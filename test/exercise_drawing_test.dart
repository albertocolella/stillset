import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/exercise.dart';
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
    if (!['Squat', 'Curl'].map(ExerciseDrawingData.assetFor).contains(key)) throw FlutterError('Unable to load asset: $key');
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
      await tester.pump(ExerciseDrawing.cycle * .25);
      seen.add(width(tester));
    }
    expect(seen, [10, 20, 30, 20, 10]);
  });

  test('every pose is shown, one after the other, whatever their number', () {
    for (final poses in [2, 3, 13]) {
      final there = <int>{for (var i = 0; i <= 500; i++) ExerciseDrawing.poseAt(i / 1000, poses)};
      expect(there.toList(), [for (var i = 0; i < poses; i++) i]);
      expect(ExerciseDrawing.poseAt(1, poses), 0);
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
    await tester.pump(ExerciseDrawing.cycle * .4);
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
    await tester.pump(ExerciseDrawing.cycle * .4);
    expect(width(tester), 30);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
