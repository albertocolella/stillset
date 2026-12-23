import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The workout's signals: a short beep and buzz for each of the last seconds
/// of a countdown, a longer one when a timer ends.
abstract class Beeper {
  Future<void> tick();
  Future<void> end();
  Future<void> buzzShort();
  Future<void> buzzLong();
  Future<void> dispose();
}

/// Does nothing; used in tests.
class SilentBeeper implements Beeper {
  const SilentBeeper();

  @override
  Future<void> tick() async {}

  @override
  Future<void> end() async {}

  @override
  Future<void> buzzShort() async {}

  @override
  Future<void> buzzLong() async {}

  @override
  Future<void> dispose() async {}
}

/// Plays bundled beeps and drives the vibration motor directly, so the
/// signals work even with the phone's touch vibration turned off. The sound
/// only lowers other audio for a moment, so music keeps playing.
class AudioBeeper implements Beeper {
  AudioBeeper() {
    _tick = _load('sounds/tick.wav');
    _end = _load('sounds/end.wav');
  }

  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      // Media volume, like music and timers: a phone on silent or with a low
      // ring volume still beeps.
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  late final Future<AudioPlayer?> _tick;
  late final Future<AudioPlayer?> _end;

  /// Loads the sound once, so each beep only rewinds and plays.
  static Future<AudioPlayer?> _load(String asset) async {
    try {
      final p = AudioPlayer();
      await p.setAudioContext(_context);
      await p.setReleaseMode(ReleaseMode.stop);
      await p.setSource(AssetSource(asset));
      return p;
    } catch (e) {
      debugPrint('Beep $asset unavailable: $e');
      return null;
    }
  }

  Future<void> _play(Future<AudioPlayer?> player) async {
    try {
      final p = await player;
      if (p == null) return;
      await p.seek(Duration.zero);
      await p.resume();
    } catch (e) {
      // A missing sound must never stop the workout.
      debugPrint('Beep failed: $e');
    }
  }

  @override
  Future<void> tick() => _play(_tick);

  @override
  Future<void> end() => _play(_end);

  static const _vibration = MethodChannel('app.stillset/vibration');

  /// Vibrates for [ms] through the app's own Android code. [usage] picks the
  /// phone setting that applies: "media" (the default, not muted by silent
  /// mode), "alarm", "ring", "touch" or "notification". Returns what Android
  /// answered, for the test button.
  static Future<String> vibrate(int ms, {String usage = 'media'}) async {
    try {
      final result = await _vibration.invokeMethod<String>('vibrate', {'ms': ms, 'usage': usage});
      return result ?? 'no answer';
    } catch (e) {
      debugPrint('Vibration failed: $e');
      return 'error $e';
    }
  }

  /// Whether the phone's main vibration switch is on; null when unknown.
  /// Replaceable in tests.
  static Future<bool?> Function() vibrationEnabled = () async {
    try {
      return await _vibration.invokeMethod<bool>('vibrationEnabled');
    } catch (_) {
      return null;
    }
  };

  /// Opens the phone's sound and vibration settings.
  static Future<void> openVibrationSettings() async {
    try {
      await _vibration.invokeMethod<void>('openVibrationSettings');
    } catch (e) {
      debugPrint('Settings not opened: $e');
    }
  }

  @override
  Future<void> buzzShort() => vibrate(80);

  @override
  Future<void> buzzLong() => vibrate(400);

  @override
  Future<void> dispose() async {
    await (await _tick)?.dispose();
    await (await _end)?.dispose();
  }
}
