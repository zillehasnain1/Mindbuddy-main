import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/logging.dart';
import '../../../core/time/app_clock.dart';
import 'exercise_controller.dart';

/// The bundled loops (spec §7.7). All four are made by
/// `app/tool/make_sounds.dart`, so there is no licence to clear.
enum CalmSound {
  rain,
  waves,
  night,
  brown;

  String get asset => 'assets/audio/$name.wav';
}

class SoundState {
  const SoundState({
    this.playing,
    this.volume = 0.7,
    this.stopsAt,
    this.sleepMinutes,
    this.failed = false,
    this.justStopped = false,
  });

  final CalmSound? playing;
  final double volume;

  /// When the sleep timer ends the sound, and what it was set to.
  final DateTime? stopsAt;
  final int? sleepMinutes;

  final bool failed;

  /// A sound was listened to and then stopped, so "did that help?" makes sense.
  final bool justStopped;
}

/// Plays one loop at a time. It carries on while the user moves around the app
/// and when the screen is off, until stopped or until the sleep timer ends.
class SoundController extends Notifier<SoundState> {
  AudioPlayer? _player;
  Timer? _sleep;
  Timer? _fade;
  DateTime? _startedAt;

  /// Below this it was a listen to see what it is, not an exercise.
  static const int _minSecondsToRecord = 30;

  @override
  SoundState build() {
    ref.onDispose(() {
      _sleep?.cancel();
      _fade?.cancel();
      unawaited(_player?.dispose());
    });
    return const SoundState();
  }

  Future<void> toggle(CalmSound sound) async {
    if (state.playing == sound) return stop();

    _fade?.cancel();
    if (state.playing != null) _record(state.playing!);
    _startedAt = ref.read(appClockProvider).now();
    state = SoundState(
      playing: sound,
      volume: state.volume,
      stopsAt: state.stopsAt,
      sleepMinutes: state.sleepMinutes,
    );

    try {
      final player = _player ??= await _makePlayer();
      await player.setAsset(sound.asset);
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(state.volume);
      // play() completes when the sound ends, which for a loop is never.
      if (state.playing == sound) unawaited(player.play());
    } on Object catch (error) {
      // Switching sounds quickly interrupts the first load. That is not a
      // failure of the one now playing.
      if (state.playing != sound) return;
      Log.failure('sound.play', error.runtimeType.toString());
      _sleep?.cancel();
      state = SoundState(volume: state.volume, failed: true);
    }
  }

  Future<AudioPlayer> _makePlayer() async {
    // "Playback" is what lets it be heard with the ringer off and carry on when
    // the screen locks.
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    return AudioPlayer();
  }

  Future<void> setVolume(double volume) async {
    state = SoundState(
      playing: state.playing,
      volume: volume,
      stopsAt: state.stopsAt,
      sleepMinutes: state.sleepMinutes,
      justStopped: state.justStopped,
    );
    await _player?.setVolume(volume);
  }

  /// Null turns the timer off.
  void setSleepTimer(int? minutes) {
    _sleep?.cancel();
    DateTime? stopsAt;
    if (minutes != null) {
      final length = Duration(minutes: minutes);
      stopsAt = ref.read(appClockProvider).now().add(length);
      _sleep = Timer(length, _fadeOut);
    }
    state = SoundState(
      playing: state.playing,
      volume: state.volume,
      stopsAt: stopsAt,
      sleepMinutes: minutes,
      justStopped: state.justStopped,
    );
  }

  /// Twelve seconds down to silence, so the end does not wake anyone.
  void _fadeOut() {
    var step = 0;
    _fade?.cancel();
    _fade = Timer.periodic(const Duration(milliseconds: 400), (timer) {
      step++;
      if (step >= 30) {
        timer.cancel();
        unawaited(stop());
        return;
      }
      unawaited(_player?.setVolume(state.volume * (1 - step / 30)));
    });
  }

  Future<void> stop() async {
    _sleep?.cancel();
    _fade?.cancel();
    final was = state.playing;
    final recorded = was != null && _record(was);
    state = SoundState(volume: state.volume, justStopped: recorded);
    await _player?.pause();
  }

  bool _record(CalmSound sound) {
    final started = _startedAt;
    _startedAt = null;
    if (started == null) return false;
    final seconds = ref
        .read(appClockProvider)
        .now()
        .difference(started)
        .inSeconds;
    if (seconds < _minSecondsToRecord) return false;
    unawaited(
      ref
          .read(exerciseRecorderProvider.notifier)
          .record(
            exercise: 'sound-${sound.name}',
            // The rules cap one exercise at a day.
            seconds: seconds.clamp(0, 86400),
          ),
    );
    return true;
  }
}

final soundProvider = NotifierProvider<SoundController, SoundState>(
  SoundController.new,
);
