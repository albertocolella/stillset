import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillset/models/profile.dart';
import 'package:stillset/widgets/exercise_drawing.dart';

/// Holds one made-up drawing: the real ones are not in this repository.
class _Bundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key != ExerciseDrawingData.assetFor('Squat')) throw FlutterError('Unable to load asset: $key');
    final json = jsonEncode({
      'female': ['M0 0l10 0', 'M0 0l20 0', 'M0 0l30 0'],
      'male': ['M0 0l110 0', 'M0 0l120 0', 'M0 0l130 0'],
    });
    return ByteData.sublistView(utf8.encode(json));
  }
}

void main() {
  Future<void> show(WidgetTester tester, String id, {Sex? sex, bool still = false, bool thumbnail = false}) async {
    await tester.pumpWidget(MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultAssetBundle(
          bundle: _Bundle(),
          child: ExerciseDrawing(exerciseId: id, sex: sex, placeholder: const Text('none'), still: thumbnail),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  double width(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((p) => p.painter)
      .whereType<DrawingPainter>()
      .single
      .pose
      .getBounds()
      .width;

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
