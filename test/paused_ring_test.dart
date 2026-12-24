import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillset/widgets/workout_visuals.dart';

void main() {
  Widget ring({required bool paused, bool still = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Center(
          child: ProgressRing(progress: 0.5, colors: RingColors.rest, paused: paused, child: const SizedBox()),
        ),
      );

  testWidgets('the ring breathes only while paused, and not with animations off', (tester) async {
    await tester.pumpWidget(ring(paused: false));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(ring(paused: true));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(ring(paused: false));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(ring(paused: true, still: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
