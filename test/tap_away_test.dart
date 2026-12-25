import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/main.dart';
import 'package:stillset/widgets/common.dart';

import 'routine_flow_test.dart' show MemoryStore;

void main() {
  testWidgets('a tap away from the name closes the keyboard and lights up the next question', (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    // The part left above the keyboard on a phone.
    tester.view.physicalSize = const Size(1080, 1480);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(StillsetApp(
      profileStore: ProfileStore(SharedPreferencesAsync()),
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
    ));
    await tester.pumpAndSettle();

    final name = find.byKey(const Key('onboarding.name'));
    final gender = find.byKey(const Key('onboarding.halo.gender'));
    for (final away in [
      find.byKey(const Key('onboarding.greeting')),
      // Off while there are questions to answer: no more than a part of the page.
      find.byType(GradientButton),
    ]) {
      await tester.tap(name);
      await tester.enterText(name, 'Ada');
      await tester.pumpAndSettle();
      expect(gender, findsNothing);
      // A tap in the field is not away from it.
      await tester.tap(name);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(away);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(gender, findsOneWidget);
    }
  });
}
