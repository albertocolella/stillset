import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/data/app_state.dart';
import 'package:stillset/data/exercise_catalog.dart';
import 'package:stillset/l10n/app_localizations.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/models/routine.dart';
import 'package:stillset/screens/player_screen.dart';
import 'package:stillset/widgets/turn_ring.dart';
import 'package:stillset/widgets/workout_visuals.dart';
import 'package:stillset/workout/rest_alerts.dart';

import 'routine_flow_test.dart' show MemoryStore;
import 'test_locale.dart';

/// Where the ring is at [angle], clockwise from the top.
Offset onRing(WidgetTester tester, double angle) {
  final box = tester.getRect(find.byType(TurnRing));
  return box.center + Offset(math.sin(angle), -math.cos(angle)) * ProgressRing.radius(box.size);
}

/// Turns the ring with a finger by [notches], twelve in a turn; back (less
/// than zero) is more time. [held] runs before the finger goes up.
Future<void> turnRing(WidgetTester tester, double notches, {Future<void> Function()? held}) async {
  const start = 1.0;
  final finger = await tester.startGesture(onRing(tester, start));
  final moves = (notches.abs() * 3).ceil();
  for (var i = 1; i <= moves; i++) {
    await finger.moveTo(onRing(tester, start + notches * math.pi / 6 * i / moves));
  }
  await tester.pump();
  if (held != null) await held();
  await finger.up();
  await tester.pump();
}

void main() {
  test('a notch is worth more when there is more time', () {
    const s = Duration(seconds: 1);
    expect([10, 239, 240, 899, 900].map((n) => TurnRing.notchFor(s * n).inSeconds), [5, 5, 60, 60, 300]);
    int turned(int from, int notches) => TurnRing.turned(s * from, notches, TurnRing.notchFor(s * from)).inSeconds;
    expect(turned(38, 1), 45, reason: 'on a round time');
    expect(turned(38, 0), 38);
    expect(turned(10, 16), 90, reason: 'from 10 s to 1:30 in little more than a turn');
    expect(turned(30, -20), 5, reason: 'never to nothing: the step does not end by itself');
    expect(turned(3, -1), 3, reason: 'less time never gives more');
    expect(turned(3 * 3600, 40), 4 * 3600);
  });

  group('in the workout', () {
    late DateTime now;
    late AppState state;
    final time = find.byKey(const Key('player.time'));
    String left(WidgetTester tester) => tester.widget<Text>(time).data!;

    Future<void> wait(WidgetTester tester, int seconds) async {
      now = now.add(Duration(seconds: seconds));
      await tester.pump(const Duration(milliseconds: 250));
    }

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      now = DateTime(2026, 12, 28, 9);
      state = AppState(catalog: ExerciseCatalog(const []), store: MemoryStore());
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          locale: testLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlayerScreen(
            routines: [
              Routine(id: 'r', name: 'Core', readyCountdown: Duration.zero, exercises: [
                RoutineExercise(
                  exerciseId: 'Plank',
                  name: 'Plank',
                  kind: ExerciseKind.time,
                  sets: const [PlannedSet.timed(Duration(seconds: 40)), PlannedSet.timed(Duration(seconds: 40))],
                  restBetweenSets: const Duration(seconds: 10),
                ),
              ]),
            ],
            units: UnitSystem.metric,
            alerts: const SilentRestAlerts(),
            clock: () => now,
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 250));
    }

    testWidgets('back is more time, on is less, and the time stands still meanwhile', (tester) async {
      await open(tester);
      await wait(tester, 10);
      expect(left(tester), '0:30');
      await turnRing(tester, -3, held: () async {
        expect(left(tester), '0:45');
        expect(tester.widget<Text>(find.byKey(const Key('player.turned'))).data, '+15 s');
        await wait(tester, 20);
        expect(left(tester), '0:45');
        expect(find.text('IN PAUSA'), findsNothing);
      });
      expect(find.byKey(const Key('player.turned')), findsNothing);
      expect(find.text('di 0:55'), findsOneWidget);
      await wait(tester, 5);
      expect(left(tester), '0:40');
      await turnRing(tester, 4);
      expect(left(tester), '0:20');
      // The set is saved with the time that was really done.
      await wait(tester, 20);
      expect(find.text('RECUPERO'), findsOneWidget);
      // A short rest made much longer, over more than a turn.
      await turnRing(tester, -16);
      expect(left(tester), '1:30');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a touch changes nothing, nor does one on the number', (tester) async {
      await open(tester);
      await wait(tester, 10);
      await turnRing(tester, .2);
      expect(left(tester), '0:30');
      await tester.drag(time, const Offset(60, 40));
      await tester.pump();
      expect(left(tester), '0:30');
      await wait(tester, 1);
      expect(left(tester), '0:29');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('while paused too, and the pause stays', (tester) async {
      await open(tester);
      await wait(tester, 10);
      await tester.tap(find.byKey(const Key('player.main')));
      await tester.pump();
      await turnRing(tester, -2);
      expect(left(tester), '0:40');
      expect(find.text('IN PAUSA'), findsOneWidget);
      await wait(tester, 30);
      expect(left(tester), '0:40');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the next step while a finger is on the ring runs', (tester) async {
      await open(tester);
      await wait(tester, 10);
      await turnRing(tester, -2, held: () async {
        await tester.tap(find.byKey(const Key('player.next')));
        await tester.pump();
        expect(find.text('RECUPERO'), findsOneWidget);
        await wait(tester, 4);
      });
      expect(left(tester), '0:06');
      expect(find.text('IN PAUSA'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('leaving the app with a finger on the ring does not stop the time', (tester) async {
      await open(tester);
      await wait(tester, 10);
      await turnRing(tester, -2, held: () async {
        for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        now = now.add(const Duration(seconds: 10));
        for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await tester.pump();
      });
      expect(left(tester), '0:30');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a screen reader changes it like any slider', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await wait(tester, 10);
      final node = tester.getSemantics(find.byType(TurnRing));
      expect(node.label, contains('tempo che manca'));
      expect((node.value, node.increasedValue, node.decreasedValue), ('0:30', '0:35', '0:25'));
      tester.semantics.performAction(find.semantics.byValue('0:30'), SemanticsAction.increase);
      await tester.pump();
      expect(left(tester), '0:35');
      await wait(tester, 5);
      expect(left(tester), '0:30');
      handle.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  });
}
