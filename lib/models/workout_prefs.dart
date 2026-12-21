/// How the workout screen signals the person: all on by default, changed in
/// Profilo.
class WorkoutPrefs {
  const WorkoutPrefs({this.sound = true, this.vibration = true, this.keepScreenOn = true});

  /// Beeps in the last seconds of a countdown and when a timer ends.
  final bool sound;
  final bool vibration;

  /// Keeps the screen from turning off during a workout.
  final bool keepScreenOn;

  WorkoutPrefs copyWith({bool? sound, bool? vibration, bool? keepScreenOn}) => WorkoutPrefs(
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      );

  Map<String, Object?> toJson() => {'sound': sound, 'vibration': vibration, 'keep_screen_on': keepScreenOn};

  factory WorkoutPrefs.fromJson(Map<String, Object?> json) => WorkoutPrefs(
        sound: json['sound'] as bool? ?? true,
        vibration: json['vibration'] as bool? ?? true,
        keepScreenOn: json['keep_screen_on'] as bool? ?? true,
      );
}
