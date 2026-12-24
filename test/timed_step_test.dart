import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/exercise_config_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';

void main() {
  testWidgets('a timed set changes by 5 seconds, and by a minute from 5 minutes up', (tester) async {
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

    await show(const Duration(minutes: 10));
    await tap(Icons.add_rounded, '11:00');
    await tap(Icons.remove_rounded, '10:00');
    await show(const Duration(minutes: 5));
    await tap(Icons.remove_rounded, '4:55');
    await tap(Icons.add_rounded, '5:00');
    await tap(Icons.add_rounded, '6:00');
    await show(const Duration(minutes: 5, seconds: 30));
    await tap(Icons.remove_rounded, '5:00');
    await show(const Duration(seconds: 30));
    await tap(Icons.add_rounded, '35 s');
  });
}
