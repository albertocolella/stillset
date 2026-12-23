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
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  late DateTime now;
  final routine = Routine(
    id: 'core',
    name: 'Core',
    readyCountdown: Duration.zero,
    exercises: [
      RoutineExercise(
        exerciseId: 'Plank',
        name: 'Plank',
        kind: ExerciseKind.time,
        sets: const [PlannedSet.timed(Duration(seconds: 40)), PlannedSet.timed(Duration(seconds: 40))],
        restBetweenSets: const Duration(seconds: 30),
      ),
      RoutineExercise(
        exerciseId: 'Pushups',
        name: 'Pushups',
        kind: ExerciseKind.reps,
        sets: const [PlannedSet.reps(10)],
      ),
    ],
  );

  setUp(() {
    now = DateTime(2026, 12, 23, 18);
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  Future<void> wait(WidgetTester tester, int seconds) async {
    now = now.add(Duration(seconds: seconds));
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('minimized, the workout is a bar and the screen under it works', (tester) async {
    var taps = 0;
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(child: TextButton(onPressed: () => taps++, child: const Text('Sotto'))),
            floatingActionButton: FloatingActionButton(
              onPressed: () => Navigator.of(context).push(playerRoute((_) => PlayerScreen(
                    routines: [routine],
                    units: UnitSystem.metric,
                    alerts: const SilentRestAlerts(),
                    clock: () => now,
                  ))),
              child: const Icon(Icons.play_arrow),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await wait(tester, 10);
    expect(find.text('LAVORO'), findsOneWidget);

    await tester.tap(find.byKey(const Key('player.minimize')));
    await wait(tester, 0);
    expect(find.byKey(const Key('player.mini')), findsOneWidget);
    expect(find.text('LAVORO'), findsOneWidget, reason: 'the bar says what is going on');
    expect(find.text('0:30'), findsOneWidget);

    // The screen underneath takes taps.
    await tester.tap(find.text('Sotto'));
    expect(taps, 1);

    // The time keeps going, and the button pauses.
    await wait(tester, 5);
    expect(find.text('0:25'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 5);
    expect(find.text('IN PAUSA'), findsOneWidget);
    expect(find.text('0:25'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 25);

    // Rest: the button skips it.
    expect(find.text('RECUPERO'), findsOneWidget);
    await tester.tap(find.byKey(const Key('player.miniAction')));
    await wait(tester, 0);
    expect(find.text('LAVORO'), findsOneWidget);

    // A tap on the bar opens the workout again.
    await tester.tap(find.byKey(const Key('player.miniValue')));
    await wait(tester, 0);
    expect(find.byKey(const Key('player.mini')), findsNothing);
    expect(find.byKey(const Key('player.minimize')), findsOneWidget);
  });
}
