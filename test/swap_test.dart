import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/routine_changes.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

Exercise _exercise(String id, {String equipment = 'dumbbell', String category = 'strength'}) =>
    Exercise(id: id, name: id, category: category, equipment: [equipment], primaryMuscles: const [Muscle.chest]);

RoutineExercise _reps(String name, int sets, {double? kg, bool linked = false, String? note}) => RoutineExercise(
      exerciseId: name,
      name: name,
      kind: ExerciseKind.reps,
      linkedToNext: linked,
      note: note,
      sets: List.filled(sets, PlannedSet.reps(10, weightKg: kg)),
    );

Routine _routine(List<RoutineExercise> exercises, {int rounds = 1}) =>
    Routine(id: 'r', name: 'r', rounds: rounds, readyCountdown: Duration.zero, exercises: exercises);

void main() {
  final t0 = DateTime(2026, 12, 26, 9);
  final other = _exercise('Other');

  /// Runs [e] to the end; [before] is called in every set, before it is done.
  void run(WorkoutEngine e, [void Function(int exercise, int set)? before]) {
    var t = t0;
    while (!e.isFinished) {
      final s = e.step!;
      if (s.kind != StepKind.work) {
        e.next(t);
        continue;
      }
      before?.call(s.exerciseIndex, s.setIndex);
      t = t.add(const Duration(seconds: 20));
      e.done(t);
    }
  }

  void swap(WorkoutEngine e, [Exercise? to]) =>
      e.swapExercise(e.currentExercise.planned.swappedFor(to ?? other), t0);

  List<RoutineChange> offered(WorkoutEngine e) => routineChanges(e.changedSets, e.routines, swaps: e.swaps);

  test('the sets left are the new one\'s, without weight; the plan does not move', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 3, kg: 40), _reps('Row', 1)])], now: t0);
    final steps = e.steps.length;
    run(e, (k, j) {
      if (k == 0 && j == 1) {
        swap(e);
        expect(e.currentSet, const PlannedSet.reps(10));
        e.setWeight(22.5);
      }
    });
    expect(e.steps.length, steps);
    expect([for (final s in e.performedSets) (s.exerciseId, s.setIndex, s.weightKg)],
        [('Bench', 0, 40), ('Other', 0, 22.5), ('Other', 1, 22.5), ('Row', 0, null)]);
    expect(e.finish(t0, id: 's').completedExercises, 2);
    final change = offered(e).single;
    expect(change.swap!.$1.exerciseId, 'Bench');
    expect(change.swap!.$2.exerciseId, 'Other');
    expect(change.to, List.filled(3, const PlannedSet.reps(10, weightKg: 22.5)));
  });

  test('back to the routine\'s exercise, its weight is there again and nothing is asked', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 3, kg: 40)])], now: t0);
    run(e, (_, j) {
      if (j == 1) swap(e);
      if (j == 2) {
        e.swapExercise(e.currentExercise.planned, t0);
        expect(e.currentSet, const PlannedSet.reps(10, weightKg: 40));
      }
    });
    expect([for (final s in e.performedSets) s.exerciseId], ['Bench', 'Other', 'Bench']);
    expect(offered(e), isEmpty);
  });

  test('swapped but not done, it is not offered', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 2)])], now: t0);
    swap(e);
    while (!e.isFinished) {
      e.next(t0);
    }
    expect(offered(e), isEmpty);
  });

  test('the next rounds and an extra round keep it, not the rounds before', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 1, kg: 40), _reps('Row', 1)], rounds: 3)], now: t0);
    run(e, (k, _) {
      if (k == 2) {
        swap(e);
        e.setWeight(20);
      }
    });
    expect([for (final se in e.exercises) se.exercise.exerciseId], ['Bench', 'Row', 'Other', 'Row', 'Other', 'Row']);
    expect(e.exercises.map((se) => se.number), [1, 2, 1, 2, 1, 2]);
    final log = e.finish(t0, id: 's');
    final again = WorkoutEngine(
      routines: [_routine([_reps('Bench', 1, kg: 40), _reps('Row', 1)])],
      now: t0,
      earlier: log,
      earlierSwaps: e.swaps,
      earlierChanges: e.changedSets,
      roundOffset: 3,
    );
    expect(again.currentExercise.exercise.exerciseId, 'Other');
    expect(again.currentSet, const PlannedSet.reps(10, weightKg: 20));
    run(again);
    expect(again.finish(t0, id: 's').completedExercises, 2);
    expect(offered(again).single.swap!.$2.exerciseId, 'Other');
  });

  test('a running timed set starts over, and a paused one stays paused', () {
    final e = WorkoutEngine(
      routines: [
        _routine([
          RoutineExercise(
            exerciseId: 'Plank',
            name: 'Plank',
            kind: ExerciseKind.time,
            sets: List.filled(2, const PlannedSet.timed(Duration(seconds: 45))),
          ),
        ]),
      ],
      now: t0,
    );
    final hold = _exercise('Hold');
    e.pause(t0.add(const Duration(seconds: 20)));
    final now = t0.add(const Duration(seconds: 60));
    e.swapExercise(e.currentExercise.planned.swappedFor(hold, entry: hold), now);
    expect(e.isPaused, isTrue);
    e.resume(now.add(const Duration(seconds: 10)));
    expect(e.remaining(now.add(const Duration(seconds: 15))), const Duration(seconds: 40));
    // What was done before counts as time, the pause does not.
    expect(e.activeTime(now.add(const Duration(seconds: 15))), const Duration(seconds: 25));
  });

  test('it survives the app being closed, with added sets and a new note', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 40), _reps('Row', 1)])], now: t0);
    e.done(t0);
    e.next(t0);
    swap(e);
    e.addSet();
    e.setWeight(20);
    e.setNote('r', 1, 'Piano');
    e.setNote('r', 0, 'Sedile 4');
    final json = (jsonDecode(jsonEncode(e.toJson(t0))) as Map).cast<String, Object?>();
    final back = WorkoutEngine.fromJson(json);
    expect(back.toJson(t0)..remove('paused_at'), json);
    expect(back.currentExercise.isSwapped, isTrue);
    expect(back.currentExercise.exercise.note, isNull);
    expect(back.exercises[1].exercise.note, 'Piano');
    expect(back.steps.length, e.steps.length);
    back.resume(t0);
    run(back);
    expect(offered(back).single.to, List.filled(3, const PlannedSet.reps(10, weightKg: 20)));
  });

  test('a superset keeps alternating', () {
    final e = WorkoutEngine(routines: [_routine([_reps('A', 2, linked: true), _reps('B', 2)])], now: t0);
    e.done(t0);
    swap(e);
    run(e);
    expect([for (final s in e.performedSets) s.exerciseId], ['A', 'A', 'Other', 'Other']);
    expect([for (final s in e.steps) if (s.kind == StepKind.work) s.exerciseIndex], [0, 1, 0, 1]);
  });

  // ---- On screen ----

  final catalog = ExerciseCatalog([
    _exercise('Barbell_Bench_Press_-_Medium_Grip', equipment: 'barbell'),
    _exercise('Dumbbell_Bench_Press'),
    _exercise('Machine_Bench_Press', equipment: 'machine'),
    _exercise('Pushups', equipment: 'body only'),
  ]);
  const bench = 'Barbell_Bench_Press_-_Medium_Grip';

  Future<AppState> open(WidgetTester tester, Widget home, [List<Routine> routines = const []]) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final state = AppState(catalog: catalog, store: MemoryStore());
    for (final r in routines) {
      await state.saveRoutine(r);
    }
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: home,
      ),
    ));
    await tester.pump();
    return state;
  }

  /// With the workout paused the ring keeps breathing: nothing ever settles.
  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('from the menu of the workout, back, and into the routine with Salva', (tester) async {
    final routine = _routine([_reps(bench, 2, kg: 40, note: 'Sedile 4')]);
    final state = await open(
      tester,
      PlayerScreen(routines: [routine], units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => t0),
      [routine],
    );
    await tap(tester, 'player.menu');
    expect(find.text('Solo per oggi'), findsOneWidget);
    await tap(tester, 'exerciseMenu.swap');
    expect(find.text('Al posto di'), findsOneWidget);
    // Only what can be done with a machine.
    await tap(tester, 'alternatives.equipment.machine');
    expect(find.byKey(const Key('alternatives.row.Dumbbell_Bench_Press')), findsNothing);
    await tap(tester, 'alternatives.equipment.all');
    await tap(tester, 'alternatives.row.Dumbbell_Bench_Press');
    expect(find.text('Solo per oggi, al posto di $bench'), findsOneWidget);
    expect(find.text('Sedile 4'), findsNothing);

    // The routine's comes first, and brings its note back.
    await tap(tester, 'player.menu');
    await tap(tester, 'exerciseMenu.swap');
    expect(find.text('Torna a quello della routine'), findsOneWidget);
    await tap(tester, 'alternatives.row.$bench');
    expect(find.text('Sedile 4'), findsOneWidget);

    // From the page of the exercise, and from the drawing of an alternative.
    await tap(tester, 'player.detail');
    await tap(tester, 'detail.swap');
    await tap(tester, 'alternatives.view.Dumbbell_Bench_Press');
    await tap(tester, 'detail.toggle');
    expect(find.text('Solo per oggi, al posto di $bench'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6)); // the tick arrives late
    await tap(tester, 'player.done');
    await tap(tester, 'player.main');
    await tap(tester, 'player.stop');
    await tap(tester, 'player.saveAndEnd');
    expect(find.text('→ Dumbbell_Bench_Press'), findsOneWidget);
    expect(state.routineById('r')!.toJson(), routine.toJson());
    await tap(tester, 'summary.change.r.0');
    final saved = state.routineById('r')!.exercises.single;
    expect((saved.exerciseId, saved.sets.length, saved.note), ('Dumbbell_Bench_Press', 2, null));
    await tap(tester, 'summary.change.r.0');
    expect(state.routineById('r')!.toJson(), routine.toJson());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('any exercise can be found with the search', (tester) async {
    final e = _reps(bench, 2, kg: 40, note: 'Sedile 4');
    await open(tester, ExerciseConfigScreen(exercise: e, units: UnitSystem.metric, routineRest: const Duration(seconds: 60)));
    await tap(tester, 'config.swap');
    await tap(tester, 'alternatives.search');
    expect(find.text('Scegli un esercizio'), findsOneWidget);
    await tap(tester, 'picker.row.Pushups');
    expect(find.text('Pushups'), findsOneWidget);
    expect(find.text('Sedile 4'), findsNothing);
    expect(find.text('Al posto di'), findsNothing);
  });

  testWidgets('in a routine the alternative stays', (tester) async {
    final routine = _routine([_reps(bench, 2, kg: 40)]);
    await open(tester, RoutineEditorScreen(routine: routine, units: UnitSystem.metric), [routine]);
    await tap(tester, 'routine.view.0');
    await tap(tester, 'detail.swap');
    await tap(tester, 'alternatives.row.Machine_Bench_Press');
    expect(find.text('Machine_Bench_Press'), findsOneWidget);
    expect(find.text(bench), findsNothing);
  });
}
