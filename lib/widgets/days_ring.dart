import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// The days to train on, tapped on the workout's ring: each lights up its
/// part of it. Until the first one, the days pulse in turn.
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

class _DaysRingState extends State<DaysRing> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));
  late bool _touched = widget.chosen.isNotEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _touched || MediaQuery.disableAnimationsOf(context) ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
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
    required this.colors,
    required this.accent,
    required this.text,
    required this.scaler,
  }) : super(repaint: pulse);

  final List<String> letters;
  final List<String> names;
  final Set<int> chosen;
  final ValueChanged<int> onTap;
  final Animation<double> pulse;
  final List<Color> colors;
  final Color accent;
  final TextStyle text;
  final TextScaler scaler;

  static Offset _centre(Size size, int day) {
    final angle = (day + .5) * WeekRing.day;
    return size.center(Offset.zero) + Offset(math.sin(angle), -math.cos(angle)) * ProgressRing.radius(size) * 105 / 140;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final u = r / 140;
    final rect = Rect.fromCircle(center: c, radius: r);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, line..color = StillsetColors.surfaceRaised);
    line
      ..color = Colors.white
      ..shader = StillsetGradients.of(colors).createShader(rect.deflate(25 * u));
    for (var i = 0; i < 7; i++) {
      final on = chosen.contains(i);
      final centre = _centre(size, i);
      if (on) {
        // Two days in a row join up.
        final from = chosen.contains((i + 6) % 7) ? 0 : .09;
        final to = chosen.contains((i + 1) % 7) ? 0 : .09;
        canvas.drawArc(rect, i * WeekRing.day - math.pi / 2 + from, WeekRing.day - from - to, false, line);
        canvas.drawCircle(centre, 21 * u, Paint()..color = accent);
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
            text.copyWith(fontSize: 19 * u, height: 1, color: on ? StillsetColors.background : StillsetColors.textSoft),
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
