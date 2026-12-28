import '../models/body_weight.dart';
import '../models/common_exercises.dart';
import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../models/workout_prefs.dart';
import '../workout/session_log.dart';

/// The kinds of rows that show by themselves that a swipe deletes them.
enum SwipeRow { exercises, sets }

/// Everything the person builds: routines, the weekly plan and their own
/// exercises.
class StoredData {
  StoredData({
    this.routines = const [],
    WeekPlan? weekPlan,
    this.customExercises = const [],
    this.sessions = const [],
    this.lastRecapWeek,
    this.workoutPrefs = const WorkoutPrefs(),
    this.healthConnect = false,
    this.lastExport,
    this.lastBackupReminder,
    this.weights = const [],
    this.swipesLearned = const {},
    this.ringTurned = false,
    this.exerciseOrder = ExerciseOrder.common,
  }) : weekPlan = weekPlan ?? WeekPlan();

  final List<Routine> routines;
  final WeekPlan weekPlan;
  final List<Exercise> customExercises;

  /// Finished workouts, oldest first.
  final List<SessionLog> sessions;

  /// The Monday of the last week whose recap was shown.
  final DateTime? lastRecapWeek;

  final WorkoutPrefs workoutPrefs;

  /// Finished workouts are sent to Health Connect.
  final bool healthConnect;

  /// When the data was last exported to a file, and when the reminder to do
  /// it was last shown.
  final DateTime? lastExport;
  final DateTime? lastBackupReminder;

  /// Body weigh-ins, oldest first.
  final List<WeightEntry> weights;

  /// The rows of which one was deleted with a swipe: they no longer show
  /// that they can be swiped.
  final Set<SwipeRow> swipesLearned;

  /// The ring in Settimana was touched once: its white dot no longer pulses.
  final bool ringTurned;

  /// The order last chosen for the exercise list.
  final ExerciseOrder exerciseOrder;

  StoredData copyWith({
    List<Routine>? routines,
    WeekPlan? weekPlan,
    List<Exercise>? customExercises,
    List<SessionLog>? sessions,
    DateTime? lastRecapWeek,
    WorkoutPrefs? workoutPrefs,
    bool? healthConnect,
    DateTime? lastExport,
    DateTime? lastBackupReminder,
    List<WeightEntry>? weights,
    Set<SwipeRow>? swipesLearned,
    bool? ringTurned,
    ExerciseOrder? exerciseOrder,
  }) =>
      StoredData(
        routines: routines ?? this.routines,
        weekPlan: weekPlan ?? this.weekPlan,
        customExercises: customExercises ?? this.customExercises,
        sessions: sessions ?? this.sessions,
        lastRecapWeek: lastRecapWeek ?? this.lastRecapWeek,
        workoutPrefs: workoutPrefs ?? this.workoutPrefs,
        healthConnect: healthConnect ?? this.healthConnect,
        lastExport: lastExport ?? this.lastExport,
        lastBackupReminder: lastBackupReminder ?? this.lastBackupReminder,
        weights: weights ?? this.weights,
        swipesLearned: swipesLearned ?? this.swipesLearned,
        ringTurned: ringTurned ?? this.ringTurned,
        exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      );

  static const formatVersion = 1;

  Map<String, Object?> toJson() => {
        ...documentsJson(),
        'sessions': [for (final s in sessions) s.toJson()],
        if (weights.isNotEmpty) 'body_weights': [for (final w in weights) w.toJson()],
      };

  /// Everything but the workouts and the weigh-ins, which have their own
  /// tables in the database.
  Map<String, Object?> documentsJson() => {
        'version': formatVersion,
        'routines': [for (final r in routines) r.toJson()],
        'week_plan': weekPlan.toJson(),
        'custom_exercises': [for (final e in customExercises) e.toJson()],
        'workout_prefs': workoutPrefs.toJson(),
        if (ringTurned) 'ring_turned': true,
        if (swipesLearned.isNotEmpty) 'swipes_learned': [for (final r in swipesLearned) r.name],
        if (exerciseOrder != ExerciseOrder.common) 'exercise_order': exerciseOrder.name,
        if (healthConnect) 'health_connect': true,
        if (lastExport != null) 'last_export': lastExport!.toUtc().toIso8601String(),
        if (lastBackupReminder != null) 'last_backup_reminder': lastBackupReminder!.toUtc().toIso8601String(),
        if (lastRecapWeek != null)
          'last_recap_week':
              '${lastRecapWeek!.year}-${lastRecapWeek!.month.toString().padLeft(2, '0')}-${lastRecapWeek!.day.toString().padLeft(2, '0')}',
      };

  factory StoredData.fromJson(Map<String, Object?> json) => StoredData(
        routines: [
          for (final r in json['routines'] as List? ?? const [])
            Routine.fromJson((r as Map).cast<String, Object?>()),
        ],
        weekPlan: json['week_plan'] == null
            ? null
            : WeekPlan.fromJson((json['week_plan'] as Map).cast<String, Object?>()),
        customExercises: [
          for (final e in json['custom_exercises'] as List? ?? const [])
            Exercise.fromJson((e as Map).cast<String, Object?>()),
        ],
        sessions: [
          for (final s in json['sessions'] as List? ?? const [])
            SessionLog.fromJson((s as Map).cast<String, Object?>()),
        ],
        lastRecapWeek: json['last_recap_week'] == null ? null : DateTime.parse(json['last_recap_week'] as String),
        workoutPrefs: json['workout_prefs'] == null
            ? const WorkoutPrefs()
            : WorkoutPrefs.fromJson((json['workout_prefs'] as Map).cast<String, Object?>()),
        ringTurned: json['ring_turned'] == true,
        swipesLearned: {for (final r in json['swipes_learned'] as List? ?? const []) ?SwipeRow.values.asNameMap()[r]},
        exerciseOrder: ExerciseOrder.values.asNameMap()[json['exercise_order']] ?? ExerciseOrder.common,
        healthConnect: json['health_connect'] == true,
        lastExport: DateTime.tryParse(json['last_export'] as String? ?? '')?.toLocal(),
        lastBackupReminder: DateTime.tryParse(json['last_backup_reminder'] as String? ?? '')?.toLocal(),
        weights: [
          for (final w in json['body_weights'] as List? ?? const [])
            WeightEntry.fromJson((w as Map).cast<String, Object?>()),
        ]..sort((a, b) => a.day.compareTo(b.day)),
      );
}
