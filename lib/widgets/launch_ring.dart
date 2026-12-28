import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../screens/player_screen.dart';
import '../theme/color_set.dart';
import '../theme/stillset_theme.dart';
import 'above_ring.dart';
import 'workout_visuals.dart';

/// The launch screen: on the app's blue ground, the icon's ring draws itself
/// until it is whole, then grows and closes where the app has its ring, and
/// the app shows through: Settimana's ring starts full too, and goes down to
/// today. It stays until [ready], so the app
/// never appears half loaded. Android's own launch screen before it is
/// plain and of the same colour (stillset_background in
/// android/app/src/main/res/values/colors.xml), so the two join up. Both stay
/// as they are, whatever colours were chosen for the app.
class LaunchRing extends StatefulWidget {
  const LaunchRing({super.key, required this.ready, required this.child});

  final bool ready;
  final Widget child;

  /// Across the ring, before it grows.
  static const size = 160.0;

  /// Completes when the launch screen has gone; null when there is none.
  static Future<void>? end(BuildContext context) {
    final state = context.findAncestorStateOfType<_LaunchRingState>();
    return state == null || state._gone ? null : state._end.future;
  }

  /// Whether the app around [context] shows in full: true also where there
  /// is no launch screen.
  static bool isOver(BuildContext context) => context.findAncestorStateOfType<_LaunchRingState>()?._gone ?? true;

  @override
  State<LaunchRing> createState() => _LaunchRingState();
}

class _LaunchRingState extends State<LaunchRing> with TickerProviderStateMixin {
  late final _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  // The whole icon grows and closes, then the fade.
  late final _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  late final _grow = CurvedAnimation(parent: _out, curve: const Interval(0, 0.7, curve: Curves.easeInOutCubic));
  final _end = Completer<void>();
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _fill.addStatusListener((_) => _maybeLeave());
    _out.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      setState(() => _gone = true);
      _end.complete();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _fill.value = 1;
      } else {
        _fill.forward();
      }
    });
  }

  @override
  void didUpdateWidget(LaunchRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  /// Once the ring is whole and the app has loaded, the app fades in.
  void _maybeLeave() {
    if (!widget.ready || !_fill.isCompleted || _out.isAnimating || _out.isCompleted) return;
    _out.forward();
  }

  @override
  void dispose() {
    _grow.dispose();
    _fill.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        // Lets touches through: under it the app is already there.
        if (!_gone) IgnorePointer(
          child: FadeTransition(
            opacity: ReverseAnimation(CurvedAnimation(parent: _out, curve: const Interval(0.7, 1))),
            child: ColoredBox(
              key: const Key('launch.ring'),
              color: ColorSet.blue.ground.background,
              child: AnimatedBuilder(
                animation: Listenable.merge([_fill, _grow]),
                builder: (context, _) => CustomPaint(
                  painter: _GrowingRing(
                    progress: Curves.easeInOut.transform(_fill.value),
                    // Without animations it does not move.
                    grown: MediaQuery.disableAnimationsOf(context) ? 0 : _grow.value,
                    top: MediaQuery.paddingOf(context).top +
                        PlayerScreen.ringTop(MediaQuery.textScalerOf(context).scale(10) / 10) -
                        AboveRing.raisedOn(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The icon's ring in the middle of the screen, on its way to the place, the
/// size and the thickness of the app's ring, where it closes.
class _GrowingRing extends CustomPainter {
  _GrowingRing({required this.progress, required this.grown, required this.top});

  final double progress;

  /// From 0, the icon, to 1, the app's ring when full.
  final double grown;

  /// Where the app's ring begins.
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final width = math.min(FillingRing.maxWidth, size.width - 40);
    final app = Size.square(width);
    final icon = IconRingPainter.arcOf(size.center(Offset.zero), LaunchRing.size);
    IconRingPainter.draw(
      canvas,
      Rect.lerp(
        icon,
        Rect.fromCircle(center: Offset(size.width / 2, top + width / 2), radius: ProgressRing.radius(app)),
        grown,
      )!,
      stroke: lerpDouble(IconRingPainter.strokeOf(LaunchRing.size), ProgressRing.stroke(app), grown)!,
      progress: progress,
      closed: grown,
      gradient: StillsetGradients.of(ColorSet.blue.work),
    );
  }

  @override
  bool shouldRepaint(_GrowingRing old) => old.progress != progress || old.grown != grown || old.top != top;
}

/// The ring of the app icon: an arc that, whole, leaves a gap just left of
/// the top. [progress] draws part of the arc; nothing shows under it.
class IconRingPainter extends CustomPainter {
  IconRingPainter({required this.progress, Gradient? gradient}) : gradient = gradient ?? StillsetGradients.of(ColorSet.blue.work);

  final double progress;

  /// From mint to blue when not given, like the app icon it grows from.
  final Gradient gradient;

  // As in the icon: a stroke of 44 on a radius of 150.
  static double strokeOf(double size) => size * 44 / 344;
  static Rect arcOf(Offset center, double size) => Rect.fromCircle(center: center, radius: size * 150 / 344);

  @override
  void paint(Canvas canvas, Size size) => draw(
        canvas,
        arcOf(size.center(Offset.zero), size.width),
        stroke: strokeOf(size.width),
        progress: progress,
        gradient: gradient,
      );

  /// [closed] goes from 0, with the icon's gap, to 1, a whole circle.
  static void draw(
    Canvas canvas,
    Rect rect, {
    required double stroke,
    required double progress,
    double closed = 0,
    required Gradient gradient,
  }) {
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      (-70 - 20 * closed) * math.pi / 180,
      (300 + 60 * closed) * math.pi / 180 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        // The colours reach their ends a little inside the ring, as in the icon.
        ..shader = gradient.createShader(rect.deflate(rect.width * 24 / 300)),
    );
  }

  @override
  bool shouldRepaint(IconRingPainter old) => old.progress != progress || old.gradient != gradient;
}
