import 'dart:convert';
import 'dart:io';

import '../models/exercise.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../workout/session_log.dart';

/// Everything the person builds: routines, the weekly plan and their own
/// exercises.
class StoredData {
  StoredData({
    this.routines = const [],
    WeekPlan? weekPlan,
    this.customExercises = const [],
    this.sessions = const [],
    this.lastRecapWeek,
  }) : weekPlan = weekPlan ?? WeekPlan();

  final List<Routine> routines;
  final WeekPlan weekPlan;
  final List<Exercise> customExercises;

  /// Finished workouts, oldest first.
  final List<SessionLog> sessions;

  /// The Monday of the last week whose recap was shown.
  final DateTime? lastRecapWeek;

  StoredData copyWith({
    List<Routine>? routines,
    WeekPlan? weekPlan,
    List<Exercise>? customExercises,
    List<SessionLog>? sessions,
    DateTime? lastRecapWeek,
  }) =>
      StoredData(
        routines: routines ?? this.routines,
        weekPlan: weekPlan ?? this.weekPlan,
        customExercises: customExercises ?? this.customExercises,
        sessions: sessions ?? this.sessions,
        lastRecapWeek: lastRecapWeek ?? this.lastRecapWeek,
      );

  static const formatVersion = 1;

  Map<String, Object?> toJson() => {
        'version': formatVersion,
        'routines': [for (final r in routines) r.toJson()],
        'week_plan': weekPlan.toJson(),
        'custom_exercises': [for (final e in customExercises) e.toJson()],
        'sessions': [for (final s in sessions) s.toJson()],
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
      );
}

/// Keeps [StoredData] in one JSON file in the app's private folder, which
/// Android's automatic backup includes. Each save writes a new file and then
/// swaps it in, so a crash mid-write never leaves a half-written file.
class LocalStore {
  LocalStore(this.directory);

  final Directory directory;

  File get _file => File('${directory.path}/stillset.json');

  Future<StoredData> load() async {
    final file = _file;
    if (!await file.exists()) return StoredData();
    final json = jsonDecode(await file.readAsString()) as Map;
    return StoredData.fromJson(json.cast<String, Object?>());
  }

  Future<void> save(StoredData data) async {
    await directory.create(recursive: true);
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(jsonEncode(data.toJson()), flush: true);
    await tmp.rename(_file.path);
  }
}
