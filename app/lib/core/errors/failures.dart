/// What went wrong, in a form the UI can turn into a sentence.
///
/// Every message shown to the user says what happened *and* what to do
/// (spec §5). Never show a raw exception, a status code or a stack trace.
enum FailureKind {
  /// No usable connection. The user's work is kept locally.
  offline,

  /// Reached the server, but it could not answer right now.
  serverUnavailable,

  /// The user has used their messages for today (spec §8).
  dailyMessageLimit,

  /// The shared free allowance for the AI model is spent for the day.
  serviceLimit,

  /// Signed out, or the session expired.
  notSignedIn,

  /// Signed in but the email address has not been verified yet.
  emailNotVerified,

  /// The encryption key for this account is not on this device, so encrypted
  /// items cannot be read (spec §11).
  missingEncryptionKey,

  /// Stored data could not be decrypted — wrong key, or it was tampered with.
  decryptionFailed,

  /// The device refused a permission the action needs.
  permissionDenied,

  /// Something we did not anticipate. Logged without any user content.
  unexpected,
}

/// A failure that has already been reduced to something safe to display.
///
/// It deliberately carries no user text, no identifiers and no payload, so that
/// it can be logged without leaking anything (spec §11).
class Failure implements Exception {
  const Failure(this.kind, {this.retryable = true, this.debugHint});

  final FailureKind kind;

  /// Whether offering "Try again" makes sense.
  final bool retryable;

  /// A short, non-sensitive hint for developers. Never shown to the user and
  /// never contains journal text, chat text, email addresses or IDs.
  final String? debugHint;

  @override
  String toString() =>
      'Failure(${kind.name}${debugHint == null ? '' : ', $debugHint'})';
}
