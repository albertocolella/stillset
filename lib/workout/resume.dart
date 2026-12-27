import '../models/week_plan.dart';
import 'session_log.dart';

/// A workout left undone: the day it was due, and what that day held.
class MissedDay {
  const MissedDay(this.date, this.plan);

  final DateTime date;
  final DayPlan plan;
}

/// Where [date] can pick up from, besides its own workout: the first one due
/// after the last one done. Null during a pause, once trained, when nothing
/// was left behind and when the day holds that same workout. Any workout done
/// clears what was missed before it: nothing piles up.
MissedDay? leftBehind(DateTime date, {required WeekPlan plan, required List<SessionLog> sessions}) {
  final day = DateTime(date.year, date.month, date.day);
  if (plan.pauseOn(day) != null) return null;

  DateTime? trained;
  for (final s in sessions) {
    final d = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (!d.isAfter(day) && (trained == null || d.isAfter(trained))) trained = d;
  }
  // Someone who never trained has a plan, not workouts left behind; unless
  // they paused it.
  final paused = plan.pauses.where((p) => p.endedBy(day)).lastOrNull?.from;
  final start = trained == null ? paused : DateTime(trained.year, trained.month, trained.day + 1);
  if (start == null) return null;

  // A week holds every routine of the weekly plan.
  for (var i = 0; i < 7; i++) {
    final d = DateTime(start.year, start.month, start.day + i);
    if (!d.isBefore(day)) return null;
    final held = plan.forDate(d);
    if (held.isRest) continue;
    return plan.forDate(day).routineIds.toSet().containsAll(held.routineIds) ? null : MissedDay(d, held);
  }
  return null;
}
