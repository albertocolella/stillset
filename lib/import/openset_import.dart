import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../models/routine.dart';
import '../openset/openset_codec.dart';
import 'other_apps.dart';

/// Reads OpenSet documents (https://github.com/getdiby/openset) of any app: a
/// workout, a library of workouts, a program or the record of a workout done.
/// A file holds one, or a list; a .zip holds as many files as it likes.
///
/// What Stillset has no place for is brought as near as it can be: a range of
/// repetitions becomes its lower end, "as many as possible" a set to failure,
/// a load in % of a maximum no weight. Exercises measured only in distance or
/// the like, and series against the clock (EMOM, AMRAP…), are left out and
/// counted in [ImportedData.skippedExercises].
abstract final class OpenSetImport {
  /// The documents in [bytes], or null when it is not an OpenSet file.
  static List<Map<String, Object?>>? documents(Uint8List bytes) {
    if (bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
      final docs = <Map<String, Object?>>[];
      try {
        for (final file in ZipDecoder().decodeBytes(bytes).files) {
          if (file.isFile && file.name.toLowerCase().endsWith('.json')) docs.addAll(_read(file.content));
        }
      } on Object {
        return null;
      }
      return docs.isEmpty ? null : docs;
    }
    final docs = _read(bytes);
    return docs.isEmpty ? null : docs;
  }

  static List<Map<String, Object?>> _read(Uint8List bytes) {
    try {
      final json = jsonDecode(utf8.decode(bytes).replaceFirst('\uFEFF', ''));
      return [
        for (final d in json is List ? json : [json])
          if (d is Map && d['openset_version'] != null) d.cast<String, Object?>(),
      ];
    } on FormatException {
      return const [];
    }
  }

  /// Throws a [FormatException] when there is no workout in [docs], such as in
  /// a file about food.
  static ImportedData parse(List<Map<String, Object?>> docs) {
    // The planned workouts, with the phase of the program they belong to.
    final planned = <({Map<String, Object?> workout, String? phase})>[];
    final done = <Map<String, Object?>>[];
    for (final d in docs) {
      switch (d['type']) {
        case 'workout':
          planned.add((workout: d, phase: null));
        case 'workout_library':
          for (final w in _maps(d['workouts'])) {
            planned.add((workout: w, phase: null));
          }
        case 'program':
          for (final p in _maps(d['phases'])) {
            for (final w in _maps(p['workouts'])) {
              planned.add((workout: w, phase: p['name'] as String?));
            }
          }
        case 'workout_execution':
          done.add(d);
      }
    }
    if (planned.isEmpty && done.isEmpty) throw const FormatException('No workout in this OpenSet file');

    var skipped = 0;
    final routines = <ImportedRoutine>[];
    // The phases of a program often repeat the names of their workouts: from
    // the second one on, the name says the phase or a number too.
    final names = <String>{};
    String unique(String name, String? phase) {
      if (names.add(name.toLowerCase())) return name;
      if (phase != null && names.add('$name · $phase'.toLowerCase())) return '$name · $phase';
      var n = 2;
      while (!names.add('$name $n'.toLowerCase())) {
        n++;
      }
      return '$name $n';
    }

    for (final (i, p) in planned.indexed) {
      final exercises = <ImportedRoutineExercise>[];
      for (final series in _series(p.workout)) {
        final (kept, left) = _exercises(series, _names(p.workout));
        exercises.addAll(kept);
        skipped += left;
      }
      if (exercises.isEmpty) continue;
      final name = _text(p.workout['name']) ?? _named(_text(p.workout['id'])) ?? 'OpenSet';
      routines.add(ImportedRoutine(
        sourceId: _text(p.workout['id']) ?? 'openset_$i',
        name: unique(name, p.phase),
        exercises: exercises,
      ));
    }

    final byId = {for (final p in planned) ?_text(p.workout['id']): p.workout};
    return ImportedData(
      source: ImportSource.openset,
      workouts: [for (final d in done) ?_workout(d, byId[(d['workout_ref'] as Map?)?['workout_id']])],
      routines: routines,
      skippedExercises: skipped,
    );
  }

  static List<Map<String, Object?>> _maps(Object? raw) =>
      [for (final e in raw as List? ?? const []) (e as Map).cast<String, Object?>()];

  static List<Map<String, Object?>> _series(Map<String, Object?> workout) =>
      [for (final b in _maps(workout['blocks'])) ..._maps(b['series'])];

