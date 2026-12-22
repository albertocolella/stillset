/// One weigh-in: the body weight on a day, in kg. One per day.
class WeightEntry {
  const WeightEntry({required this.day, required this.kg});

  /// The date, at midnight.
  final DateTime day;
  final double kg;

  Map<String, Object?> toJson() => {
        'date': '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
        'kg': kg,
      };

  factory WeightEntry.fromJson(Map<String, Object?> json) {
    final d = DateTime.parse(json['date'] as String);
    return WeightEntry(day: DateTime(d.year, d.month, d.day), kg: (json['kg'] as num).toDouble());
  }
}

/// What the weight card shows, from weigh-ins sorted oldest first.
class WeightTrend {
  WeightTrend(List<WeightEntry> entries, DateTime today)
      : latest = entries.isEmpty ? null : entries.last,
        recent = [
          for (final e in entries)
            if (!e.day.isBefore(DateTime(today.year, today.month, today.day).subtract(const Duration(days: window))))
              e,
        ] {
    final last = latest;
    if (last == null) return;
    // Compared with the last weigh-in 30 days before the latest one or
    // earlier; failing that, with the first one.
    final cutoff = last.day.subtract(const Duration(days: 30));
    final before = entries.where((e) => !e.day.isAfter(cutoff)).lastOrNull ??
        (entries.first.day.isBefore(last.day) ? entries.first : null);
    if (before != null) {
      change = last.kg - before.kg;
      changeDays = last.day.difference(before.day).inDays;
    }
  }

  /// Days the chart covers.
  static const window = 90;

  final WeightEntry? latest;

  /// The weigh-ins of the last [window] days, for the chart.
  final List<WeightEntry> recent;

  /// Latest minus an earlier weigh-in, and how many days apart.
  double? change;
  int? changeDays;
}
