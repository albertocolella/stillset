/// What a day holds: routine ids in the order they are done, and which of them
/// run on into the next one as a single session. An empty list is a rest day.
class DayPlan {
  const DayPlan({this.routineIds = const [], this.linkedToNext = const {}});

  static const rest = DayPlan();

  final List<String> routineIds;

  /// Indexes into [routineIds] whose routine is joined to the one after it
  /// ("Collega alla successiva"). Unlinked routines are separate sessions.
  final Set<int> linkedToNext;

  bool get isRest => routineIds.isEmpty;

  /// The day's sessions: consecutive routines joined by a link form one.
  List<List<String>> get sessions {
    final result = <List<String>>[];
    var current = <String>[];
    for (var i = 0; i < routineIds.length; i++) {
      current.add(routineIds[i]);
      if (!linkedToNext.contains(i) || i == routineIds.length - 1) {
        result.add(current);
        current = <String>[];
      }
    }
    return result;
  }
}

/// The weekly schedule plus one-off changes for specific dates
/// ("Solo questa settimana").
class WeekPlan {
  WeekPlan({Map<int, DayPlan>? weekdays, Map<DateTime, DayPlan>? overrides})
      : _weekdays = {...?weekdays},
        _overrides = {
          for (final e in (overrides ?? const <DateTime, DayPlan>{}).entries)
            _day(e.key): e.value,
        };

  /// Keyed by [DateTime.weekday]: 1 = Monday … 7 = Sunday.
  final Map<int, DayPlan> _weekdays;
  final Map<DateTime, DayPlan> _overrides;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The plan for [date]: its one-off change if there is one, otherwise the
  /// weekly schedule, otherwise rest.
  DayPlan forDate(DateTime date) =>
      _overrides[_day(date)] ?? _weekdays[date.weekday] ?? DayPlan.rest;

  /// Every week on [weekday] ("Tutti i venerdì").
  WeekPlan setWeekday(int weekday, DayPlan plan) {
    RangeError.checkValueInInterval(weekday, DateTime.monday, DateTime.sunday);
    return WeekPlan(weekdays: {..._weekdays, weekday: plan}, overrides: _overrides);
  }

  /// Only on [date] ("Solo questa settimana").
  WeekPlan setDate(DateTime date, DayPlan plan) =>
      WeekPlan(weekdays: _weekdays, overrides: {..._overrides, _day(date): plan});

  /// Drops the one-off change for [date], going back to the weekly schedule.
  WeekPlan clearDate(DateTime date) =>
      WeekPlan(weekdays: _weekdays, overrides: {..._overrides}..remove(_day(date)));
}
