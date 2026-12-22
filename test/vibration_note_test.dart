import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/workout/beeper.dart';

import 'pro_test.dart' show profileWith;

void main() {
  final note = find.byKey(const Key('prefs.vibration.off'));

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  testWidgets('a warning shows while the phone has vibration turned off', (tester) async {
    var on = false;
    AudioBeeper.vibrationEnabled = () async => on;
    addTearDown(() => AudioBeeper.vibrationEnabled = () async => null);
    await tester.pumpWidget(profileWith(NoPro()));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const Key('prefs.vibration')), 100, scrollable: find.byType(Scrollable).first);
    expect(note, findsOneWidget);
    expect(find.textContaining('nessuna app può vibrare'), findsOneWidget);

    // Back from the phone's settings with vibration on: the warning goes.
    on = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(note, findsNothing);
  });

  testWidgets('no warning when the phone does not say', (tester) async {
    AudioBeeper.vibrationEnabled = () async => null;
    await tester.pumpWidget(profileWith(NoPro()));
    await tester.pump();
    expect(note, findsNothing);
  });
}
