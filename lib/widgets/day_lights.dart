import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'ring_glow.dart';

/// How lit each of the seven days on a ring is, from 0 to 1. They light up
/// fast and go out slowly, so that a finger leaves a trail.
class DayLights {
  DayLights(TickerProvider vsync, double Function(int day) level)
      : days = [for (var i = 0; i < 7; i++) AnimationController(vsync: vsync, value: level(i))];

  final List<AnimationController> days;

  /// A day that is not on, under the finger.
  static const passing = .5;

  /// How far the light of a day goes into the ones beside it, in days. Two in
  /// a row add up to a full light.
  static const _fade = .28;

  Listenable get listenable => Listenable.merge(days);

  double operator [](int day) => days[day].value;

  /// From 0 to 1 as a day goes from [passing] to full.
  double full(int day) => ((this[day] - passing) / (1 - passing)).clamp(0, 1);

  void go(double Function(int day) level, {required bool still}) {
    for (final (i, day) in days.indexed) {
      final to = level(i);
      if (still) {
        day.value = to;
      } else {
        day.animateTo(to, duration: Duration(milliseconds: to > day.value ? 180 : 550), curve: Curves.easeOut);
      }
    }
  }

  void dispose() {
    for (final day in days) {
      day.dispose();
    }
  }

  /// The light at [at], in days from the start of the first one.
  double _at(double at) {
    var sum = 0.0;
    for (var i = 0; i < 7; i++) {
      final away = ((at - i - .5 + 3.5) % 7 - 3.5).abs();
      sum += this[i] * ((.5 + _fade - away) / (2 * _fade)).clamp(0, 1);
    }
    return math.min(1, sum);
  }

  /// With [whole] at 1 the ring is lit all the way round; at 0 only its days
  /// are. [turned] is how much of it has come in, clockwise from the top.
  void paint(Canvas canvas, Size size, List<Color> colors, {double whole = 0, double turned = 1}) {
    if (whole == 0 && days.every((day) => day.value == 0)) return;
    const each = 16;
    const points = 7 * each;
    double alpha(int i) {
      final come = turned >= 1 ? 1.0 : ((turned * 7 - i / each) / _fade).clamp(0.0, 1.0);
      final light = _at(i / each) * come;
      return light + (1 - light) * whole;
    }

    paintRingLight(
      canvas,
      size,
      colors,
      alphas: [for (var i = 0; i <= points; i++) alpha(i)],
      stops: [for (var i = 0; i <= points; i++) i / points],
    );
  }
}
