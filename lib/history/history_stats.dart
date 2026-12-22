import '../models/week_plan.dart';
import '../workout/session_log.dart';

/// Midnight of the Monday that starts [d]'s week.
DateTime weekStart(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  return day.subtract(Duration(days: day.weekday - 1));
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Kilos lifted in a session: reps × weight over every set with both.
double sessionVolumeKg(SessionLog s) =>
    s.sets.fold(0.0, (v, p) => v + (p.reps ?? 0) * (p.weightKg ?? 0));

/// A heaviest set that beats everything done before the week.
class Improvement {
  const Improvement({
    required this.exerciseId,
    required this.name,
    required this.weightKg,
    required this.reps,
    required this.previousKg,
  });

  final String exerciseId;
  final String name;
  final double weightKg;
  final int reps;
  final double previousKg;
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
    required this.improvement,
  });

  /// The Monday the week starts on.
  final DateTime start;

  /// Workouts done, newest first.
  final List<SessionLog> sessions;

  /// Sessions the weekly plan held for these seven days.
  final int planned;
  final Duration activeTime;
  final double volumeKg;

  /// Volume against the week before, as a fraction (0.08 = +8 %); null when
  /// the week before had no volume.
  final double? volumeChange;

  /// Weeks in a row, ending with this one, with at least one workout.
  final int streak;
  final Improvement? improvement;

  DateTime get end => start.add(const Duration(days: 6));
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
    final next = monday.add(const Duration(days: 7));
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
  /// of [monday]. The current week counts only once it has a workout.
  int streakAt(DateTime monday) {
    var week = weekStart(monday);
    var count = 0;
    while (inWeek(week).isNotEmpty) {
      count++;
      week = week.subtract(const Duration(days: 7));
    }
    return count;
  }

  /// The current streak: the running week if it has a workout already,
  /// otherwise the weeks up to the last one.
  int currentStreak(DateTime now) {
    final thisWeek = weekStart(now);
    final here = streakAt(thisWeek);
    return here > 0 ? here : streakAt(thisWeek.subtract(const Duration(days: 7)));
  }

  WeekSummary week(DateTime anyDay) {
    final monday = weekStart(anyDay);
    final done = inWeek(monday).reversed.toList();
    var planned = 0;
    for (var i = 0; i < 7; i++) {
      planned += plan.forDate(monday.add(Duration(days: i))).sessions.length;
    }
    final volume = done.fold(0.0, (v, s) => v + sessionVolumeKg(s));
    final before = inWeek(monday.subtract(const Duration(days: 7))).fold(0.0, (v, s) => v + sessionVolumeKg(s));
    return WeekSummary(
      start: monday,
      sessions: done,
      planned: planned,
      activeTime: done.fold(Duration.zero, (t, s) => t + s.activeTime),
      volumeKg: volume,
      volumeChange: before > 0 ? volume / before - 1 : null,
      streak: streakAt(monday),
      improvement: _improvement(monday, done),
    );
  }

  /// The exercise whose heaviest set this week beats its previous best by the
  /// widest margin.
  Improvement? _improvement(DateTime monday, List<SessionLog> week) {
    final bestBefore = <String, double>{};
    for (final s in sessions) {
      if (!s.startedAt.isBefore(monday)) break;
      for (final p in s.sets) {
        final w = p.weightKg;
        if (w != null && w > (bestBefore[p.exerciseId] ?? 0)) bestBefore[p.exerciseId] = w;
      }
    }
    Improvement? best;
    var bestGain = 0.0;
    for (final s in week) {
      for (final p in s.sets) {
        final w = p.weightKg;
        final prev = bestBefore[p.exerciseId];
        if (w == null || prev == null || w <= prev) continue;
        final gain = w / prev - 1;
        if (gain > bestGain) {
          bestGain = gain;
          best = Improvement(exerciseId: p.exerciseId, name: p.name, weightKg: w, reps: p.reps ?? 0, previousKg: prev);
        }
      }
    }
    return best;
  }
}
