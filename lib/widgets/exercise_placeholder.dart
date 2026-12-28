import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/stillset_theme.dart';

/// What stands in for an exercise without a photo or a drawing: a faint line
/// drawing of its equipment, or a dumbbell when that is unknown.
class ExercisePlaceholder extends StatelessWidget {
  const ExercisePlaceholder({super.key, required this.exercise});

  final Exercise? exercise;

  @override
  Widget build(BuildContext context) {
    final known = [for (final q in exercise?.equipment ?? const <String>[]) ?Equipment.fromCatalog(q)];
    return EquipmentOutline(equipment: known.firstOrNull ?? Equipment.dumbbell);
  }
}

/// A line drawing of [equipment], filling its box.
class EquipmentOutline extends StatelessWidget {
  const EquipmentOutline({super.key, required this.equipment, this.color});

  final Equipment equipment;
  /// The quietest of the texts' colours when null.
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size.infinite, painter: _EquipmentPainter(equipment, color ?? StillsetColors.textTertiary)),
      );
}

class _EquipmentPainter extends CustomPainter {
  _EquipmentPainter(this.equipment, this.color);

  final Equipment equipment;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 100 x 100 square, in the middle of the box.
    final scale = size.shortestSide * .72 / 100;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..drawPath(
        _paths[equipment]!,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.6, 1.4 / scale)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_EquipmentPainter old) => old.equipment != equipment || old.color != color;

  static final _paths = {for (final e in Equipment.values) e: _path(e)};

  /// The drawing around (0, 0), from -50 to 50.
  static Path _path(Equipment e) {
    final p = Path();
    void line(List<(double, double)> points) {
      p.moveTo(points.first.$1, points.first.$2);
      for (final (x, y) in points.skip(1)) {
        p.lineTo(x, y);
      }
    }

    void circle(double x, double y, double r) => p.addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    void box(double x, double y, double w, double h, double r) => p.addRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: w, height: h), Radius.circular(r)));

    switch (e) {
      case Equipment.bodyOnly:
        circle(0, -35, 9);
        line([(-22, 6), (-15, -16), (15, -16), (22, 6)]);
        line([(-9, -16), (-9, 10), (-13, 46)]);
        line([(9, -16), (9, 10), (13, 46)]);
        line([(-9, 10), (9, 10)]);
      case Equipment.dumbbell:
        line([(-16, 0), (16, 0)]);
        for (final s in [-1.0, 1.0]) {
          box(s * 22, 0, 12, 44, 4);
          box(s * 33, 0, 10, 28, 4);
          line([(s * 38, 0), (s * 44, 0)]);
        }
      case Equipment.barbell || Equipment.ezBar:
        line(e == Equipment.barbell
            ? [(-26, 0), (26, 0)]
            : [(-26, 0), (-17, 0), (-9, 8), (0, 0), (9, 8), (17, 0), (26, 0)]);
        for (final s in [-1.0, 1.0]) {
          box(s * 30, 0, 8, 60, 3);
          box(s * 38, 0, 8, 38, 3);
          line([(s * 42, 0), (s * 50, 0)]);
        }
      case Equipment.kettlebells:
        circle(0, 16, 27);
        p
          ..moveTo(-17, -5)
          ..cubicTo(-30, -46, 30, -46, 17, -5)
          ..moveTo(-8, -10)
          ..cubicTo(-16, -33, 16, -33, 8, -10);
      case Equipment.bands:
        box(0, 0, 40, 92, 20);
        box(0, 0, 26, 78, 13);
      case Equipment.cable:
        line([(-26, -46), (26, -46)]);
        circle(0, -34, 11);
        line([(11, -34), (11, 12)]);
        line([(11, 12), (-9, 38), (31, 38), (11, 12)]);
      case Equipment.machine:
        line([(-32, 46), (-32, -44), (32, -44), (32, 46)]);
        line([(-42, 46), (42, 46)]);
        line([(0, -44), (0, -10)]);
        for (final y in [-4.0, 8.0, 20.0, 32.0]) {
          box(0, y, 40, 12, 3);
        }
      case Equipment.medicineBall:
        circle(0, 0, 36);
        p
          ..moveTo(-25, -26)
          ..quadraticBezierTo(2, 0, -25, 26)
          ..moveTo(25, -26)
          ..quadraticBezierTo(-2, 0, 25, 26);
      case Equipment.exerciseBall:
        circle(0, 0, 44);
        p
          ..moveTo(-41, -16)
          ..quadraticBezierTo(0, 0, 41, -16)
          ..moveTo(-41, 16)
          ..quadraticBezierTo(0, 32, 41, 16);
      case Equipment.foamRoll:
        p
          ..addOval(const Rect.fromLTRB(-46, -20, -22, 20))
          ..addOval(const Rect.fromLTRB(-39, -9, -29, 9))
          ..moveTo(-34, -20)
          ..lineTo(34, -20)
          ..arcToPoint(const Offset(34, 20), radius: const Radius.elliptical(12, 20))
          ..lineTo(-34, 20);
      case Equipment.pullUpBar:
        line([(-38, 46), (-38, -34), (38, -34), (38, 46)]);
        line([(-48, 46), (-28, 46)]);
        line([(28, 46), (48, 46)]);
        for (final s in [-1.0, 1.0]) {
          box(s * 17, -34, 12, 10, 4);
        }
      case Equipment.parallelBars:
        // One bar behind the other, each on two legs.
        line([(-46, -14), (22, -14)]);
        line([(-22, -34), (46, -34)]);
        for (final x in [-38.0, 14.0]) {
          line([(x, -14), (x, 44)]);
        }
        for (final x in [-14.0, 38.0]) {
          line([(x, -34), (x, 24)]);
        }
      case Equipment.plates:
        circle(0, 0, 42);
        circle(0, 0, 30);
        circle(0, 0, 7);
      case Equipment.box:
        line([(-36, -14), (12, -14), (12, 40), (-36, 40), (-36, -14), (-12, -36), (36, -36), (36, 18), (12, 40)]);
        line([(12, -14), (36, -36)]);
      case Equipment.suspension:
        circle(0, -40, 6);
        for (final s in [-1.0, 1.0]) {
          line([(s * 3, -34), (s * 24, 14), (s * 36, 38), (s * 12, 38), (s * 24, 14)]);
        }
      case Equipment.stretchStrap:
        // A strap with a loop at each end.
        p
          ..addOval(const Rect.fromLTRB(-46, -40, -18, -8))
          ..addOval(const Rect.fromLTRB(18, 8, 46, 40))
          ..moveTo(-20, -16)
          ..cubicTo(16, -2, -16, 2, 20, 16);
      case Equipment.sled:
        line([(-46, 24), (-34, 36), (44, 36)]);
        line([(-30, 36), (-22, 18), (38, 18), (38, 36)]);
        line([(28, 18), (28, -40)]);
        line([(8, 18), (8, -40)]);
        box(-8, 10, 20, 16, 3);
      case Equipment.cones:
        line([(-6, -40), (6, -40), (24, 34), (-24, 34), (-6, -40)]);
        line([(-38, 34), (38, 34), (38, 42), (-38, 42), (-38, 34)]);
        line([(-12, -14), (12, -14)]);
        line([(-18, 10), (18, 10)]);
    }
    return p;
  }
}
