import '../models/week_plan.dart';
import 'session_log.dart';

/// A workout left undone: the last day it was due, and what that day held.
class MissedDay {
  const MissedDay(this.date, this.plan);

  final DateTime date;
  final DayPlan plan;
}

/// What a day can start again from, besides its own workout, after days
/// without training.
class Resume {
  const Resume(this.missed, {required this.asks});

  /// Oldest first. A routine due more than once is there once, on its last
  /// day; the day's own is left out.
  final List<MissedDay> missed;

  /// Whether to ask "Da dove riprendi?" before anything else. After a single
  /// workout missed without a pause a line under "Inizia" is enough.
  final bool asks;
}

/// How far back to look: a week holds every routine of the weekly plan, so
/// the choice stays short however long the absence.
const _lookBack = 7;

/// What to offer on [date]; null when there is nothing left behind, on a day
/// of pause, or once the day's workout is chosen or done. Any workout done
/// clears what was missed before it: nothing piles up.
Resume? resumeOn(DateTime date, {required WeekPlan plan, required List<SessionLog> sessions}) {
  final day = DateTime(date.year, date.month, date.day);
  if (plan.resumedOn == day || plan.pauseOn(day) != null) return null;
  final ended = plan.pauses.where((p) => !p.back.isAfter(day)).lastOrNull;

  DateTime? trained;
  for (final s in sessions) {
    final d = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
    if (!d.isAfter(day) && (trained == null || d.isAfter(trained))) trained = d;
  }
  if (trained == day) return null;
  // Someone who never trained has a plan, not workouts left behind; unless
  // they paused it.
  final after = trained ?? (ended == null ? null : DateTime(ended.from.year, ended.from.month, ended.from.day - 1));
  if (after == null) return null;

  final today = plan.forDate(day).routineIds.toSet();
  final missed = <MissedDay>[];
  var days = 0;
  for (var back = 1; back <= _lookBack; back++) {
    final d = DateTime(day.year, day.month, day.day - back);
    if (!d.isAfter(after)) break;
    final held = plan.forDate(d);
    if (held.isRest) continue;
    days++;
    final ids = held.routineIds.toSet();
    if (today.containsAll(ids)) continue;
    if (missed.any((m) => m.plan.routineIds.toSet().containsAll(ids))) continue;
    missed.insert(0, MissedDay(d, held));
  }
  if (missed.isEmpty) return null;
  final paused = ended != null && ended.back.isAfter(after);
  return Resume(missed, asks: paused || days > 1);
}
