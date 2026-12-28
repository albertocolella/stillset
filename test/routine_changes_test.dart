import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/routine_changes.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

RoutineExercise _reps(String name, int sets, {double? kg, bool linked = false}) => RoutineExercise(
      exerciseId: name,
      name: name,
      kind: ExerciseKind.reps,
      linkedToNext: linked,
      sets: List.filled(sets, PlannedSet.reps(10, weightKg: kg)),
    );

RoutineExercise _timed(String name, int sets) => RoutineExercise(
      exerciseId: name,
      name: name,
      kind: ExerciseKind.time,
      sets: List.filled(sets, const PlannedSet.timed(Duration(seconds: 45))),
    );

Routine _routine(List<RoutineExercise> exercises, {String id = 'r', int rounds = 1}) =>
    Routine(id: id, name: id, rounds: rounds, readyCountdown: Duration.zero, exercises: exercises);

void main() {
  final t0 = DateTime(2026, 12, 26, 9);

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
      if (s.isTimed) {
        t = t.add(e.stepLength()!);
        e.tick(t);
      } else {
        t = t.add(const Duration(seconds: 20));
        e.done(t);
      }
    }
  }

  List<RoutineChange> offered(WorkoutEngine e, [List<Routine>? saved]) =>
      routineChanges(e.changedSets, saved ?? e.routines);

  test('a workout done as planned asks nothing', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 3, kg: 20), _timed('Plank', 2)])], now: t0);
    run(e);
    expect(e.changedSets, isEmpty);
  });

  test('more weight, more reps and more time are offered, set by set', () {
    final e = WorkoutEngine(
      routines: [_routine([_reps('Bench', 4, kg: 20), _reps('Push', 2), _timed('Plank', 2)])],
      now: t0,
    );
    run(e, (k, j) {
      if (k == 0 && j == 1) e.setWeight(22.5);
      if (k == 1 && j == 1) e.changeReps(2);
      if (k == 2 && j == 1) e.changeTime(const Duration(seconds: 15), t0);
    });
    final changes = offered(e);
    expect(changes.map((c) => c.exerciseId), ['Bench', 'Push', 'Plank']);
    expect(changes[0].to.map((s) => s.weightKg), [20, 22.5, 22.5, 22.5]);
    expect(changes[0].lines.single.$3, [2, 3, 4]);
    expect(changes[1].to.map((s) => s.reps), [10, 12]);
    expect(changes[2].to.map((s) => s.duration!.inSeconds), [45, 60]);
  });

  test('fewer reps are ignored, unless the weight went up', () {
    final tired = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 20)])], now: t0);
    run(tired, (k, j) => tired.changeReps(-2));
    expect(offered(tired), isEmpty);

    final heavier = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 20)])], now: t0);
    run(heavier, (k, j) {
      if (j == 0) heavier.setWeight(25);
      heavier.changeReps(-2);
    });
    expect(offered(heavier).single.to, List.filled(2, const PlannedSet.reps(8, weightKg: 25)));
  });

  test('a lower weight is offered too', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 20)])], now: t0);
    run(e, (k, j) {
      if (j == 0) e.setWeight(17.5);
    });
    expect(offered(e).single.to.map((s) => s.weightKg), [17.5, 17.5]);
  });

  test('a timed set ended early, and less time, are ignored', () {
    final e = WorkoutEngine(routines: [_routine([_timed('Plank', 2)])], now: t0);
    e.changeTime(const Duration(seconds: 15), t0);
    e.done(t0.add(const Duration(seconds: 50)));
    e.next(t0.add(const Duration(seconds: 50)));
    e.changeTime(const Duration(seconds: -15), t0.add(const Duration(seconds: 50)));
    e.tick(t0.add(const Duration(seconds: 80)));
    expect(e.isFinished, isTrue);
    expect(offered(e), isEmpty);
  });

  test('a timed set done again starts from its planned time', () {
    final e = WorkoutEngine(routines: [_routine([_timed('Plank', 1), _reps('Bench', 1)])], now: t0);
    e.changeTime(const Duration(seconds: 15), t0);
    e.tick(t0.add(const Duration(seconds: 60)));
    e.previous(t0.add(const Duration(seconds: 60)));
    run(e);
    expect(offered(e), isEmpty);
  });

  test('skipped sets count for nothing, but the weight chosen before them does', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 3, kg: 20), _reps('Row', 2, kg: 20)])], now: t0);
    e.setWeight(22.5);
    e.done(t0);
    while (!e.isFinished) {
      if (e.step!.kind == StepKind.work && e.step!.exerciseIndex == 1) e.setWeight(30);
      e.next(t0);
    }
    expect(offered(e).single.to.map((s) => s.weightKg), [22.5, 22.5, 22.5]);
  });

  test('a changed weight stays for the next rounds, and the last round counts', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 1, kg: 20)], rounds: 3)], now: t0);
    run(e, (k, j) {
      if (k == 0) e.setWeight(22.5);
      if (k == 1) expect(e.currentSet.weightKg, 22.5);
      if (k == 2) e.setWeight(25);
    });
    expect(offered(e).single.to.single.weightKg, 25);
  });

  test('an extra round goes on with the weight and keeps what it does not touch', () {
    final r = _routine([_reps('Bench', 1, kg: 20), _reps('Push', 1)]);
    final first = WorkoutEngine(routines: [r], now: t0);
    run(first, (k, j) => k == 0 ? first.setWeight(22.5) : first.changeReps(2));
    final log = first.finish(t0, id: 'a');
    var extra = WorkoutEngine(
      routines: [r],
      now: t0,
      earlier: log,
      earlierChanges: first.changedSets,
      roundOffset: 1,
    );
    extra = WorkoutEngine.fromJson(extra.toJson(t0), running: true);
    expect(extra.currentSet.weightKg, 22.5);
    // Stopped after the first exercise.
    extra.done(t0);
    final changes = offered(extra);
    expect(changes[0].to.single.weightKg, 22.5);
    expect(changes[1].to.single.reps, 12);
  });

  test('the warm-up sets of an extra round stay warm-up sets', () {
    final r = _routine([
      RoutineExercise(
        exerciseId: 'Bench',
        name: 'Bench',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10, type: SetType.warmUp), PlannedSet.reps(10)],
      ),
    ]);
    final first = WorkoutEngine(routines: [r], now: t0);
    run(first);
    final extra = WorkoutEngine(routines: [r], now: t0, earlier: first.finish(t0, id: 'a'), roundOffset: 1);
    run(extra);
    expect(extra.finish(t0, id: 'b').workSetCount, 2);
  });

  group('one more set', () {
    test('it is done after the planned ones and offered', () {
      final e = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 20), _reps('Row', 1)])], now: t0);
      run(e, (k, j) {
        if (k == 0 && j == 1) {
          e.setWeight(25);
          e.addSet();
          expect(e.currentSetIndex, 1);
        }
        if (j == 2) expect(e.currentSet, const PlannedSet.reps(10, weightKg: 25));
      });
      expect(e.performedSets.map((s) => (s.exerciseId, s.setIndex)), [('Bench', 0), ('Bench', 1), ('Bench', 2), ('Row', 0)]);
      final change = offered(e).single;
      expect(change.addsSets, isTrue);
      expect(change.to.map((s) => s.weightKg), [20, 25, 25]);
    });

    test('from any set, never changing the steps so far, nor during a rest', () {
      final r = _routine([_reps('Bench', 2, linked: true), _reps('Row', 3), _timed('Plank', 2)])
          .copyWith(readyCountdown: const Duration(seconds: 5));
      final length = WorkoutEngine(routines: [r], now: t0).steps.length;
      for (var i = 0; i < length; i++) {
        final e = WorkoutEngine(routines: [r], now: t0);
        while (e.stepIndex < i) {
          e.next(t0);
        }
        final before = [for (final s in e.steps.take(i + 1)) (s.kind, s.exerciseIndex, s.setIndex, s.duration)];
        final can = e.canAddSet;
        expect(can, !e.step!.isRest);
        final name = e.currentExercise.exercise.name;
        final sets = e.currentExercise.exercise.sets.length;
        e.addSet();
        expect([for (final s in e.steps.take(i + 1)) (s.kind, s.exerciseIndex, s.setIndex, s.duration)], before);
        expect(e.currentExercise.exercise.name, name);
        expect(e.currentExercise.exercise.sets.length, can ? sets + 1 : sets);
      }
    });

    test('not done, it is not offered', () {
      final e = WorkoutEngine(routines: [_routine([_reps('Bench', 1)])], now: t0);
      e.addSet();
      e.done(t0);
      expect(e.isFinished, isFalse);
      expect(offered(e), isEmpty);
    });

    test('it survives the app being closed, and a new note', () {
      final e = WorkoutEngine(routines: [_routine([_reps('Bench', 1), _reps('Row', 1)])], now: t0);
      e.addSet();
      e.done(t0);
      e.next(t0);
      e.setNote('r', 0, 'slow');
      final back = WorkoutEngine.fromJson(e.toJson(t0), running: true);
      expect(back.steps.length, e.steps.length);
      expect(back.step!.setIndex, 1);
      expect(back.currentExercise.exercise.note, 'slow');
      run(back);
      expect(offered(back).single.to.length, 2);
    });

    test('in a superset and in rounds the sets keep their numbers', () {
      final e = WorkoutEngine(
        routines: [_routine([_reps('Bench', 1, linked: true), _reps('Row', 1)], rounds: 2)],
        now: t0,
      );
      run(e, (k, j) {
        if (k == 0 && j == 0) e.addSet();
      });
      expect([for (final s in e.performedSets) if (s.exerciseId == 'Bench') s.setIndex], [0, 1, 2]);
      expect([for (final s in e.performedSets) if (s.exerciseId == 'Row') s.setIndex], [0, 1]);
    });
  });

  test('a routine changed meanwhile keeps its own sets', () {
    final e = WorkoutEngine(routines: [_routine([_reps('Bench', 2, kg: 20)])], now: t0);
    run(e, (k, j) => j == 0 ? e.setWeight(22.5) : null);
    final moved = _routine([_reps('Row', 2), _reps('Bench', 1, kg: 20)]);
    final change = offered(e, [moved]).single;
    expect((change.index, change.to.length), (1, 1));
    expect(offered(e, [_routine([_reps('Row', 2)])]), isEmpty);
  });

  test('set numbers are written as ranges', () {
    expect(Fmt.ranges([1, 2, 3, 5]), '1-3, 5');
    expect(Fmt.ranges([2]), '2');
  });

  Future<AppState> play(WidgetTester tester, List<Routine> routines, {required Future<void> Function() during}) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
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
        home: PlayerScreen(
          routines: routines,
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => t0,
        ),
      ),
    ));
    await tester.pump();
    await during();
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('each button in the summary saves one change, and takes back only that one', (tester) async {
    Future<void> tap(String key) async {
      if (key == 'player.done') await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
    }

    final routine = _routine([_reps('Bench', 1, kg: 20), _reps('Curl', 1, kg: 12.5)])
        .copyWith(restBetweenExercises: Duration.zero, restBetweenSets: Duration.zero);
    final state = await play(tester, [routine], during: () async {
      await tester.tap(find.byTooltip('Più peso'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('player.menu')));
      // Paused, the ring keeps breathing: nothing ever settles.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Da 1 a 2, uguale all\'ultima'), findsOneWidget);
      await tester.tap(find.byKey(const Key('exerciseMenu.addSet')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('SERIE 1 / 2'), findsOneWidget);
      await tap('player.done');
      await tap('player.done');
      await tester.tap(find.byTooltip('Meno peso'));
      await tester.pump();
      await tap('player.done');
    });
    expect(find.text('Aggiornare la routine?'), findsOneWidget);
    expect(find.textContaining('1 → 2 serie', findRichText: true), findsOneWidget);
    expect(find.textContaining('20 kg → 22,5 kg ·\u00a0serie\u00a01', findRichText: true), findsOneWidget);
    expect(state.routineById('r')!.toJson(), routine.toJson());

    List<PlannedSet> sets(int i) => state.routineById('r')!.exercises[i].sets;
    Future<void> toggle(int i) async {
      await tester.ensureVisible(find.byKey(Key('summary.change.r.$i')));
      await tester.pump();
      await tester.tap(find.byKey(Key('summary.change.r.$i')));
      await tester.pumpAndSettle();
    }

    final bench = List.filled(2, const PlannedSet.reps(10, weightKg: 22.5));
    await toggle(0);
    expect(find.text('Routine aggiornata'), findsOneWidget);
    expect(sets(0), bench);
    expect(sets(1).single.weightKg, 12.5);
    await toggle(1);
    expect(sets(1).single.weightKg, 10);

    // Taken back in the order they were saved, not in reverse.
    await toggle(0);
    expect(find.text('Modifica annullata'), findsOneWidget);
    expect(sets(0), routine.exercises[0].sets);
    expect(sets(1).single.weightKg, 10);
    await toggle(1);
    expect(state.routineById('r')!.toJson(), routine.toJson());

    // An extra round follows what was saved, and asks only about the rest.
    await toggle(0);
    await tester.tap(find.byKey(const Key('summary.anotherRound')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('GIRO 2 · SERIE 1 / 2'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tap('player.done');
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('summary.change.r.0')), findsNothing);
    expect(find.byKey(const Key('summary.change.r.1')), findsOneWidget);
    expect(sets(0), bench);
  });

  testWidgets('a screen reader hears the change, and whether it is saved', (tester) async {
    final handle = tester.ensureSemantics();
    await play(tester, [_routine([_reps('Bench', 1, kg: 20)])], during: () async {
      await tester.tap(find.byTooltip('Più peso'));
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(find.byKey(const Key('player.done')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
    });
    final row = find.semantics.byLabel(RegExp('Bench'));
    expect(row, isSemantics(label: 'Bench\n20 kg → 22,5 kg ·\u00a0serie\u00a01', isButton: true, hasToggledState: true, isToggled: false, hint: 'Aggiorna la routine'));
    await tester.tap(find.byKey(const Key('summary.change.r.0')));
    await tester.pumpAndSettle();
    expect(row, isSemantics(isToggled: true, hint: 'Annulla'));
    handle.dispose();
  });

  testWidgets('a timed set stands still while the menu is open', (tester) async {
    var now = t0;
    await tester.pumpWidget(AppScope(
      state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: PlayerScreen(
          routines: [_routine([_timed('Plank', 1), _timed('Hollow', 1)])],
          units: UnitSystem.metric,
          alerts: const SilentRestAlerts(),
          clock: () => now,
        ),
      ),
    ));
    await tester.pump();
    await tester.tap(find.byKey(const Key('player.menu')));
    await tester.pump(const Duration(milliseconds: 500));
    now = now.add(const Duration(minutes: 5));
    await tester.pump(const Duration(milliseconds: 500));
    // Closed without choosing: the same set goes on from where it was.
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('SERIE 1 / 1'), findsOneWidget);
    expect(find.text('0:45'), findsWidgets);
    now = now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('0:40'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('without changes the summary asks nothing', (tester) async {
    await play(tester, [_routine([_reps('Bench', 1)])], during: () async {
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(find.byKey(const Key('player.done')));
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pump(const Duration(milliseconds: 650));
    });
    expect(find.text('Un altro giro'), findsOneWidget);
    expect(find.byKey(const Key('summary.routineChanges')), findsNothing);
  });
}
