import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/workout/workout_engine.dart';

void main() {
  test('taking time away, the steps get smaller with it', () {
    var time = const Duration(minutes: 30);
    final seen = <String>[];
    while (time > Duration.zero) {
      time -= timeStepFor(time);
      seen.add('${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}');
    }
    expect(seen.join(' '),
        '25:00 20:00 15:00 10:00 9:00 8:00 7:00 6:00 5:00 4:00 3:00 2:30 2:00 1:30 1:00 0:30 0:15 0:00');
  });
}
