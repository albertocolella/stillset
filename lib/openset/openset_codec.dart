import '../models/routine.dart';
import '../models/sides.dart';

/// Converts routines to and from OpenSet workout documents
/// (https://github.com/getdiby/openset, MIT), the format used for export,
/// import and backups.
///
/// Mapping:
/// - a routine is one workout with one block;
/// - each exercise is a `SEQUENTIAL` series whose `rest_after` is the rest
///   before the next exercise (left out on the last one);
/// - each set carries `reps` or `duration`, plus `load` when it has a weight,
///   and `rest_after` for the rest before the next set (left out on the last
///   set, so a one-set exercise falls back to the default on import);
/// - exercises are referenced by `exercise_id` only, because OpenSet accepts
///   either an id or a name but not both; the display names travel in
///   `app_stillset.exercise_names`;
/// - settings OpenSet has no field for live under the top-level
///   `app_stillset` object.
abstract final class OpenSetCodec {
  static const version = '1.4';
  static const extensionKey = 'app_stillset';

  /// On a set: warmup, failure or drop; left out for a normal set.
  static const setTypeKey = 'app_stillset_type';

  /// On a set: how steep the treadmill is, in percent.
  static const inclineKey = 'app_stillset_incline';

  static Map<String, Object?> encodeRoutine(Routine routine) => {
        'openset_version': version,
        'type': 'workout',
        'id': routine.id,
        'name': routine.name,
        'sports': ['strength'],
        extensionKey: {
          'rest_between_sets_s': routine.restBetweenSets.inSeconds,
          'rest_between_exercises_s': routine.restBetweenExercises.inSeconds,
          'ready_countdown_s': routine.readyCountdown.inSeconds,
          'warm_up': routine.isWarmUp,
          'prepend_to_every_workout': routine.prependToEveryWorkout,
          if (routine.continueAfterWarmUp) 'continue_after_warm_up': true,
          if (routine.rounds != 1) 'rounds': routine.rounds,
          'exercise_names': {
            for (final e in routine.exercises) e.exerciseId: e.name,
          },
          // By place in the routine: how each exercise uses the two sides.
          if (routine.exercises.any((e) => e.sideMode != null))
            'exercise_sides': {
              for (final (i, e) in routine.exercises.indexed)
                if (e.sideMode case final mode?)
                  '$i': {'mode': mode.code, 'train': ?e.sides?.name, 'first': ?e.firstSide?.name},
            },
        },
        'blocks': [
          {
            'name': routine.name,
            'series': [
              for (final (first, last) in routine.groups.toSet())
                {
                  'execution_mode': first == last ? 'SEQUENTIAL' : 'SUPERSET',
                  if (last < routine.exercises.length - 1)
                    'rest_after': _seconds(routine.restBetweenExercises),
                  'exercises': [
                    for (final exercise in routine.exercises.sublist(first, last + 1))
                      _encodeExercise(exercise, routine.restFor(exercise)),
                  ],
                },
            ],
          },
        ],
      };

  static Map<String, Object?> _encodeExercise(
    RoutineExercise exercise,
    Duration rest,
  ) =>
      {
        'exercise_id': exercise.exerciseId,
        if (exercise.note case final note? when note.isNotEmpty) 'note': note,
        'sets': [
          for (final (i, set) in exercise.sets.indexed)
            {
              'dimensions': [
                if (set.reps != null) 'reps' else 'duration',
                if (set.weightKg != null) 'load',
              ],
              if (set.reps case final reps?) 'reps': {'type': 'fixed', 'value': reps},
              if (set.duration case final d?) 'duration': _seconds(d),
              if (set.weightKg case final kg?)
                'load': {'type': 'fixed', 'value': kg, 'unit': 'kg'},
              if (i < exercise.sets.length - 1)
                'rest_after': _seconds(rest),
              setTypeKey: ?set.type.code,
              inclineKey: ?set.incline,
            },
        ],
      };

  static Map<String, Object?> _seconds(Duration d) =>
      {'type': 'fixed', 'value': d.inSeconds, 'unit': 's'};

