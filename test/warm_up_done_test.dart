import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/openset/openset_codec.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

RoutineExercise timed(String id) => RoutineExercise(
      exerciseId: id,
      name: id,
      kind: ExerciseKind.time,
      sets: const [PlannedSet.timed(Duration(seconds: 30))],
    );

RoutineExercise reps(String id) => RoutineExercise(
      exerciseId: id,
      name: id,
      kind: ExerciseKind.reps,
      sets: const [PlannedSet.reps(10)],
    );

void main() {
  final t0 = DateTime(2026, 12, 24, 7);
  DateTime at(int s) => t0.add(Duration(seconds: s));

  // 30 s, 10 s rest, 30 s: over at 70 s.
  final warmUp = Routine(
    id: 'warm',
    name: 'Mobilità',
    exercises: [timed('Cat'), timed('Cow')],
    restBetweenExercises: const Duration(seconds: 10),
    readyCountdown: Duration.zero,
    isWarmUp: true,
    prependToEveryWorkout: true,
  );
  final legs = Routine(
    id: 'legs',
    name: 'Gambe',
    exercises: [reps('Squat'), reps('Lunge'), timed('Plank')],
    readyCountdown: const Duration(seconds: 5),
  );

  group('engine', () {
    test('stops after the warm-up until the workout is started', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0);
      expect(e.upcomingAlerts(t0).last.kind, AlertKind.warmUpDone);
      e.tick(at(1000));
      expect(e.isWarmUpDone, isTrue);
      expect(e.currentRoutine.id, 'warm');
      expect(e.routinesLeft.map((r) => r.id), ['legs']);
      expect(e.activeTime(at(1000)), const Duration(seconds: 70), reason: 'the wait does not count');
      e.startAfterWarmUp(at(1000));
      expect(e.step!.kind, StepKind.ready);
      expect(e.currentRoutine.id, 'legs');
      expect(e.activeTime(at(1003)), const Duration(seconds: 73));
    });

    test('a pause during the wait counts once', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0)..tick(at(70));
      e.pause(at(80));
      expect(e.activeTime(at(90)), const Duration(seconds: 70));
      e.resume(at(100));
      e.pause(at(110));
      e.startAfterWarmUp(at(130));
      expect(e.isPaused, isFalse);
      expect(e.activeTime(at(131)), const Duration(seconds: 71));
    });

    test('goes straight on when the routine says so, or without a warm-up', () {
      for (final first in [
        warmUp.copyWith(continueAfterWarmUp: true),
        warmUp.copyWith(isWarmUp: false, prependToEveryWorkout: false),
      ]) {
        final e = WorkoutEngine(routines: [first, legs], now: t0)..tick(at(70));
        expect(e.step!.kind, StepKind.restExercise);
      }
    });

    test('a warm-up alone, or between its rounds, asks nothing', () {
      final e = WorkoutEngine(routines: [warmUp.copyWith(rounds: 2)], now: t0);
      expect(e.steps.map((s) => s.kind), isNot(contains(StepKind.warmUpDone)));
    });

    test('each routine has its own bars and its own count', () {
      final e = WorkoutEngine(routines: [warmUp.copyWith(continueAfterWarmUp: true), legs], now: t0);
      e.tick(at(40));
      expect(e.routineProgress(at(40)), [1, 0]);
      e.tick(at(85)); // rest 10 s, ready 5 s, first squat set
      expect(e.routineProgress(at(85)), [0, 0, 0]);
      expect((e.currentExercise.number, e.currentExercise.count), (1, 3));
      expect(e.exerciseCount, 5);
    });

    test('ended after the warm-up, only the warm-up is saved', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0)..tick(at(70));
      final log = e.finish(at(300), id: 's');
      expect(log.routineIds, ['warm']);
      expect(log.title, 'Mobilità');
      expect(log.plannedExercises, 2);
      expect(log.activeTime, const Duration(seconds: 70));
    });

    test('comes back at the question after the app was closed', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0)..tick(at(70));
      final back = WorkoutEngine.fromJson(e.toJson(at(80)));
      expect(back.isWarmUpDone, isTrue);
      back.startAfterWarmUp(at(5000));
      expect(back.activeTime(at(5001)), const Duration(seconds: 71));
    });
  });

  group('skipping the warm-up', () {
    test('goes to the workout, with its countdown, and the warm-up is not part of it', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0);
      expect(e.canSkipWarmUp, isTrue);
      e.skipRoutine(at(4));
      expect(e.step!.kind, StepKind.ready);
      expect(e.currentRoutine.id, 'legs');
      expect(e.canSkipWarmUp, isFalse);
      expect(e.exerciseCount, 3);
      e
        ..tick(at(9))
        ..done(at(20));
      final log = e.finish(at(30), id: 's');
      expect(log.routineIds, ['legs']);
      expect((log.title, log.plannedExercises), ('Gambe', 3));
    });

    test('what was done of it stays', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0)..tick(at(45));
      e.skipRoutine(at(45));
      final log = e.finish(at(60), id: 's');
      expect(log.routineIds, ['warm', 'legs']);
      expect(log.sets.map((s) => s.exerciseId), ['Cat']);
      expect(log.plannedExercises, 4);
    });

    test('skipped one set at a time, the title leaves it out but the day is not asked for again', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0);
      while (e.currentRoutine.id == 'warm') {
        e.isWarmUpDone ? e.startAfterWarmUp(at(3)) : e.next(at(2));
      }
      e
        ..tick(at(9))
        ..done(at(20));
      final log = e.finish(at(30), id: 's');
      expect(log.title, 'Gambe');
      expect(log.routineIds, ['warm', 'legs']);
    });

    test('back from the first set returns to where it was, also after the app was closed', () {
      final before = WorkoutEngine(routines: [warmUp, legs], now: t0)..skipRoutine(at(4));
      final e = WorkoutEngine.fromJson(before.toJson(at(5)), running: true);
      expect(e.exerciseCount, 3);
      e
        ..tick(at(9))
        ..previous(at(10));
      expect(e.currentExercise.exercise.exerciseId, 'Cat');
      expect(e.exerciseCount, 5);
      expect(e.canSkipWarmUp, isTrue);
    });

    test('a pause stays one, and does not count', () {
      final e = WorkoutEngine(routines: [warmUp, legs], now: t0)..pause(at(10));
      e.skipRoutine(at(60));
      expect(e.isPaused, isTrue);
      e.resume(at(100));
      expect(e.activeTime(at(102)), const Duration(seconds: 12));
      expect(e.remaining(at(102)), const Duration(seconds: 3));
    });

    test('only in the warm-up that opens a workout', () {
      expect(WorkoutEngine(routines: [warmUp], now: t0).canSkipWarmUp, isFalse);
      final linked = warmUp.copyWith(prependToEveryWorkout: false);
      expect(WorkoutEngine(routines: [linked, legs], now: t0).canSkipWarmUp, isFalse);
      expect((WorkoutEngine(routines: [warmUp, legs], now: t0)..tick(at(70))).canSkipWarmUp, isFalse);
      final straight = warmUp.copyWith(continueAfterWarmUp: true);
      final e = WorkoutEngine(routines: [straight, legs], now: t0)..skipRoutine(at(1));
      expect(e.step!.kind, StepKind.ready);
    });
  });

  test('any routine can be skipped for the next one, more than one too', () {
    Routine named(String id) => Routine.fromJson({...legs.toJson(), 'id': id, 'name': id});
    final e = WorkoutEngine(routines: [warmUp, named('a'), named('b')], now: t0)
      ..skipRoutine(at(1))
      ..skipRoutine(at(2));
    expect(e.currentRoutine.id, 'b');
    expect(e.canSkipRoutine, isFalse, reason: 'nothing after it');
    final back = WorkoutEngine.fromJson(e.toJson(at(3)), running: true);
    expect(back.finish(at(9), id: 's').routineIds, ['b']);
    e.previous(at(3));
    expect(e.currentRoutine.id, 'a');
    e.previous(at(4));
    expect(e.currentRoutine.id, 'warm');
    expect(e.exerciseCount, 8);
  });

  test('the choice is saved, in the app and in exported files', () {
    final r = warmUp.copyWith(continueAfterWarmUp: true);
    expect(Routine.fromJson(r.toJson()).continueAfterWarmUp, isTrue);
    expect(Routine.fromJson(warmUp.toJson()).continueAfterWarmUp, isFalse);
    expect(OpenSetCodec.decodeRoutine(OpenSetCodec.encodeRoutine(r)).continueAfterWarmUp, isTrue);
  });

  group('screen', () {
    late DateTime now;
    late AppState state;

    setUp(() {
      now = t0;
      state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(1080, 2340);
      view.devicePixelRatio = 3;
    });

    Future<void> pump(WidgetTester tester, Widget home) => tester.pumpWidget(AppScope(
          state: state,
          child: MaterialApp(
            locale: testLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: buildStillsetTheme(),
            home: home,
          ),
        ));

    Future<void> open(WidgetTester tester) => pump(
          tester,
          PlayerScreen(
            routines: [warmUp, legs],
            units: UnitSystem.metric,
            alerts: const SilentRestAlerts(),
            clock: () => now,
          ),
        );

    Future<void> wait(WidgetTester tester, int seconds) async {
      now = now.add(Duration(seconds: seconds));
      await tester.pump(const Duration(milliseconds: 250));
    }

    int bars(WidgetTester tester) => tester.widget<ExerciseBars>(find.byType(ExerciseBars)).progress.length;

    testWidgets('asks before the workout, with the bars of one routine at a time', (tester) async {
      await open(tester);
      expect(find.text('Mobilità'), findsOneWidget);
      expect(find.text('ESERCIZIO 1 DI 2'), findsOneWidget);
      expect(bars(tester), 2);
      await wait(tester, 70);
      expect(find.text('Riscaldamento terminato'), findsOneWidget);
      expect(find.text('Vuoi iniziare l\'allenamento di oggi?'), findsOneWidget);
      expect(find.text('Gambe'), findsOneWidget);
      expect(bars(tester), 2);
      await wait(tester, 600);
      expect(find.text('Riscaldamento terminato'), findsOneWidget);
      await tester.tap(find.byKey(const Key('player.startWorkout')));
      await wait(tester, 0);
      expect(find.text('PRONTO'), findsOneWidget);
      expect(find.text('ESERCIZIO 1 DI 3'), findsOneWidget);
      expect(bars(tester), 3);
    });

    testWidgets('the menu skips it, and only in the warm-up', (tester) async {
      await open(tester);
      Future<void> menu() async {
        await tester.tap(find.byKey(const Key('player.menu')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await menu();
      expect(find.text('Poi: Gambe'), findsOneWidget);
      await tester.tap(find.text('Salta il riscaldamento'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('PRONTO'), findsOneWidget);
      expect(find.text('ESERCIZIO 1 DI 3'), findsOneWidget);
      await wait(tester, 6);
      await menu();
      expect(find.byKey(const Key('exerciseMenu.addSet')), findsOneWidget);
      expect(find.byKey(const Key('exerciseMenu.skipWarmUp')), findsNothing);
    });

    testWidgets('holding "next" asks before leaving the routine', (tester) async {
      await open(tester);
      final next = find.byKey(const Key('player.next'));
      final question = find.text('Saltare «Mobilità»?');
      Future<void> hold(Duration time) async {
        final finger = await tester.startGesture(tester.getCenter(next));
        await tester.pump(time);
        await finger.up();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await hold(const Duration(milliseconds: 1100));
      expect(question, findsOneWidget);
      expect(find.text('Poi: Gambe'), findsOneWidget);
      await tester.tap(find.text('Annulla'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('ESERCIZIO 1 DI 2'), findsOneWidget, reason: 'nothing skipped, not even the set');
      expect(find.text('IN PAUSA'), findsNothing);

      await hold(const Duration(milliseconds: 1100));
      await tester.tap(find.byKey(const Key('player.skipRoutine')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('PRONTO'), findsOneWidget);
      expect(find.text('ESERCIZIO 1 DI 3'), findsOneWidget);

      // The last routine: nothing to go to.
      await hold(const Duration(milliseconds: 1100));
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a short press on "next" still skips one set', (tester) async {
      await open(tester);
      final finger = await tester.startGesture(tester.getCenter(find.byKey(const Key('player.next'))));
      await tester.pump(const Duration(milliseconds: 700));
      await finger.up();
      await tester.pump();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('RECUPERO'), findsWidgets);
    });

    testWidgets('"not now" saves the warm-up alone', (tester) async {
      await open(tester);
      await wait(tester, 70);
      await tester.tap(find.byKey(const Key('player.endAfterWarmUp')));
      await tester.pumpAndSettle();
      expect(state.sessions.single.routineIds, ['warm']);
      expect(find.text('Mobilità'), findsOneWidget);
    });

    testWidgets('the workout starts from the locked screen and from the bar too', (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('player.lock')));
      await wait(tester, 70);
      await tester.tap(find.byKey(const Key('player.endAfterWarmUp')), warnIfMissed: false);
      await tester.pump();
      expect(state.sessions, isEmpty, reason: 'locked');
      await tester.tap(find.byKey(const Key('player.startWorkout')).last);
      await wait(tester, 0);
      expect(find.text('PRONTO'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await tester.tap(find.byKey(const Key('player.minimize')));
      await wait(tester, 70);
      expect(find.text('RISCALDAMENTO TERMINATO'), findsOneWidget);
      await tester.tap(find.byKey(const Key('player.miniAction')));
      await wait(tester, 0);
      expect(find.text('PRONTO'), findsOneWidget);
    });

    testWidgets('the question fits a small screen with large text', (tester) async {
      tester.view.physicalSize = const Size(960, 1700);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      tester.takeException(); // Only the question's layout is checked here.
      await wait(tester, 70);
      await tester.pump();
      expect(find.byKey(const Key('player.startWorkout')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the switch shows only on the warm-up, off at first', (tester) async {
      final plain = warmUp.copyWith(isWarmUp: false, prependToEveryWorkout: false);
      await state.saveRoutine(plain);
      await pump(tester, RoutineEditorScreen(routine: plain, units: UnitSystem.metric));
      final toggle = find.byKey(const Key('routine.continueAfterWarmUp'));
      await tester.tap(find.byKey(const Key('routine.options')));
      await tester.pumpAndSettle();
      expect(toggle, findsNothing);
      await tester.ensureVisible(find.byKey(const Key('routine.warmUp')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('routine.warmUp')));
      await tester.pump();
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pump();
      await tester.tap(find.byKey(const Key('routine.save')));
      await tester.pumpAndSettle();
      expect(state.routineById('warm')!.continueAfterWarmUp, isTrue);
    });
  });
}
