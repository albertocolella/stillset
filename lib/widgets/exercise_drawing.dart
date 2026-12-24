import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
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

  final List<Path> female;
  final List<Path> male;

  List<Path> framesFor(Sex? sex) => sex == Sex.female ? female : male;

  static const _folder = 'packages/stillset_drawings/drawings/';

  static String assetFor(String exerciseId) => '$_folder$exerciseId.json';

  /// The exercises that have a drawing in this build.
  static Future<Set<String>> ids(AssetBundle bundle) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      return {
        for (final a in manifest.listAssets())
          if (a.startsWith(_folder) && a.endsWith('.json')) a.substring(_folder.length, a.length - '.json'.length),
      };
    } on FlutterError {
      return const {};
    }
  }

  /// Null when there is no drawing for [exerciseId].
  static Future<ExerciseDrawingData?> load(AssetBundle bundle, String exerciseId) async {
    final String raw;
    try {
      raw = await bundle.loadString(assetFor(exerciseId), cache: false);
    } on FlutterError {
      return null; // not in this build
    }
    final json = jsonDecode(raw) as Map<String, Object?>;
    List<Path> frames(String key) => [for (final d in json[key]! as List) parsePath(d as String)];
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

  /// How long each pose stays.
  static const poseTime = Duration(milliseconds: 600);

  @override
  State<ExerciseDrawing> createState() => _ExerciseDrawingState();
}

class _ExerciseDrawingState extends State<ExerciseDrawing> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  ExerciseDrawingData? _data;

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
      _load();
    }
    _animate();
  }

  Future<void> _load() async {
    final id = widget.exerciseId;
    final data = await ExerciseDrawingData.load(DefaultAssetBundle.of(context), id);
    if (!mounted || id != widget.exerciseId) return;
    setState(() => _data = data);
    _animate();
  }

  /// Poses in the order they are shown: 0 1 2 1, then again.
  List<int> _order(int frames) => [
        for (var i = 0; i < frames; i++) i,
        for (var i = frames - 2; i > 0; i--) i,
      ];

  void _animate() {
    final frames = _data?.framesFor(widget.sex).length ?? 0;
    if (frames < 2 || widget.still || MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    final duration = ExerciseDrawing.poseTime * _order(frames).length;
    if (_controller.isAnimating && _controller.duration == duration) return;
    _controller
      ..duration = duration
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frames = _data?.framesFor(widget.sex);
    if (frames == null || frames.isEmpty) return widget.placeholder;
    final order = _order(frames.length);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => CustomPaint(
            size: Size.infinite,
            painter: DrawingPainter(
              widget.still
                  ? frames.last
                  : frames[order[(_controller.value * order.length).floor() % order.length]],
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

  /// Lines never get thinner than this on screen, so small boxes stay readable.
  static const minLine = 1.2;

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