  /// Reads a workout document back into a routine. Throws [FormatException]
  /// for documents Stillset cannot represent (for example circuits or
  /// reps given as a range).
  static Routine decodeRoutine(Map<String, Object?> doc) {
    if (doc['type'] != 'workout') {
      throw const FormatException('Not an OpenSet workout document');
    }
    final ext = (doc[extensionKey] as Map?)?.cast<String, Object?>() ?? const {};
    final blocks = (doc['blocks'] as List).cast<Map<String, Object?>>();
    final series = [
      for (final block in blocks) ...(block['series'] as List).cast<Map<String, Object?>>(),
    ];

    final names = (ext['exercise_names'] as Map?)?.cast<String, Object?>() ?? const {};
    final sides = (ext['exercise_sides'] as Map?)?.cast<String, Object?>() ?? const {};
    final exercises = <RoutineExercise>[];
    Duration? restBetweenExercises;
    for (final s in series) {
      final mode = s['execution_mode'];
      if (mode != 'SEQUENTIAL' && mode != 'SUPERSET') {
        throw FormatException('Unsupported execution mode $mode');
      }
      if (s['rest_after'] != null) restBetweenExercises ??= _readSeconds(s['rest_after']);
      final list = (s['exercises'] as List).cast<Map<String, Object?>>();
      for (final (i, e) in list.indexed) {
        final exercise = _decodeExercise(e, names);
        final split = (sides['${exercises.length}'] as Map?)?.cast<String, Object?>() ?? const {};
        exercises.add(exercise.copyWith(
          linkedToNext: mode == 'SUPERSET' && i < list.length - 1,
          sideMode: SideMode.fromCode(split['mode']),
          sides: () => SideChoice.fromName(split['train']),
          firstSide: () => BodySide.fromName(split['first']),
        ));
      }
    }

    final restBetweenSets = _readExtSeconds(ext['rest_between_sets_s']) ??
        Routine.defaultRestBetweenSets;
    return Routine(
      id: doc['id'] as String? ?? '',
      name: doc['name'] as String? ?? 'Routine',
      // OpenSet keeps the rest on every set: only the ones that differ from
      // the routine's stay on the exercise.
      exercises: [
        for (final e in exercises)
          e.restBetweenSets == restBetweenSets
              ? e.copyWith(restBetweenSets: () => null)
              : e,
      ],
      restBetweenSets: restBetweenSets,
      restBetweenExercises: _readExtSeconds(ext['rest_between_exercises_s']) ??
          restBetweenExercises ??
          const Duration(minutes: 1),
      readyCountdown:
          _readExtSeconds(ext['ready_countdown_s']) ?? const Duration(seconds: 5),
      isWarmUp: ext['warm_up'] as bool? ?? false,
      prependToEveryWorkout: ext['prepend_to_every_workout'] as bool? ?? false,
      continueAfterWarmUp: ext['continue_after_warm_up'] as bool? ?? false,
      rounds: ((ext['rounds'] as num?)?.round() ?? 1).clamp(1, Routine.maxRounds),
    );
  }

  static RoutineExercise _decodeExercise(
    Map<String, Object?> e,
    Map<String, Object?> names,
  ) {
    final rawSets = (e['sets'] as List).cast<Map<String, Object?>>();
    final sets = [
      for (final s in rawSets)
        PlannedSet(
          reps: _readFixedInt(s['reps']),
          duration: s['duration'] == null ? null : _readSeconds(s['duration']),
          weightKg: _readLoadKg(s['load']),
          incline: (s[inclineKey] as num?)?.toDouble(),
          type: SetType.fromCode(s[setTypeKey]),
        ),
    ];
    final kind = sets.first.kind;
    if (sets.any((s) => s.kind != kind)) {
      throw const FormatException('Mixed reps and timed sets in one exercise');
    }
    final rest = rawSets
        .map((s) => s['rest_after'])
        .where((r) => r != null)
        .map(_readSeconds)
        .firstOrNull;
    final id = e['exercise_id'] as String?;
    final name = names[id] as String? ?? e['name'] as String? ?? id ?? 'Esercizio';
    return RoutineExercise(
      exerciseId: id ?? 'custom_${name.toLowerCase().replaceAll(' ', '_')}',
      name: name,
      kind: kind,
      sets: sets,
      restBetweenSets: rest,
      note: e['note'] as String?,
    );
  }

  static Map<String, Object?> _fixed(Object? raw) {
    final v = (raw as Map).cast<String, Object?>();
    if (v['type'] != 'fixed') {
      throw FormatException('Only fixed values are supported, got ${v['type']}');
    }
    return v;
  }

  static int? _readFixedInt(Object? raw) =>
      raw == null ? null : (_fixed(raw)['value'] as num).round();

  static Duration _readSeconds(Object? raw) {
    final v = _fixed(raw);
    final value = (v['value'] as num).toDouble();
    final seconds = switch (v['unit']) {
      's' => value,
      'min' => value * 60,
      'h' => value * 3600,
      final unit => throw FormatException('Unsupported time unit $unit'),
    };
    return Duration(milliseconds: (seconds * 1000).round());
  }

  static Duration? _readExtSeconds(Object? raw) =>
      raw is num ? Duration(seconds: raw.round()) : null;

  static double? _readLoadKg(Object? raw) {
    if (raw == null) return null;
    final v = _fixed(raw);
    final value = (v['value'] as num).toDouble();
    return switch (v['unit']) {
      'kg' => value,
      'lb' => value * 0.45359237,
      final unit => throw FormatException('Unsupported load unit $unit'),
    };
  }
}

