import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/widgets/first_turn.dart';
import 'package:stillset/widgets/workout_visuals.dart';

/// A finger along the ring of the first screen, in degrees from the top.
Future<void> turnFirstRing(WidgetTester tester, double from, double to) async {
  final ring = tester.getRect(find.byType(FirstTurn));
  Offset at(double degrees) {
    final a = degrees * math.pi / 180;
    return ring.center + Offset(math.sin(a), -math.cos(a)) * ProgressRing.radius(ring.size);
  }

  final finger = await tester.startGesture(at(from));
  for (var i = 1; i <= 24; i++) {
    await finger.moveTo(at(from + (to - from) * i / 24));
    await tester.pump();
    if (!tester.any(find.byType(FirstTurn))) break;
  }
  await finger.up();
  await tester.pump();
}

void main() {
  late int done;

  Future<void> open(WidgetTester tester) async {
    done = 0;
    await tester.pumpWidget(MaterialApp(
      home: Center(child: SizedBox(width: 300, child: FirstTurn(label: 'Mostrami', onDone: () => done++))),
    ));
  }

  testWidgets('one whole turn, either way, goes on once', (tester) async {
    for (final way in [360.0, -360.0]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await turnFirstRing(tester, 130, 130 + way);
      await tester.pump(const Duration(seconds: 1));
      expect(done, 1);
    }
  });

  testWidgets('what is lit stays when the finger leaves', (tester) async {
    await open(tester);
    await turnFirstRing(tester, 0, 200);
    await tester.pump(const Duration(seconds: 2));
    expect(done, 0);
    // The same part again adds nothing.
    await turnFirstRing(tester, 0, 200);
    await tester.pump(const Duration(seconds: 2));
    expect(done, 0);
    await turnFirstRing(tester, 0, -165);
    await tester.pump(const Duration(seconds: 1));
    expect(done, 1);
  });

  testWidgets('a tap or a line across the middle is not a turn', (tester) async {
    await open(tester);
    final ring = tester.getRect(find.byType(FirstTurn));
    await tester.tapAt(ring.topCenter + const Offset(0, 20));
    await tester.pump(const Duration(seconds: 2));
    final finger = await tester.startGesture(ring.topCenter + const Offset(0, 20));
    for (var i = 1; i <= 10; i++) {
      await finger.moveBy(const Offset(0, 26));
    }
    await finger.up();
    await tester.pump(const Duration(seconds: 1));
    expect(done, 0);
  });

  testWidgets('is a button for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    tester.semantics.performAction(find.semantics.byLabel('Mostrami'), SemanticsAction.tap);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(done, 1);
    semantics.dispose();
  });
}
