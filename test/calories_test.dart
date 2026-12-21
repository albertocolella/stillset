import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/workout/calories.dart';

void main() {
  test('MET × kg × hours', () {
    expect(Calories.estimate(active: const Duration(hours: 1), weightKg: 80, met: 3.5), 280);
    expect(Calories.estimate(active: const Duration(minutes: 30), weightKg: 60, met: 7), closeTo(210, 1e-9));
  });

  test('session MET averages the exercises; unknown ones count as strength', () {
    expect(Calories.sessionMet(const []), Calories.strengthMet);
    expect(Calories.metOf(null), Calories.strengthMet);
    const stretch = Exercise(id: 's', name: 'S', primaryMuscles: [], category: 'stretching');
    const cardio = Exercise(id: 'c', name: 'C', primaryMuscles: [], category: 'cardio');
    expect(Calories.sessionMet(const [stretch, cardio]), closeTo((2.3 + 7) / 2, 1e-9));
  });
}
