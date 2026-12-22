import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show FlutterErrorDetails, debugPrint;

import 'env.dart';

/// Logging that cannot leak user content.
///
/// Spec §11: "No sensitive text in logs, notifications, URLs or error reports."
/// So this takes an event name and a small map of values that are safe by
/// construction — counts, durations, enum names, error codes. It never takes a
/// free-text message, and it refuses values that are not of a safe type.
abstract final class Log {
  /// Values an [event] field may hold. A `String` is allowed only because enum names
  /// and error codes are strings; callers must not pass user text, and the
  /// assertion below catches the obvious cases in debug builds.
  static bool _isSafe(Object? v) =>
      v == null || v is num || v is bool || v is Duration || v is String;

  static void event(String name, [Map<String, Object?> fields = const {}]) {
    assert(() {
      for (final e in fields.entries) {
        if (!_isSafe(e.value)) {
          throw ArgumentError('Log field "${e.key}" is not a safe type');
        }
        if (e.value is String && (e.value! as String).length > 64) {
          throw ArgumentError(
            'Log field "${e.key}" is longer than 64 characters — it looks like '
            'user content, which must never be logged.',
          );
        }
      }
      return true;
    }());

    if (AppEnv.current == AppEnv.prod) return;
    final rendered = fields.isEmpty
        ? name
        : '$name ${fields.entries.map((e) => '${e.key}=${e.value}').join(' ')}';
    developer.log(rendered, name: 'mindbuddy');
  }

  /// Records that something failed, by kind only. The exception object itself
  /// is never rendered, because a Firebase or HTTP exception can carry a URL,
  /// an email address or a document path.
  static void failure(String where, String kind) {
    event('failure', {'where': where, 'kind': kind});
  }

  /// For wiring up `FlutterError.onError`. Flutter's own error text can contain
  /// widget content, so in release builds only the library and a flag are kept.
  static void flutterError(FlutterErrorDetails details) {
    if (AppEnv.current == AppEnv.prod) {
      event('flutter_error', {'library': details.library ?? 'unknown'});
      return;
    }
    debugPrint(details.toString());
  }
}
