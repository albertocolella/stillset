import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/sides.dart';
import '../models/exercise_sides.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import 'body_muscles.dart';

/// The line drawings of an exercise: a few poses from start to end, for each
/// body, with the muscles at work.
///
/// The drawings are not in this repository. They live in the private
/// stillset_drawings package, which the Play Store build adds; a build from
/// this repository alone finds none and shows the placeholders.
class ExerciseDrawingData {
  ExerciseDrawingData({required this.female, required this.male, this.mapCorner = Alignment.topRight, this.mapSize = 1});

  /// The canvas the paths are drawn on.
  static const canvas = 512.0;

  /// How strong the muscles that help are, next to the ones that work most.
  static const secondaryOpacity = .36;

  final List<DrawingPose> female;
  final List<DrawingPose> male;

  /// The corner that no pose reaches, where [BodyMuscles] goes, and how large
  /// it can be there: 1 is the usual size.
  final Alignment mapCorner;
  final double mapSize;

  List<DrawingPose> framesFor(Sex? sex) => sex == Sex.female ? female : male;

  static String assetFor(String exerciseId) => 'packages/stillset_drawings/drawings/$exerciseId.json';

  /// Null when there is no drawing for [exerciseId].
  static Future<ExerciseDrawingData?> load(AssetBundle bundle, String exerciseId) async {
    final String raw;
    try {
      raw = await bundle.loadString(assetFor(exerciseId), cache: false);
    } on FlutterError {
      return null; // not in this build
    }
    final json = jsonDecode(raw) as Map<String, Object?>;
    final muscles = json['muscles'] as Map<String, Object?>?; // missing in the first drawings
    List<DrawingPose> frames(String key) {
      final fills = muscles?[key] as List?;
      return [
        for (final (i, d) in (json[key]! as List).indexed)
          DrawingPose(d as String, (fills?[i] as List?)?[0] as String?, (fills?[i] as List?)?[1] as String?),
      ];
    }

    final [corner, size] = json['map'] as List? ?? const ['tr', 1];
    return ExerciseDrawingData(
      female: frames('female'),
      male: frames('male'),
      mapCorner: switch (corner) {
        'tl' => Alignment.topLeft,
        'bl' => Alignment.bottomLeft,
        'br' => Alignment.bottomRight,
        _ => Alignment.topRight,
      },
      mapSize: (size as num).toDouble(),
    );
  }

  static final _command = RegExp(r'([Mlc])([^Mlc]*)');
  static final _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

  /// Reads the only three SVG commands the drawings use: M (move to), l and
  /// c (line and curve, relative). The z that ends a muscle is skipped: filling
  /// closes the shape anyway.
  static Path parsePath(String d) {
    final path = Path();
    for (final m in _command.allMatches(d)) {
      final n = [for (final v in _number.allMatches(m[2]!)) double.parse(v[0]!)];
      switch (m[1]) {
        case 'M':
          path.moveTo(n[0], n[1]);
        case 'l':
          path.relativeLineTo(n[0], n[1]);
        case 'c':
          path.relativeCubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      }
    }
    return path;
  }
}

/// One pose of a drawing. Its paths are read only when it is shown: a picture in
/// a list needs one pose out of all those of both bodies.
class DrawingPose {
  DrawingPose(this._source, [this._primary, this._secondary]);

  final String _source;
  final String? _primary;
  final String? _secondary;

  /// The white lines.
  late final Path path = ExerciseDrawingData.parsePath(_source);

  /// The muscles that work most and the ones that help, as shapes to fill.
  late final Path primary = _area(_primary);
  late final Path secondary = _area(_secondary);

  static Path _area(String? d) => ExerciseDrawingData.parsePath(d ?? '')..fillType = PathFillType.evenOdd;
}

/// The drawing of an exercise, moving back and forth between its poses, or
/// [placeholder] without one. Still when the phone's animations are off, or
/// with [still], which shows the end of the movement.
class ExerciseDrawing extends StatefulWidget {
  const ExerciseDrawing({
    super.key,
    required this.exerciseId,
    required this.sex,
    required this.placeholder,
    this.still = false,
    this.bodyMap,
    this.onBodyMapTap,
    this.side,
  });

  final String exerciseId;
  final Sex? sex;
  final Widget placeholder;
  final bool still;

