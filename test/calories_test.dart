import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/workout/calories.dart';

void main() {
  test('MET × kcal at rest × hours', () {
    expect(Calories.estimate(active: const Duration(hours: 1), restingPerHour: 80, met: 3.5), 280);
    expect(Calories.estimate(active: const Duration(minutes: 30), restingPerHour: 60, met: 7), closeTo(210, 1e-9));
  });

  group('at rest', () {
    final today = DateTime(2026, 12, 24);
    final man = Profile(
        name: 'A', sex: Sex.male, units: UnitSystem.metric, heightCm: 180, weightKg: 80, birthDate: const BirthDate.full(1986, 5, 7));
    double perDay(Profile? p) => Calories.restingPerHour(p, today)! * 24;

    test('Mifflin-St Jeor from gender, age, height and weight', () {
      expect(perDay(man), closeTo(800 + 1125 - 200 + 5, 1e-9));
      expect(perDay(man.copyWith(sex: Sex.female)), closeTo(800 + 1125 - 200 - 161, 1e-9));
      expect(perDay(man.copyWith(sex: Sex.nonBinary)), closeTo(800 + 1125 - 200 - 78, 1e-9));
      expect(perDay(man.copyWith(birthDate: const BirthDate(1966))), closeTo(perDay(man) - 100, 1e-9));
    });

    test('the body of the drawings changes nothing', () {
      expect(perDay(man.copyWith(drawingsChoice: Sex.female)), perDay(man));
    });

    test('1 kcal per kg without a birth date or with an impossible height', () {
      const old = Profile(name: 'A', sex: Sex.female, units: UnitSystem.metric, heightCm: 165, weightKg: 60);
      expect(Calories.restingPerHour(old, today), 60);
      expect(Calories.restingPerHour(man.copyWith(heightCm: 1.8), today), 80);
      const weightOnly = Profile(units: UnitSystem.metric, weightKg: 60);
      expect(Calories.restingPerHour(weightOnly, today), 60);
    });

    test('nothing without a weight: no estimate from a made up one', () {
      expect(Calories.restingPerHour(null, today), isNull);
      final json = man.toJson()..remove('weight_kg');
      expect(Calories.restingPerHour(Profile.fromJson(json), today), isNull);
    });
  });

  test('session MET averages the exercises; unknown ones count as strength', () {
    expect(Calories.sessionMet(const []), Calories.strengthMet);
    expect(Calories.metOf(null), Calories.strengthMet);
    const stretch = Exercise(id: 's', name: 'S', primaryMuscles: [], category: 'stretching');
    const cardio = Exercise(id: 'c', name: 'C', primaryMuscles: [], category: 'cardio');
    expect(Calories.sessionMet(const [stretch, cardio]), closeTo((2.3 + 7) / 2, 1e-9));
  });
}
