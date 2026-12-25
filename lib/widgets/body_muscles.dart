import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import 'exercise_drawing.dart';

/// A small standing figure with the muscles of an exercise coloured, for the
/// corner of its drawing. It shows them also when the drawing hides them: a
/// push-up seen from any side has the chest towards the floor. It is seen from
/// the front or from behind, where more of the main muscles are.
///
/// Takes no room in a build without the drawings: see [ExerciseDrawingData].
class BodyMuscles extends StatefulWidget {
  const BodyMuscles({super.key, required this.primary, required this.secondary, required this.sex, this.size = 1});

  /// Muscle names as in the catalog.
  final List<String> primary;
  final List<String> secondary;
  final Sex? sex;

  /// 1 is the usual size: [share] of the box around.
  final double size;

  /// Width and margin, as a share of the drawing. The drawings are checked
  /// against them: see MAP in the program that makes them.
  static const share = .18;
  static const margin = .03;

  static const asset = 'packages/stillset_drawings/drawings/_body.json';

  /// The part of the 512-wide canvas that the figures take.
  static const width = 300.0;

  @override
  State<BodyMuscles> createState() => _BodyMusclesState();
}

class _BodyMusclesState extends State<BodyMuscles> {
  Map<String, Object?>? _body;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _load();
  }

  Future<void> _load() async {
    final String raw;
    try {
      raw = await DefaultAssetBundle.of(context).loadString(BodyMuscles.asset);
    } on FlutterError {
      return; // not in this build
    }
    if (mounted) setState(() => _body = jsonDecode(raw) as Map<String, Object?>);
  }

  @override
  Widget build(BuildContext context) {
    final body = _body?[widget.sex == Sex.female ? 'female' : 'male'] as Map<String, Object?>?;
    if (body == null || widget.primary.isEmpty && widget.secondary.isEmpty) return const SizedBox.shrink();
    final [front, back] = [
      for (final view in ['front', 'back'])
        BodyPainter(body[view]! as Map<String, Object?>, widget.primary, widget.secondary),
    ];
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (_, box) {
          final side = box.biggest.shortestSide;
          final width = side * BodyMuscles.share * widget.size;
          return Padding(
            padding: EdgeInsets.all(side * BodyMuscles.margin * widget.size),
            child: CustomPaint(
              size: Size(width, width * ExerciseDrawingData.canvas / BodyMuscles.width),
              painter: back.shown > front.shown ? back : front,
            ),
          );
        },
      ),
    );
  }
}

@visibleForTesting
class BodyPainter extends CustomPainter {
  BodyPainter(Map<String, Object?> view, List<String> primary, List<String> secondary)
      : lines = ExerciseDrawingData.parsePath(view['lines']! as String),
        primary = _areas(view, primary),
        secondary = _areas(view, secondary);

  final Path lines;
  final List<Path> primary;
  final List<Path> secondary;

  /// How much of the main muscles this side shows, roughly.
  double get shown => primary.fold(0.0, (sum, p) => sum + p.getBounds().width * p.getBounds().height);

  /// A muscle that this side of the body doesn't show has no shape.
  static List<Path> _areas(Map<String, Object?> view, List<String> names) => [
        for (final name in names)
          if ((view['muscles']! as Map<String, Object?>)[name] case final String d)
            ExerciseDrawingData.parsePath(d)..fillType = PathFillType.evenOdd,
      ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.height / ExerciseDrawingData.canvas)
      ..translate((BodyMuscles.width - ExerciseDrawingData.canvas) / 2, 0);
    // One shape for all: where two muscles overlap the colour stays the same.
    void fill(List<Path> areas, double opacity) {
      final all = areas.fold(Path(), (a, b) => Path.combine(PathOperation.union, a, b));
      canvas.drawPath(all, Paint()..color = StillsetColors.work.withValues(alpha: opacity));
    }

    fill(secondary, ExerciseDrawingData.secondaryOpacity);
    fill(primary, 1);
    canvas.drawPath(
      lines,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 // thinner than this, the lines fade away at this size
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = StillsetColors.textPrimary,
    );
  }

  @override
  bool shouldRepaint(BodyPainter old) => true;
}
