import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'ring_glow.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// The days to train on, tapped on the workout's ring: each lights up its
/// part of it, that fades into the next ones. Until the first one, the days pulse in turn.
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

  /// How lit each day is, from 0 to 1. They light up fast and go out slowly.
  late final _lit = [
    for (var i = 0; i < 7; i++)
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 220),
        reverseDuration: const Duration(milliseconds: 550),
        value: widget.chosen.contains(i) ? 1 : 0,
      ),
  ];

  @override
  void didUpdateWidget(DaysRing old) {
    super.didUpdateWidget(old);
    final still = MediaQuery.disableAnimationsOf(context);
    for (final (i, day) in _lit.indexed) {
      final on = widget.chosen.contains(i);
      if (still) {
        day.value = on ? 1 : 0;
      } else {
        on ? day.forward() : day.reverse();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _touched || MediaQuery.disableAnimationsOf(context) ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    for (final day in _lit) {
      day.dispose();
    }
    super.dispose();
  }

  void _toggle(int day) {
    HapticFeedback.selectionClick();
    _touched = true;
    _pulse
      ..stop()
      ..value = 0;
    widget.onChanged(widget.chosen.contains(day) ? ({...widget.chosen}..remove(day)) : {...widget.chosen, day});
  }

  void _tap(TapUpDetails details) {
    final d = details.localPosition - context.size!.center(Offset.zero);
    final r = ProgressRing.radius(context.size!);
    // On the ring or on a letter, not on the number in it.
    if (d.distance < r * .55 || d.distance > r + 30) return;
    _toggle(math.min(6, math.atan2(d.dx, -d.dy) % (2 * math.pi) ~/ WeekRing.day));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: _tap,
        child: CustomPaint(
          painter: _DaysPainter(
            letters: widget.letters,
            names: widget.names,
            chosen: widget.chosen,
            onTap: _toggle,
            pulse: _pulse,
            lit: _lit,
            colors: StillsetColors.set.work,
            accent: StillsetColors.work,
            text: DefaultTextStyle.of(context).style,
            scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
          ),
          child: AspectRatio(
            aspectRatio: 1,
            child: Center(
              child: FractionallySizedBox(
                widthFactor: .42,
                heightFactor: .36,
                child: FittedBox(fit: BoxFit.scaleDown, child: widget.child),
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
    required this.colors,
    required this.accent,
    required this.text,
    required this.scaler,
  }) : super(repaint: Listenable.merge([pulse, ...lit]));

  final List<String> letters;
  final List<String> names;
  final Set<int> chosen;
  final ValueChanged<int> onTap;
  final Animation<double> pulse;
  final List<Animation<double>> lit;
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
      sum += Curves.easeOut.transform(lit[i].value) * ((.5 + _fade - away) / (2 * _fade)).clamp(0, 1);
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
      final light = Curves.easeOut.transform(lit[i].value);
      if (light > 0) {
        canvas.drawCircle(centre, 21 * u, Paint()..color = accent.withValues(alpha: light));
      } else if (pulse.value > 0) {
        final t = (pulse.value * 7 - i) / 1.4;
        if (t > 0 && t < 1) {
          canvas.drawCircle(centre, (15 + 13 * t) * u, Paint()..color = accent.withValues(alpha: .6 * math.sin(math.pi * t)));
        }
      }
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        text: TextSpan(
          text: letters[i],
          style: StillsetFonts.weight(
            text.copyWith(fontSize: 19 * u, height: 1, color: Color.lerp(StillsetColors.textSoft, StillsetColors.background, light)),
            FontWeight.w600,
          ),
        ),
      )..layout();
      painter.paint(canvas, centre - painter.size.center(Offset.zero));
      painter.dispose();
    }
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
