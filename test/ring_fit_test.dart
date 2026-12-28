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
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'turn_ring_test.dart' show turnRing;

void main() {
  for (final (size, scale) in [(const Size(384, 800), 1.0), (const Size(360, 640), 1.0), (const Size(360, 780), 1.5)]) {
    testWidgets('an hour stays inside the ring at $size, text x$scale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      var now = DateTime(2026, 12, 24, 18);
      await tester.pumpWidget(AppScope(
        state: AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: PlayerScreen(
            routines: [
              Routine(id: 'r', name: 'Cardio', exercises: [
                RoutineExercise(
                  exerciseId: 'run',
                  name: 'Run',
                  kind: ExerciseKind.time,
                  sets: const [PlannedSet.timed(Duration(hours: 1))],
                ),
              ]),
            ],
            units: UnitSystem.metric,
            alerts: const SilentRestAlerts(),
            clock: () => now,
          ),
        ),
      ));
      for (var i = 0; i < 14; i++) {
        now = now.add(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }
      final ring = tester.getRect(find.byType(ProgressRing).first);
      final time = tester.getRect(find.byKey(const Key('player.time')));
      expect(find.textContaining('59:5'), findsOneWidget);
      // Its corners too, within the inner edge of the arc.
      final inner = ring.width / 2 * .925 - 12;
      for (final corner in [time.topLeft, time.topRight, time.bottomLeft, time.bottomRight]) {
        expect((corner - ring.center).distance, lessThan(inner));
      }
      // An hour changes by five minutes, not by seconds.
      await turnRing(tester, 1);
      expect(find.text('55:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
