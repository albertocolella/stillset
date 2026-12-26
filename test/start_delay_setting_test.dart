import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/pro/pro.dart';

import 'pro_test.dart' show profileWith;

void main() {
  testWidgets('Profilo sets one start delay for the whole app, from 0 to 10 s', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(profileWith(NoPro()));
    await tester.pump();
    final row = find.byKey(const Key('prefs.startDelay'));
    await tester.scrollUntilVisible(row, 100, scrollable: find.byType(Scrollable).first);
    Finder button(IconData icon) => find.descendant(of: row, matching: find.widgetWithIcon(IconButton, icon));
    Finder value(String text) => find.descendant(of: row, matching: find.text(text));
    final state = AppScope.of(tester.element(row));

    expect(value('5 s'), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await tester.tap(button(Icons.add_rounded), warnIfMissed: false);
      await tester.pump();
    }
    expect(value('10 s'), findsOneWidget);
    expect(state.workoutPrefs.startDelay, const Duration(seconds: 10));
    for (var i = 0; i < 12; i++) {
      await tester.tap(button(Icons.remove_rounded), warnIfMissed: false);
      await tester.pump();
    }
    expect(value('0 s'), findsOneWidget);
    expect(state.workoutPrefs.startDelay, Duration.zero);

    await tester.tap(find.descendant(of: row, matching: find.byIcon(Icons.info_outline_rounded)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vale per tutte le routine'), findsOneWidget);
  });
}
