import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

void main() {
  testWidgets('the longer a timed set, the bigger the steps that change it', (tester) async {
    Future<void> show(Duration duration) => tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildStillsetTheme(),
          home: ExerciseConfigScreen(
            exercise: RoutineExercise(
              exerciseId: 'Running',
              name: 'Running',
              kind: ExerciseKind.time,
              sets: [PlannedSet.timed(duration)],
            ),
            units: UnitSystem.metric,
            routineRest: const Duration(seconds: 60),
            hasNext: false,
          ),
        ));
    final amount = find.byKey(const Key('config.amount.0'));
    Future<void> tap(IconData icon, String shown) async {
      await tester.tap(find.descendant(of: amount, matching: find.byIcon(icon)));
      await tester.pump();
      expect(find.descendant(of: amount, matching: find.text(shown)), findsOneWidget);
    }

    await show(const Duration(minutes: 30));
    for (final shown in ['25:00', '20:00', '15:00', '10:00', '9:00']) {
      await tap(Icons.remove_rounded, shown);
    }
    await tap(Icons.add_rounded, '10:00');
    await show(const Duration(minutes: 4));
    for (final shown in ['3:00', '2:30', '2:00']) {
      await tap(Icons.remove_rounded, shown);
    }
    // A time in between goes to the nearest round one.
    await show(const Duration(minutes: 5, seconds: 30));
    await tap(Icons.remove_rounded, '5:00');
    await show(const Duration(seconds: 55));
    await tap(Icons.add_rounded, '1:00');
    await tap(Icons.remove_rounded, '55 s');
    await show(const Duration(seconds: 30));
    await tap(Icons.add_rounded, '35 s');
    await show(const Duration(minutes: 60));
    await tap(Icons.add_rounded, '65:00');
  });
}
