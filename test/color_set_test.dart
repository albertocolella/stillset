import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/data/local_store.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/main.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/models/week_plan.dart';
import 'package:stillset/pro/pro.dart';
import 'package:stillset/theme/color_set.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/workout/rest_alerts.dart';
import 'package:stillset/workout/session_log.dart';

import 'pro_test.dart' show FakePro;
import 'routine_flow_test.dart' show MemoryStore;
import 'week_helpers.dart';

/// How many pixels of what is on screen have exactly [color].
Future<int> pixels(WidgetTester tester, Color color) async {
  final view = tester.binding.renderViews.first;
  final bytes = (await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(view.paintBounds);
    return (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint32List();
  }))!;
  final argb = color.toARGB32();
  // RGBA in memory, read as a little-endian number.
  final wanted = 0xFF000000 | (argb & 0xFF) << 16 | (argb & 0xFF00) | (argb >> 16 & 0xFF);
  return bytes.where((p) => p == wanted).length;
}

void main() {
  const profile = Profile(name: 'Ada', units: UnitSystem.metric);
  final routine = Routine(id: 'r', name: 'Gambe', exercises: [
    RoutineExercise(exerciseId: 'x', name: 'Squat', kind: ExerciseKind.reps, sets: [PlannedSet.reps(10)]),
  ]);

  tearDown(() => StillsetColors.set = ColorSet.blue);

  test('the choice is in the profile, so also in its file and in the exported data', () {
    expect(profile.toJson().containsKey('colors'), isFalse);
    final pink = profile.copyWith(colors: ColorSet.pink);
    expect(Profile.fromJson(pink.toJson()), pink);
    expect(Profile.fromJson({...pink.toJson(), 'colors': 'from a newer version'}).colors, ColorSet.blue);
    expect(Profile.fromJson({...pink.toJson(), 'colors': 'mint'}).colors, ColorSet.blue, reason: 'a set that is no longer there');
  });

  test('every set is easy to read on the ground, and dark text on its buttons', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
    }

    for (final set in ColorSet.values) {
      final ground = set.ground;
      for (final c in [set.accent, set.rest[1], set.amber, set.danger, ground.textSoft, ground.textSecondary, ground.textTertiary]) {
        expect(contrast(c, ground.surface), greaterThan(4.5), reason: '${set.name} $c');
      }
      for (final c in [...set.button, set.accent, set.rest[1]]) {
        expect(contrast(c, ground.background), greaterThan(4.5), reason: '${set.name} button $c');
      }
    }
  });

  testWidgets('choosing a set changes the open screens at once, and the next launch keeps it; most need Pro', (tester) async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    // All of Profilo at once, down to the name at the bottom, which only the
    // redraw reaches.
    tester.view.physicalSize = const Size(400, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = ProfileStore(SharedPreferencesAsync());
    await store.save(profile);
    final day = DateTime.now();
    Future<void> launch(Pro pro) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(StillsetApp(
        key: UniqueKey(),
        profileStore: store,
        pro: pro,
        loadState: () async => AppState(
          catalog: ExerciseCatalog(const []),
          store: MemoryStore(),
          data: StoredData(
            routines: [routine],
            weekPlan: WeekPlan().setWeekday(day.weekday, const DayPlan(routineIds: ['r'])),
            lastRecapWeek: DateTime(day.year, day.month, day.day - day.weekday - 6),
            sessions: [
              SessionLog(
                id: 's',
                routineIds: const ['r'],
                title: 'Gambe',
                startedAt: day.subtract(const Duration(days: 7)),
                endedAt: day.subtract(const Duration(days: 7)),
                activeTime: const Duration(minutes: 30),
                sets: const [PerformedSet(exerciseId: 'x', name: 'Squat', setIndex: 0, reps: 10)],
                plannedExercises: 1,
              ),
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    Future<void> everyTab(ColorSet shown, ColorSet gone) async {
      for (final tab in [3, 2, 1, 0]) {
        await tester.tap(homeTab(tab));
        await tester.pumpAndSettle();
        expect(await pixels(tester, shown.accent), greaterThan(0), reason: 'tab $tab');
        for (final c in [gone.accent, gone.ground.background, gone.ground.surface, gone.ground.border]) {
          expect(await pixels(tester, c), 0, reason: 'tab $tab, $c');
        }
        expect(await pixels(tester, shown.ground.background), greaterThan(0), reason: 'tab $tab');
      }
    }

    Future<void> openProfile() async {
      await tester.tap(homeTab(3));
      await tester.pumpAndSettle();
    }

    final row = find.byKey(const Key('profile.colors'));
    Finder tile(ColorSet set) => find.byKey(Key('colors.${set.name}'));
    Future<void> tap(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    List<ColorSet> offered() => [for (final set in ColorSet.values) if (tile(set).evaluate().isNotEmpty) set];

    // Without Pro there are two sets, and nothing tells of the others.
    await launch(NoPro());
    await everyTab(ColorSet.blue, ColorSet.pink);
    await openProfile();
    await tap(row);
    expect(offered(), [ColorSet.blue, ColorSet.pink]);
    await tap(tile(ColorSet.pink));
    expect(row, findsOneWidget, reason: 'still on Profilo');
    expect(await pixels(tester, ColorSet.blue.accent), 0);
    expect(notificationColor, ColorSet.pink.accent);
    await everyTab(ColorSet.pink, ColorSet.blue);

    // The same where Pro can be bought, until it is.
    final pro = FakePro();
    await launch(pro);
    await everyTab(ColorSet.pink, ColorSet.blue);
    await openProfile();
    await tap(row);
    expect(offered(), [ColorSet.blue, ColorSet.pink]);
    await tap(tile(ColorSet.pink));
    await pro.buy();
    await tester.pumpAndSettle();
    await tap(row);
    expect(offered(), ColorSet.values);
    await tap(tile(ColorSet.violet));
    await everyTab(ColorSet.violet, ColorSet.pink);

    // Without Pro the app goes back to blue, but keeps the choice.
    await launch(NoPro());
    await everyTab(ColorSet.blue, ColorSet.violet);
    expect((await store.load())!.colors, ColorSet.violet);

    // It comes back with Pro, at once.
    final again = FakePro();
    await launch(again);
    await openProfile();
    expect(await pixels(tester, ColorSet.violet.accent), 0);
    await again.buy();
    await tester.pumpAndSettle();
    await everyTab(ColorSet.violet, ColorSet.blue);
  });

  testWidgets('an alert has a ground of its own and the page behind it goes dark', (tester) async {
    addTearDown(() => StillsetColors.set = ColorSet.blue);
    for (final set in ColorSet.values) {
      StillsetColors.set = set;
      await tester.pumpWidget(MaterialApp(theme: buildStillsetTheme(), home: const Scaffold()));
      await tester.pumpAndSettle();
      showDialog<void>(
        context: tester.element(find.byType(Scaffold)),
        builder: (_) => const AlertDialog(title: Text('?')),
      );
      await tester.pumpAndSettle();
      final box = tester.widget<Material>(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(Material)).first,
      );
      expect(box.color, set.ground.surface);
      expect((box.shape! as RoundedRectangleBorder).side.color, set.ground.border);
      expect(tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color!.a, greaterThan(.8));
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await tester.pumpAndSettle();
    }
  });
}
