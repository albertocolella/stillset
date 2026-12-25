import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';

/// The line drawings of an exercise: a few poses from start to end, for each
/// body.
///
/// The drawings are not in this repository. They live in the private
/// stillset_drawings package, which the Play Store build adds; a build from
/// this repository alone finds none and shows the placeholders.
class ExerciseDrawingData {
  ExerciseDrawingData({required this.female, required this.male});

  /// The canvas the paths are drawn on.
  static const canvas = 512.0;

  final List<DrawingPose> female;
  final List<DrawingPose> male;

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
    List<DrawingPose> frames(String key) => [for (final d in json[key]! as List) DrawingPose(d as String)];
    return ExerciseDrawingData(female: frames('female'), male: frames('male'));
  }

  static final _command = RegExp(r'([Mlc])([^Mlc]*)');
  static final _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

  /// Reads the only three SVG commands the drawings use: M (move to), l and
  /// c (line and curve, relative).
  @visibleForTesting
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

/// One pose of a drawing. Its path is read only when it is shown: a picture in
/// a list needs one pose out of all those of both bodies.
class DrawingPose {
  DrawingPose(this._source);

  final String _source;

  late final Path path = ExerciseDrawingData.parsePath(_source);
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
  });

  final String exerciseId;
  final Sex? sex;
  final Widget placeholder;
  final bool still;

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
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: DrawingPainter(
              widget.still
                  ? frames.last.path
                  : frames[ExerciseDrawing.poseAt(_controller.value, frames.length)].path,
              fill: widget.still,
            ),
          ),
        ),
      ),
    );
  }
}

@visibleForTesting
class DrawingPainter extends CustomPainter {
  DrawingPainter(this.pose, {this.fill = false});

  final Path pose;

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
    final box = fill ? pose.getBounds() : canvasBox;
    final room = fill ? size.shortestSide * .86 : size.shortestSide;
    final scale = room / math.max(box.longestSide, 1);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy)
      ..drawPath(
        pose,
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
