import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/exercise.dart';
import 'package:stillset/models/exercise_tempo.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/theme/stillset_theme.dart';
import 'package:stillset/widgets/body_muscles.dart';
import 'package:stillset/widgets/exercise_drawing.dart';

/// Holds one made-up drawing: the real ones are not in this repository.
class _Bundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == BodyMuscles.asset) {
      const muscles = {
        'front': {'lines': 'M0 0l9 0', 'muscles': {'biceps': 'M0 0l50 0l0 50z', 'forearms': 'M0 0l9 0l0 9z'}},
        'back': {'lines': 'M0 0l9 0', 'muscles': {'triceps': 'M0 0l50 0l0 50z', 'forearms': 'M0 0l9 0l0 9z'}},
      };
      return ByteData.sublistView(utf8.encode(jsonEncode({'female': muscles, 'male': muscles})));
    }
    if (!['Squat', 'Curl', 'Walk', 'Run'].map(ExerciseDrawingData.assetFor).contains(key)) throw FlutterError('Unable to load asset: $key');
    if (key.contains('Walk')) {
      final box = [for (var i = 0; i < 3; i++) 'M${100 + i * 20} 100l80 0l0 120l-80 0l0-120'];
      return ByteData.sublistView(utf8.encode(jsonEncode({'female': box, 'male': box})));
    }
    if (key.contains('Run')) {
      // Round a square, so that the last pose is next to the first.
      final box = [for (final p in ['100 100', '120 100', '120 120', '100 120']) 'M${p}l80 0l0 120l-80 0l0-120'];
      return ByteData.sublistView(utf8.encode(jsonEncode({'female': box, 'male': box, 'loop': true})));
    }
    final json = jsonEncode({
      'female': ['M0 0l10 0', 'M0 0l20 0', 'M0 0l30 0'],
      'male': ['M0 0l110 0', 'M0 0l120 0', 'M0 0l130 0'],
      if (key.contains('Curl')) 'map': ['bl', .75],
      if (key.contains('Curl'))
        'muscles': {
          'female': [for (var i = 0; i < 3; i++) ['M0 0l5 0l0 5z', 'M0 0l7 0l0 7z']],
          'male': [for (var i = 0; i < 3; i++) ['M0 0l5 0l0 5zM10 10l5 0l0 5z', '']],
        },
    });
    return ByteData.sublistView(utf8.encode(json));
  }
}

