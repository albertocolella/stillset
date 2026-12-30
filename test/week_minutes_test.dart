import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/app_language.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/home_shell.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/session_log.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  final today = DateTime(2026, 12, 29, 9);

  for (final (seconds, number, word) in [(null, '2', 'minuti'), (55, '1', 'minuto fatto'), (560, '10', 'minuti fatti')]) {
    testWidgets('the ring says "$word" after ${seconds ?? 'no'} seconds of workout', (tester) async {
      final state = AppState(
        catalog: ExerciseCatalog(const []),
        store: MemoryStore(),
        data: StoredData(weekPlan: WeekPlan(weekdays: const {DateTime.tuesday: DayPlan(routineIds: ['a'])})),
      );
      await state.saveRoutine(Routine(
        id: 'a',
        name: 'Core',
        readyCountdown: Duration.zero,
        exercises: [
          RoutineExercise(
            exerciseId: 'Plank',
            name: 'Plank',
            kind: ExerciseKind.time,
            sets: const [PlannedSet.timed(Duration(seconds: 100))],
          ),
        ],
      ));
      if (seconds != null) {
        await state.saveSession(SessionLog(
          id: 's',
          routineIds: const ['a'],
          title: 'Core',
          startedAt: today,
          endedAt: today.add(Duration(seconds: seconds)),
          activeTime: Duration(seconds: seconds),
          plannedExercises: 1,
          sets: const [PerformedSet(exerciseId: 'Plank', name: 'Plank', setIndex: 0)],
        ));
      }
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          theme: buildStillsetTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShell(
            profile: const Profile(units: UnitSystem.metric),
            onProfileChanged: (_) {},
            language: AppLanguage.italian,
            onLanguageChanged: (_) {},
            clock: () => today,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(number), findsOneWidget);
      expect(find.text(word), findsOneWidget);
    });
  }
}
