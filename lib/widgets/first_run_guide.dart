import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// The places the first-run guide lights up, in the order it goes through
/// them: from the first routine to its first workout.
enum GuideStep {
  newRoutine,
  routineName,
  addExercise,
  pickExercises,
  exerciseRow,
  setRow,
  configDone,
  saveRoutine,
  today,
  assignRoutine,
  assignSave,
  start,
}

/// The first-run guide. Right after the first-launch questions it lights
/// up, one at a time, the things to tap to make a routine and start it.
/// Nothing is explained and nothing is blocked: each halo stays until its
/// target is tapped. Tapping a later target skips ahead.
class FirstRunGuide extends ChangeNotifier {
  FirstRunGuide({this.onChanged});

  GuideStep? _step;

  /// Saves the step, null once the guide is over.
  final void Function(GuideStep? step)? onChanged;

  /// The target lit up now, or null when the guide isn't running.
  GuideStep? get step => _step;

  void begin() => _set(GuideStep.values.first);

  /// Picks up a guide left halfway, without saving it again. Silent, for
  /// use while the screens are first built.
  void resume(GuideStep step) => _step = step;

  void finish() => _set(null);

  /// The target of [tapped] was tapped: the guide moves past it.
  void tap(GuideStep tapped) {
    final current = _step;
    if (current == null || tapped.index < current.index) return;
    final next = tapped.index + 1;
    _set(next < GuideStep.values.length ? GuideStep.values[next] : null);
  }

  void _set(GuideStep? step) {
    if (step == _step) return;
    _step = step;
    onChanged?.call(step);
    notifyListeners();
  }
}

class GuideScope extends InheritedNotifier<FirstRunGuide> {
  const GuideScope({super.key, required FirstRunGuide guide, required super.child}) : super(notifier: guide);

  /// The guide, or null where there is none (tests, and screens shown alone).
  static FirstRunGuide? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GuideScope>()?.notifier;
}

/// Lights up [child] with a slowly pulsing lime halo while the guide is on
/// [step], and tells the guide when it is tapped. Taps still reach [child].
class GuideHalo extends StatefulWidget {
  const GuideHalo({
    super.key,
    required this.step,
    required this.child,
    this.radius = 18,
    this.enabled = true,
  });

  final GuideStep step;
  final Widget child;

  /// The corner radius of [child], so the halo follows its shape.
  final double radius;

  /// False while [child] can't be used yet ("Salva" without a name): no
  /// halo, and taps don't count.
  final bool enabled;

  @override
  State<GuideHalo> createState() => _GuideHaloState();
}

class _GuideHaloState extends State<GuideHalo> {
  Offset? _down;

  @override
  Widget build(BuildContext context) {
    final guide = GuideScope.maybeOf(context);
    if (guide == null) return widget.child;
    final on = widget.enabled && guide.step != null;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _down = e.position,
      onPointerUp: (e) {
        final down = _down;
        _down = null;
        // A tap, not the start of a scroll.
        if (on && down != null && (e.position - down).distance < 18) guide.tap(widget.step);
      },
      child: PulsingHalo(
        lit: on && guide.step == widget.step,
        radius: widget.radius,
        haloKey: Key('guide.halo.${widget.step.name}'),
        child: widget.child,
      ),
    );
  }
}

/// A slowly pulsing lime halo around [child] while [lit]. It holds still
/// when the phone's animations are off.
class PulsingHalo extends StatefulWidget {
  const PulsingHalo({
    super.key,
    required this.lit,
    required this.child,
    this.radius = 18,
    this.haloKey,
  });

  final bool lit;
  final Widget child;

  /// The corner radius of [child], so the halo follows its shape.
  final double radius;

  /// The key of the halo itself, there only while [lit].
  final Key? haloKey;

  @override
  State<PulsingHalo> createState() => _PulsingHaloState();
}

class _PulsingHaloState extends State<PulsingHalo> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.lit && !still) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
    }
    // The stack stays when the halo goes: taking it away would rebuild the
    // child from scratch, and a text field would lose the focus.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (widget.lit)
          Positioned(
            left: -5,
            top: -5,
            right: -5,
            bottom: -5,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) => CustomPaint(
                  key: widget.haloKey,
                  painter: _HaloPainter(
                    radius: widget.radius + 5,
                    glow: still ? 0.7 : Curves.easeInOut.transform(_pulse.value),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HaloPainter extends CustomPainter {
  _HaloPainter({required this.radius, required this.glow});

  final double radius;

  /// 0 to 1, the halo at its faintest and at its brightest.
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = StillsetColors.work.withValues(alpha: 0.25 + 0.45 * glow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 6 * glow),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = StillsetColors.work.withValues(alpha: 0.6 + 0.4 * glow),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.glow != glow || old.radius != radius;
}
