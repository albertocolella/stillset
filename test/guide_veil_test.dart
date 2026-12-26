import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/widgets/first_run_guide.dart';
import 'package:stillset/widgets/guide_veil.dart';
import 'package:stillset/widgets/launch_ring.dart';

void main() {
  final lit = ValueNotifier(0);
  setUp(() => lit.value = 0);

  Widget screen(String name, {Widget? extra}) => ValueListenableBuilder(
        valueListenable: lit,
        builder: (context, on, _) => GuideVeil(
          active: true,
          child: Scaffold(
            body: ListView(
              children: [
                for (var i = 0; i < 2; i++)
                  PulsingHalo(lit: on == i, haloKey: Key('halo$i'), child: SizedBox(height: 80, child: Text('$name$i'))),
                ?extra,
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      );

  Future<void> pumpApp(WidgetTester tester, {bool still = false, Widget? extra, Widget Function(Widget)? around}) =>
      tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: around?.call(child!) ?? child!,
        ),
        home: screen('a', extra: extra),
      ));

  double shade(WidgetTester tester, String text) => GuideVeil.fallOf(tester.element(find.text(text))).value;

  /// The halos never stop: frames for [ms], and no settling.
  Future<void> wait(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('a screen is in full light for a second, then the shade falls and stays', (tester) async {
    await pumpApp(tester);
    await wait(tester, 960);
    expect(shade(tester, 'a0'), 0);
    await wait(tester, 300);
    expect(shade(tester, 'a0'), inExclusiveRange(0, 1));
    await wait(tester, 400);
    expect(shade(tester, 'a0'), 1);

    // The light moves on without all coming back.
    lit.value = 1;
    for (var t = 0; t < 500; t += 20) {
      await wait(tester, 20);
      expect(shade(tester, 'a0'), 1);
    }
    // Nor does a finger take the shade away.
    await tester.tap(find.text('a0'));
    await wait(tester, 100);
    expect(shade(tester, 'a0'), 1);
  });

  testWidgets('without animations it waits as long, then the shade is there at once', (tester) async {
    await pumpApp(tester, still: true);
    await wait(tester, 960);
    expect(shade(tester, 'a0'), 0);
    await wait(tester, 100);
    expect(shade(tester, 'a0'), 1);
  });

  testWidgets('it waits for a finger, a scroll and the typing to end', (tester) async {
    await pumpApp(tester, extra: const TextField());
    await wait(tester, 500);
    final finger = await tester.startGesture(tester.getCenter(find.text('a1')));
    await wait(tester, 2000);
    expect(shade(tester, 'a0'), 0);
    await finger.moveBy(const Offset(0, -40));
    await finger.up();
    await wait(tester, 800);
    expect(shade(tester, 'a0'), 0);

    await tester.showKeyboard(find.byType(TextField));
    await wait(tester, 2000);
    expect(shade(tester, 'a0'), 0);
    FocusManager.instance.primaryFocus!.unfocus();
    await wait(tester, 800);
    expect(shade(tester, 'a0'), 0);
    await wait(tester, 900);
    expect(shade(tester, 'a0'), 1);
  });

  testWidgets('each screen arrives in full light, also when it comes back; a dialog changes nothing', (tester) async {
    await pumpApp(tester);
    await wait(tester, 1700);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.push(DialogRoute<void>(context: navigator.context, builder: (_) => const Text('dialog')));
    await wait(tester, 1000);
    navigator.pop();
    await wait(tester, 500);
    expect(shade(tester, 'a0'), 1);

    navigator.push(MaterialPageRoute<void>(builder: (_) => screen('b')));
    await wait(tester, 1000);
    expect(shade(tester, 'b0'), 0);
    await wait(tester, 1200);
    expect(shade(tester, 'b0'), 1);
    navigator.pop();
    await wait(tester, 1000);
    expect(shade(tester, 'a0'), 0);
    await wait(tester, 1200);
    expect(shade(tester, 'a0'), 1);
  });

  testWidgets('it waits for what moves by itself, and for the launch screen to go', (tester) async {
    await pumpApp(tester);
    for (var t = 0; t < 1900; t += 20) {
      const GuideMotion().dispatch(tester.element(find.text('a0')));
      await wait(tester, 20);
      expect(shade(tester, 'a0'), 0);
    }
    await wait(tester, 1000);
    expect(shade(tester, 'a0'), 1);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, around: (child) => LaunchRing(ready: true, child: child));
    // The ring takes about two seconds.
    await wait(tester, 2700);
    expect(shade(tester, 'a0'), 0);
    await wait(tester, 1200);
    expect(shade(tester, 'a0'), 1);
  });
}
