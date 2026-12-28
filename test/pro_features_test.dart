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
import 'package:stillset/pro/pro_features.dart';

import 'history_stats_test.dart' show session;
import 'pro_test.dart' show FakePro;
import 'routine_flow_test.dart' show MemoryStore;
import 'week_helpers.dart';

class FakeFeatures implements ProFeatures, ProCharts {
  AppDataAccess? data;

  @override
  void start(AppDataAccess data) => this.data = data;

  @override
  Widget progress(BuildContext context) => Scaffold(
        body: Text('${data!.sessions.length} · ${data!.units.name} · '
            '${data!.exerciseName(context, 'Squat', 'Saved name')} · ${data!.exerciseMuscles(context, 'Squat')}'),
      );

  @override
  List<Widget> dataTiles(BuildContext context) => [
        TextButton(onPressed: () => data!.openPro(context), child: const Text('extra row')),
      ];
}

const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 6000);
    view.devicePixelRatio = 3;
  });

  Future<(FakeFeatures, FakePro, AppState)> pumpApp(WidgetTester tester, {Profile? saved = profile}) async {
    final store = ProfileStore(SharedPreferencesAsync());
    if (saved != null) await store.save(saved);
    final state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
    final features = FakeFeatures();
    final pro = FakePro();
    await tester.pumpWidget(StillsetApp(
      profileStore: store,
      loadState: () async => state,
      pro: pro,
      features: features,
    ));
    await tester.pumpAndSettle();
    return (features, pro, state);
  }

  testWidgets('plugged-in features get a row in Profilo and can open Pro', (tester) async {
    await pumpApp(tester);
    await tester.tap(homeTab(3));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('extra row'), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('extra row'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('extra row'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pro.buy')), findsOneWidget);
  });

  testWidgets('features hear about data, profile and Pro, and can export and restore', (tester) async {
    final (features, pro, state) = await pumpApp(tester);
    final data = features.data!;
    var heard = 0;
    data.addListener(() => heard++);
    expect(data.hasProfile, isTrue);
    expect(data.proUnlocked, isFalse);

    await pro.buy();
    expect(data.proUnlocked, isTrue);
    expect(heard, 1);

    await state.saveRoutine(Routine(id: 'a', name: 'Gambe', exercises: const []));
    expect(heard, 2);
    expect(data.routineCount, 1);
    final copy = data.export(DateTime(2026, 12, 22));

    await state.deleteRoutine('a');
    expect(data.routineCount, 0);
    await data.restore(data.read(copy));
    await tester.pumpAndSettle();
    expect(state.routines.single.name, 'Gambe');
    expect(state.profile!.name, 'Alberto');
    expect(() => data.read(copy.sublist(1)), throwsFormatException);
  });

  testWidgets('Progressi in Storico sells Pro, then opens the charts', (tester) async {
    final (_, pro, state) = await pumpApp(tester);
    await tester.tap(homeTab(2));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history.progress')), findsNothing, reason: 'nothing to draw yet');

    await state.saveSession(session(DateTime(2026, 12, 8, 18)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history.progress')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pro.buy')), findsOneWidget);
    await pro.buy();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('history.progress')));
    await tester.pumpAndSettle();
    expect(find.text('1 · metric · Saved name · '), findsOneWidget);
  });

  testWidgets('on first launch there is no profile until the questions are answered', (tester) async {
    // The questions' halo pulses forever: hold it still so the app can settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (features, _, _) = await pumpApp(tester, saved: null);
    expect(features.data!.hasProfile, isFalse);
  });
}
