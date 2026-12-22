import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/env.dart';
import '../../../core/logging.dart';

enum VoiceAvailability {
  available,

  /// The microphone or speech recognition was refused.
  notAllowed,

  /// This phone cannot recognise the language Buddy is set to.
  unsupported,
}

/// Turns speech into text with the phone's own recogniser (spec §7.4).
///
/// MindBuddy never records or stores the sound. The phone's provider — Apple or
/// Google — may process it on its servers, and the app says so before the first
/// use.
abstract interface class VoiceInput {
  /// Whether permission is already given. Never shows a prompt.
  Future<bool> hasPermission();

  /// Asks for permission if needed, then checks the language.
  Future<VoiceAvailability> prepare(String chatLanguage);

  /// Calls [onText] with everything heard so far, and [onDone] once when
  /// listening ends for any reason.
  Future<void> start({
    required void Function(String text) onText,
    required void Function() onDone,
  });

  Future<void> stop();
}

class PhoneVoiceInput implements VoiceInput {
  final SpeechToText _speech = SpeechToText();

  /// Null lets the phone use its own language.
  String? _locale;
  void Function()? _onDone;

  @override
  Future<bool> hasPermission() async {
    try {
      return await _speech.hasPermission;
    } on Object catch (error) {
      Log.failure('voice.permission', error.runtimeType.toString());
      return false;
    }
  }

  @override
  Future<VoiceAvailability> prepare(String chatLanguage) async {
    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _finish();
        },
        onError: (_) => _finish(),
      );
      if (!ready) {
        return await _speech.hasPermission
            ? VoiceAvailability.unsupported
            : VoiceAvailability.notAllowed;
      }

      final locales = await _speech.locales();
      if (chatLanguage != 'ur') {
        _locale = null;
        return locales.isEmpty
            ? VoiceAvailability.unsupported
            : VoiceAvailability.available;
      }
      _locale = locales
          .map((locale) => locale.localeId)
          .where((id) => id.toLowerCase().startsWith('ur'))
          .firstOrNull;
      return _locale == null
          ? VoiceAvailability.unsupported
          : VoiceAvailability.available;
    } on Object catch (error) {
      Log.failure('voice.prepare', error.runtimeType.toString());
      return VoiceAvailability.unsupported;
    }
  }

  @override
  Future<void> start({
    required void Function(String text) onText,
    required void Function() onDone,
  }) async {
    _onDone = onDone;
    try {
      await _speech.listen(
        onResult: (result) => onText(result.recognizedWords),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          cancelOnError: true,
          autoPunctuation: true,
          pauseFor: const Duration(seconds: 5),
          listenFor: const Duration(minutes: 1),
          localeId: _locale,
        ),
      );
    } on Object catch (error) {
      Log.failure('voice.start', error.runtimeType.toString());
      _finish();
    }
  }

  @override
  Future<void> stop() async {
    await _speech.stop();
    _finish();
  }

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }
}

/// Null in demo mode, which never uses a network: the button is then hidden.
final voiceInputProvider = Provider<VoiceInput?>(
  (ref) => AppConfig.env.isDemo ? null : PhoneVoiceInput(),
);
