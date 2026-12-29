import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/main.dart';
import 'package:stillset/screens/import_screen.dart';

import 'import_test.dart' show bytes, hevyCsv;
import 'pro_features_test.dart' show profile;
import 'routine_flow_test.dart' show MemoryStore;

void main() {
  Uint8List? incoming;

  Future<AppState> pumpApp(WidgetTester tester, {bool withProfile = true}) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = ProfileStore(SharedPreferencesAsync());
    if (withProfile) await store.save(profile);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    await tester.pumpWidget(StillsetApp(
      profileStore: store,
      loadState: () async => state,
      incomingFile: () async {
        final file = incoming;
        incoming = null;
        return file;
      },
    ));
    // Not pumpAndSettle: the ring keeps pulsing.
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    return state;
  }

  testWidgets('a file shared by another app opens the import, and waits for the yes', (tester) async {
    incoming = bytes(hevyCsv);
    final state = await pumpApp(tester);
    expect(find.byType(ImportScreen), findsOneWidget);
    expect(state.sessions, isEmpty);
    await tester.tap(find.byKey(const Key('import.confirm')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ImportScreen), findsNothing);
    expect(state.sessions, hasLength(1));
  });

  testWidgets('also when the app was already open; only once', (tester) async {
    await pumpApp(tester);
    expect(find.byType(ImportScreen), findsNothing);
    void comeBack() {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    incoming = bytes(hevyCsv);
    comeBack();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ImportScreen), findsOneWidget);
    comeBack();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ImportScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('during the first launch the file waits', (tester) async {
    incoming = bytes(hevyCsv);
    await pumpApp(tester, withProfile: false);
    expect(find.byType(ImportScreen), findsNothing);
    expect(incoming, isNotNull);
  });
}
