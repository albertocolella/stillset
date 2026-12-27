import '../models/week_plan.dart';
import '../workout/session_log.dart';

/// Midnight of the Monday that starts [d]'s week.
DateTime weekStart(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  return addDays(day, 1 - day.weekday);
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Midnight [days] after [d]'s day. Adding a Duration instead would be an
/// hour off when the clocks change in between.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Kilos lifted in a session: reps × weight over every set with both,
/// warm-ups left out.
double sessionVolumeKg(SessionLog s) =>
    s.sets.fold(0.0, (v, p) => p.isWarmUp ? v : v + (p.reps ?? 0) * (p.weightKg ?? 0));

/// An exercise whose best set of the week beats everything done before it.
class Improvement {
  const Improvement({required this.best, required this.previous});

  final PerformedSet best;

  /// The best set before the week.
  final PerformedSet previous;
}

/// One week of training, as shown on the history card and the Monday recap.
class WeekSummary {
  const WeekSummary({
    required this.start,
    required this.sessions,
    required this.planned,
    required this.activeTime,
    required this.volumeKg,
    required this.volumeChange,
    required this.streak,
    required this.improvements,
  });

  /// The Monday the week starts on.
  final DateTime start;

  /// Workouts done, newest first.
  final List<SessionLog> sessions;

  /// Sessions the weekly plan held for these seven days, pauses left out.
  final int planned;
  final Duration activeTime;
  final double volumeKg;

  /// Volume against the week before, as a fraction (0.08 = +8 %); null when
  /// the week before had no volume.
  final double? volumeChange;

  /// Weeks in a row, ending with this one, with at least one workout; those
  /// of a pause are skipped.
  final int streak;

  /// One per exercise that got better, in the order they were done.
  final List<Improvement> improvements;

  DateTime get end => addDays(start, 6);
}

/// Numbers for the Storico tab and the weekly recap, computed from the saved
/// sessions.
class HistoryStats {
  HistoryStats(List<SessionLog> sessions, {required this.plan})
      : sessions = [...sessions]..sort((a, b) => a.startedAt.compareTo(b.startedAt));

  /// Oldest first.
  final List<SessionLog> sessions;
  final WeekPlan plan;

  List<SessionLog> inWeek(DateTime monday) {
    final next = addDays(monday, 7);
    return [
      for (final s in sessions)
        if (!s.startedAt.isBefore(monday) && s.startedAt.isBefore(next)) s,
    ];
  }

  /// Sets done per day, for the heatmap.
  Map<DateTime, int> setsPerDay() {
    final map = <DateTime, int>{};
    for (final s in sessions) {
      final d = _day(s.startedAt);
      map[d] = (map[d] ?? 0) + s.workSetCount;
    }
    return map;
  }

  /// 0 for nothing, then 1 to 3 as more sets were done that day.
  static int level(int sets) => sets == 0 ? 0 : (sets < 10 ? 1 : (sets < 20 ? 2 : 3));

  /// Weeks in a row with at least one workout, counting back from the week
  /// of [monday]. The current week counts only once it has a workout. A week
  /// without any that a pause falls in suspends the count: it adds nothing
  /// and breaks nothing.
  int streakAt(DateTime monday) {
    var week = weekStart(monday);
    var count = 0;
    while (true) {
      if (inWeek(week).isNotEmpty) {
        count++;
      } else if (!_pausedIn(week)) {
        return count;
      }
      week = addDays(week, -7);
    }
  }

  bool _pausedIn(DateTime monday) =>
      plan.pauses.any((p) => p.from.isBefore(addDays(monday, 7)) && !p.endedBy(monday));

  /// The current streak: the running week if it has a workout already,
  /// otherwise the weeks up to the last one.
  int currentStreak(DateTime now) {
    final thisWeek = weekStart(now);
    final here = streakAt(thisWeek);
    return here > 0 ? here : streakAt(addDays(thisWeek, -7));
  }

  /// The week worth showing: the running one or, until it has a workout, the
  /// last one that had any. A holiday is not shown as a week of zeros.
  DateTime lastTrainedWeek(DateTime now) {
    final thisWeek = weekStart(now);
    final last = sessions.where((s) => s.startedAt.isBefore(addDays(thisWeek, 7))).lastOrNull;
    return last == null ? addDays(thisWeek, -7) : weekStart(last.startedAt);
  }

  WeekSummary week(DateTime anyDay) {
    final monday = weekStart(anyDay);
    final done = inWeek(monday).reversed.toList();
    var planned = 0;
    for (var i = 0; i < 7; i++) {
      final day = addDays(monday, i);
      // A day of pause counts only if there was a workout all the same.
      final trained = done.any((s) => _day(s.startedAt) == day);
      planned += (trained ? plan.forDate(day) : plan.dueOn(day)).sessions.length;
    }
    final volume = done.fold(0.0, (v, s) => v + sessionVolumeKg(s));
    final before = inWeek(addDays(monday, -7)).fold(0.0, (v, s) => v + sessionVolumeKg(s));
    return WeekSummary(
      start: monday,
      sessions: done,
      planned: planned,
      activeTime: done.fold(Duration.zero, (t, s) => t + s.activeTime),
      volumeKg: volume,
      volumeChange: before > 0 ? volume / before - 1 : null,
      streak: streakAt(monday),
      improvements: _improvements(monday),
    );
  }

  /// The exercises whose best set this week beats every set before it. One
  /// done for the first time, or that went from reps to time, has nothing to
  /// beat.
  List<Improvement> _improvements(DateTime monday) {
    final next = addDays(monday, 7);
    final before = <String, PerformedSet>{};
    final now = <String, PerformedSet>{};
    for (final s in sessions) {
      if (!s.startedAt.isBefore(next)) break;
      final best = s.startedAt.isBefore(monday) ? before : now;
      for (final p in s.sets) {
        if (p.isWarmUp) continue;
        final b = best[p.exerciseId];
        if (b == null || p.beats(b)) best[p.exerciseId] = p;
      }
    }
    return [
      for (final MapEntry(key: id, value: best) in now.entries)
        if (before[id] case final previous? when previous.kind == best.kind && best.beats(previous))
          Improvement(best: best, previous: previous),
    ];
  }
}
