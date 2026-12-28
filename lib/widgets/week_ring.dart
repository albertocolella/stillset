import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'day_lights.dart';
import 'ring_glow.dart';
import 'workout_visuals.dart';

/// The week as the workout's ring: the days with something to do are lit, with
/// their letters inside. A finger on the ring moves the white dot and chooses
/// the day: the others light up a little, and show their letter, only as it
/// passes. A tap in the middle shows all the letters for a while. Today is on
/// a disc.
class WeekRing extends StatefulWidget {
  const WeekRing({
    super.key,
    required this.letters,
    required this.names,
    required this.today,
    required this.selected,
    required this.planned,
    required this.label,
    required this.onSelect,
    this.onRelease,
    this.paused = false,
    this.invite = false,
    this.enter = kAlwaysCompleteAnimation,
    this.fromFull = false,
    this.child,
  });

  /// From Monday to Sunday, as are all the days here: 0 to 6.
  final List<String> letters;

  /// For screen readers.
  final List<String> names;
  final int today;
  final int selected;

  /// The days with something to do.
  final Set<int> planned;
  final String label;
  final ValueChanged<int> onSelect;

  /// The finger that chose is off.
  final VoidCallback? onRelease;
  final bool paused;

  /// The white dot pulses, for who never took hold of it.
  final bool invite;

  /// The ring lights up in the first part, then the rest comes in.
  final Animation<double> enter;

  /// It starts all lit, as the launch screen leaves it, and only its days
  /// stay so.
  final bool fromFull;
  final Widget? child;

  /// The part of [enter] in which the ring lights up.
  static const filled = 0.67;

  /// One day of the seven, in radians.
  static const day = 2 * math.pi / 7;

  @override
  State<WeekRing> createState() => _WeekRingState();
}

class _WeekRingState extends State<WeekRing> with TickerProviderStateMixin {
  late final _slide = AnimationController(vsync: this, duration: const Duration(milliseconds: 180), value: 1);
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _all = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  double _level(int day) => widget.planned.contains(day) ? 1 : (day == widget.selected ? DayLights.passing : 0);
  late final _lights = DayLights(this, _level);
  Timer? _rest;
  Timer? _hide;
  int? _pointer;

  /// How long all the letters stay after a tap in the middle.
  static const _stay = Duration(seconds: 4);

  /// Where the white dot is under the finger, or comes from while it slides
  /// to its day; clockwise from the top.
  late double _from = _middle(widget.selected);

  static double _middle(int day) => (day + .5) * WeekRing.day;

  double get _at => _pointer != null
      ? _from
      : _from + (_middle(widget.selected) - _from) * Curves.easeOutCubic.transform(_slide.value);

