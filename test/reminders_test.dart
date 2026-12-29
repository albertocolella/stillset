import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/screens/week_screen.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/reminders.dart';
import 'package:stillset/workout/session_log.dart';

import 'history_stats_test.dart' show session;
import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

class RecordingReminders extends NoReminders {
  int asked = 0;
  @override
  Future<void> askPermission() async => asked++;
  @override
  Future<void> sync(List<PlannedReminder> reminders, AppLocalizations l10n) async {}
}

void main() {
  // Tuesday 22 December 2026, 10:00.
  final now = DateTime(2026, 12, 22, 10);
  String? name(String id) => {'w': 'Riscaldamento', 'a': 'Core A', 'b': 'Gambe'}[id];

  test('a reminder per planned day, skipping rest days, past times and today once trained', () {
    final plan = WeekPlan(weekdays: {
      DateTime.tuesday: const DayPlan(routineIds: ['w', 'a'], reminder: 18 * 60 + 30),
      DateTime.wednesday: const DayPlan(routineIds: ['b'], reminder: 7 * 60),
      DateTime.thursday: const DayPlan(routineIds: ['a']),
      DateTime.saturday: const DayPlan(reminder: 9 * 60),
    });
    // Seven days from today: Tuesday to Monday, so next Tuesday is outside.
    expect(upcomingReminders(plan: plan, sessions: const [], routineName: name, now: now), [
      PlannedReminder(at: DateTime(2026, 12, 22, 18, 30), routineNames: const ['Riscaldamento', 'Core A']),
      PlannedReminder(at: DateTime(2026, 12, 23, 7), routineNames: const ['Gambe']),
    ]);

    final trained = <SessionLog>[session(DateTime(2026, 12, 22, 8))];
    final after = upcomingReminders(plan: plan, sessions: trained, routineName: name, now: now);
    expect(after.first.at, DateTime(2026, 12, 23, 7));

    final evening = upcomingReminders(plan: plan, sessions: const [], routineName: name, now: DateTime(2026, 12, 22, 19));
    expect(evening.first.at, DateTime(2026, 12, 23, 7));
  });

  test('the reminder is saved with the day', () {
    const day = DayPlan(routineIds: ['a'], reminder: 1110);
    expect(DayPlan.fromJson(day.toJson()), day);
    expect(day.without('x').reminder, 1110);
  });

  testWidgets('the day screen sets a reminder and asks for notifications', (tester) async {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    const plank = Exercise(id: 'Plank', name: 'Plank', primaryMuscles: [Muscle.abdominals], equipment: ['body only']);
    final state = AppState(catalog: ExerciseCatalog(const [plank]), store: MemoryStore());
    await state.saveRoutine(Routine(id: 'a', name: 'Core A', exercises: [RoutineExercise.fromExercise(plank)]));
    final day = DateTime(2026, 12, 22);
    await state.assignDay(day, const DayPlan(routineIds: ['a']), everyWeek: true);
    final reminders = RecordingReminders();
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        locale: testLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildStillsetTheme(),
        home: Scaffold(body: WeekScreen(today: day, units: UnitSystem.metric, reminders: reminders)),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week.edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dayMenu.edit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week.reminder')));
    await tester.pump();
    expect(reminders.asked, 1);
    expect(find.text('18:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('week.done')));
    await tester.pumpAndSettle();
    expect(state.weekPlan.forDate(day).reminder, 18 * 60);
    expect(state.weekPlan.forDate(day.add(const Duration(days: 7))).reminder, 18 * 60, reason: 'every Tuesday');
  });
}
