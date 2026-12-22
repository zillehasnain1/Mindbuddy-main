/**
 * The only error codes the Worker ever returns (spec §8).
 *
 * The app maps each one to a sentence that says what happened and what to do.
 * No error carries a message, a stack trace or anything from the request.
 */
export type ErrorCode =
  | 'unauthorized'
  | 'invalid_request'
  | 'user_limit'
  | 'service_limit'
  | 'unavailable';

export class WorkerError extends Error {
  constructor(
    readonly code: ErrorCode,
    readonly status: number,
    /** A short, non-sensitive note for the developer. Never returned, never logged. */
    readonly hint?: string,
  ) {
    super(code);
    this.name = 'WorkerError';
  }

  static unauthorized(hint?: string): WorkerError {
    return new WorkerError('unauthorized', 401, hint);
  }

  static invalidRequest(hint?: string): WorkerError {
    return new WorkerError('invalid_request', 400, hint);
  }

  /** This user has used their messages for today. */
  static userLimit(): WorkerError {
    return new WorkerError('user_limit', 429, 'daily');
  }

  /** The shared Workers AI allowance is spent. Resets at 00:00 UTC. */
  static serviceLimit(): WorkerError {
    return new WorkerError('service_limit', 429, 'neurons');
  }

  static unavailable(hint?: string): WorkerError {
    return new WorkerError('unavailable', 503, hint);
  }
}

/** A JSON error response. The body carries the code and nothing else. */
export function errorResponse(error: WorkerError): Response {
  return new Response(JSON.stringify({ error: error.code }), {
    status: error.status,
    headers: {
      'content-type': 'application/json; charset=utf-8',
      'cache-control': 'no-store',
    },
  });
}