  /// The names Stillset writes beside the ids in its own documents.
  static Map<Object?, Object?> _names(Map<String, Object?>? workout) =>
      (workout?['app_stillset'] as Map?)?['exercise_names'] as Map? ?? const {};

  static String? _text(Object? raw) => raw is String && raw.trim().isNotEmpty ? raw.trim() : null;

  /// A run with an [incline] is on a treadmill.
  static (String, String?) _exerciseName(
    Map<String, Object?> e,
    Map<Object?, Object?> names, {
    required bool incline,
  }) {
    var id = _text(e['exercise_id']);
    if (id == 'run' && incline) id = 'treadmill';
    final (known, muscle) = _library[id] ?? (null, null);
    return (_text(names[id]) ?? known ?? _text(e['name']) ?? _named(id) ?? '?', muscle);
  }

  /// "leg_press" as "Leg press".
  static String? _named(String? id) {
    if (id == null) return null;
    final words = id.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    return words.isEmpty ? id : words[0].toUpperCase() + words.substring(1);
  }

  static const _inTurn = {'SUPERSET', 'CIRCUIT', 'INTERVAL'};
  static const _modes = {'SEQUENTIAL', 'LADDER', 'CLUSTER', ..._inTurn};

  /// The exercises of a series and how many of them are left out.
  static (List<ImportedRoutineExercise>, int) _exercises(Map<String, Object?> series, Map<Object?, Object?> names) {
    final all = _maps(series['exercises']);
    final mode = series['execution_mode'];
    if (!_modes.contains(mode)) return (const [], all.length);
    final rounds = _number(series['rounds'])?.round() ?? 1;
    final kept = <({Map<String, Object?> exercise, List<ImportedPlannedSet> sets})>[];
    for (final e in all) {
      var sets = [for (final s in _maps(e['sets'])) _set(s)].nonNulls.toList();
      if (sets.isEmpty) continue;
      // A circuit is written as one set per exercise and a number of rounds.
      if (sets.length == 1 && rounds > 1) sets = List.filled(rounds.clamp(1, 50), sets.single);
      kept.add((exercise: e, sets: sets));
    }
    return (
      [
        for (final (i, k) in kept.indexed)
          () {
            final (name, muscle) = _exerciseName(k.exercise, names, incline: k.sets.any((s) => s.incline != null));
            return ImportedRoutineExercise(
              name: name,
              muscle: muscle,
              sets: k.sets,
              restSeconds: [for (final s in _maps(k.exercise['sets'])) _seconds(s['rest_after'])].nonNulls.firstOrNull,
              note: _text(k.exercise['note']),
              linkedToNext: _inTurn.contains(mode) && i < kept.length - 1,
            );
          }(),
      ],
      all.length - kept.length,
    );
  }

  /// Null when it has neither repetitions nor a time.
  static ImportedPlannedSet? _set(Map<String, Object?> s) {
    final reps = s['reps'] as Map?;
    final seconds = _seconds(s['duration']) ?? _seconds(s['duration_per_side']);
    if (reps == null && (seconds == null || seconds <= 0)) return null;
    final load = s['load'] as Map?;
    return ImportedPlannedSet(
      reps: reps == null ? null : _number(reps)?.round() ?? 10,
      seconds: reps == null ? seconds : null,
      weightKg: _kg(_number(load), load?['unit']),
      incline: _number(s['incline']) ?? (s[OpenSetCodec.inclineKey] as num?)?.toDouble(),
      type: switch (s[OpenSetCodec.setTypeKey]) {
        final String code => SetType.fromCode(code),
        _ => reps != null && (reps['type'] == 'amrap' || reps['type'] == 'max') ? SetType.failure : SetType.normal,
      },
    );
  }

  /// The value, or the lower end of a range; null when there is no number.
  static double? _number(Object? raw) =>
      raw is Map ? ((raw['value'] ?? raw['min']) as num?)?.toDouble() : (raw as num?)?.toDouble();

  static int? _seconds(Object? raw) {
    final value = _number(raw);
    if (value == null) return null;
    return switch ((raw! as Map)['unit']) {
      'min' => (value * 60).round(),
      'h' => (value * 3600).round(),
      _ => value.round(),
    };
  }

  static double? _kg(double? value, Object? unit) => switch (unit) {
        _ when value == null => null,
        'kg' => value,
        'lb' => value * 0.45359237,
        // In % of a maximum or of the body weight, which the file doesn't say.
        _ => null,
      };

