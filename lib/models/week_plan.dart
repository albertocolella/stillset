/// What a day holds: routine ids in the order they are done, and which of them
/// run on into the next one as a single session. An empty list is a rest day.
class DayPlan {
  const DayPlan({this.routineIds = const [], this.linkedToNext = const {}, this.reminder});

  static const rest = DayPlan();

  final List<String> routineIds;

  /// Indexes into [routineIds] whose routine is joined to the one after it
  /// ("Collega alla successiva"). Unlinked routines are separate sessions.
  final Set<int> linkedToNext;

  /// "Ricordamelo alle": minutes after midnight for a reminder that day,
  /// or null for none. Ignored on rest days.
  final int? reminder;

  bool get isRest => routineIds.isEmpty;

  /// The same plan with the reminder at [minutes], or none when null.
  DayPlan withReminder(int? minutes) =>
      DayPlan(routineIds: routineIds, linkedToNext: linkedToNext, reminder: minutes);

  /// The same plan without [routineId], keeping links between the routines
  /// that remain.
  DayPlan without(String routineId) {
    final ids = <String>[];
    final links = <int>{};
    for (var i = 0; i < routineIds.length; i++) {
      if (routineIds[i] == routineId) continue;
      if (linkedToNext.contains(i) && i + 1 < routineIds.length && routineIds[i + 1] != routineId) {
        links.add(ids.length);
      }
      ids.add(routineIds[i]);
    }
    return DayPlan(routineIds: ids, linkedToNext: links, reminder: reminder);
  }

  /// This day with the routines of [other] after its own. A routine it already
  /// has is not repeated, and its own reminder stays.
  DayPlan adding(DayPlan other) {
    if (isRest) return other;
    final ids = [...routineIds];
    final links = {...linkedToNext};
    for (var i = 0; i < other.routineIds.length; i++) {
      if (routineIds.contains(other.routineIds[i])) continue;
      ids.add(other.routineIds[i]);
      final linked = other.linkedToNext.contains(i) &&
          i + 1 < other.routineIds.length &&
          !routineIds.contains(other.routineIds[i + 1]);
      if (linked) links.add(ids.length - 1);
    }
    return DayPlan(routineIds: ids, linkedToNext: links, reminder: reminder ?? other.reminder);
  }

  Map<String, Object?> toJson() => {
        'routines': routineIds,
        if (linkedToNext.isNotEmpty) 'linked': (linkedToNext.toList()..sort()),
        if (reminder != null) 'remind_at': reminder,
      };

  factory DayPlan.fromJson(Map<String, Object?> json) => DayPlan(
        routineIds: [for (final id in json['routines'] as List) id as String],
        linkedToNext: {for (final i in json['linked'] as List? ?? const []) i as int},
        reminder: json['remind_at'] as int?,
      );

  @override
  bool operator ==(Object other) =>
      other is DayPlan &&
      other.reminder == reminder &&
      _listEquals(other.routineIds, routineIds) &&
      other.linkedToNext.length == linkedToNext.length &&
      other.linkedToNext.containsAll(linkedToNext);

  @override
  int get hashCode => Object.hash(Object.hashAll(routineIds), Object.hashAllUnordered(linkedToNext), reminder);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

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

/// Days without training ("Metti in pausa"): from [from] up to the day before
/// [back], or until it is taken away when [back] is null.
class Pause {
  Pause({required DateTime from, DateTime? back})
      : from = DateTime(from.year, from.month, from.day),
        back = back == null ? null : DateTime(back.year, back.month, back.day);

  final DateTime from;
  final DateTime? back;

  bool covers(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return !day.isBefore(from) && !endedBy(day);
  }

  /// Whether training had started again by [day].
  bool endedBy(DateTime day) => back != null && !back!.isAfter(day);

  @override
  bool operator ==(Object other) => other is Pause && other.from == from && other.back == back;

  @override
  int get hashCode => Object.hash(from, back);
}

/// The weekly schedule plus one-off changes for specific dates
/// ("Solo questa settimana") and the pauses.
class WeekPlan {
  WeekPlan({
    Map<int, DayPlan>? weekdays,
    Map<DateTime, DayPlan>? overrides,
    this.pauses = const [],
  })  : _weekdays = {...?weekdays},
        _overrides = {
          for (final e in (overrides ?? const <DateTime, DayPlan>{}).entries)
            _day(e.key): e.value,
        };

  /// Keyed by [DateTime.weekday]: 1 = Monday … 7 = Sunday.
  final Map<int, DayPlan> _weekdays;
  final Map<DateTime, DayPlan> _overrides;

  /// Oldest first; the past ones stay, so that their weeks don't count
  /// workouts that were not due.
  final List<Pause> pauses;

