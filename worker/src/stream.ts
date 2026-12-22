import type { ErrorCode } from './errors';

/**
 * The server-sent events `/v1/chat` emits (spec §8).
 *
 * `meta` once, then any number of `delta`s, then exactly one `done` or one
 * `error`. The app can rely on that order.
 */
export type ChatTone = 'bright' | 'warm' | 'calm' | 'gentle';

export interface MetaEvent {
  tone: ChatTone;
  safety: 'none' | 'concern' | 'urgent';
  remaining: number;
  /**
   * Whether the Worker's own classifier answered.
   *
   * An addition to the shape spec §8 lists, and a deliberate one: without it
   * `safety: "none"` means both "checked, nothing found" and "could not
   * check", and the spec also says never to treat a failed check as proof of
   * safety. The app needs to tell those apart to honour that, so the Worker
   * says which it was. Recorded in docs/DECISIONS.md.
   */
  safetyChecked: boolean;
}

function event(name: string, data: unknown): string {
  return `event: ${name}\ndata: ${JSON.stringify(data)}\n\n`;
}

export const sse = {
  meta: (meta: MetaEvent): string => event('meta', meta),
  delta: (text: string): string => event('delta', { text }),
  done: (): string => event('done', {}),
  error: (code: ErrorCode): string => event('error', { code }),
};

export function sseHeaders(): HeadersInit {
  return {
    'content-type': 'text/event-stream; charset=utf-8',
    'cache-control': 'no-store',
    connection: 'keep-alive',
    // The app is the only client; nothing in a browser should be reading this.
    'x-content-type-options': 'nosniff',
  };
}

/**
 * Strips reasoning the model should not have produced.
 *
 * Spec §8: reasoning is turned off through `chat_template_kwargs`, but "must
 * never reach the user" is too important to rest on one switch — a model
 * update, or a model swapped in from config, could start emitting
 * `<think>…</think>` again. So the text is filtered on the way out as well.
 *
 * It is a streaming filter, so it has to cope with a tag split across chunks.
 */
export class ReasoningFilter {
  private buffer = '';
  private inside = false;

  private static readonly openTags = ['<think>', '<thinking>', '<reasoning>'];
  private static readonly closeTags = ['</think>', '</thinking>', '</reasoning>'];

  /** The longest tag, so the tail held back is never longer than it needs. */
  private static readonly maxTag = 12;

  /** Feeds a chunk in and returns whatever is safe to send on. */
  push(chunk: string): string {
    this.buffer += chunk;
    let out = '';

    for (;;) {
      if (this.inside) {
        const close = ReasoningFilter.firstIndex(
          this.buffer,
          ReasoningFilter.closeTags,
        );
        if (close === null) {
          // Still inside: keep only enough to recognise a split closing tag.
          this.buffer = this.buffer.slice(-ReasoningFilter.maxTag);
          return out;
        }
        this.buffer = this.buffer.slice(close.index + close.tag.length);
        this.inside = false;
        continue;
      }

      const open = ReasoningFilter.firstIndex(
        this.buffer,
        ReasoningFilter.openTags,
      );
      if (open === null) {
        // Hold back a short tail in case a tag is split across chunks.
        const keep = Math.min(this.buffer.length, ReasoningFilter.maxTag);
        out += this.buffer.slice(0, this.buffer.length - keep);
        this.buffer = this.buffer.slice(this.buffer.length - keep);
        return out;
      }

      out += this.buffer.slice(0, open.index);
      this.buffer = this.buffer.slice(open.index + open.tag.length);
      this.inside = true;
    }
  }

  /** Whatever is left once the model has finished. */
  flush(): string {
    if (this.inside) {
      // An unclosed reasoning block: drop it rather than show it.
      this.buffer = '';
      return '';
    }
    const rest = this.buffer;
    this.buffer = '';
    return rest;
  }

  private static firstIndex(
    haystack: string,
    tags: readonly string[],
  ): { index: number; tag: string } | null {
    let best: { index: number; tag: string } | null = null;
    for (const tag of tags) {
      const index = haystack.indexOf(tag);
      if (index !== -1 && (best === null || index < best.index)) {
        best = { index, tag };
      }
    }
    return best;
  }
}

/**
 * The answer text in one Workers AI result or stream chunk, or null.
 *
 * Models on the platform use two shapes: `{response}`, and the OpenAI one,
 * `{choices: [{message | delta: {content}}]}`, which is what Gemma 4 sends.
 * `reasoning_content` is deliberately never read: reasoning must not reach the
 * user (spec §8).
 */
export function modelText(result: unknown): string | null {
  const shape = result as {
    response?: unknown;
    choices?: { message?: { content?: unknown }; delta?: { content?: unknown } }[];
  } | null;

  const choice = shape?.choices?.[0];
  const text = choice?.delta?.content ?? choice?.message?.content ?? shape?.response;
  return typeof text === 'string' ? text : null;
}

/**
 * Pulls the text out of Workers AI's own SSE stream.
 *
 * This yields just the text, so the chat handler never has to know the shape
 * each model uses (see `modelText`). A final `data: [DONE]` is skipped.
 */
export async function* readModelStream(
  stream: ReadableStream<Uint8Array>,
): AsyncGenerator<string> {
  const reader = stream.getReader();
  const decoder = new TextDecoder();
  let pending = '';

  try {
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;

      pending += decoder.decode(value, { stream: true });

      let newline = pending.indexOf('\n');
      while (newline !== -1) {
        const line = pending.slice(0, newline).trim();
        pending = pending.slice(newline + 1);
        newline = pending.indexOf('\n');

        if (!line.startsWith('data:')) continue;
        const payload = line.slice(5).trim();
        if (payload === '' || payload === '[DONE]') continue;

        try {
          const text = modelText(JSON.parse(payload));
          if (text !== null && text !== '') yield text;
        } catch {
          // A partial or malformed line is skipped rather than shown. Never
          // logged: it would be model output.
        }
      }
    }
  } finally {
    reader.releaseLock();
  }
}
