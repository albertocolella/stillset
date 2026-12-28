import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';
import 'ring_glow.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// One of two or three answers, chosen by turning the workout's ring. Each has
/// an equal share of it, the first one around the top, and its words show in
/// the middle only while the finger is there, then stay. Nothing is chosen
/// until the ring is touched.
class ChoiceRing<T> extends StatefulWidget {
  const ChoiceRing({
    super.key,
    required this.label,
    required this.options,
    required this.chosen,
    required this.onChanged,
    this.width = 300,
  });

  /// What is asked, for screen readers.
  final String label;
  final Map<T, String> options;
  final T? chosen;
  final ValueChanged<T> onChanged;
  final double width;

  @override
  State<ChoiceRing<T>> createState() => _ChoiceRingState<T>();
}

class _ChoiceRingState<T> extends State<ChoiceRing<T>> with SingleTickerProviderStateMixin {
  int? _pointer;

  /// Where the light goes, clockwise from the top. It goes on past a whole
  /// turn, so that it always moves the short way round.
  double _to = 0;
  late final _glow = ValueNotifier(RingGlow.still(_to, _half));
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  List<T> get _values => widget.options.keys.toList();
  double get _half => math.pi / widget.options.length;

  @override
  void initState() {
    super.initState();
    final chosen = widget.chosen;
    if (chosen != null) _to = _values.indexOf(chosen) * 2 * _half;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _glow.dispose();
    super.dispose();
  }

  Offset _fromCentre(Offset local) => local - Size.square(widget.width).center(Offset.zero);

  bool _onRing(Offset local) =>
      (_fromCentre(local).distance - ProgressRing.radius(Size.square(widget.width))).abs() <= 32;

  void _tick(Duration now) {
    final seconds = math.min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _glow.value = _glow.value.towards(_to, _half, seconds);
    if (_glow.value.isAt(_to, _half)) {
      _glow.value = RingGlow.still(_to, _half);
      _ticker.stop();
    }
  }

  void _goTo(double angle) {
    final by = angle - _to;
    _to += math.atan2(math.sin(by), math.cos(by));
    if (MediaQuery.disableAnimationsOf(context)) {
      _glow.value = RingGlow.still(_to, _half);
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _choose(T value) {
    if (value == widget.chosen) return;
    HapticFeedback.selectionClick();
    widget.onChanged(value);
  }

  void _follow(Offset local) {
    final d = _fromCentre(local);
    final angle = math.atan2(d.dx, -d.dy);
    // The first time the light opens from under the finger.
    if (widget.chosen == null) {
      _to = angle;
      _glow.value = RingGlow(angle, angle, angle);
    }
    _goTo(angle);
    _choose(_values[(angle / 2 / _half).round() % _values.length]);
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || !_onRing(e.localPosition)) return;
    setState(() => _pointer = e.pointer);
    _follow(e.localPosition);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer) _follow(e.localPosition);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    setState(() => _pointer = null);
    // To the middle of the answer it is on.
    _goTo((_to / 2 / _half).round() * 2 * _half);
  }

  /// For screen readers, that go through the answers as with any slider.
  int _next(int by) {
    final chosen = widget.chosen;
    return chosen == null ? 0 : (_values.indexOf(chosen) + by) % _values.length;
  }

  void _step(int by) {
    final i = _next(by);
    _goTo(i * 2 * _half);
    _choose(_values[i]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final u = ProgressRing.radius(Size.square(widget.width)) / 140;
    final chosen = widget.chosen;
    final text = chosen == null ? l.turnTheRing : widget.options[chosen]!;
    return Semantics(
      slider: true,
      label: widget.label,
      value: text,
      increasedValue: widget.options[_values[_next(1)]],
      decreasedValue: widget.options[_values[_next(-1)]],
      onIncrease: () => _step(1),
      onDecrease: () => _step(-1),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.width,
        child: RawGestureDetector(
          gestures: {
            // The page does not scroll with a finger that turns the ring.
            RingTouch: GestureRecognizerFactoryWithHandlers<RingTouch>(() => RingTouch(_onRing), (_) {}),
          },
          child: Listener(
            key: const Key('ring.choice'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: CustomPaint(
              painter: _ChoicePainter(
                glow: _glow,
                on: chosen != null,
                held: _pointer != null,
                colors: StillsetColors.set.work,
              ),
              child: Center(
                child: SizedBox(
                  width: 200 * u,
                  height: 120 * u,
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220),
                    // One goes before the next one comes.
                    switchInCurve: const Interval(.5, 1),
                    switchOutCurve: const Interval(.5, 1),
                    child: FittedBox(
                      key: ValueKey(chosen),
                      fit: BoxFit.scaleDown,
                      child: Text(
                        // What is after the slash goes on its own line.
                        text.replaceFirst(' / ', ' /\n'),
                        textAlign: TextAlign.center,
                        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                        style: StillsetFonts.heading(chosen == null || text.length > 16 ? 20 : 34).copyWith(height: 1.25),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoicePainter extends CustomPainter {
  _ChoicePainter({required this.glow, required this.on, required this.held, required this.colors}) : super(repaint: glow);

  final ValueNotifier<RingGlow> glow;
  final bool on;
  final bool held;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final u = r / 140;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13 * u
        ..color = StillsetColors.surfaceRaised,
    );
    if (!on) return;
    glow.value.paint(canvas, size, colors);
    final at = glow.value.at;
    final dot = c + Offset(math.sin(at), -math.cos(at)) * r;
    canvas.drawCircle(
      dot + Offset(0, u),
      (held ? 17 : 11) * u,
      Paint()
        ..color = const Color(0xAA000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(dot, (held ? 17 : 11) * u, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ChoicePainter old) => old.on != on || old.held != held || old.colors != colors || old.glow != glow;
}
