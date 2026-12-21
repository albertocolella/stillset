import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// The workout's sounds: a short beep for each of the last seconds of a
/// countdown, and a longer one when a timer ends.
abstract class Beeper {
  Future<void> tick();
  Future<void> end();
  Future<void> dispose();
}

/// Plays nothing; used in tests.
class SilentBeeper implements Beeper {
  const SilentBeeper();

  @override
  Future<void> tick() async {}

  @override
  Future<void> end() async {}

  @override
  Future<void> dispose() async {}
}

/// Plays bundled beeps. The sound only lowers other audio for a moment, so
/// music keeps playing.
class AudioBeeper implements Beeper {
  AudioBeeper();

  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  AudioPlayer? _tick;
  AudioPlayer? _end;

  Future<AudioPlayer> _player() async {
    final p = AudioPlayer();
    await p.setAudioContext(_context);
    await p.setPlayerMode(PlayerMode.lowLatency);
    await p.setReleaseMode(ReleaseMode.stop);
    return p;
  }

  Future<void> _play(Future<AudioPlayer> Function() get, String asset) async {
    try {
      final p = await get();
      await p.stop();
      await p.play(AssetSource(asset));
    } catch (e) {
      // A missing sound must never stop the workout.
      debugPrint('Beep failed: $e');
    }
  }

  @override
  Future<void> tick() => _play(() async => _tick ??= await _player(), 'sounds/tick.wav');

  @override
  Future<void> end() => _play(() async => _end ??= await _player(), 'sounds/end.wav');

  @override
  Future<void> dispose() async {
    await _tick?.dispose();
    await _end?.dispose();
  }
}
