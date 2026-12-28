import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'ring_glow.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// The days to train on, chosen on the workout's ring: the one where the
/// finger lifts lights up its part of it, that fades into the next ones, or
/// goes out if it was on. Only the chosen days have their letter, and the one
/// under the finger; a tap in the middle shows them all for a while. Until the
/// first touch they show in turn.
class DaysRing extends StatefulWidget {
  const DaysRing({super.key, required this.letters, required this.names, required this.chosen, required this.onChanged, required this.child});

  /// From Monday to Sunday, 0 to 6 as all the days here.
  final List<String> letters;

  /// For screen readers.
  final List<String> names;
  final Set<int> chosen;
  final ValueChanged<Set<int>> onChanged;
  final Widget child;

  @override
  State<DaysRing> createState() => _DaysRingState();
}

class _DaysRingState extends State<DaysRing> with TickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));
  late bool _touched = widget.chosen.isNotEmpty;

  /// The finger, and where it is: clockwise from the top.
  int? _pointer;
  double _at = 0;

  int? get _held => _pointer == null ? null : math.min(6, _at ~/ WeekRing.day);

  /// How lit each day is: 1 when chosen, [_passing] under the finger. They
  /// light up fast and go out slowly.
  static const _passing = .5;
  late final _lit = [
    for (var i = 0; i < 7; i++)
      AnimationController(vsync: this, value: widget.chosen.contains(i) ? 1 : 0),
  ];

  /// All the letters, for a while.
  late final _all = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  Timer? _hide;

  void _light() {
    final still = MediaQuery.disableAnimationsOf(context);
    for (final (i, day) in _lit.indexed) {
      final to = widget.chosen.contains(i) ? 1.0 : (i == _held ? _passing : 0.0);
      if (still) {
        day.value = to;
      } else {
        day.animateTo(to, duration: Duration(milliseconds: to > day.value ? 180 : 550), curve: Curves.easeOut);
      }
    }
  }

  @override
  void didUpdateWidget(DaysRing old) {
    super.didUpdateWidget(old);
    _light();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _touched || MediaQuery.disableAnimationsOf(context) ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _hide?.cancel();
    _all.dispose();
    _pulse.dispose();
    for (final day in _lit) {
      day.dispose();
    }
    super.dispose();
  }

  void _touch() {
    _touched = true;
    _pulse
      ..stop()
      ..value = 0;
  }

  void _toggle(int day) {
    HapticFeedback.selectionClick();
    _touch();
    widget.onChanged(widget.chosen.contains(day) ? ({...widget.chosen}..remove(day)) : {...widget.chosen, day});
  }

  Offset _fromCentre(Offset local) => local - context.size!.center(Offset.zero);

  /// On the ring or on a letter, not on the number in it.
  bool _onRing(Offset local) {
    final r = ProgressRing.radius(context.size!);
    final d = _fromCentre(local).distance;
    return d > r * .66 && d < r + 30;
  }

  void _follow(Offset local) {
    final d = _fromCentre(local);
    final before = _held;
    setState(() => _at = math.atan2(d.dx, -d.dy) % (2 * math.pi));
    if (_held == before) return;
    if (before != null) HapticFeedback.selectionClick();
    _light();
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || !_onRing(e.localPosition)) return;
    _touch();
    _showAll(false);
    _pointer = e.pointer;
    _follow(e.localPosition);
    _light();
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    final day = _held!;
    setState(() => _pointer = null);
    e is PointerUpEvent ? _toggle(day) : _light();
  }

  void _showAll(bool on) {
    _hide?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _all.value = on ? 1 : 0;
    } else {
      on ? _all.forward() : _all.reverse();
    }
    if (on) _hide = Timer(const Duration(seconds: 4), () => _showAll(false));
  }

  void _tapMiddle(TapUpDetails tap) {
    if (_onRing(tap.localPosition) || _fromCentre(tap.localPosition).distance > ProgressRing.radius(context.size!)) return;
    _touch();
    _showAll(_all.value == 0 || _all.status == AnimationStatus.reverse);
  }

  @override
  Widget build(BuildContext context) => RawGestureDetector(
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
          onPointerDown: _down,
          onPointerMove: (e) {
            if (e.pointer == _pointer) _follow(e.localPosition);
          },
          onPointerUp: _up,
          onPointerCancel: _up,
          child: CustomPaint(
            painter: _DaysPainter(
              letters: widget.letters,
              names: widget.names,
              chosen: widget.chosen,
              onTap: _toggle,
              pulse: _pulse,
              lit: _lit,
              all: _all,
              at: _pointer == null ? null : _at,
              colors: StillsetColors.set.work,
              accent: StillsetColors.work,
              text: DefaultTextStyle.of(context).style,
              scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: .46,
                  heightFactor: .36,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    // Two days may have the same letter.
                    child: switch (_held) {
                      final day? => ExcludeSemantics(child: Text(widget.names[day], style: StillsetFonts.heading(26))),
                      null => widget.child,
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _DaysPainter extends CustomPainter {
  _DaysPainter({
    required this.letters,
    required this.names,
    required this.chosen,
    required this.onTap,
    required this.pulse,
    required this.lit,
    required this.all,
    required this.at,
    required this.colors,
    required this.accent,
    required this.text,
    required this.scaler,
  }) : super(repaint: Listenable.merge([pulse, all, ...lit]));

  final List<String> letters;
  final List<String> names;
  final Set<int> chosen;
  final ValueChanged<int> onTap;
  final Animation<double> pulse;
  final List<Animation<double>> lit;
  final Animation<double> all;

  /// The angle of the white dot under the finger.
  final double? at;
  final List<Color> colors;
  final Color accent;
  final TextStyle text;
  final TextScaler scaler;

  static Offset _centre(Size size, int day) {
    final angle = (day + .5) * WeekRing.day;
    return size.center(Offset.zero) + Offset(math.sin(angle), -math.cos(angle)) * ProgressRing.radius(size) * 105 / 140;
  }

  /// How far the light of a day goes into the ones beside it, in days. Two in
  /// a row add up to a full light.
  static const _fade = .28;

  /// The light at [at], in days from the start of Monday.
  double _light(double at) {
    var sum = 0.0;
    for (var i = 0; i < 7; i++) {
      final away = ((at - i - .5 + 3.5) % 7 - 3.5).abs();
      sum += lit[i].value * ((.5 + _fade - away) / (2 * _fade)).clamp(0, 1);
    }
    return math.min(1, sum);
  }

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
    if (lit.any((day) => day.value > 0)) {
      const points = 7 * 16;
      paintRingLight(
        canvas,
        size,
        colors,
        alphas: [for (var i = 0; i <= points; i++) _light(i / 16)],
        stops: [for (var i = 0; i <= points; i++) i / points],
      );
    }
    for (var i = 0; i < 7; i++) {
      final centre = _centre(size, i);
      // The disc comes only with the choice.
      final light = ((lit[i].value - _DaysRingState._passing) / (1 - _DaysRingState._passing)).clamp(0.0, 1.0);
      final t = (pulse.value * 7 - i) / 1.4;
      final turn = t > 0 && t < 1 ? math.sin(math.pi * t) : 0.0;
      final seen = [math.min(1.0, lit[i].value / _DaysRingState._passing), all.value, turn].reduce(math.max);
      if (seen == 0) continue;
      if (light > 0) {
        canvas.drawCircle(centre, 21 * u, Paint()..color = accent.withValues(alpha: light));
      } else if (turn > 0) {
        canvas.drawCircle(centre, (15 + 13 * t) * u, Paint()..color = accent.withValues(alpha: .6 * turn));
      }
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        text: TextSpan(
          text: letters[i],
          style: StillsetFonts.weight(
            text.copyWith(fontSize: 19 * u, height: 1, color: Color.lerp(StillsetColors.textPrimary, StillsetColors.background, light)!.withValues(alpha: seen)),
            FontWeight.w600,
          ),
        ),
      )..layout();
      painter.paint(canvas, centre - painter.size.center(Offset.zero));
      painter.dispose();
    }
    if (at case final at?) paintRingDot(canvas, size, at, held: true);
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) => [
        for (var i = 0; i < 7; i++)
          CustomPainterSemantics(
            key: ValueKey(i),
            rect: Rect.fromCenter(center: _centre(size, i), width: 48, height: 48),
            properties: SemanticsProperties(
              label: names[i],
              checked: chosen.contains(i),
              textDirection: TextDirection.ltr,
              onTap: () => onTap(i),
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(_DaysPainter old) => old.chosen != chosen;

  @override
  bool shouldRepaint(_DaysPainter old) => true;
}
