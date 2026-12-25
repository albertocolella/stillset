import '../models/exercise.dart';
import '../models/profile.dart';

/// Rough energy use from MET values (Compendium of Physical Activities):
/// kcal = MET × what the body burns at rest in an hour × hours. Rests are counted in the session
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

  /// Resistance training, moderate effort with rests.
  static const strengthMet = 3.5;

  static double metOf(Exercise? e) => _metByCategory[e?.category] ?? strengthMet;

  /// The average MET of a session's exercises.
  static double sessionMet(Iterable<Exercise?> exercises) {
    final list = exercises.toList();
    if (list.isEmpty) return strengthMet;
    return list.map(metOf).reduce((a, b) => a + b) / list.length;
  }

  /// What the person burns in an hour at rest: the Mifflin-St Jeor equation,
  /// from gender, age, height and weight. [Sex.nonBinary] is halfway between
  /// its two results.
  ///
  /// Null without a weight: there is no estimate then. Without a gender, a
  /// birth date or a height, or with a height or weight outside what the
  /// equation is for (such as 1.78 typed for 178), it is the usual average of
  /// 1 kcal per kg of body weight.
  static double? restingPerHour(Profile? profile, DateTime today) {
    if (profile == null) return null;
    final Profile(:heightCm, :weightKg, :sex) = profile;
    if (weightKg == null) return null;
    if (sex == null || heightCm == null) return weightKg;
    final age = profile.ageOn(today);
    final fits = heightCm >= 100 && heightCm <= 250 && weightKg >= 30 && weightKg <= 300;
    if (age == null || age < 0 || age > 110 || !fits) return weightKg;
    final offset = switch (sex) { Sex.male => 5, Sex.female => -161, Sex.nonBinary => -78 };
    return (10 * weightKg + 6.25 * heightCm - 5 * age + offset) / 24;
  }

  static double estimate({required Duration active, required double restingPerHour, required double met}) =>
      met * restingPerHour * active.inSeconds / 3600;
}
