import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/stored_data.dart';
import 'package:stillset/import/import_plan.dart';
import 'package:stillset/import/other_apps.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/openset/openset_codec.dart';

/// OpenSet files written by any app.
void main() {
  Uint8List bytes(Object json) => Uint8List.fromList(utf8.encode(jsonEncode(json)));
  Map<String, Object?> fixed(num v, [String? unit]) => {'type': 'fixed', 'value': v, 'unit': ?unit};
  Map<String, Object?> doc(String type, Map<String, Object?> rest) => {'openset_version': '1.0', 'type': type, ...rest};
  Map<String, Object?> series(String mode, List<Object?> exercises, {int? rounds}) =>
      {'execution_mode': mode, 'exercises': exercises, if (rounds != null) 'rounds': fixed(rounds)};
  Map<String, Object?> workout(String name, List<Object?> list, {String? id}) => {
        'id': ?id,
        'name': name,
        'blocks': [
          {'series': list},
        ],
      };
  final squat = {
    'exercise_id': 'back_squat',
    'sets': [
      {'dimensions': ['reps', 'load'], 'reps': fixed(5), 'load': fixed(100, 'kg'), 'rest_after': fixed(3, 'min')},
      {'dimensions': ['reps', 'load'], 'reps': {'type': 'range', 'min': 8, 'max': 12}, 'load': fixed(80, '%1RM')},
      {'dimensions': ['reps'], 'reps': {'type': 'amrap'}, 'load': fixed(100, 'lb')},
    ],
  };
  final run = {
    'exercise_id': 'run',
    'sets': [
      {'dimensions': ['distance'], 'distance': fixed(5, 'km')},
    ],
  };
  Map<String, Object?> plank({Object? id = 'plank'}) => {
        'exercise_id': id,
        'sets': [
          {'dimensions': ['duration'], 'duration': fixed(1, 'min')},
        ],
      };

  test('a workout: ranges, sets to failure, units, rests and what has no place here', () {
    final data = parseOtherAppExport(bytes(doc('workout', workout('Gambe', [
      series('SEQUENTIAL', [squat, run]),
      series('CIRCUIT', [plank(), plank(id: 'side_plank')], rounds: 3),
      series('EMOM', [plank()]),
    ]))));
    expect(data.source, ImportSource.openset);
    final r = data.routines.single;
    expect(r.name, 'Gambe');
    expect(r.exercises.map((e) => e.name), ['Barbell Squat', 'Plank', 'Side Plank']);
    final sets = r.exercises.first.sets;
    expect(sets.map((s) => s.reps), [5, 8, 10]);
    expect(sets.map((s) => s.type), [SetType.normal, SetType.normal, SetType.failure]);
    expect(sets.map((s) => s.weightKg?.round()), [100, null, 45]);
    expect(r.exercises.first.restSeconds, 180);
    expect(r.exercises[1].sets.map((s) => s.seconds), [60, 60, 60]);
    expect(r.exercises.map((e) => e.linkedToNext), [false, true, false]);
    expect(data.skippedExercises, 2);
  });

  test('a program: every workout has a name of its own', () {
    final data = parseOtherAppExport(bytes(doc('program', {
      'name': 'Forza',
      'phases': [
        for (final p in ['Base', 'Picco'])
          {
            'name': p,
            'workouts': [
              workout('Giorno 1', [series('SEQUENTIAL', [squat])]),
            ],
          },
      ],
    })));
    expect(data.routines.map((r) => r.name), ['Giorno 1', 'Giorno 1 · Picco']);
  });

  test('a workout done, with its plan in the same file', () {
    Map<String, Object?> done(int exercise, String status, Map<String, Object?> dimensions) => {
          'set_ref': {'block': 0, 'series': 0, 'exercise': exercise, 'set': 0},
          'status': status,
          'dimensions': dimensions,
        };
    final data = parseOtherAppExport(bytes([
      doc('workout', workout('Gambe', id: 'legs', [series('SEQUENTIAL', [squat, plank()])])),
      doc('workout_execution', {
        'execution_id': 'x',
        'workout_ref': {'workout_id': 'legs'},
        'started_at': '2026-12-14T17:00:00Z',
        'completed_at': '2026-12-14T17:24:00Z',
        'set_executions': [
          done(0, 'completed', {'reps': {'value': 5}, 'load': {'value': 100, 'unit': 'kg'}}),
          done(1, 'partial', {'duration': {'value': 40, 'unit': 's'}}),
          done(1, 'skipped', {}),
        ],
      }),
    ]));
    final w = data.workouts.single;
    expect(w.title, 'Gambe');
    expect(w.start, DateTime.utc(2026, 12, 14, 17).toLocal());
    expect(w.sets.map((s) => (s.exercise, s.reps, s.seconds, s.weightKg)),
        [('Barbell Squat', 5, null, 100), ('Plank', null, 40, null)]);
  });

  test("Stillset's own OpenSet routines come back", () {
    final routine = Routine(id: 'r', name: 'Core', exercises: [
      for (final linked in [true, false])
        RoutineExercise(
          exerciseId: linked ? 'Plank' : 'custom_1',
          name: linked ? 'Plank' : 'Mio esercizio',
          kind: ExerciseKind.time,
          sets: const [PlannedSet.timed(Duration(seconds: 30))],
          linkedToNext: linked,
        ),
    ]);
    final r = parseOtherAppExport(bytes(OpenSetCodec.encodeRoutine(routine))).routines.single;
    expect(r.exercises.map((e) => e.name), ['Plank', 'Mio esercizio']);
    expect(r.exercises.first.linkedToNext, isTrue);
  });

  test('the incline of the treadmill comes along, planned and done', () {
    final data = parseOtherAppExport(bytes([
      doc('workout', workout('Corsa', id: 'run', [
        series('SEQUENTIAL', [
          {
            'exercise_id': 'run',
            'sets': [
              {'dimensions': ['duration', 'incline'], 'duration': fixed(10, 'min'), 'incline': fixed(4, '%')},
            ],
          },
        ]),
      ])),
      doc('workout_execution', {
        'execution_id': 'x',
        'workout_ref': {'workout_id': 'run'},
        'started_at': '2026-12-14T17:00:00Z',
        'completed_at': '2026-12-14T17:24:00Z',
        'set_executions': [
          {
            'set_ref': {'block': 0, 'series': 0, 'exercise': 0, 'set': 0},
            'status': 'completed',
            'dimensions': {'duration': {'value': 600, 'unit': 's'}, 'incline': {'value': 3, 'unit': '%'}},
          },
        ],
      }),
    ]));
    const treadmill =
        Exercise(id: 'Running_Treadmill', name: 'Running, Treadmill', primaryMuscles: [Muscle.quadriceps]);
    final plan = ImportPlan.build(data, mine: StoredData(), catalog: [treadmill], newId: (p) => p);
    expect(plan.newExercises, isEmpty);
    expect(plan.routines.single.exercises.single.sets.single.incline, 4);
    expect(plan.sessions.single.sets.single.incline, 3);
  });

  test('a file about something else is refused', () {
    expect(() => parseOtherAppExport(bytes(doc('recipe', {'name': 'Torta'}))), throwsFormatException);
  });

  test("OpenSet's own exercises are found in the catalog", () {
    final catalog = [
      for (final e in jsonDecode(File('assets/data/exercises.json').readAsStringSync()) as List)
        Exercise.fromCatalogJson((e as Map).cast<String, Object?>()),
    ];
    const ids = [
      'back_squat', 'front_squat', 'goblet_squat', 'bodyweight_squat', 'leg_press', 'deadlift', 'romanian_deadlift', //
      'hip_thrust', 'kettlebell_swing', 'lunge', 'bulgarian_split_squat', 'step_up', 'calf_raise', 'bench_press',
      'incline_bench_press', 'dumbbell_bench_press', 'push_up', 'dip', 'overhead_press', 'lateral_raise', 'pull_up',
      'chin_up', 'lat_pulldown', 'barbell_row', 'dumbbell_row', 'seated_row', 'inverted_row', 'bicep_curl',
      'tricep_pushdown', 'tricep_extension', 'leg_curl', 'leg_extension', 'plank', 'crunch', 'sit_up', 'leg_raise',
      'farmer_carry', 'sled_push', 'box_jump', 'burpee', 'run', 'sprint', 'treadmill', 'rowing_machine',
      'stationary_bike', 'jump_rope', 'swimming', 'elliptical',
    ];
    final data = parseOtherAppExport(bytes(doc('workout', workout('Tutti', [
      series('SEQUENTIAL', [for (final id in [...ids, 'wall_sit', 'side_plank']) plank(id: id)]),
    ]))));
    var n = 0;
    final plan = ImportPlan.build(data, mine: StoredData(), catalog: ExerciseCatalog(catalog).all, newId: (p) => '$p${n++}');
    expect(plan.newExercises.map((e) => e.name), ['Wall Sit', 'Side Plank']);
    expect(plan.newExercises.expand((e) => e.primaryMuscles), [Muscle.quadriceps, Muscle.abdominals]);
  });
}
