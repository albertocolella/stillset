import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/models/week_plan.dart';

void main() {
  // Monday 21 December 2026.
  final monday = DateTime(2026, 12, 21);
  final friday = DateTime(2026, 12, 25);
  final nextFriday = DateTime(2027, 1, 1);

  test('days without a routine are rest days', () {
    expect(WeekPlan().forDate(monday).isRest, isTrue);
  });

  test('a weekday assignment repeats every week', () {
    final plan = WeekPlan().setWeekday(DateTime.friday, const DayPlan(routineIds: ['legs']));
    expect(plan.forDate(friday).routineIds, ['legs']);
    expect(plan.forDate(nextFriday).routineIds, ['legs']);
  });

  test('"solo questa settimana" changes one date only', () {
    final plan = WeekPlan()
        .setWeekday(DateTime.friday, const DayPlan(routineIds: ['legs']))
        .setDate(friday.add(const Duration(hours: 18)), const DayPlan(routineIds: ['full']));
    expect(plan.forDate(friday).routineIds, ['full']);
    expect(plan.forDate(nextFriday).routineIds, ['legs']);
    expect(plan.clearDate(friday).forDate(friday).routineIds, ['legs']);
  });

  test('a routine put on more weekdays is added after what they hold', () {
    const core = DayPlan(routineIds: ['core', 'mobility'], linkedToNext: {0}, reminder: 1080);
    final plan = WeekPlan(weekdays: {
      2: const DayPlan(routineIds: ['warmup', 'legs'], linkedToNext: {0}, reminder: 1140),
      3: const DayPlan(routineIds: ['core']),
    });
    DayPlan after(int weekday) => plan.addToWeekday(weekday, core).forWeekday(weekday);

    expect(after(1), core, reason: 'a rest day takes it as it is');
    expect(
      after(2),
      const DayPlan(routineIds: ['warmup', 'legs', 'core', 'mobility'], linkedToNext: {0, 2}, reminder: 1140),
      reason: 'its links and its reminder stay',
    );
    expect(after(3), const DayPlan(routineIds: ['core', 'mobility'], reminder: 1080), reason: 'not twice');
    expect(plan.addToWeekday(2, DayPlan.rest).forWeekday(2).isRest, isTrue);
  });

  test('routines are separate sessions unless linked', () {
    const separate = DayPlan(routineIds: ['warmup', 'legs', 'mobility']);
    expect(separate.sessions, [
      ['warmup'],
      ['legs'],
      ['mobility'],
    ]);

    const linked = DayPlan(routineIds: ['warmup', 'legs', 'mobility'], linkedToNext: {0});
    expect(linked.sessions, [
      ['warmup', 'legs'],
      ['mobility'],
    ]);
  });

  test('weekday must be between Monday and Sunday', () {
    expect(() => WeekPlan().setWeekday(0, DayPlan.rest), throwsRangeError);
  });
}