void main() {
  Future<void> show(
    WidgetTester tester,
    String id, {
    Sex? sex,
    bool still = false,
    bool thumbnail = false,
    bool smooth = false,
    ExerciseTempo tempo = ExerciseTempo.steady,
    Exercise? bodyMap,
  }) async {
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultAssetBundle(
          bundle: _Bundle(),
          child: ExerciseDrawing(
            exerciseId: id,
            sex: sex,
            placeholder: const Text('none'),
            still: thumbnail,
            smooth: smooth,
            tempo: tempo,
            bodyMap: bodyMap,
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  DrawingPose pose(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((p) => p.painter)
      .whereType<DrawingPainter>()
      .single
      .pose;

  double width(WidgetTester tester) => pose(tester).path.getBounds().width;

  test('reads numbers written without separators', () {
    final box = ExerciseDrawingData.parsePath('M10 20l.5.5c0 0 0 0-10.5-5.5').getBounds();
    expect(box, const Rect.fromLTRB(0, 15, 10.5, 20.5));
  });

  testWidgets('goes through the poses and back', (tester) async {
    await show(tester, 'Squat', sex: Sex.female);
    final seen = [width(tester)];
    for (var i = 0; i < 4; i++) {
      await tester.pump(ExerciseTempo.steady.cycle * .25);
      seen.add(width(tester));
    }
    expect(seen, [10, 20, 30, 20, 10]);
  });

  test('every pose is shown, one after the other, whatever their number', () {
    for (final tempo in ExerciseTempo.values) {
      for (final poses in [2, 3, 13, 25]) {
        final there = <int>{for (var i = 0; i <= 1000; i++) ExerciseDrawing.placeAt(i / 2000, poses, tempo).round()};
        expect(there.toList(), [for (var i = 0; i < poses; i++) i]);
        expect(ExerciseDrawing.placeAt(1, poses, tempo), 0);
      }
    }
  });

  testWidgets('a whole turn goes on from the last pose to the first, never back', (tester) async {
    await show(tester, 'Run');
    Offset at() => pose(tester).path.getBounds().topLeft;
    final seen = [at()];
    for (var i = 0; i < 8; i++) {
      await tester.pump(ExerciseTempo.turn * .25);
      seen.add(at());
    }
    const turn = [Offset(100, 100), Offset(120, 100), Offset(120, 120), Offset(100, 120)];
    expect(seen, [...turn, ...turn, turn.first]);
  });

  testWidgets('a whole turn is filled in also between the last pose and the first', (tester) async {
    await show(tester, 'Run', smooth: true, tempo: ExerciseTempo.quick);
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    await tester.pump(ExerciseTempo.turn * .75);
    final tops = <double>[];
    for (var i = 0; i < 12; i++) {
      await tester.pump(ExerciseTempo.turn * .02);
      tops.add(pose(tester).path.getBounds().top);
    }
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i] - tops[i - 1], inInclusiveRange(-4, .5));
    }
    expect(tops.toSet().length, greaterThan(8));
    expect(tops.last, closeTo(100, 2));
  });

  testWidgets('large pictures move between the poses too', (tester) async {
    await show(tester, 'Walk', smooth: true);
    // The way between the poses is worked out in an isolate.
    await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
    final lefts = <double>[];
    for (var i = 0; i < 50; i++) {
      await tester.pump(ExerciseTempo.steady.cycle * .01);
      final box = pose(tester).path.getBounds();
      lefts.add(box.left);
      expect(box.size.width, closeTo(80, 2));
    }
    expect(lefts.toSet().length, greaterThan(20));
    expect(lefts.last, closeTo(140, .1));
    for (var i = 1; i < lefts.length; i++) {
      expect(lefts[i] - lefts[i - 1], inInclusiveRange(-.5, 4));
    }
  });

  testWidgets('male drawings for male, non binary and no profile', (tester) async {
    for (final sex in [Sex.male, Sex.nonBinary, null]) {
      await show(tester, 'Squat', sex: sex, still: true);
      expect(width(tester), 110, reason: '$sex');
    }
  });

  testWidgets('still when animations are off', (tester) async {
    await show(tester, 'Squat', sex: Sex.female, still: true);
    await tester.pump(ExerciseTempo.steady.cycle * .4);
    expect(width(tester), 10);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('shows the muscles at work, also in thumbnails', (tester) async {
    for (final thumbnail in [false, true]) {
      await show(tester, 'Curl', sex: Sex.female, thumbnail: thumbnail);
      expect(pose(tester).primary.getBounds(), const Rect.fromLTRB(0, 0, 5, 5));
      expect(pose(tester).secondary.getBounds(), const Rect.fromLTRB(0, 0, 7, 7));
      expect(find.byType(CustomPaint), paints..path(color: StillsetColors.work.withValues(alpha: .36))..path(color: StillsetColors.work)..path(color: StillsetColors.textPrimary));
    }
    await show(tester, 'Curl', sex: Sex.male);
    expect(pose(tester).primary.getBounds(), const Rect.fromLTRB(0, 0, 15, 15));
    expect(pose(tester).secondary.getBounds(), Rect.zero);
  });

  testWidgets('the body map goes in the free corner, on the side that shows the main muscles', (tester) async {
    BodyPainter map() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<BodyPainter>()
        .single;
    for (final (muscle, front) in [(Muscle.biceps, true), (Muscle.triceps, false)]) {
      await show(tester, 'Curl', bodyMap: Exercise(
        id: 'Curl',
        name: 'Curl',
        primaryMuscles: [muscle],
        secondaryMuscles: const [Muscle.forearms],
      ));
      await tester.pump();
      expect(map().primary, hasLength(1), reason: front ? 'front' : 'back');
      expect(map().secondary, hasLength(1));
      final box = tester.getRect(find.byType(BodyMuscles));
      final all = tester.getRect(find.byType(ExerciseDrawing));
      expect(box.bottomLeft, all.bottomLeft);
      expect(box.width, closeTo(all.shortestSide * .24 * .75, .01));
      await tester.pumpWidget(const SizedBox());
    }
    await show(tester, 'Curl');
    expect(find.byType(BodyMuscles), findsNothing);
  });

  testWidgets('drawings without muscles are only lines', (tester) async {
    await show(tester, 'Squat', sex: Sex.female);
    expect(pose(tester).primary.getBounds(), Rect.zero);
  });

  testWidgets('placeholder without a drawing', (tester) async {
    await show(tester, 'Unknown');
    expect(find.text('none'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('thumbnails stand still at the end of the movement', (tester) async {
    await show(tester, 'Squat', sex: Sex.female, thumbnail: true);
    expect(width(tester), 30);
    await tester.pump(ExerciseTempo.steady.cycle * .4);
    expect(width(tester), 30);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
