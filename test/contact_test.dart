import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stillset/pro/pro.dart';

import 'pro_test.dart' show FakePro, profileWith;

void main() {
  const channel = MethodChannel('app.stillset/contact');
  final row = find.byKey(const Key('profile.contact'));
  Map<Object?, Object?>? sent;

  void phone({required bool hasMailApp}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'device') return 'Android 16, asus AI2302';
      sent = call.arguments as Map<Object?, Object?>;
      return hasMailApp;
    });
  }

  setUp(() {
    sent = null;
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
    PackageInfo.setMockInitialValues(
        appName: 'Stillset', packageName: 'app.stillset', version: '1.0.0', buildNumber: '2001', buildSignature: '');
  });

  Future<void> tapRow(WidgetTester tester, Pro pro) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(profileWith(pro, contactAddress: 'ciao@example.com'));
    await tester.scrollUntilVisible(find.byKey(const Key('profile.version')), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(row);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('without an address there is no row', (tester) async {
    await tester.pumpWidget(profileWith(FakePro()));
    await tester.scrollUntilVisible(find.byKey(const Key('profile.version')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('profile.credits')), findsOneWidget);
    expect(row, findsNothing);
  });

  testWidgets('the message carries version, phone and the order number', (tester) async {
    phone(hasMailApp: true);
    await tapRow(tester, FakePro(unlocked: true, orderId: 'GPA.1234-5678-9012-34567'));
    expect(sent!['to'], 'ciao@example.com');
    expect(sent!['body'],
        '\n\n--\nVersione 1.0.0 (2001) · Pro: ordine GPA.1234-5678-9012-34567 · Android 16, asus AI2302');

    await tapRow(tester, FakePro(unlocked: true));
    expect(sent!['body'], contains("Pro: sì, senza numero d'ordine"));
    await tapRow(tester, FakePro());
    expect(sent!['body'], contains('Pro: no'));
  });

  testWidgets('a build without Pro does not mention it in the message', (tester) async {
    phone(hasMailApp: true);
    await tapRow(tester, NoPro());
    expect(sent!['body'], '\n\n--\nVersione 1.0.0 (2001) · Android 16, asus AI2302');
  });

  testWidgets('without a mail app the address is shown', (tester) async {
    phone(hasMailApp: false);
    await tapRow(tester, FakePro());
    expect(find.text('Nessuna app di posta trovata. Scrivi a ciao@example.com'), findsOneWidget);
  });
}
