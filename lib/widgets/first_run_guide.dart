import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'guide_veil.dart';

/// The places the first-run guide lights up, in the order it goes through
/// them: from today in Settimana, through its first routine, to the first
/// workout.
enum GuideStep {
  today,
  newRoutine,
  routineName,
  addExercise,
  pickExercises,
  exerciseRow,
  setRow,
  configDone,
  saveRoutine,
  assignSave,
  start,
}

/// The first-run guide. Right after the first-launch questions it lights
/// up, one at a time, the things to tap to give today a routine and start it.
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

  /// The target of [tapped] was tapped: the guide moves past it. A target
  /// that stays lit until the step [through] also takes the guide back to
  /// itself, for someone who left halfway.
  void tap(GuideStep tapped, {GuideStep? through}) {
    final current = _step;
    if (current == null || (through ?? tapped).index < current.index) return;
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

  /// Whether the guide is running. While it is, only what it lights up is
  /// lime: things merely chosen turn white, so nothing competes with it.
  static bool running(BuildContext context) => maybeOf(context)?.step != null;

  /// The colour of something chosen: lime, or white during the guide.
  static Color chosen(BuildContext context) => running(context) ? StillsetColors.textPrimary : StillsetColors.work;
}

/// Ends the typing when the keyboard is closed. Android's back button hides
/// it but leaves the field focused, with its lime outline.
mixin UnfocusWithKeyboard<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  bool _keyboardUp = false;

  /// The fields of this screen.
  List<FocusNode> get typingFields;

  void stopTyping() {
    for (final f in typingFields) {
      f.unfocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    final up = View.of(context).viewInsets.bottom > 0;
    if (_keyboardUp && !up) stopTyping();
    _keyboardUp = up;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// Lights up [child] with a slowly pulsing lime halo while the guide is on
/// [step], and tells the guide when it is tapped. Taps still reach [child].
class GuideHalo extends StatefulWidget {
  const GuideHalo({
    super.key,
    required this.step,
    required this.child,
    this.radius = 18,
    this.gap = 5,
    this.enabled = true,
    this.from,
    this.through,
    this.lights = true,
    this.rewinds = true,
    this.reveal = false,
  });

  final GuideStep step;

  /// The first and last steps that light it up, when not just [step]. The
  /// screens of the steps in between cover this one, so it only shows to
  /// someone who left them halfway.
  final GuideStep? from;
  final GuideStep? through;

  /// False for a target that counts when tapped but has no halo: the days
  /// other than today, or anything while a field is being typed in.
  final bool lights;

  /// Whether a tap while [through] keeps it lit takes the guide back here.
  final bool rewinds;

  /// Scrolls [child] into view when it lights up.
  final bool reveal;

  /// See [PulsingHalo.gap].
  final double gap;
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
  bool _revealed = false;

  void _reveal() {
    final target = context.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (target == null || !target.attached || position == null || !position.hasContentDimensions) return;
    final viewport = RenderAbstractViewport.maybeOf(target);
    if (viewport == null) return;
    // Room around it for the halo's glow.
    const margin = 24.0;
    final lowest = viewport.getOffsetToReveal(target, 0).offset - margin;
    final highest = viewport.getOffsetToReveal(target, 1).offset + margin;
    final to = (position.pixels > lowest ? lowest : position.pixels < highest ? highest : position.pixels)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (to == position.pixels) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      position.jumpTo(to);
    } else {
      position.animateTo(to, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final guide = GuideScope.maybeOf(context);
    if (guide == null) return widget.child;
    final step = guide.step;
    final on = widget.enabled && step != null;
    final through = widget.through ?? widget.step;
    final lit = on &&
        widget.lights &&
        step.index >= (widget.from ?? widget.step).index &&
        step.index <= through.index;
    if (!lit) {
      _revealed = false;
    } else if (widget.reveal && !_revealed && TickerMode.valuesOf(context).enabled) {
      // Tickers are off under another screen: wait until this one is back.
      _revealed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal();
      });
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _down = e.pointer == GuideDetour._pointer ? null : e.position,
      onPointerUp: (e) {
        final down = _down;
        _down = null;
        // A tap, not the start of a scroll.
        if (on && down != null && (e.position - down).distance < 18) guide.tap(widget.step, through: widget.rewinds ? through : null);
      },
      child: PulsingHalo(
        lit: lit,
        radius: widget.radius,
        gap: widget.gap,
        haloKey: Key('guide.halo.${widget.step.name}'),
        child: widget.child,
      ),
    );
  }
}

/// A part of a [GuideHalo]'s target that does something else: tapping it
/// leaves the guide where it is.
class GuideDetour extends StatelessWidget {
  const GuideDetour({super.key, required this.child});

  final Widget child;

  /// The last finger that went down here. The halo around hears of it after.
  static int? _pointer;

  @override
  Widget build(BuildContext context) => Listener(onPointerDown: (e) => _pointer = e.pointer, child: child);
}

/// A slowly pulsing lime halo around [child] while [lit]. It holds still
/// when the phone's animations are off. A [GuideVeil] around leaves it in
/// full light, and the halo comes up when that shade falls.
class PulsingHalo extends StatefulWidget {
  const PulsingHalo({
    super.key,
    required this.lit,
    required this.child,
    this.radius = 18,
    this.gap = 5,
    this.haloKey,
  });

  final bool lit;
  final Widget child;

  /// The corner radius of [child], so the halo follows its shape.
  final double radius;

  /// How far outside [child] the halo runs; negative to run inside it, where
  /// there is no room around.
  final double gap;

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
    final fall = GuideVeil.fallOf(context);
    if (widget.lit && !still) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
    }
    // The stack stays when the halo goes: taking it away would rebuild the
    // child from scratch, and a text field would lose the focus.
    return GuideSpot(
      on: widget.lit,
      radius: widget.radius,
      child: Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (widget.lit)
          Positioned(
            left: -widget.gap,
            top: -widget.gap,
            right: -widget.gap,
            bottom: -widget.gap,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([_pulse, fall]),
                builder: (context, _) => CustomPaint(
                  key: widget.haloKey,
                  painter: _HaloPainter(
                    radius: widget.radius + widget.gap,
                    strength: fall.value,
                    glow: still ? 0.7 : Curves.easeInOut.transform(_pulse.value),
                  ),
                ),
              ),
            ),
          ),
      ],
      ),
    );
  }
}

class _HaloPainter extends CustomPainter {
  _HaloPainter({required this.radius, required this.glow, required this.strength});

  final double radius;

  /// 0 to 1, the halo at its faintest and at its brightest.
  final double glow;

  /// 0 to 1, how much of it shows: it comes up with the shade around.
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength == 0) return;
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = StillsetColors.work.withValues(alpha: (0.25 + 0.45 * glow) * strength)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 6 * glow),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = StillsetColors.work.withValues(alpha: (0.6 + 0.4 * glow) * strength),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.glow != glow || old.strength != strength || old.radius != radius;
}