  static ImportedWorkout? _workout(Map<String, Object?> d, Map<String, Object?>? plan) {
    final ref = (d['workout_ref'] as Map?)?.cast<String, Object?>() ?? const {};
    final start = DateTime.parse(d['started_at']! as String).toLocal();
    final sets = <ImportedSet>[];
    for (final s in _maps(d['set_executions'])) {
      if (s['status'] == 'skipped') continue;
      final at = (s['set_ref'] as Map?)?.cast<String, Object?>() ?? const {};
      final values = (s['dimensions'] as Map?)?.cast<String, Object?>() ?? const {};
      final incline = _number(values['incline']);
      final (name, muscle) = _exerciseName(_planned(plan, at) ?? s, _names(plan), incline: incline != null);
      if (name == '?') continue;
      final reps = _number(values['reps'])?.round();
      final seconds = _seconds(values['duration']) ?? _seconds(values['duration_per_side']);
      if ((reps ?? 0) <= 0 && (seconds ?? 0) <= 0) continue;
      sets.add(ImportedSet(
        exercise: name,
        muscle: muscle,
        reps: (reps ?? 0) > 0 ? reps : null,
        seconds: seconds,
        weightKg: _kg(_number(values['load']), (values['load'] as Map?)?['unit']),
        incline: incline,
      ));
    }
    if (sets.isEmpty) return null;
    return ImportedWorkout(
      title: _text(plan?['name']) ?? _named(_text(ref['workout_id'])) ?? 'OpenSet',
      start: start,
      end: DateTime.tryParse(d['completed_at'] as String? ?? '')?.toLocal(),
      sets: sets,
    );
  }

  /// The exercise a done set points at, when the file has the plan too.
  static Map<String, Object?>? _planned(Map<String, Object?>? plan, Map<String, Object?> at) {
    Map<String, Object?>? pick(List<Map<String, Object?>> list, Object? i) =>
        i is int && i >= 0 && i < list.length ? list[i] : null;
    final block = plan == null ? null : pick(_maps(plan['blocks']), at['block']);
    final series = block == null ? null : pick(_maps(block['series']), at['series']);
    return series == null ? null : pick(_maps(series['exercises']), at['exercise']);
  }

  /// The ids of OpenSet's own library whose exercise the catalog has under
  /// another name, with a muscle for the two it lacks.
  static const _library = <String?, (String, String?)>{
    'back_squat': ('Barbell Squat', null),
    'front_squat': ('Front Barbell Squat', null),
    'wall_sit': ('Wall Sit', 'quadriceps'),
    'deadlift': ('Barbell Deadlift', null),
    'hip_thrust': ('Barbell Hip Thrust', null),
    'lunge': ('Bodyweight Walking Lunge', null),
    'bulgarian_split_squat': ('Bulgarian Split Squat with Dumbbells', null),
    'step_up': ('Dumbbell Step Ups', null),
    'calf_raise': ('Bodyweight Standing Calf Raise', null),
    'bench_press': ('Barbell Bench Press - Medium Grip', null),
    'incline_bench_press': ('Barbell Incline Bench Press - Medium Grip', null),
    'push_up': ('Pushups', null),
    'dip': ('Parallel Bar Dip', null),
    'overhead_press': ('Standing Military Press', null),
    'lateral_raise': ('Side Lateral Raise', null),
    'pull_up': ('Pullups', null),
    'lat_pulldown': ('Wide-Grip Lat Pulldown', null),
    'barbell_row': ('Bent Over Barbell Row', null),
    'dumbbell_row': ('One-Arm Dumbbell Row', null),
    'seated_row': ('Seated Cable Rows', null),
    'bicep_curl': ('Dumbbell Bicep Curl', null),
    'tricep_pushdown': ('Triceps Pushdown', null),
    'tricep_extension': ('Standing Dumbbell Triceps Extension', null),
    'leg_curl': ('Lying Leg Curls', null),
    'leg_extension': ('Leg Extensions', null),
    'side_plank': ('Side Plank', 'abdominals'),
    'crunch': ('Crunches', null),
    'leg_raise': ('Flat Bench Lying Leg Raise', null),
    'farmer_carry': ("Farmer's Walk", null),
    'box_jump': ('Front Box Jump', null),
    'burpee': ('Burpees', null),
    'run': ('Running, Outdoor', null),
    'sprint': ('Sprints', null),
    'treadmill': ('Running, Treadmill', null),
    'rowing_machine': ('Rowing, Stationary', null),
    'stationary_bike': ('Bicycling, Stationary', null),
    'jump_rope': ('Rope Jumping', null),
    'swimming': ('Swimming, Freestyle', null),
    'elliptical': ('Elliptical Trainer', null),
  };
}
