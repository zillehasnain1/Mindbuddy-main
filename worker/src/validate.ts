import { REQUEST_LIMITS } from './config';
import { WorkerError } from './errors';
import type { ChatContext } from './prompt';

/** A message in the conversation. Only these two roles exist. */
export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface ChatRequest {
  messages: ChatMessage[];
  context?: ChatContext;
}

const ALLOWED_ROLES = new Set(['user', 'assistant']);
const ALLOWED_TOP_LEVEL_KEYS = new Set(['messages', 'context']);
const ALLOWED_CONTEXT_KEYS = new Set([
  'mood',
  'stress',
  'examInDays',
  'localHour',
  'preferredLanguage',
]);
const ALLOWED_MOODS = ['great', 'calm', 'meh', 'low', 'stressed'] as const;
type MoodKey = (typeof ALLOWED_MOODS)[number];

function isMood(value: unknown): value is MoodKey {
  return typeof value === 'string' && (ALLOWED_MOODS as readonly string[]).includes(value);
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/**
 * Validates a `/v1/chat` body (spec §8).
 *
 * Three things this does that matter beyond tidiness:
 *
 *  1. **Rejects any role but user and assistant.** A `system` role in the body
 *     would let a client replace the prompt's limits, which the prompt itself
 *     forbids. Structure enforces it; the prompt only states it.
 *
 *  2. **Rejects unknown keys**, at the top level and inside `context`. The spec
 *     forbids sending a name, an email address, a user ID, a university,
 *     journal text or burnout scores. Rejecting extras means a future change to
 *     the app cannot quietly start sending one: it fails loudly here instead.
 *
 *  3. **Caps lengths** so the model call stays inside the free allowance and
 *     inside the 10 ms CPU budget.
 */
export function parseChatRequest(raw: unknown): ChatRequest {
  if (!isRecord(raw)) throw WorkerError.invalidRequest('not an object');

  for (const key of Object.keys(raw)) {
    if (!ALLOWED_TOP_LEVEL_KEYS.has(key)) {
      throw WorkerError.invalidRequest('unknown top-level key');
    }
  }

  const messagesRaw = raw['messages'];
  if (!Array.isArray(messagesRaw)) throw WorkerError.invalidRequest('messages not an array');
  if (messagesRaw.length === 0) throw WorkerError.invalidRequest('no messages');
  if (messagesRaw.length > REQUEST_LIMITS.maxMessages) {
    throw WorkerError.invalidRequest('too many messages');
  }

  let totalChars = 0;
  const messages: ChatMessage[] = messagesRaw.map((item) => {
    if (!isRecord(item)) throw WorkerError.invalidRequest('message not an object');

    for (const key of Object.keys(item)) {
      if (key !== 'role' && key !== 'content') {
        throw WorkerError.invalidRequest('unknown message key');
      }
    }

    const role = item['role'];
    const content = item['content'];

    if (typeof role !== 'string' || !ALLOWED_ROLES.has(role)) {
      // A `system` or `developer` role lands here.
      throw WorkerError.invalidRequest('bad role');
    }
    if (typeof content !== 'string') throw WorkerError.invalidRequest('content not a string');
    if (content.length === 0) throw WorkerError.invalidRequest('empty content');
    if (content.length > REQUEST_LIMITS.maxMessageChars) {
      throw WorkerError.invalidRequest('message too long');
    }

    totalChars += content.length;
    return { role: role as 'user' | 'assistant', content };
  });

  if (totalChars > REQUEST_LIMITS.maxTotalChars) {
    throw WorkerError.invalidRequest('conversation too long');
  }

  // The reply is to the user, so the user must have spoken last.
  if (messages[messages.length - 1]?.role !== 'user') {
    throw WorkerError.invalidRequest('last message not from user');
  }

  const context = parseContext(raw['context']);
  return context === undefined ? { messages } : { messages, context };
}

function parseContext(raw: unknown): ChatContext | undefined {
  if (raw === undefined || raw === null) return undefined;
  if (!isRecord(raw)) throw WorkerError.invalidRequest('context not an object');

  for (const key of Object.keys(raw)) {
    if (!ALLOWED_CONTEXT_KEYS.has(key)) {
      // This is the line that stops a nickname, an email address or a burnout
      // score reaching the model because someone added a field to the app.
      throw WorkerError.invalidRequest('unknown context key');
    }
  }

  const context: ChatContext = {};

  const mood = raw['mood'];
  if (mood !== undefined) {
    if (!isMood(mood)) throw WorkerError.invalidRequest('bad mood');
    context.mood = mood;
  }

  const stress = raw['stress'];
  if (stress !== undefined) {
    if (typeof stress !== 'number' || !Number.isInteger(stress) || stress < 0 || stress > 10) {
      throw WorkerError.invalidRequest('bad stress');
    }
    context.stress = stress;
  }

  const examInDays = raw['examInDays'];
  if (examInDays !== undefined) {
    if (
      typeof examInDays !== 'number' ||
      !Number.isInteger(examInDays) ||
      examInDays < 0 ||
      examInDays > 365
    ) {
      throw WorkerError.invalidRequest('bad examInDays');
    }
    context.examInDays = examInDays;
  }

  const localHour = raw['localHour'];
  if (localHour !== undefined) {
    if (
      typeof localHour !== 'number' ||
      !Number.isInteger(localHour) ||
      localHour < 0 ||
      localHour > 23
    ) {
      throw WorkerError.invalidRequest('bad localHour');
    }
    context.localHour = localHour;
  }

  const preferredLanguage = raw['preferredLanguage'];
  if (preferredLanguage !== undefined) {
    // A language tag, not free text — capped so it cannot smuggle a sentence.
    if (
      typeof preferredLanguage !== 'string' ||
      preferredLanguage.length > 32 ||
      !/^[A-Za-z0-9_-]+$/.test(preferredLanguage)
    ) {
      throw WorkerError.invalidRequest('bad preferredLanguage');
    }
    context.preferredLanguage = preferredLanguage;
  }

  return Object.keys(context).length === 0 ? undefined : context;
}
