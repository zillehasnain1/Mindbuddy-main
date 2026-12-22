import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failures.dart';
import '../../../core/logging.dart';
import '../../../core/theme/mood.dart';
import '../../home/presentation/home_controller.dart';
import '../data/check_in_repository.dart';
import '../domain/check_in.dart';

/// Saving, changing and deleting a check-in (spec §7.3).
///
/// The mood tap saves on its own, before the sheet opens, because the spec's
/// first principle is that a check-in takes about ten seconds — the details are
/// an offer, not a second step the user has to finish for the first one to
/// count.
class CheckInController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  CheckInRepository get _repository => ref.read(checkInRepositoryProvider);

  String? get _uid => ref.read(currentUidProvider);

  /// Records [mood] and returns the new check-in's id, or null if it failed.
  Future<String?> recordMood(Mood mood) async {
    final uid = _uid;
    if (uid == null) {
      state = AsyncError<void>(
        const Failure(FailureKind.notSignedIn, retryable: false),
        StackTrace.current,
      );
      return null;
    }

    state = const AsyncLoading<void>();
    try {
      final id = await _repository.add(uid, CheckInDraft(mood: mood));
      state = const AsyncData<void>(null);
      return id;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return null;
    } on Object catch (_, stack) {
      Log.failure('checkin.record', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return null;
    }
  }

  /// Saves the optional details onto a check-in that already exists.
  Future<bool> saveDetails(String id, CheckInDraft draft) =>
      _run(() => _repository.update(_uid!, id, draft));

  /// Deletable any time (spec §7.3).
  Future<bool> delete(String id) => _run(() => _repository.delete(_uid!, id));

  Future<bool> _run(Future<void> Function() action) async {
    if (_uid == null) {
      state = AsyncError<void>(
        const Failure(FailureKind.notSignedIn, retryable: false),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<void>();
    try {
      await action();
      state = const AsyncData<void>(null);
      return true;
    } on Failure catch (failure, stack) {
      state = AsyncError<void>(failure, stack);
      return false;
    } on Object catch (_, stack) {
      Log.failure('checkin.action', 'unexpected');
      state = AsyncError<void>(const Failure(FailureKind.unexpected), stack);
      return false;
    }
  }
}

final checkInControllerProvider =
    NotifierProvider<CheckInController, AsyncValue<void>>(
      CheckInController.new,
    );
