import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/history/history_stats.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/workout/session_log.dart';

SessionLog session(DateTime at, {double squatKg = 20, int sets = 3, String id = ''}) => SessionLog(
      id: 's${at.toIso8601String()}$id',
      routineIds: const ['legs'],
      title: 'Gambe',
      startedAt: at,
      endedAt: at.add(const Duration(minutes: 40)),
      activeTime: const Duration(minutes: 40),
      plannedExercises: 2,
      sets: [
        for (var i = 0; i < sets; i++)
          PerformedSet(exerciseId: 'Squat', name: 'Squat', setIndex: i, reps: 10, weightKg: squatKg),
        const PerformedSet(exerciseId: 'Plank', name: 'Plank', setIndex: 0, duration: Duration(seconds: 45)),
      ],
    );

void main() {
  // Weeks starting Monday 7, 14 and 21 December 2026.
  final plan = WeekPlan()
      .setWeekday(DateTime.monday, const DayPlan(routineIds: ['legs']))
      .setWeekday(DateTime.thursday, const DayPlan(routineIds: ['a', 'b']));

  final stats = HistoryStats([
    session(DateTime(2026, 12, 8, 18)),
    session(DateTime(2026, 12, 14, 18), squatKg: 20),
    session(DateTime(2026, 12, 17, 18), squatKg: 22.5),
  ], plan: plan);

  test('weeks start on Monday', () {
    expect(weekStart(DateTime(2026, 12, 20, 23)), DateTime(2026, 12, 14));
    expect(weekStart(DateTime(2026, 12, 21, 1)), DateTime(2026, 12, 21));
  });

  test('a week sums time and volume and compares with the week before', () {
    final w = stats.week(DateTime(2026, 12, 16));
    expect(w.sessions, hasLength(2));
    expect(w.sessions.first.startedAt.day, 17, reason: 'newest first');
    expect(w.planned, 3, reason: 'one session on Monday, two separate ones on Thursday');
    expect(w.activeTime, const Duration(minutes: 80));
    expect(w.volumeKg, 3 * 10 * 20 + 3 * 10 * 22.5);
    expect(w.volumeChange, closeTo(1275 / 600 - 1, 1e-9));
    expect(w.streak, 2);
  });

  test('the improvement is the heaviest set that beats the previous best', () {
    final i = stats.week(DateTime(2026, 12, 16)).improvement!;
    expect(i.name, 'Squat');
    expect(i.weightKg, 22.5);
    expect(i.previousKg, 20);
    expect(stats.week(DateTime(2026, 12, 8)).improvement, isNull);
  });

  test('the streak counts the running week only once it has a workout', () {
    expect(stats.currentStreak(DateTime(2026, 12, 21, 9)), 2);
    final more = HistoryStats([...stats.sessions, session(DateTime(2026, 12, 21, 18))], plan: plan);
    expect(more.currentStreak(DateTime(2026, 12, 21, 20)), 3);
  });

  test('heatmap levels grow with the sets of the day', () {
    expect(stats.setsPerDay()[DateTime(2026, 12, 17)], 4);
    expect([0, 4, 12, 25].map(HistoryStats.level), [0, 1, 2, 3]);
  });
}
