import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/widgets/home_tabs.dart';
import 'package:stillset/widgets/week_ring.dart';

/// Where [weekday], from 1, is on the ring of Settimana.
Offset dayOnRing(WidgetTester tester, num weekday) {
  final ring = tester.getRect(find.byType(WeekRing));
  final angle = (weekday - .5) * WeekRing.day;
  return ring.center + Offset(math.sin(angle), -math.cos(angle)) * ring.width * .43;
}

/// Taps [weekday] on the ring of Settimana.
Future<void> pickDay(WidgetTester tester, int weekday) async {
  await tester.tapAt(dayOnRing(tester, weekday));
  await tester.pumpAndSettle();
}

/// The tab at [index] in the capsule at the top, in any language.
Finder homeTab(int index) => find.descendant(of: find.byType(HomeTabs), matching: find.byType(InkWell)).at(index);
