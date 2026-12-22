import '../../l10n/generated/app_localizations.dart';
import 'failures.dart';

/// Turns a [Failure] into a sentence that says what happened and what to do
/// (spec §5).
///
/// This is the only place that decides that wording, so no screen can invent a
/// message, and nothing can leak an exception string into the UI. Anything that
/// is not a [Failure] is "something went wrong on our side", because an
/// unexpected error is our problem, never the user's.
String failureMessage(AppLocalizations l, Object? error) {
  if (error is! Failure) return l.errorSomethingWentWrong;

  return switch (error.kind) {
    FailureKind.offline => l.errorOffline,
    FailureKind.serverUnavailable => l.errorSomethingWentWrong,
    // Phase 5 replaces these two with the chat screen's own wording, which can
    // say when the allowance comes back. Until chat exists, nothing raises
    // them.
    FailureKind.dailyMessageLimit => l.errorSomethingWentWrong,
    FailureKind.serviceLimit => l.errorSomethingWentWrong,
    FailureKind.notSignedIn => l.errorNotSignedIn,
    FailureKind.emailNotVerified => l.verifyNotYet,
    FailureKind.missingEncryptionKey => l.errorMissingKey,
    FailureKind.decryptionFailed => l.errorDecryptionFailed,
    FailureKind.permissionDenied => l.errorPermissionDenied,
    FailureKind.unexpected => l.errorSomethingWentWrong,
  };
}
