import '../models/profile.dart';
import '../models/routine.dart';

/// Italian labels and number formats used across the screens.
abstract final class Fmt {
  static const weekdaysShort = ['LUN', 'MAR', 'MER', 'GIO', 'VEN', 'SAB', 'DOM'];
  static const weekdays = ['lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'];
  static const months = [
    'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
    'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre',
  ];

  /// "lunedì 21 dicembre".
  static String date(DateTime d) => '${weekdays[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';

  /// "Tutti i venerdì", "Tutte le domeniche".
  static String everyWeekday(int weekday) =>
      weekday == DateTime.sunday ? 'Tutte le domeniche' : 'Tutti i ${weekdays[weekday - 1]}';

  static String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// "45 s" under a minute, otherwise "1:30".
  static String duration(Duration d) {
    final s = d.inSeconds;
    if (s < 60) return '$s s';
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  /// "circa 40 min".
  static String minutes(Duration d) => 'circa ${(d.inSeconds / 60).ceil().clamp(1, 999)} min';

  /// A number with an Italian decimal comma and no trailing ",0".
  static String number(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1).replaceAll('.', ',');

  /// A stored weight (always kg) in the person's units.
  static double weightValue(double kg, UnitSystem units) =>
      units == UnitSystem.metric ? kg : Units.kgToLb(kg);

  static String weightUnit(UnitSystem units) => units == UnitSystem.metric ? 'kg' : 'lb';

  static String weight(double kg, UnitSystem units) =>
      '${number(weightValue(kg, units))} ${weightUnit(units)}';

  /// "4 × 10 · 20 kg", "3 × 45 s". With mixed values the first set is shown.
  static String sets(RoutineExercise e, UnitSystem units) {
    final first = e.sets.first;
    final amount = first.reps != null ? '${first.reps}' : duration(first.duration!);
    final weight = first.weightKg == null ? '' : ' · ${Fmt.weight(first.weightKg!, units)}';
    return '${e.sets.length} × $amount$weight';
  }

  /// "6 esercizi", "1 esercizio".
  static String exercises(int n) => n == 1 ? '1 esercizio' : '$n esercizi';
}