  @override
  void initState() {
    super.initState();
    _pulse.addStatusListener((status) {
      if (status == AnimationStatus.completed) _rest = Timer(const Duration(milliseconds: 700), _invite);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _invite();
  }

  /// A still halo for who asked the phone for fewer animations.
  void _invite() {
    _rest?.cancel();
    if (!widget.invite) {
      _pulse.value = 0;
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = .3;
    } else {
      _pulse.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(WeekRing old) {
    super.didUpdateWidget(old);
    if (old.invite != widget.invite) _invite();
    _lights.go(_level, still: MediaQuery.disableAnimationsOf(context));
    if (_pointer == null && old.selected != widget.selected) {
      _from = _middle(old.selected);
      _settle();
    }
  }

  void _settle() => MediaQuery.disableAnimationsOf(context) ? _slide.value = 1 : _slide.forward(from: 0);

  @override
  void dispose() {
    _rest?.cancel();
    _slide.dispose();
    _hide?.cancel();
    _pulse.dispose();
    _lights.dispose();
    _all.dispose();
    super.dispose();
  }

  Offset _fromCentre(Offset local) => local - context.size!.center(Offset.zero);

  /// On the ring or on a letter, with room for large fingers.
  bool _onRing(Offset local) {
    final r = ProgressRing.radius(context.size!);
    final d = _fromCentre(local).distance;
    return d > r * 0.66 && d < r + 30;
  }

  void _follow(Offset local) {
    final d = _fromCentre(local);
    _from = math.atan2(d.dx, -d.dy) % (2 * math.pi);
    final day = math.min(6, _from ~/ WeekRing.day);
    if (day != widget.selected) {
      HapticFeedback.selectionClick();
      widget.onSelect(day);
    }
    setState(() {});
  }

  /// All the letters, or back to one.
  void _showAll(bool on) {
    _hide?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _all.value = on ? 1 : 0;
    } else {
      on ? _all.forward() : _all.reverse();
    }
    if (on) _hide = Timer(_stay, () => _showAll(false));
  }

  void _tapMiddle(TapUpDetails tap) {
    if (_onRing(tap.localPosition) || _fromCentre(tap.localPosition).distance > ProgressRing.radius(context.size!)) return;
    _showAll(_all.value == 0 || _all.status == AnimationStatus.reverse);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer || !mounted) return;
    setState(() => _pointer = null);
    _showAll(false);
    _settle();
    widget.onRelease?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.paused ? StillsetColors.set.rest : StillsetColors.set.work;
    final next = (widget.selected + 1) % 7;
    final before = (widget.selected + 6) % 7;
    void choose(int day) {
      widget.onSelect(day);
      widget.onRelease?.call();
    }

    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        // The page does not scroll with a finger that turns the ring.
        RingTouch: GestureRecognizerFactoryWithHandlers<RingTouch>(() => RingTouch(_onRing), (_) {}),
        TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (tap) => tap.onTapUp = _tapMiddle,
        ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) {
          if (_pointer != null || !_onRing(e.localPosition)) return;
          _pointer = e.pointer;
          _hide?.cancel();
          _follow(e.localPosition);
        },
        onPointerMove: (e) {
          if (e.pointer == _pointer) _follow(e.localPosition);
        },
        onPointerUp: _up,
        onPointerCancel: _up,
        child: AnimatedBuilder(
          animation: Listenable.merge([_slide, _pulse, _all, _lights.listenable, widget.enter]),
          builder: (context, _) {
            final enter = widget.enter.value;
            final arc = Curves.easeInOut.transform(math.min(1, enter / WeekRing.filled));
            final shown = math.max(0.0, (enter - WeekRing.filled) / (1 - WeekRing.filled));
            return Stack(
              fit: StackFit.passthrough,
              children: [
                ProgressRing(progress: 0, colors: colors, child: const SizedBox.shrink()),
                Positioned.fill(
                  child: CustomPaint(
                    painter: WeekLightPainter(
                      lights: _lights,
                      colors: colors,
                      whole: widget.fromFull ? 1 - arc : 0,
                      turned: widget.fromFull ? 1 : arc,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: shown,
                    child: Semantics(
                      slider: true,
                      label: widget.label,
                      value: widget.names[widget.selected],
                      increasedValue: widget.names[next],
                      decreasedValue: widget.names[before],
                      onIncrease: () => choose(next),
                      onDecrease: () => choose(before),
                      child: CustomPaint(
                        painter: DaysPainter(
                          letters: widget.letters,
                          today: widget.today,
                          lights: _lights,
                          at: _at,
                          held: _pointer != null,
                          all: _all.value,
                          pulse: widget.invite && _pointer == null ? _pulse.value : 0,
                          accent: widget.paused ? StillsetColors.rest : StillsetColors.work,
                          text: DefaultTextStyle.of(context).style,
                          scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.child case final child?)
                  Positioned.fill(
                    child: Opacity(
                      opacity: shown,
                      child: Center(
                        child: FractionallySizedBox(
                          widthFactor: .42,
                          heightFactor: .36,
                          child: FittedBox(fit: BoxFit.scaleDown, child: child),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Keeps for itself the fingers that go down on the ring.
class RingTouch extends EagerGestureRecognizer {
  RingTouch(this.onRing);

  final bool Function(Offset local) onRing;

  @override
  bool isPointerAllowed(PointerDownEvent event) => onRing(event.localPosition) && super.isPointerAllowed(event);
}

/// The lit days on the ring.
class WeekLightPainter extends CustomPainter {
  WeekLightPainter({required this.lights, required this.colors, required this.whole, required this.turned});

  final DayLights lights;
  final List<Color> colors;

  /// See [DayLights.paint].
  final double whole;
  final double turned;

  @override
  void paint(Canvas canvas, Size size) => lights.paint(canvas, size, colors, whole: whole, turned: turned);

  @override
  bool shouldRepaint(WeekLightPainter old) => true;
}

/// The letters inside the ring and the white dot.
class DaysPainter extends CustomPainter {
  DaysPainter({
    required this.letters,
    required this.today,
    required this.lights,
    required this.at,
    required this.held,
    required this.all,
    required this.pulse,
    required this.accent,
    required this.text,
    required this.scaler,
  });

  final List<String> letters;
  final int today;
  final DayLights lights;

  /// The angle of the white dot.
  final double at;
  final bool held;

  /// From 0, only the letters of the lit days and the one by the dot, to 1,
  /// all of them.
  final double all;

  /// From 0 to 1 while a halo leaves the dot; 0 for none.
  final double pulse;
  final Color accent;
  final TextStyle text;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final u = r / 140;
    Offset on(double angle, double radius) => c + Offset(math.sin(angle), -math.cos(angle)) * radius;

    for (var i = 0; i < 7; i++) {
      final angle = (i + .5) * WeekRing.day;
      // From 0 to 1 as the white dot comes near.
      final away = math.atan2(math.sin(at - angle), math.cos(at - angle)).abs();
      final lit = math.max(0.0, 1 - away / (WeekRing.day * .85));
      final due = lights.full(i);
      final seen = [all, due, Curves.easeOut.transform(math.min(1, lit * 1.6))].reduce(math.max);
      if (seen == 0) continue;
      final centre = on(angle, 105 * u);
      final isToday = i == today;
      if (isToday) canvas.drawCircle(centre, (15 + 3 * lit) * u * scaler.scale(10) / 10, Paint()..color = accent.withValues(alpha: seen));
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        text: TextSpan(
          text: letters[i],
          style: StillsetFonts.weight(
            text.copyWith(
              fontSize: (15 + lit * (isToday ? 3 : 8)) * u,
              height: 1,
              color: (isToday
                      ? StillsetColors.background
                      : Color.lerp(StillsetColors.textTertiary, accent, math.max(due, lit))!)
                  .withValues(alpha: seen),
            ),
            FontWeight.w600,
          ),
        ),
      )..layout();
      painter.paint(canvas, centre - painter.size.center(Offset.zero));
      painter.dispose();
    }

    final dot = on(at, r);
    if (pulse > 0) {
      canvas.drawCircle(
        dot,
        (11 + 17 * Curves.easeOut.transform(pulse)) * u,
        Paint()..color = Colors.white.withValues(alpha: .5 * (1 - pulse)),
      );
    }
    paintRingDot(canvas, size, at, held: held);
  }

  @override
  bool shouldRepaint(DaysPainter old) => true;
}
