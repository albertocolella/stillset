import '../models/exercise.dart';

/// Rough energy use from MET values (Compendium of Physical Activities):
/// kcal = MET × body weight in kg × hours. Rests are counted in the session
/// time, so the METs are averages over a whole workout, not peaks.
abstract final class Calories {
  static const _metByCategory = {
    'stretching': 2.3,
    'cardio': 7.0,
    'plyometrics': 7.5,
    'strongman': 6.0,
    'olympic weightlifting': 6.0,
    'powerlifting': 6.0,
  };

  /// Used when no profile weight is known.
  static const defaultWeightKg = 70.0;

  /// Resistance training, moderate effort with rests.
  static const strengthMet = 3.5;

  static double metOf(Exercise? e) => _metByCategory[e?.category] ?? strengthMet;

  /// The average MET of a session's exercises.
  static double sessionMet(Iterable<Exercise?> exercises) {
    final list = exercises.toList();
    if (list.isEmpty) return strengthMet;
    return list.map(metOf).reduce((a, b) => a + b) / list.length;
  }

  static double estimate({required Duration active, required double weightKg, required double met}) =>
      met * weightKg * active.inSeconds / 3600;
}
