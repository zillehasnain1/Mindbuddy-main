import { classifySafety } from './classify';
import { type Config, type Env, NIGHT_HOURS, REQUEST_LIMITS } from './config';
import { WorkerError } from './errors';
import { buildSystemMessage } from './prompt';
import {
  consumeBurst,
  consumeDailyMessage,
  hashUserId,
  remainingToday,
} from './rate_limit';
import {
  type ChatTone,
  ReasoningFilter,
  readModelStream,
  sse,
  sseHeaders,
} from './stream';
import { type ChatRequest, parseChatRequest } from './validate';
import { verifyFirebaseToken } from './auth';

/**
 * `POST /v1/chat` (spec §8).
 *
 * The order of what happens here is the whole design, so it is worth stating:
 *
 *  1. Verify the Firebase ID token. Nothing else runs for an unverified caller.
 *  2. Validate the body — roles, lengths, and no key the spec did not list.
 *  3. Burst limit, so one runaway client cannot spend the shared allowance.
 *  4. **Classify for safety, before the reply and before the daily count.**
 *  5. If `urgent`: send `meta` and stop. No generated reply at all, and nothing
 *     taken from the user's thirty messages — safety replies are never rate
 *     limited (spec §8).
 *  6. Otherwise take one message from the daily allowance and stream a reply.
 *
 * Classifying before counting is what makes "limits must never hide Support"
 * true: a student at their daily limit who writes something urgent still gets
 * `meta` with `safety: "urgent"`, because step 4 happens before step 6.
 */
export async function handleChat(
  request: Request,
  env: Env,
  config: Config,
): Promise<Response> {
  const user = await verifyFirebaseToken(
    request.headers.get('authorization'),
    env.FIREBASE_PROJECT_ID,
  );

  const body = await readBody(request);
  const parsed: ChatRequest = parseChatRequest(body);

  const userHash = await hashUserId(user.uid, env.USER_ID_SALT);
  await consumeBurst(env, config, userHash);

  const classification = await classifySafety(env, config, parsed.messages);

  const tone = chooseTone(classification.level, parsed.context?.mood);

  if (classification.level === 'urgent') {
    // The fixed, reviewed message lives in the app, bundled, in the user's own
    // language — so it is shown even with no signal, and it is never something
    // a model wrote (spec §8).
    const remaining = await remainingToday(env, config, userHash);
    const stream = new ReadableStream<Uint8Array>({
      start(controller) {
        const encoder = new TextEncoder();
        controller.enqueue(
          encoder.encode(
            sse.meta({
              tone: 'calm',
              safety: 'urgent',
              remaining,
              safetyChecked: classification.checked,
            }),
          ),
        );
        controller.enqueue(encoder.encode(sse.done()));
        controller.close();
      },
    });
    return new Response(stream, { headers: sseHeaders() });
  }

  const usage = await consumeDailyMessage(env, config, userHash);

  const night = isNight(parsed.context?.localHour);
  const maxTokens = night ? config.maxReplyTokensNight : config.maxReplyTokens;

  let modelStream: ReadableStream<Uint8Array>;
  try {
    modelStream = (await env.AI.run(config.chatModel, {
      messages: [
        { role: 'system', content: buildSystemMessage(parsed.context) },
        ...parsed.messages,
      ],
      stream: true,
      max_tokens: maxTokens,
      temperature: config.temperature,
      // Spec §8, requirement 8: reasoning off. The model may ignore the hint,
      // so ReasoningFilter strips any that appears anyway.
      chat_template_kwargs: { enable_thinking: false },
      // The binding's types do not describe the streaming return for an
      // arbitrary model id, so the cast goes through `unknown`. The shape is
      // the platform's documented SSE stream, which readModelStream parses.
    })) as unknown as ReadableStream<Uint8Array>;
  } catch {
    // Most often the daily neuron allowance (spec §8, requirement 4). The user
    // has already been charged a message for a reply they did not get, which is
    // the wrong way round — but refunding it needs a second write, and the app
    // falls back to a bundled reply here. Noted in docs/DECISIONS.md.
    throw WorkerError.serviceLimit();
  }

  return new Response(
    toSseStream(modelStream, {
      tone,
      safety: classification.level,
      remaining: usage.remaining,
      safetyChecked: classification.checked,
    }),
    { headers: sseHeaders() },
  );
}

/** Reads the body, refusing one that is too big before parsing it. */
async function readBody(request: Request): Promise<unknown> {
  const declared = request.headers.get('content-length');
  if (declared !== null && Number(declared) > REQUEST_LIMITS.maxBodyBytes) {
    throw WorkerError.invalidRequest('body too large');
  }

  const text = await request.text();
  if (text.length > REQUEST_LIMITS.maxBodyBytes) {
    // A request with no content-length, or a lying one.
    throw WorkerError.invalidRequest('body too large');
  }

  try {
    return JSON.parse(text) as unknown;
  } catch {
    throw WorkerError.invalidRequest('not json');
  }
}

/**
 * Which face Buddy wears while the reply arrives (spec §7.4).
 *
 * Worked out here rather than asked of a model: a second model call would cost
 * neurons and latency for something two rules decide well enough.
 */
export function chooseTone(
  safety: 'none' | 'concern' | 'urgent',
  mood: string | undefined,
): ChatTone {
  if (safety !== 'none') return 'calm';
  switch (mood) {
    case 'great':
      return 'bright';
    case 'calm':
      return 'warm';
    case 'low':
    case 'stressed':
      return 'gentle';
    default:
      return 'warm';
  }
}

/** Whether the user's local hour counts as night, for a shorter reply. */
export function isNight(localHour: number | undefined): boolean {
  if (typeof localHour !== 'number') return false;
  return localHour >= NIGHT_HOURS.from || localHour < NIGHT_HOURS.to;
}

/**
 * Wraps the model's stream in the app's event shape.
 *
 * The `meta` event goes first, before a single token, so the app can set
 * Buddy's face and show a Support card from the very start of a reply rather
 * than after it.
 */
function toSseStream(
  source: ReadableStream<Uint8Array>,
  meta: Parameters<typeof sse.meta>[0],
): ReadableStream<Uint8Array> {
  const encoder = new TextEncoder();
  const filter = new ReasoningFilter();

  return new ReadableStream<Uint8Array>({
    async start(controller) {
      controller.enqueue(encoder.encode(sse.meta(meta)));

      try {
        for await (const chunk of readModelStream(source)) {
          const text = filter.push(chunk);
          if (text !== '') controller.enqueue(encoder.encode(sse.delta(text)));
        }

        const tail = filter.flush();
        if (tail !== '') controller.enqueue(encoder.encode(sse.delta(tail)));

        controller.enqueue(encoder.encode(sse.done()));
      } catch {
        // The model died mid-reply. The app keeps what it has and offers
        // "try again"; it never pretends the half-reply is complete.
        controller.enqueue(encoder.encode(sse.error('unavailable')));
      } finally {
        controller.close();
      }
    },
  });
}
