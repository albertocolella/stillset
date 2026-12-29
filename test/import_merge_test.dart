import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/backup_file.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/stored_data.dart';
import 'package:stillset/import/import_plan.dart';
import 'package:stillset/models/body_weight.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/models/workout_prefs.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;

/// Importing a file exported by Stillset: it adds, and asks where the two
/// differ.
void main() {
  final now = DateTime(2026, 12, 29, 9);
  const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 180, weightKg: 78);
  final catalog = ExerciseCatalog(const [
    Exercise(id: 'Squat', name: 'Squat', primaryMuscles: [Muscle.quadriceps]),
  ]);

  Routine routine(String id, {String? name, int sets = 3, String exercise = 'Squat', bool opens = false}) => Routine(
        id: id,
        name: name ?? id,
        isWarmUp: opens,
        prependToEveryWorkout: opens,
        exercises: [
          RoutineExercise(
            exerciseId: exercise,
            name: exercise,
            kind: ExerciseKind.reps,
            sets: List.filled(sets, const PlannedSet.reps(10)),
          ),
        ],
      );

  SessionLog log(String id, DateTime at, {String routine = 'legs', String exercise = 'Squat'}) => SessionLog(
        id: id,
        routineIds: [routine],
        title: 'Gambe',
        startedAt: at,
        endedAt: at.add(const Duration(hours: 1)),
        activeTime: const Duration(hours: 1),
        sets: [PerformedSet(exerciseId: exercise, name: exercise, setIndex: 0, reps: 10)],
        plannedExercises: 1,
      );

  Exercise own(String id, String name, {Muscle muscle = Muscle.chest, String? photo}) =>
      Exercise(id: id, name: name, primaryMuscles: [muscle], custom: true, photo: photo);

  ImportPlan plan(StoredData file, StoredData mine, {Profile? fileProfile, Profile? myProfile}) =>
      // Through the file, as it happens.
      ImportPlan.fromStillset(
        BackupFile.decode(BackupFile.encode(file, profile: fileProfile, now: now)),
        mine: mine,
        profile: myProfile,
        catalog: catalog,
        now: now,
      );

  DayPlan day(String id) => DayPlan(routineIds: [id]);

  test('the same data adds nothing and asks nothing', () {
    final data = StoredData(
      routines: [routine('legs')],
      weekPlan: WeekPlan().setWeekday(1, day('legs')),
      customExercises: [own('custom_1', 'Mio', photo: 'a.jpg')],
      sessions: [log('s1', DateTime(2026, 12, 21, 18))],
      weights: [WeightEntry(day: DateTime(2026, 12, 21), kg: 78)],
    );
    final p = plan(data, data, fileProfile: profile, myProfile: profile);
    expect(p.isEmpty, isTrue);
    expect(p.skippedWorkouts, 1);
    expect(p.resolve(const {}).$1.toJson(), data.toJson());
  });

  test('what is missing is added, and nothing on the phone goes', () {
    final mine = StoredData(
      routines: [routine('mine')],
      weekPlan: WeekPlan().setWeekday(1, day('mine')),
      sessions: [log('s1', DateTime(2026, 12, 21, 18))],
      weights: [WeightEntry(day: DateTime(2026, 12, 21), kg: 78)],
    );
    final file = StoredData(
      routines: [routine('legs')],
      weekPlan: WeekPlan().setWeekday(2, day('legs')),
      customExercises: [own('custom_1', 'Mio')],
      sessions: [log('s0', DateTime(2026, 12, 1, 18)), log('s2', DateTime(2026, 12, 28, 18))],
      weights: [WeightEntry(day: DateTime(2026, 12, 28), kg: 77)],
    );
    final p = plan(file, mine, fileProfile: profile, myProfile: profile);
    expect(p.conflicts, isEmpty);
    final (data, after) = p.resolve(p.proposal);
    expect(data.routines.map((r) => r.id), ['mine', 'legs']);
    expect(data.weekPlan.forWeekday(1), day('mine'));
    expect(data.weekPlan.forWeekday(2), day('legs'));
    expect(data.sessions.map((s) => s.id), ['s0', 's1', 's2']);
    expect(data.customExercises.single.name, 'Mio');
    expect(data.weights.map((w) => w.kg), [78, 77]);
    expect(after!.weightKg, 77, reason: 'the newest weigh-in');
  });

  test('every difference is asked, and each side can be chosen alone', () {
    final mine = StoredData(
      routines: [routine('legs'), routine('core')],
      weekPlan: WeekPlan().setWeekday(1, day('legs')),
      customExercises: [own('custom_1', 'Mio')],
      sessions: [log('s1', DateTime(2026, 12, 21, 18))],
      weights: [WeightEntry(day: DateTime(2026, 12, 21), kg: 78)],
    );
    final file = StoredData(
      routines: [routine('legs', sets: 5), routine('core')],
      weekPlan: WeekPlan().setWeekday(1, day('core')),
      customExercises: [own('custom_1', 'Mio', muscle: Muscle.lats)],
      weights: [WeightEntry(day: DateTime(2026, 12, 21), kg: 80)],
      workoutPrefs: const WorkoutPrefs(sound: false),
    );
    final p = plan(file, mine, fileProfile: profile.copyWith(heightCm: 181), myProfile: profile);
    expect(p.conflicts.map((c) => c.kind), ImportConflictKind.values);
    expect(p.proposal, isEmpty);

    final (kept, same) = p.resolve(const {});
    expect(kept.toJson(), mine.toJson());
    expect(same, profile);

    final (taken, changed) = p.resolve({...p.conflicts});
    expect(taken.routines.map((r) => r.exercises.single.sets.length), [5, 3]);
    expect(taken.weekPlan.forWeekday(1), day('core'));
    expect(taken.customExercises.single.primaryMuscles, [Muscle.lats]);
    expect(taken.weights.single.kg, 80);
    expect(taken.workoutPrefs.sound, isFalse);
    expect(changed!.heightCm, 181);
    expect(taken.sessions, hasLength(1), reason: 'history is never replaced');

    final (one, _) = p.resolve({p.conflicts.firstWhere((c) => c.kind == ImportConflictKind.weekday)});
    expect(one.weekPlan.forWeekday(1), day('core'));
    expect(one.routines.first.exercises.single.sets, hasLength(3));
  });

  test('on a new phone the file is proposed, and answers missing here are filled in', () {
    final mine = StoredData(routines: [routine('r_new', name: 'Gambe', sets: 1)]);
    final file = StoredData(
      routines: [routine('legs', name: 'Gambe')],
      sessions: [log('s1', DateTime(2026, 12, 21, 18))],
      weekPlan: WeekPlan(pauses: [Pause(from: DateTime(2026, 12, 27))]),
    );
    final p = plan(file, mine, fileProfile: profile, myProfile: const Profile(units: UnitSystem.metric));
    expect(p.newPhone, isTrue);
    expect(p.conflicts.single.kind, ImportConflictKind.routine);
    final (data, after) = p.resolve(p.proposal);
    expect(data.routines.single.exercises.single.sets, hasLength(3));
    expect(data.sessions.single.routineIds, ['r_new'], reason: 'the history follows the routine');
    expect(data.weekPlan.pauseOn(now), isNotNull);
    expect(after, profile);
  });

  test('a pause running in the file does not stop the training here; a past one is kept', () {
    final mine = StoredData(sessions: [log('s9', DateTime(2026, 12, 28, 18))]);
    final past = Pause(from: DateTime(2026, 8, 1), back: DateTime(2026, 8, 15));
    final file = StoredData(
      sessions: [log('s1', DateTime(2026, 12, 21, 18))],
      weekPlan: WeekPlan(pauses: [past, Pause(from: DateTime(2026, 12, 27))]),
    );
    expect(plan(file, mine).resolve(const {}).$1.weekPlan.pauses, [past]);
  });

  test('the same exercise with another id is one, in routines and history too', () {
    final mine = StoredData(customExercises: [own('custom_a', 'Hip Thrust')], sessions: [log('s9', now)]);
    final file = StoredData(
      customExercises: [own('custom_b', 'hip thrust', photo: 'p.jpg')],
      routines: [routine('legs', exercise: 'custom_b')],
      sessions: [log('s1', DateTime(2026, 12, 21, 18), exercise: 'custom_b')],
    );
    final p = plan(file, mine);
    expect(p.conflicts, isEmpty);
    final (data, _) = p.resolve(const {});
    expect(data.customExercises.single.id, 'custom_a');
    expect(data.customExercises.single.photo, 'p.jpg', reason: 'there was none here');
    expect(data.routines.single.exercises.single.exerciseId, 'custom_a');
    expect(data.sessions.first.sets.single.exerciseId, 'custom_a');
  });

  test('only one routine starts before every workout', () {
    final mine = StoredData(routines: [routine('warm', opens: true)], sessions: [log('s9', now)]);
    final (data, _) = plan(StoredData(routines: [routine('other', opens: true)]), mine).resolve(const {});
    expect({for (final r in data.routines) r.id: r.prependToEveryWorkout}, {'warm': true, 'other': false});
  });

  test('the incline comes with workouts and routines, and another one is a difference', () {
    Routine run(double incline) => Routine(id: 'run', name: 'Corsa', exercises: [
          RoutineExercise(
            exerciseId: 'Running_Treadmill',
            name: 'Tapis roulant',
            kind: ExerciseKind.time,
            sets: [PlannedSet.timed(const Duration(minutes: 10), incline: incline)],
          ),
        ]);
    final done = SessionLog(
      id: 's1',
      routineIds: const ['run'],
      title: 'Corsa',
      startedAt: DateTime(2026, 12, 21, 18),
      endedAt: DateTime(2026, 12, 21, 19),
      activeTime: const Duration(hours: 1),
      sets: const [
        PerformedSet(
            exerciseId: 'Running_Treadmill', name: 'Tapis', setIndex: 0, duration: Duration(minutes: 10), incline: 4),
      ],
      plannedExercises: 1,
    );
    final p = plan(StoredData(routines: [run(4)], sessions: [done]), StoredData(routines: [run(2)]));
    expect(p.conflicts.single.kind, ImportConflictKind.routine);
    final (data, _) = p.resolve({...p.conflicts});
    expect(data.routines.single.exercises.single.sets.single.incline, 4);
    expect(data.sessions.single.sets.single.incline, 4);
  });

  test('photos are saved with the exercises that use them', () async {
    final store = _PhotoStore();
    final state = AppState(catalog: catalog, store: store)..profile = profile;
    final file = BackupFile.decode(BackupFile.encode(
      StoredData(customExercises: [own('custom_1', 'Mio', photo: 'a.jpg')]),
      photos: {'a.jpg': Uint8List.fromList(utf8.encode('x')), 'stray.jpg': Uint8List(1)},
      now: now,
    ));
    final p = state.planStillsetImport(file);
    await state.applyImport(p, fromFile: p.proposal, photos: file.photos);
    expect(state.customExercises.single.photo, 'a.jpg');
    expect(store.photos.keys, ['a.jpg']);
  });
}

class _PhotoStore extends MemoryStore {
  final photos = <String, Uint8List>{};

  @override
  Future<void> savePhoto(String name, Uint8List bytes) async => photos[name] = bytes;
}
