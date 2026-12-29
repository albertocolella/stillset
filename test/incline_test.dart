import 'package:flutter/services.dart';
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
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/format.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/routine_changes.dart';
import 'package:stillset/workout/workout_engine.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

RoutineExercise _run(List<double?> inclines) => RoutineExercise(
      exerciseId: 'Running_Treadmill',
      name: 'Corsa sul tapis roulant',
      kind: ExerciseKind.time,
      sets: [for (final i in inclines) PlannedSet.timed(const Duration(minutes: 1), incline: i)],
    );

Routine _routine(RoutineExercise e) => Routine(
    id: 'r', name: 'Corsa', readyCountdown: Duration.zero, restBetweenSets: Duration.zero, exercises: [e]);

void main() {
  late ExerciseCatalog catalog;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    catalog = await ExerciseCatalog.load(rootBundle);
  });

  Future<AppState> open(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1080, 2340);
    addTearDown(tester.view.reset);
    final state = AppState(catalog: catalog, store: MemoryStore());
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
    return state;
  }

  Widget config(RoutineExercise e) =>
      ExerciseConfigScreen(exercise: e, units: UnitSystem.metric, routineRest: const Duration(minutes: 1), hasNext: false);

  Finder within(String key, Finder f) => find.descendant(of: find.byKey(Key(key)), matching: f);

  test('only the four exercises on the treadmill have an incline', () {
    expect({for (final e in catalog.all) if (e.hasIncline) e.id}, {
      'Jogging_Treadmill', 'Running_Treadmill', 'Running_Treadmill_Incline', 'Walking_Treadmill', //
    });
  });

  testWidgets('on a treadmill the incline takes the place of the weight, by 1%', (tester) async {
    await open(tester, config(_run([null, 4])));
    expect(find.text('PENDENZA'), findsOneWidget);
    expect(find.text('PESO'), findsNothing);
    final minus = within('config.weight.0', find.byIcon(Icons.remove_rounded));
    final plus = within('config.weight.0', find.byIcon(Icons.add_rounded));
    expect(within('config.weight.0', find.text('—')), findsOneWidget);
    await tester.tap(plus);
    await tester.tap(plus);
    await tester.pump();
    expect(within('config.weight.0', find.text('2%')), findsOneWidget);
    await tester.tap(minus);
    await tester.pump();
    await tester.tap(minus);
    await tester.pump();
    expect(within('config.weight.0', find.text('—')), findsOneWidget);
  });

  testWidgets('the incline is written too, and the next equal sets follow', (tester) async {
    await open(tester, config(_run([4, 4, 8])));
    await tester.tap(find.text('4%').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('number.typed')), '2,5');
    await tester.tap(find.byKey(const Key('number.typedOk')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2,5%'), findsNWidgets(2));
    expect(find.text('8%'), findsOneWidget);
    await tester.tap(within('config.weight.0', find.byIcon(Icons.add_rounded)));
    await tester.pump();
    expect(find.text('3%'), findsNWidgets(2));
  });

  testWidgets('held down, + runs up to 40% and stops', (tester) async {
    await open(tester, config(_run([1])));
    final hold = await tester.startGesture(tester.getCenter(within('config.weight.0', find.byIcon(Icons.add_rounded))));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await hold.up();
    await tester.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
  });

  testWidgets('the weight has its name over the field and its unit inside', (tester) async {
    await open(tester, config(RoutineExercise(
        exerciseId: 'Goblet_Squat', name: 'Goblet squat', kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10, weightKg: 7.5)])));
    expect(find.text('PESO'), findsOneWidget);
    expect(within('config.weight.0', find.text('7,5 kg')), findsOneWidget);
  });

  testWidgets('the incline is under the ring, and goes into the history', (tester) async {
    var now = DateTime(2026, 12, 29, 8);
    final state = await open(tester, PlayerScreen(
        routines: [_routine(_run([4, 4, 1]))],
        units: UnitSystem.metric, alerts: const SilentRestAlerts(), clock: () => now));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('PENDENZA'), findsOneWidget);
    expect(find.byKey(const Key('player.weight')), findsNothing);
    await tester.tap(find.byTooltip('Più pendenza'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('player.incline'))).textSpan!.toPlainText(), '5%');
    for (var i = 0; i < 40 && state.sessions.isEmpty; i++) {
      now = now.add(const Duration(seconds: 10));
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.pumpAndSettle();
    expect(state.sessions.single.sets.map((s) => s.incline), [5, 5, 1]);
    expect(state.sessions.single.sets.map((s) => s.weightKg), everyElement(isNull));
  });

  test('a steeper set is offered to the routine', () {
    final routine = _routine(_run([4, 4]));
    var now = DateTime(2026, 12, 29, 8);
    final engine = WorkoutEngine(routines: [routine], now: now);
    engine.setIncline(6);
    while (!engine.isFinished) {
      now = now.add(const Duration(seconds: 30));
      engine.tick(now);
    }
    final changes = routineChanges(engine.changedSets, [routine]);
    expect(changes.single.to.map((s) => s.incline), [6, 6]);
  });

  test('the incline stays with its exercise', () {
    final other = _run([4]).swappedFor(catalog.byId('Bicycling_Stationary')!);
    expect(other.sets.single.incline, isNull);
  });

  test('written as each language does', () async {
    for (final (code, text) in [('it', '4%'), ('en', '4%'), ('de', '4\u00a0%'), ('es', '4\u00a0%'), ('pt', '4%')]) {
      final fmt = Fmt(await AppLocalizations.delegate.load(Locale(code)), code);
      expect(fmt.incline(4), text, reason: code);
    }
  });
}
