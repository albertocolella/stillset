import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/workout/workout_engine.dart';

void main() {
  test('the time buttons follow the time planned for the set', () {
    Duration step(int seconds) => timeStepFor(Duration(seconds: seconds));
    expect(step(30), const Duration(seconds: 15));
    expect(step(59), const Duration(seconds: 15));
    expect(step(60), const Duration(seconds: 30));
    expect(step(4 * 60), const Duration(seconds: 30));
    expect(step(5 * 60), const Duration(minutes: 1));
    expect(step(10 * 60), const Duration(minutes: 1));
    expect(step(30 * 60), const Duration(minutes: 5));
    expect(step(100 * 60), const Duration(minutes: 5));
  });
}