  /// The exercise whose muscles a small figure in a corner sums up; null for
  /// none.
  final Exercise? bodyMap;
  final VoidCallback? onBodyMapTap;

  /// The side to show at work: the drawing is mirrored when it shows the
  /// other one.
  final BodySide? side;

  /// From the first pose to the last and back, however many there are.
  static const cycle = Duration(milliseconds: 2400);

  /// The pose shown at [t], from 0 to 1 along the [cycle]. The movement slows
  /// down at both ends, like a real one.
  static int poseAt(double t, int poses) =>
      ((1 - math.cos(t * 2 * math.pi)) / 2 * (poses - 1)).round();

  @override
  State<ExerciseDrawing> createState() => _ExerciseDrawingState();
}

class _ExerciseDrawingState extends State<ExerciseDrawing> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: ExerciseDrawing.cycle);
  ExerciseDrawingData? _data;

  /// Whether the drawing was looked for: until then the box stays empty, so
  /// the placeholder doesn't flash before a drawing.
  bool _looked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_data == null) _load();
    _animate();
  }

  @override
  void didUpdateWidget(ExerciseDrawing old) {
    super.didUpdateWidget(old);
    if (old.exerciseId != widget.exerciseId) {
      _data = null;
      _looked = false;
      _load();
    }
    _animate();
  }

  Future<void> _load() async {
    final id = widget.exerciseId;
    final data = await ExerciseDrawingData.load(DefaultAssetBundle.of(context), id);
    if (!mounted || id != widget.exerciseId) return;
    setState(() {
      _data = data;
      _looked = true;
    });
    _animate();
  }

  void _animate() {
    final frames = _data?.framesFor(widget.sex).length ?? 0;
    if (frames < 2 || widget.still || MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    if (!_controller.isAnimating) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_looked) return const SizedBox.expand();
    final frames = _data?.framesFor(widget.sex);
    if (frames == null || frames.isEmpty) return widget.placeholder;
    final map = widget.bodyMap;
    final drawing = ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: DrawingPainter(
              widget.still
                  ? frames.last
                  : frames[ExerciseDrawing.poseAt(_controller.value, frames.length)],
              fill: widget.still,
            ),
          ),
        ),
      ),
    );
    final mirror = widget.side != null && drawnSide(widget.exerciseId) == widget.side!.other;
    final facing = mirror ? Transform.flip(flipX: true, child: drawing) : drawing;
    if (map == null) return facing;
    return Stack(
      fit: StackFit.expand,
      children: [
        facing,
        Align(
          alignment: _data!.mapCorner,
          child: BodyMuscles(
            primary: [for (final m in map.primaryMuscles) m.catalogName],
            secondary: [for (final m in map.secondaryMuscles) m.catalogName],
            sex: widget.sex,
            size: _data!.mapSize,
            onTap: widget.onBodyMapTap,
          ),
        ),
      ],
    );
  }
}

@visibleForTesting
class DrawingPainter extends CustomPainter {
  DrawingPainter(this.pose, {this.fill = false});

  final DrawingPose pose;

  /// Enlarges the pose until it fills the box, for the smallest ones. Not for
  /// moving drawings: each pose would get its own size.
  final bool fill;

  /// Lines never get thinner than this on screen, so small boxes stay
  /// readable. Thicker ones run into each other and fill dumbbells, hands and
  /// machines with white.
  static const minLine = .6;

  @override
  void paint(Canvas canvas, Size size) {
    const canvasBox = Rect.fromLTWH(0, 0, ExerciseDrawingData.canvas, ExerciseDrawingData.canvas);
    final box = fill ? pose.path.getBounds() : canvasBox;
    final room = fill ? size.shortestSide * .86 : size.shortestSide;
    final scale = room / math.max(box.longestSide, 1);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy)
      ..drawPath(pose.secondary, Paint()..color = StillsetColors.work.withValues(alpha: ExerciseDrawingData.secondaryOpacity))
      ..drawPath(pose.primary, Paint()..color = StillsetColors.work)
      ..drawPath(
        pose.path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(3.4, minLine / scale)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = StillsetColors.textPrimary,
      );
  }

  @override
  bool shouldRepaint(DrawingPainter old) => old.pose != pose || old.fill != fill;
}
