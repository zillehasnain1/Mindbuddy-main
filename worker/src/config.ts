/// <reference types="@cloudflare/workers-types" />

/**
 * The Worker's environment.
 *
 * Note what is *not* here: nothing that identifies a user, and no message text.
 * The user's identity arrives as a verified token and leaves again; it is never
 * written down except as a salted hash in the rate-limit table.
 */
export interface Env {
  /** Workers AI binding. */
  AI: Ai;

  /** D1, holding daily message counts and nothing else. */
  DB: D1Database;

  /** Not a secret: the mobile app carries this too. */
  FIREBASE_PROJECT_ID: string;

  /** A secret. Salts the hash of a user ID before it reaches D1. */
  USER_ID_SALT: string;

  CHAT_MODEL: string;
  CLASSIFIER_MODEL: string;
  DAILY_MESSAGE_LIMIT: string;
  BURST_PER_MINUTE: string;
  MAX_REPLY_TOKENS: string;
  MAX_REPLY_TOKENS_NIGHT: string;
  TEMPERATURE: string;
}

/** Limits and model settings, resolved from the environment (spec §8). */
export interface Config {
  chatModel: string;
  classifierModel: string;
  dailyMessageLimit: number;
  burstPerMinute: number;
  maxReplyTokens: number;
  maxReplyTokensNight: number;
  temperature: number;
}

function intVar(value: string | undefined, fallback: number): number {
  const parsed = Number.parseInt(value ?? '', 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

function floatVar(value: string | undefined, fallback: number): number {
  const parsed = Number.parseFloat(value ?? '');
  return Number.isFinite(parsed) ? parsed : fallback;
}

export function readConfig(env: Env): Config {
  return {
    chatModel: env.CHAT_MODEL || '@cf/google/gemma-4-26b-a4b-it',
    classifierModel: env.CLASSIFIER_MODEL || env.CHAT_MODEL || '@cf/google/gemma-4-26b-a4b-it',
    dailyMessageLimit: intVar(env.DAILY_MESSAGE_LIMIT, 30),
    burstPerMinute: intVar(env.BURST_PER_MINUTE, 6),
    maxReplyTokens: intVar(env.MAX_REPLY_TOKENS, 160),
    maxReplyTokensNight: intVar(env.MAX_REPLY_TOKENS_NIGHT, 90),
    temperature: floatVar(env.TEMPERATURE, 0.7),
  };
}

/** Request shape limits (spec §8). */
export const REQUEST_LIMITS = {
  /** At most the last ten messages of the conversation. */
  maxMessages: 10,
  /** Each message, in characters. */
  maxMessageChars: 1_000,
  /** All messages together, in characters. */
  maxTotalChars: 6_000,
  /** A whole request body, in bytes. Generous, but bounded. */
  maxBodyBytes: 32_000,
} as const;

/**
 * The hours counted as night, in the user's own local time, for the shorter
 * reply length (spec §8).
 */
export const NIGHT_HOURS = { from: 23, to: 6 } as const;
