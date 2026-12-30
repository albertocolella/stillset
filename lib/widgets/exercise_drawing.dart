import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/sides.dart';
import '../models/exercise_sides.dart';
import '../models/exercise_tempo.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import 'body_muscles.dart';
import 'drawing_motion.dart';

/// The line drawings of an exercise: a few poses from start to end, for each
/// body, with the muscles at work.
///
/// The drawings are not in this repository. They live in the private
/// stillset_drawings package, which the Play Store build adds; a build from
/// this repository alone finds none and shows the placeholders.
class ExerciseDrawingData {
  ExerciseDrawingData({required this.female, required this.male, this.mapCorner = Alignment.topRight, this.mapSize = 1, this.loops = false});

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

  /// Whether the first pose follows the last, as in running: going back would
  /// show it in reverse.
  final bool loops;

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
      loops: json['loop'] == true,
    );
  }

  static Path parsePath(String d) => _pathOf(Outline.parse(d));

  /// The path of [outline], with every point moved by a [part] of [steps].
  static Path _pathOf(Outline outline, [Float32List? steps, double part = 0]) {
    final path = Path();
    final p = outline.points;
    var i = 0;
    double next() {
      final v = steps == null ? p[i] : p[i] + steps[i] * part;
      i++;
      return v;
    }

    for (final verb in outline.verbs) {
      switch (verb) {
        case 0:
          path.moveTo(next(), next());
        case 1:
          path.lineTo(next(), next());
        default:
          path.cubicTo(next(), next(), next(), next(), next(), next());
      }
    }
    return path;
  }
}

/// One pose of a drawing. Its paths are read only when it is shown: a picture in
/// a list needs one pose out of all those of both bodies.
class DrawingPose {
  DrawingPose(String source, [String? primary, String? secondary])
      : this._([source, primary ?? '', secondary ?? ''], null, null, 0);

  DrawingPose._(this.sources, this._from, this._steps, this._part);

  /// The white lines, the muscles that work most and the ones that help.
  final List<String> sources;

  /// Set on a pose on its way to another one, see [towards].
  final DrawingPose? _from;
  final List<Float32List>? _steps;
  final double _part;

  late final List<Outline> _outlines = _from?._outlines ?? [for (final d in sources) Outline.parse(d)];

  /// The white lines.
  late final Path path = _pathAt(0);

  /// The muscles that work most and the ones that help, as shapes to fill.
  late final Path primary = _pathAt(1)..fillType = PathFillType.evenOdd;
  late final Path secondary = _pathAt(2)..fillType = PathFillType.evenOdd;

  Path _pathAt(int i) => ExerciseDrawingData._pathOf(_outlines[i], _steps?[i], _part);

  /// This pose a [part] of the way to the next or the previous one, which
  /// [steps] lead to.
  DrawingPose towards(List<Float32List> steps, double part) =>
      part == 0 ? this : DrawingPose._(sources, this, steps, part);
}

/// The drawing of an exercise, moving back and forth between its poses, or
/// round and round when they are a whole turn, or [placeholder] without one.
/// Still when the phone's animations are off, or with [still], which shows the
/// end of the movement.
class ExerciseDrawing extends StatefulWidget {
  const ExerciseDrawing({
    super.key,
    required this.exerciseId,
    required this.sex,
    required this.placeholder,
    this.still = false,
    this.tempo = ExerciseTempo.steady,
    this.smooth = false,
    this.bodyMap,
    this.onBodyMapTap,
    this.side,
  });

  final String exerciseId;
  final Sex? sex;
  final Widget placeholder;
  final bool still;
  final ExerciseTempo tempo;

  /// Fills in the movement between the poses, for large pictures: small ones
  /// don't show the difference. Quick exercises do without, and
  /// so do whole turns, which have poses enough.
  final bool smooth;

  /// The exercise whose muscles a small figure in a corner sums up; null for
  /// none.
  final Exercise? bodyMap;
  final VoidCallback? onBodyMapTap;

  /// The side to show at work: the drawing is mirrored when it shows the
  /// other one.
  final BodySide? side;

  /// Where the movement is at [t], from 0 to 1 along the cycle of [tempo]: 0 is
  /// the first of the [poses], 1 the second and so on. It slows down where it
  /// turns, like a real one, and half way too when there are two movements.
  /// With [loops] it goes on from the last to the first, always at one speed.
  static double placeAt(double t, int poses, ExerciseTempo tempo, {bool loops = false}) {
    if (loops) return t % 1 * poses;
    final way = 1 - (1 - 2 * t).abs();
    double ease(double x) => (1 - math.cos(x * math.pi)) / 2;
    final done = switch (tempo) {
      ExerciseTempo.twofold || ExerciseTempo.held => way < .5 ? ease(way * 2) / 2 : .5 + ease(way * 2 - 1) / 2,
      ExerciseTempo.long => way, // each repetition slows down by itself, in its poses
      _ => ease(way),
    };
    return done * (poses - 1);
  }

  @override
  State<ExerciseDrawing> createState() => _ExerciseDrawingState();
}

class _ExerciseDrawingState extends State<ExerciseDrawing> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: widget.tempo.cycle);
  ExerciseDrawingData? _data;

  /// The movement between the poses of [_stepsOf], once it is worked out.
  List<Steps?>? _steps;
  List<DrawingPose>? _stepsOf;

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
    final loops = _data!.loops;
    final cycle = loops ? ExerciseTempo.turn : widget.tempo.cycle;
    if (_controller.duration != cycle) {
      _controller
        ..stop()
        ..duration = cycle;
    }
    if (!_controller.isAnimating) _controller.repeat();
    if (widget.smooth && !loops && widget.tempo != ExerciseTempo.quick) unawaited(_fillIn(_data!.framesFor(widget.sex)));
  }

  /// Works out the movement between [frames], aside: it takes about a second,
  /// and until then the bare poses go by.
  Future<void> _fillIn(List<DrawingPose> frames) async {
    if (identical(frames, _stepsOf)) return;
    _stepsOf = frames;
    _steps = null;
    final poses = [for (final f in frames) f.sources];
    final steps = await _stepsAside(poses);
    if (mounted && identical(frames, _stepsOf)) _steps = steps;
  }

  /// Static, so that the isolate gets the poses and nothing else.
  static Future<List<Steps?>> _stepsAside(List<List<String>> poses) => Isolate.run(() => stepsBetween(poses));

  DrawingPose _poseNow(List<DrawingPose> frames) {
    final place = ExerciseDrawing.placeAt(_controller.value, frames.length, widget.tempo, loops: _data!.loops);
    final i = place.floor(), part = place - i;
    final steps = identical(frames, _stepsOf) ? _steps : null;
    if (steps == null || i >= steps.length || steps[i] == null) return frames[place.round() % frames.length];
    final (:there, :back) = steps[i]!;
    return part < .5 ? frames[i].towards(there, part) : frames[i + 1].towards(back, 1 - part);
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
                  : _poseNow(frames),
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
