import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/screens/routine_editor_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

RoutineExercise _reps(String name, int sets, {bool linked = false}) => RoutineExercise(
  exerciseId: name,
  name: name,
  kind: ExerciseKind.reps,
  sets: List.filled(sets, const PlannedSet.reps(8, weightKg: 40)),
  linkedToNext: linked,
);

void main() {
  final t0 = DateTime(2026, 12, 22, 18);

  // Bench and row as a superset (3 sets each), then curls on their own.
  Routine routine({int rounds = 1}) => Routine(
    id: 'push',
    name: 'Petto e schiena',
    readyCountdown: Duration.zero,
    rounds: rounds,
    exercises: [_reps('Bench', 3, linked: true), _reps('Row', 3), _reps('Curl', 2)],
  );

  String describe(WorkoutStep s, WorkoutEngine e) => switch (s.kind) {
    StepKind.work => '${e.exercises[s.exerciseIndex].exercise.name}${s.setIndex + 1}',
    StepKind.restSet => 'rest',
    StepKind.restExercise => 'REST',
    StepKind.ready => 'ready',
    StepKind.warmUpDone => 'warm-up done',
  };

  test('a superset alternates its exercises set by set, resting only after the last one', () {
    final e = WorkoutEngine(routines: [routine()], now: t0);
    expect(
      e.steps.map((s) => describe(s, e)).join(' '),
      'Bench1 Row1 rest Bench2 Row2 rest Bench3 Row3 REST Curl1 rest Curl2',
    );
    expect(e.exercises[0].inSuperset, isTrue);
    expect(e.exercises[2].inSuperset, isFalse);
    expect(e.exerciseCount, 3);
  });

  test('the last exercise of a routine cannot link past its end', () {
    final r = Routine(id: 'x', name: 'x', exercises: [_reps('A', 1), _reps('B', 1, linked: true)]);
    expect(r.groups, [(0, 0), (1, 1)]);
  });

  test('rounds repeat the routine with the rest between exercises in between, and sets go on counting', () {
    final e = WorkoutEngine(routines: [routine(rounds: 2)], now: t0);
    final works = e.steps.where((s) => s.kind == StepKind.work).length;
    expect(works, 16);
    expect(e.exerciseCount, 3);
    expect(e.roundOf(3), (2, 2));
    var now = t0;
    while (!e.isFinished) {
      now = now.add(const Duration(seconds: 30));
      if (e.step!.kind == StepKind.work) {
        e.done(now);
      } else {
        e.next(now);
      }
    }
    final log = e.finish(now, id: 's');
    final bench = log.sets.where((s) => s.exerciseId == 'Bench').map((s) => s.setIndex).toList();
    expect(bench, [0, 1, 2, 3, 4, 5]);
    expect(log.plannedExercises, 3);
  });

  test('an extra round adds its sets to the saved workout and survives a restart', () {
    final first = WorkoutEngine(routines: [routine()], now: t0);
    var now = t0;
    while (!first.isFinished) {
      now = now.add(const Duration(seconds: 20));
      first.step!.kind == StepKind.work ? first.done(now) : first.next(now);
    }
    final saved = first.finish(now, id: 'a');

    final again = WorkoutEngine(
      routines: [routine()],
      now: now.add(const Duration(minutes: 1)),
      earlier: saved,
      roundOffset: 1,
    );
    expect(again.roundOf(0), (2, null));
    final restored = WorkoutEngine.fromJson(again.toJson(now.add(const Duration(minutes: 1))));
    expect(restored.earlier!.id, 'a');
    expect(restored.roundOffset, 1);
    restored.resume(now.add(const Duration(minutes: 1)));
    var t = now.add(const Duration(minutes: 1));
    while (!restored.isFinished) {
      t = t.add(const Duration(seconds: 20));
      restored.step!.kind == StepKind.work ? restored.done(t) : restored.next(t);
    }
    final merged = restored.finish(t, id: 'b');
    expect(merged.startedAt, saved.startedAt);
    expect(merged.sets.length, saved.sets.length * 2);
    expect(merged.sets.where((s) => s.exerciseId == 'Curl').map((s) => s.setIndex), [0, 1, 2, 3]);
    expect(merged.activeTime > saved.activeTime, isTrue);
  });

  test('routine JSON keeps rounds and links', () {
    final r = routine(rounds: 3);
    final back = Routine.fromJson(r.toJson());
    expect(back.rounds, 3);
    expect(back.exercises.map((e) => e.linkedToNext), [true, false, false]);
  });

  testWidgets('the player names the superset and the summary offers another round', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    addTearDown(view.resetPhysicalSize);
    var now = t0;
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    final short = Routine(
      id: 'p',
      name: 'Petto e schiena',
      readyCountdown: Duration.zero,
      exercises: [_reps('Bench', 1, linked: true), _reps('Row', 1)],
    );
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlayerScreen(
                    routines: [short],
                    units: UnitSystem.metric,
                    alerts: const SilentRestAlerts(),
                    clock: () => now,
                  ),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('SUPERSERIE · 1 DI 2'), findsOneWidget);

    Future<void> fatto() async {
      now = now.add(const Duration(seconds: 20));
      await tester.pump(const Duration(seconds: 6)); // the tick arrives late
      await tester.tap(find.byKey(const Key('player.done')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
    }

    await fatto();
    expect(find.text('SUPERSERIE · 2 DI 2'), findsOneWidget);
    await fatto();
    await tester.pumpAndSettle();
    expect(find.text('Un altro giro?'), findsOneWidget);
    expect(state.sessions.single.sets.length, 2);

    await tester.tap(find.byKey(const Key('summary.anotherRound')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('GIRO 2 · SERIE 1 / 1'), findsOneWidget);
    expect(find.text('Poi: Row · senza recupero'), findsOneWidget);
    await fatto();
    await fatto();
    await tester.pumpAndSettle();
    expect(state.sessions.single.sets.length, 4);
    await tester.tap(find.byKey(const Key('summary.close')));
    await tester.pumpAndSettle();
  });

  testWidgets('the chain between two exercises in the editor makes and splits a superset', (tester) async {
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final r = Routine(id: 'r', name: 'R', exercises: [_reps('A', 2), _reps('B', 2)]);
    await state.saveRoutine(r);
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: RoutineEditorScreen(routine: r, units: UnitSystem.metric),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('routine.link.0')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('routine.link.0')));
    await tester.pumpAndSettle();
    expect(find.text('SUPERSERIE'), findsOneWidget);
    await tester.tap(find.byKey(const Key('routine.save')));
    await tester.pumpAndSettle();
    expect(state.routines.single.exercises.map((e) => e.linkedToNext), [true, false]);
  });
}
