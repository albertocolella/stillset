import 'sides.dart';

/// How workouts start and signal the person, changed in Profilo.
class WorkoutPrefs {
  const WorkoutPrefs({
    this.sound = true,
    this.vibration = true,
    this.keepScreenOn = true,
    this.startDelay = defaultStartDelay,
    this.showCalories = false,
    this.sides = const SidePrefs(),
  });

  static const defaultStartDelay = Duration(seconds: 5);
  static const maxStartDelay = Duration(seconds: 10);

  /// Beeps in the last seconds of a countdown and when a timer ends.
  final bool sound;
  final bool vibration;

  /// Keeps the screen from turning off during a workout.
  final bool keepScreenOn;

  /// From the tap on "Inizia" to the first exercise, the same for every
  /// routine; zero starts at once.
  final Duration startDelay;

  /// Whether the calories beside the ring are open: as they were left, from
  /// one workout to the next.
  final bool showCalories;

  /// Where to start from and what to train, one side at a time.
  final SidePrefs sides;

  WorkoutPrefs copyWith({
    bool? sound,
    bool? vibration,
    bool? keepScreenOn,
    Duration? startDelay,
    bool? showCalories,
    SidePrefs? sides,
  }) =>
      WorkoutPrefs(
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
        startDelay: startDelay ?? this.startDelay,
        showCalories: showCalories ?? this.showCalories,
        sides: sides ?? this.sides,
      );

  Map<String, Object?> toJson() => {
        'sound': sound,
        'vibration': vibration,
        'keep_screen_on': keepScreenOn,
        'start_delay_s': startDelay.inSeconds,
        'show_calories': showCalories,
        'sides': sides.toJson(),
      };

  factory WorkoutPrefs.fromJson(Map<String, Object?> json) => WorkoutPrefs(
        sound: json['sound'] as bool? ?? true,
        vibration: json['vibration'] as bool? ?? true,
        keepScreenOn: json['keep_screen_on'] as bool? ?? true,
        startDelay: Duration(
          seconds: (json['start_delay_s'] as int? ?? defaultStartDelay.inSeconds).clamp(0, maxStartDelay.inSeconds),
        ),
        showCalories: json['show_calories'] as bool? ?? false,
        sides: SidePrefs.fromJson(json['sides']),
      );
}
