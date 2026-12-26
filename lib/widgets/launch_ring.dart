import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/color_set.dart';
import '../theme/stillset_theme.dart';

/// The launch screen: on black, the icon's ring draws itself until it is the
/// icon, then the app shows through. It stays until [ready], so the app
/// never appears half loaded. Android's own launch screen before it is plain
/// black (android/app/src/main/res/values-v31/styles.xml), so the two join
/// up.
class LaunchRing extends StatefulWidget {
  const LaunchRing({super.key, required this.ready, required this.child});

  final bool ready;
  final Widget child;

  /// Across the ring.
  static const size = 160.0;

  /// Whether the app around [context] shows in full: true also where there
  /// is no launch screen.
  static bool isOver(BuildContext context) => context.findAncestorStateOfType<_LaunchRingState>()?._gone ?? true;

  @override
  State<LaunchRing> createState() => _LaunchRingState();
}

class _LaunchRingState extends State<LaunchRing> with TickerProviderStateMixin {
  late final _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  // A short pause on the whole icon, then the fade.
  late final _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 850));
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _fill.addStatusListener((_) => _maybeLeave());
    _out.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => _gone = true);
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
    _fill.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return widget.child;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        // Lets touches through: under it the app is already there.
        IgnorePointer(
          child: FadeTransition(
            opacity: ReverseAnimation(CurvedAnimation(parent: _out, curve: const Interval(0.4, 1))),
            child: ColoredBox(
              key: const Key('launch.ring'),
              color: StillsetColors.background,
              child: Center(
                child: AnimatedBuilder(
                  animation: _fill,
                  builder: (context, _) => CustomPaint(
                    size: const Size.square(LaunchRing.size),
                    painter: IconRingPainter(progress: Curves.easeInOut.transform(_fill.value)),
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

/// The ring of the app icon: an arc that, whole, leaves a gap just left of
/// the top. [progress] draws part of the arc; nothing shows under it.
class IconRingPainter extends CustomPainter {
  IconRingPainter({required this.progress, Gradient? gradient}) : gradient = gradient ?? StillsetGradients.of(ColorSet.lime.work);

  final double progress;

  /// Lime when not given, like the app icon it grows from.
  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    // As in the icon: a stroke of 44 on a radius of 150.
    final stroke = size.width * 44 / 344;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    if (progress <= 0) return;
    final sweep = 300 * math.pi / 180 * progress.clamp(0.0, 1.0);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect);
    const start = -70 * math.pi / 180;
    // A faint, wide glow under the arc, as on the workout ring: a strong
    // one as wide as the arc blurs its edge.
    canvas.saveLayer(null, Paint()..color = const Color(0x40000000));
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.6
        ..strokeCap = StrokeCap.round
        ..shader = arc.shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.restore();
    canvas.drawArc(rect, start, sweep, false, arc);
  }

  @override
  bool shouldRepaint(IconRingPainter old) => old.progress != progress || old.gradient != gradient;
}
