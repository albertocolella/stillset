import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:json_schema/json_schema.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/openset/openset_codec.dart';

Routine _legsAndCore() => Routine(
      id: 'r1',
      name: 'Gambe e core',
      restBetweenExercises: const Duration(seconds: 75),
      readyCountdown: const Duration(seconds: 5),
      exercises: [
        RoutineExercise(
          exerciseId: 'Dumbbell_Squat',
          name: 'Squat con manubri',
          kind: ExerciseKind.reps,
          note: 'Peso sui talloni',
          sets: const [
            PlannedSet.reps(10, weightKg: 20),
            PlannedSet.reps(10, weightKg: 20),
            PlannedSet.reps(8, weightKg: 22.5),
          ],
        ),
        RoutineExercise(
          exerciseId: 'Plank',
          name: 'Plank',
          kind: ExerciseKind.time,
          restBetweenSets: const Duration(seconds: 30),
          sets: const [
            PlannedSet.timed(Duration(seconds: 45)),
            PlannedSet.timed(Duration(seconds: 45)),
          ],
        ),
      ],
    );

void main() {
  late JsonSchema schema;

  setUpAll(() {
    final raw = jsonDecode(File('spec/openset/openset.schema.json').readAsStringSync())
        as Map<String, dynamic>;
    // The published schema closes `Workout` with additionalProperties: false,
    // so the envelope fields that `WorkoutDocument` adds through allOf
    // (openset_version, type, x_extensions) are rejected, and even the
    // official examples fail plain JSON Schema validation. OpenSet's own
    // validator is rule based and never hits this. Declare those fields on
    // `Workout` here so the rest of the schema still checks our output.
    final workout = (raw[r'$defs'] as Map)['Workout'] as Map;
    (workout['properties'] as Map<String, dynamic>).addAll(<String, dynamic>{
      'openset_version': {'type': 'string'},
      'type': {'type': 'string'},
      'x_extensions': {'type': 'array'},
    });
    schema = JsonSchema.create(raw, schemaVersion: SchemaVersion.draft2020_12);
  });

  test('the schema accepts an official OpenSet example', () {
    final example = jsonDecode(
      File('spec/openset/examples/mixed-workout.json').readAsStringSync(),
    );
    final result = schema.validate(example);
    expect(result.isValid, isTrue, reason: result.errors.join('\n'));
  });

  test('encoded routine is a valid OpenSet workout document', () {
    final doc = OpenSetCodec.encodeRoutine(_legsAndCore());
    final result = schema.validate(jsonDecode(jsonEncode(doc)));
    expect(result.isValid, isTrue, reason: result.errors.join('\n'));
  });

  test('rests go between sets and exercises, never after the last one', () {
    final doc = OpenSetCodec.encodeRoutine(_legsAndCore());
    final series = ((doc['blocks'] as List).single as Map)['series'] as List;
    expect((series.first as Map)['rest_after'], {'type': 'fixed', 'value': 75, 'unit': 's'});
    expect((series.last as Map).containsKey('rest_after'), isFalse);

    final squatSets = (((series.first as Map)['exercises'] as List).single as Map)['sets'] as List;
    expect((squatSets.first as Map)['rest_after'], {'type': 'fixed', 'value': 90, 'unit': 's'});
    expect((squatSets.last as Map).containsKey('rest_after'), isFalse);
    expect((squatSets.last as Map)['dimensions'], ['reps', 'load']);

    final plankSets = (((series.last as Map)['exercises'] as List).single as Map)['sets'] as List;
    expect((plankSets.first as Map)['dimensions'], ['duration']);
  });

  test('set types travel on each set and come back', () {
    final base = _legsAndCore();
    final squat = base.exercises.first;
    final routine = base.copyWith(exercises: [
      squat.copyWith(sets: [squat.sets.first.withType(SetType.warmUp), squat.sets.last.withType(SetType.drop)]),
      ...base.exercises.skip(1),
    ]);
    final doc = jsonDecode(jsonEncode(OpenSetCodec.encodeRoutine(routine))) as Map<String, Object?>;
    final result = schema.validate(doc);
    expect(result.isValid, isTrue, reason: result.errors.join('\n'));
    final decoded = OpenSetCodec.decodeRoutine(doc);
    expect(decoded.exercises.first.sets.map((s) => s.type), [SetType.warmUp, SetType.drop]);
    expect(decoded.exercises.last.sets.map((s) => s.type), everyElement(SetType.normal));
  });

  test('the incline travels on each set and comes back', () {
    final run = Routine(id: 'run', name: 'Corsa', exercises: [
      RoutineExercise(exerciseId: 'Running_Treadmill', name: 'Corsa', kind: ExerciseKind.time, sets: const [
        PlannedSet.timed(Duration(minutes: 5), incline: 1),
        PlannedSet.timed(Duration(minutes: 2), incline: 8.5),
        PlannedSet.timed(Duration(minutes: 5)),
      ]),
    ]);
    final doc = jsonDecode(jsonEncode(OpenSetCodec.encodeRoutine(run))) as Map<String, Object?>;
    expect(schema.validate(doc).errors, isEmpty);
    expect(OpenSetCodec.decodeRoutine(doc).exercises.single.sets, run.exercises.single.sets);
  });

  test('a superset becomes a SUPERSET series, rounds stay in the extension, and both come back', () {
    final base = _legsAndCore();
    final routine = base.copyWith(
      rounds: 3,
      exercises: [base.exercises.first.copyWith(linkedToNext: true), ...base.exercises.skip(1)],
    );
    final doc = jsonDecode(jsonEncode(OpenSetCodec.encodeRoutine(routine))) as Map<String, Object?>;
    final result = schema.validate(doc);
    expect(result.isValid, isTrue, reason: result.errors.join('\n'));
    final series = ((doc['blocks'] as List).single as Map)['series'] as List;
    expect((series.single as Map)['execution_mode'], 'SUPERSET');
    expect(((series.single as Map)['exercises'] as List).length, 2);

    final decoded = OpenSetCodec.decodeRoutine(doc);
    expect(decoded.rounds, 3);
    expect(decoded.exercises.map((e) => e.linkedToNext), [true, false]);
  });

  test('a routine survives an encode and decode round trip', () {
    final original = _legsAndCore();
    final decoded = OpenSetCodec.decodeRoutine(
      jsonDecode(jsonEncode(OpenSetCodec.encodeRoutine(original))) as Map<String, Object?>,
    );

    expect(decoded.id, original.id);
    expect(decoded.name, original.name);
    expect(decoded.restBetweenSets, original.restBetweenSets);
    expect(decoded.restBetweenExercises, original.restBetweenExercises);
    expect(decoded.readyCountdown, original.readyCountdown);
    for (final (i, e) in original.exercises.indexed) {
      final d = decoded.exercises[i];
      expect(d.exerciseId, e.exerciseId);
      expect(d.kind, e.kind);
      expect(d.sets, e.sets);
      expect(d.restBetweenSets, e.restBetweenSets);
      expect(d.note, e.note);
    }
  });

  test('exercises follow the routine rest unless they set their own', () {
    final routine = _legsAndCore();
    expect(routine.restFor(routine.exercises.first), const Duration(seconds: 90));
    expect(routine.restFor(routine.exercises.last), const Duration(seconds: 30));
  });

  test('documents Stillset cannot represent are rejected clearly', () {
    final doc = OpenSetCodec.encodeRoutine(_legsAndCore());
    final series = ((doc['blocks'] as List).single as Map)['series'] as List;
    (series.first as Map)['execution_mode'] = 'EMOM';
    expect(() => OpenSetCodec.decodeRoutine(doc), throwsFormatException);
  });
}
