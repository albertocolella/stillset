import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/exercise_matcher.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/import/import_plan.dart';
import 'package:stillset/import/other_apps.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;

Exercise own(String id, String name, {List<String> equipment = const [], String? photo}) => Exercise(
    id: id, name: name, primaryMuscles: const [Muscle.shoulders], equipment: equipment, custom: true, photo: photo);

RoutineExercise planned(String id, String name, {String? note, bool linkedToNext = false}) => RoutineExercise(
      exerciseId: id,
      name: name,
      kind: ExerciseKind.reps,
      sets: const [PlannedSet.reps(12, weightKg: 7.5, type: SetType.warmUp), PlannedSet.reps(8, weightKg: 10)],
      restBetweenSets: const Duration(seconds: 40),
      note: note,
      linkedToNext: linkedToNext,
    );

PerformedSet done(String id, String name, int set, int reps) =>
    PerformedSet(exerciseId: id, name: name, setIndex: set, reps: reps, weightKg: 10);

SessionLog log(String id, List<PerformedSet> sets, {int planned = 3}) => SessionLog(
      id: id,
      routineIds: const ['r'],
      title: 'Spalle',
      startedAt: DateTime(2026, 12, 20, 18),
      endedAt: DateTime(2026, 12, 20, 19),
      activeTime: const Duration(minutes: 50),
      sets: sets,
      plannedExercises: planned,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ExerciseCatalog catalog;
  setUpAll(() async => catalog = await ExerciseCatalog.load(rootBundle));

  test('a renamed exercise is found by its old name and its new one', () {
    final matcher = ExerciseMatcher(catalog.all);
    for (final (id, names) in [
      ('Wide_Stance_Stiff_Legs', ['Stretching a gambe larghe e tese', 'Stacco a gambe tese e larghe con bilanciere']),
      (
        'Prone_Manual_Hamstring',
        ['Stretching femorali assistito da proni', 'Leg curl da proni con resistenza del partner'],
      ),
    ]) {
      for (final name in names) {
        expect(matcher.find(name)?.id, id, reason: name);
      }
    }
  });

  StoredData sample() => StoredData(
        customExercises: [own('custom_1', 'Banded Row'), own('custom_2', 'Mio esercizio')],
        routines: [
          Routine(id: 'r', name: 'Spalle', exercises: [
            planned('custom_1', 'Banded Row', note: 'Schiena dritta', linkedToNext: true),
            planned('custom_2', 'Mio esercizio'),
          ]),
        ],
        sessions: [
          log('s', [done('custom_1', 'Banded Row', 0, 12), done('custom_2', 'Mio esercizio', 0, 5)]),
        ],
      );

  test('every name finds its own exercise, and only two pairs need the exact one', () {
    final matcher = ExerciseMatcher(catalog.all);
    for (final e in catalog.all) {
      for (final name in [e.name, ...e.translatedNames.values, ...e.formerNames, ...e.otherNames]) {
        expect(matcher.find(name)?.id, e.id, reason: name);
      }
    }
    expect(matcher.find(''), isNull);
    expect(matcher.find('Приседания'), isNull);
    expect(ExerciseMatcher.key('Жим лёжа'), isNot(ExerciseMatcher.key('Приседания')));
  });

  test('names from older routines find the catalog; others do not', () {
    final matcher = ExerciseMatcher(catalog.all);
    const names = {
      'Banded Row': 'Banded_Row',
      'Banded Face Pull': 'Banded_Face_Pull',
      'Banded Overhead Pull-Apart': 'Banded_Overhead_Pull_Apart',
      'Pike Push-up': 'Pike_Push-Up',
      'Band Lateral Raise': 'Lateral_Raise_-_With_Bands',
      'Prone Y-W Raise': 'Prone_Y-W_Raise',
      'Vacuum da sdraiato': 'Lying_Vacuum',
      'Circonduzioni delle spalle': 'Shoulder_Circles',
      'Circonduzioni delle braccia': 'Arm_Circles',
      'Posizione del bambino': 'Childs_Pose',
      'Cobra': 'Cobra_Stretch',
      // The catalog's id "Split_Squats" is a jump.
      'Split Squats': 'Bodyweight_Split_Squat',
      'Inclinazioni della testa': 'Side_Neck_Stretch',
      'Circonduzioni delle anche': 'Standing_Hip_Circles',
      'Allungamento laterale da sdraiato': 'Side-Lying_Floor_Stretch',
      'Stretching a gambe aperte': 'The_Straddle',
      'Band Overhead Triceps Extension': 'Speed_Band_Overhead_Triceps',
      'Circonduzioni delle ginocchia': null,
    };
    for (final MapEntry(key: name, value: id) in names.entries) {
      expect(matcher.find(name)?.id, id, reason: name);
    }
  });

  test('a linked exercise keeps everything but its id and name', () {
    final before = sample();
    final after = linkToCatalog(before, catalog);

    expect(after.customExercises.map((e) => e.id), ['custom_2']);
    final [row, mine] = after.routines.single.exercises;
    expect(row.toJson(), {
      ...before.routines.single.exercises.first.toJson(),
      'exercise_id': 'Banded_Row',
      'name': 'Banded Row',
    });
    expect(mine.toJson(), before.routines.single.exercises.last.toJson());

    final session = after.sessions.single;
    expect(session.sets.first.toJson(), {...before.sessions.single.sets.first.toJson(), 'exercise_id': 'Banded_Row'});
    expect({...session.toJson(), 'sets': null}, {...before.sessions.single.toJson(), 'sets': null});

    expect(identical(linkToCatalog(after, catalog), after), isTrue, reason: 'nothing left to link');
  });

  test('a photo or other equipment keeps an exercise apart', () {
    final data = StoredData(customExercises: [
      own('custom_1', 'Banded Row', photo: 'photo_1.jpg'),
      own('custom_2', 'Banded Face Pull', equipment: ['cable']),
      own('custom_3', 'Prone Y-W Raise', equipment: ['body only']),
    ], routines: [
      Routine(id: 'r', name: 'Spalle', exercises: [planned('custom_1', 'Banded Row')]),
    ]);
    final after = linkToCatalog(data, catalog);
    expect(after.customExercises.map((e) => e.id), ['custom_1', 'custom_2']);
    expect(after.routines.single.exercises.single.exerciseId, 'custom_1');
  });

  test('one deleted from the list is linked by the name routines and history kept', () {
    final data = StoredData(
      routines: [Routine(id: 'r', name: 'Spalle', exercises: [planned('custom_9', 'Cobra')])],
      sessions: [log('s', [done('custom_9', 'Cobra', 0, 5), done('custom_8', 'Altro', 0, 5)])],
    );
    final after = linkToCatalog(data, catalog);
    expect(after.routines.single.exercises.single.exerciseId, 'Cobra_Stretch');
    expect(after.sessions.single.sets.map((s) => s.exerciseId), ['Cobra_Stretch', 'custom_8']);
  });

  test('two entries of the same exercise in one workout count on', () {
    final data = StoredData(
      customExercises: [own('custom_1', 'Banded Row')],
      sessions: [
        log('s', [
          done('custom_1', 'Banded Row', 0, 12),
          done('custom_1', 'Banded Row', 1, 11),
          done('Banded_Row', 'Rematore con elastico', 0, 10),
          done('Plank', 'Plank', 0, 9),
        ]),
      ],
    );
    final s = linkToCatalog(data, catalog).sessions.single;
    expect(s.sets.map((p) => (p.exerciseId, p.setIndex, p.reps)),
        [('Banded_Row', 0, 12), ('Banded_Row', 1, 11), ('Banded_Row', 2, 10), ('Plank', 0, 9)]);
    expect(s.plannedExercises, 2);
  });

  test('restoring a backup and opening the app both link', () async {
    final backup = BackupFile.decode(BackupFile.encode(sample(), now: DateTime(2026, 12, 24)));
    final state = AppState(catalog: catalog, store: MemoryStore());
    await state.restore(backup.data);
    expect(state.routines.single.exercises.first.exerciseId, 'Banded_Row');
    expect(state.personalBest('Banded_Row')?.reps, 12);
    expect(state.exerciseName('Banded_Row', state.routines.single.exercises.first.name, 'it'), 'Rematore con elastico');

    final store = MemoryStore()..saved = sample();
    final opened = await AppState.load(catalog: catalog, store: store);
    expect(opened.lastPerformance('Banded_Row')?.single.reps, 12);
    expect(store.saved!.customExercises.map((e) => e.id), ['custom_2'], reason: 'saved at once');
  });

  test('an import finds translated and other names', () {
    final plan = ImportPlan.build(
      ImportedData(source: ImportSource.generic, workouts: [
        ImportedWorkout(title: 'Mobilità', start: DateTime(2026, 12, 21), sets: const [
          ImportedSet(exercise: 'Posizione del bambino', seconds: 30),
          ImportedSet(exercise: 'Cobra', seconds: 30),
          ImportedSet(exercise: 'Mio esercizio', seconds: 30),
        ]),
      ]),
      known: catalog.all,
      history: const [],
      routines: const [],
      weekPlan: WeekPlan(),
      newId: (prefix) => '${prefix}_1',
    );
    expect(plan.sessions.single.sets.map((s) => s.exerciseId), ['Childs_Pose', 'Cobra_Stretch', 'custom_1']);
    expect(plan.newExercises.map((e) => e.name), ['Mio esercizio']);
  });
}
