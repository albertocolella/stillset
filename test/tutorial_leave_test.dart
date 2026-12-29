import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/main.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/alerts_intro_screen.dart';
import 'package:stillset/screens/onboarding_screen.dart';
import 'package:stillset/workout/alert_permissions.dart';

import 'alert_permissions_test.dart' show FakePermissions;
import 'first_turn_test.dart' show turnFirstRing;
import 'routine_flow_test.dart' show MemoryStore;

/// Android's back during the tutorial.
void main() {
  final stay = find.byKey(const Key('tutorial.stay'));
  final leave = find.byKey(const Key('tutorial.leave'));
  final newRoutine = find.byKey(const Key('week.newRoutine'));
  final start = find.byKey(const Key('tutorial.start'));

  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  late AppState state;

  Future<ProfileStore> open(WidgetTester tester, {FakePermissions? permissions}) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.platformDispatcher.localesTestValue = const [Locale('it')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final store = ProfileStore(SharedPreferencesAsync());
    await tester.pumpWidget(StillsetApp(
      profileStore: store,
      loadState: () async => state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore()),
      alertPermissions: permissions ?? FakePermissions({}),
    ));
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  /// Goes once around the ring of the first screen.
  Future<void> begin(WidgetTester tester) async {
    await turnFirstRing(tester, 0, 360);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  /// Whether Android closes the app on a back from the first page.
  bool closesApp(WidgetTester tester) {
    final home = tester.widget<PopScope>(find.byWidgetPredicate((w) => w is PopScope, skipOffstage: false).first);
    return home.canPop;
  }

  OnboardingScreen questions(WidgetTester tester) => tester.widget(find.byType(OnboardingScreen));

  /// "Uomo" is at four o'clock on the ring, "kg · cm" at the top.
  Future<void> choose(WidgetTester tester, String answer) async {
    final ring = tester.getRect(find.byKey(const Key('ring.choice')));
    final to = answer == 'Uomo' ? const Offset(.87, .5) : const Offset(0, -1);
    await tester.tapAt(ring.center + to * ring.width * .45);
    await tester.pumpAndSettle();
    expect(find.text(answer), findsOneWidget);
  }

  /// The questions about the person, up to the first routine.
  Future<void> aboutMe(WidgetTester tester) async {
    for (final answer in ['Uomo', 'kg · cm']) {
      await choose(tester, answer);
      await tap(tester, find.byKey(const Key('onboarding.next')));
    }
    for (var i = 0; i < 3; i++) {
      final ring = tester.getRect(find.byKey(const Key('ring.number')));
      await tester.tapAt(ring.centerRight - Offset(ring.width * .08, 0));
      await tester.pumpAndSettle();
      await tap(tester, find.byKey(const Key('onboarding.next')));
    }
  }

  const answers = (
    profile: Profile(units: UnitSystem.metric),
    routine: null,
    days: <int>{},
  );

  testWidgets('in the questions about the person back goes a step back, and does not ask', (tester) async {
    await open(tester);
    await begin(tester);
    expect(closesApp(tester), isFalse);
    await choose(tester, 'Uomo');
    await tap(tester, find.byKey(const Key('onboarding.next')));
    expect(find.text('Chilogrammi o libbre?'), findsOneWidget);

    await back(tester);
    expect(leave, findsNothing);
    expect(find.text('Il tuo genere'), findsOneWidget);
    await back(tester);
    expect(leave, findsNothing);
    expect(start, findsOneWidget);
  });

  testWidgets('the arrow at the top goes back without asking', (tester) async {
    await open(tester);
    await begin(tester);
    await tap(tester, find.byKey(const Key('onboarding.back')));
    expect(leave, findsNothing);
    expect(start, findsOneWidget);
  });

  testWidgets('from the first screen back closes the app, without asking', (tester) async {
    await open(tester);
    expect(closesApp(tester), isTrue);
    await back(tester);
    expect(leave, findsNothing);
    await begin(tester);
    expect(questions(tester).withRoutine, isTrue);
  });

  testWidgets('left while making the routine, it goes on to Settimana with what was said', (tester) async {
    final store = await open(tester);
    await begin(tester);
    await aboutMe(tester);
    expect(find.text('Crea la tua prima routine'), findsOneWidget);
    await back(tester);
    expect(leave, findsOneWidget);
    await back(tester);
    expect(leave, findsNothing, reason: 'back closes the question, and stays');
    await back(tester);
    await tap(tester, stay);
    expect(find.text('Crea la tua prima routine'), findsOneWidget);
    await back(tester);
    await tap(tester, leave);
    expect(newRoutine, findsOneWidget);
    expect(state.routines, isEmpty);
    expect((await store.load())!.sex, Sex.male);
    expect(closesApp(tester), isTrue);
  });

  testWidgets('back closes what is open over a question', (tester) async {
    await open(tester);
    await begin(tester);
    for (final answer in ['Uomo', 'kg · cm']) {
      await choose(tester, answer);
      await tap(tester, find.byKey(const Key('onboarding.next')));
    }
    final ring = tester.getRect(find.byKey(const Key('ring.number')));
    await tester.tapAt(ring.centerRight - Offset(ring.width * .08, 0));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('ring.value')));
    await back(tester);
    expect(find.byKey(const Key('number.typed')), findsNothing);
    expect(leave, findsNothing);
    expect(find.byKey(const Key('ring.value')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the first routine is on its days in Settimana', (tester) async {
    await open(tester);
    await begin(tester);
    questions(tester).onDone((
      profile: answers.profile,
      routine: Routine(id: 'r', name: 'Gambe', exercises: const []),
      days: {1, 5},
    ));
    await tester.pumpAndSettle();
    expect(state.routines.single.name, 'Gambe');
    expect([for (var d = 1; d <= 7; d++) if (!state.weekPlan.forWeekday(d).isRest) d], [1, 5]);
    expect(find.byKey(const Key('week.edit')), findsOneWidget);
    expect(closesApp(tester), isTrue);
  });

  testWidgets('the alerts come last and can be skipped', (tester) async {
    final permissions = FakePermissions(AlertPermission.values.toSet());
    final store = await open(tester, permissions: permissions);
    await begin(tester);
    questions(tester).onDone(answers);
    await tester.pumpAndSettle();
    expect(find.byType(AlertsIntroScreen), findsOneWidget);
    expect(await store.load(), isNotNull, reason: 'the answers are safe already');
    expect(closesApp(tester), isTrue);

    await tap(tester, find.byKey(const Key('alerts.skip')));
    expect(newRoutine, findsOneWidget);
    expect(permissions.calls, isEmpty);
    expect(await AlertPermissions.asked(), isFalse, reason: 'a workout may ask once more');
  });

  testWidgets('"Attiva" asks Android for both, and a workout asks no more', (tester) async {
    final permissions = FakePermissions(AlertPermission.values.toSet());
    await open(tester, permissions: permissions);
    await begin(tester);
    questions(tester).onDone(answers);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('alerts.allow')));
    expect(permissions.calls, ['ask', 'settings exactAlarms']);
    expect(newRoutine, findsOneWidget);
    expect(await AlertPermissions.asked(), isTrue);
  });
}
