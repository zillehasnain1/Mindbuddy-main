import { handleChat } from './chat';
import { type Env, readConfig } from './config';
import { errorResponse, WorkerError } from './errors';
import { logRequest } from './log';
import { pruneOldUsage } from './rate_limit';

/**
 * MindBuddy's AI gateway.
 *
 * What it does: verifies a Firebase ID token, checks the daily limit, runs the
 * safety classifier, and streams a reply from Workers AI.
 *
 * What it does not do, ever: store message text, log message text, or receive a
 * name, email address, user ID, university, journal entry or burnout score
 * (spec §8).
 *
 * Both endpoints are live. Chat was built only after the on-phone safety layer
 * existed, because the AI is never the only safety layer (spec §1, principle 4).
 */
export default {
  async fetch(request: Request, env: Env, _ctx: ExecutionContext): Promise<Response> {
    const started = Date.now();
    const url = new URL(request.url);
    const route = url.pathname;

    const respond = (response: Response, code?: WorkerError['code']): Response => {
      logRequest({
        route,
        status: response.status,
        durationMs: Date.now() - started,
        ...(code ? { code } : {}),
      });
      return response;
    };

    try {
      if (route === '/health' && request.method === 'GET') {
        return respond(
          new Response(JSON.stringify({ ok: true }), {
            headers: {
              'content-type': 'application/json; charset=utf-8',
              'cache-control': 'no-store',
            },
          }),
        );
      }

      if (route === '/v1/chat') {
        if (request.method !== 'POST') {
          throw WorkerError.invalidRequest('method');
        }
        return respond(await handleChat(request, env, readConfig(env)));
      }

      throw WorkerError.invalidRequest('no such route');
    } catch (error) {
      if (error instanceof WorkerError) {
        return respond(errorResponse(error), error.code);
      }
      // Anything unanticipated becomes `unavailable`. The exception itself is
      // never rendered or logged: it can carry a URL or a fragment of a body.
      const wrapped = WorkerError.unavailable();
      return respond(errorResponse(wrapped), wrapped.code);
    }
  },

  /** Clears rate-limit rows older than two days (spec §8). */
  async scheduled(_event: ScheduledController, env: Env, _ctx: ExecutionContext): Promise<void> {
    const removed = await pruneOldUsage(env);
    console.log(JSON.stringify({ route: 'scheduled/prune', removed }));
  },
} satisfies ExportedHandler<Env>;

export { readConfig };
