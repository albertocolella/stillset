import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/main.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/screens/exercise_picker_screen.dart';
import 'package:stillset/widgets/common.dart';
import 'package:stillset/widgets/equipment_field.dart';
import 'package:stillset/widgets/profile_fields.dart';
import 'package:stillset/widgets/tap_away.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

void main() {
  testWidgets('a tap away from a field closes the keyboard, on a label and on a button that is off', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final field = TextEditingController();
    final focus = FocusNode();
    addTearDown(field.dispose);
    addTearDown(focus.dispose);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => TapAwayEndsTyping(child: child!),
      home: Scaffold(
        body: ListView(children: [
          NumberField(
            fieldKey: const Key('height'),
            label: 'Altezza',
            suffix: 'cm',
            controller: field,
            focusNode: focus,
            action: TextInputAction.done,
          ),
          const GradientButton(label: 'Avanti', onPressed: null),
        ]),
      ),
    ));
    final height = find.byKey(const Key('height'));
    for (final away in [find.byType(SectionLabel), find.byType(GradientButton)]) {
      await tester.tap(height);
      await tester.enterText(height, '178');
      await tester.pumpAndSettle();
      // A tap in the field is not away from it. Too late for a double tap,
      // which would open the copy menu over the label.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(height);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);

      await tester.tap(away);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
    }
  });

  testWidgets('a control outside the field closes the keyboard and answers to the same tap', (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final store = ProfileStore(SharedPreferencesAsync());
    await store.save(const Profile(name: 'Ada', units: UnitSystem.metric));
    await tester.pumpWidget(StillsetApp(
      profileStore: store,
      loadState: () async => AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('week.newRoutine')));
    await tester.pumpAndSettle();

    final name = find.byKey(const Key('routine.name'));
    Future<void> type() async {
      await tester.tap(name);
      await tester.enterText(name, 'Gambe');
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);
    }

    await tester.tap(find.byKey(const Key('routine.options')));
    await tester.pumpAndSettle();

    // A scroll is not a tap.
    await type();
    await tester.drag(find.byKey(const Key('routine.setRest')), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    final warmUp = find.byKey(const Key('routine.warmUp'));
    await tester.tap(warmUp);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(tester.widget<SwitchListTile>(warmUp).value, isTrue);

    await type();
    await tester.tap(find.descendant(of: find.byKey(const Key('routine.setRest')), matching: find.byIcon(Icons.add_rounded)));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('1:30'), findsNothing);

    await type();
    await tester.scrollUntilVisible(find.byKey(const Key('routine.addExercise')), 100, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routine.addExercise')));
    await tester.pumpAndSettle();
    expect(find.byType(ExercisePickerScreen), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('from one field to another the keyboard stays, and a tag leaves its field ready', (tester) async {
    final other = FocusNode();
    addTearDown(other.dispose);
    await tester.pumpWidget(MaterialApp(
      locale: testLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => TapAwayEndsTyping(child: child!),
      home: Scaffold(
        body: ListView(children: [
          const TextField(key: Key('first')),
          TextField(key: const Key('other'), focusNode: other),
          const EquipmentField(initial: []),
        ]),
      ),
    ));
    await tester.tap(find.byKey(const Key('first')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('other')));
    await tester.pump();
    expect(other.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.byKey(const Key('equipment.text')));
    await tester.pump();
    await tester.tap(find.byType(ActionChip).first);
    await tester.pump();
    expect(find.byType(InputChip), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
  });
}