  WeekPlan _with({
    Map<int, DayPlan>? weekdays,
    Map<DateTime, DayPlan>? overrides,
    List<Pause>? pauses,
  }) =>
      WeekPlan(
        weekdays: weekdays ?? _weekdays,
        overrides: overrides ?? _overrides,
        pauses: pauses ?? this.pauses,
      );

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The plan for [date]: its one-off change if there is one, otherwise the
  /// weekly schedule, otherwise rest.
  DayPlan forDate(DateTime date) =>
      _overrides[_day(date)] ?? _weekdays[date.weekday] ?? DayPlan.rest;

  /// What there is to do on [date]: its plan, or nothing during a pause.
  DayPlan dueOn(DateTime date) => pauseOn(date) == null ? forDate(date) : DayPlan.rest;

  /// The pause [date] falls in, if any.
  Pause? pauseOn(DateTime date) => pauses.where((p) => p.covers(date)).firstOrNull;

  /// A pause from today until it is taken away.
  WeekPlan pause(DateTime now) {
    final before = endPause(now);
    return before._with(pauses: [...before.pauses, Pause(from: now)]);
  }

  /// Ends today the pause that is running. The days already passed stay
  /// paused; one taken away the day it began leaves nothing.
  WeekPlan endPause(DateTime now) {
    final today = _day(now);
    return _with(pauses: [
      for (final p in pauses)
        if (p.endedBy(today)) p else if (p.from.isBefore(today)) Pause(from: p.from, back: today),
    ]);
  }

  /// Every week on [weekday] ("Tutti i venerdì").
  WeekPlan setWeekday(int weekday, DayPlan plan) {
    RangeError.checkValueInInterval(weekday, DateTime.monday, DateTime.sunday);
    return _with(weekdays: {..._weekdays, weekday: plan});
  }

  /// Every week on [weekday], after what it already holds. Rest empties it.
  WeekPlan addToWeekday(int weekday, DayPlan plan) =>
      setWeekday(weekday, plan.isRest ? plan : forWeekday(weekday).adding(plan));

  /// Only on [date] ("Solo questa settimana").
  WeekPlan setDate(DateTime date, DayPlan plan) =>
      _with(overrides: {..._overrides, _day(date): plan});

  /// Whether [date] follows a one-off change instead of the weekly schedule.
  bool hasOverride(DateTime date) => _overrides.containsKey(_day(date));

  /// The weekly schedule for [weekday], ignoring one-off changes.
  DayPlan forWeekday(int weekday) => _weekdays[weekday] ?? DayPlan.rest;

  /// The one-off changes, by date.
  Map<DateTime, DayPlan> get dates => Map.unmodifiable(_overrides);

  /// With [others] too, leaving out those that touch one already here.
  WeekPlan withPauses(Iterable<Pause> others) => _with(pauses: [
        ...pauses,
        for (final o in others)
          if (!pauses.any((p) => !p.endedBy(o.from) && !o.endedBy(p.from))) o,
      ]..sort((a, b) => a.from.compareTo(b.from)));

  /// Takes [routineId] out of every day, e.g. after the routine is deleted.
  WeekPlan without(String routineId) => _with(
        weekdays: {for (final e in _weekdays.entries) e.key: e.value.without(routineId)},
        overrides: {for (final e in _overrides.entries) e.key: e.value.without(routineId)},
      );

  Map<String, Object?> toJson() => {
        'weekdays': {for (final e in _weekdays.entries) '${e.key}': e.value.toJson()},
        'dates': {for (final e in _overrides.entries) _iso(e.key): e.value.toJson()},
        if (pauses.isNotEmpty)
          'pauses': [for (final p in pauses) {'from': _iso(p.from), if (p.back case final back?) 'back': _iso(back)}],
      };

  factory WeekPlan.fromJson(Map<String, Object?> json) => WeekPlan(
        weekdays: {
          for (final e in (json['weekdays'] as Map? ?? const {}).entries)
            int.parse(e.key as String): DayPlan.fromJson((e.value as Map).cast<String, Object?>()),
        },
        overrides: {
          for (final e in (json['dates'] as Map? ?? const {}).entries)
            DateTime.parse(e.key as String): DayPlan.fromJson((e.value as Map).cast<String, Object?>()),
        },
        pauses: [
          for (final p in json['pauses'] as List? ?? const [])
            Pause(
              from: DateTime.parse((p as Map)['from'] as String),
              back: DateTime.tryParse(p['back'] as String? ?? ''),
            ),
        ],
      );

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Drops the one-off change for [date], going back to the weekly schedule.
  WeekPlan clearDate(DateTime date) =>
      _with(overrides: {..._overrides}..remove(_day(date)));
}
