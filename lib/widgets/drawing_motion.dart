import 'dart:math' as math;
import 'dart:typed_data';

/// The movement between the poses of a drawing: played slowly, a dozen poses
/// alone would go in jerks.
///
/// Two poses in a row share no points, because each is the outline of a figure
/// drawn anew. So every point of the lines looks for its place on the next pose,
/// near and running in the same direction, together with the points around it:
/// from far first, then closer and closer.

/// A path as points: [verbs] says how many each command takes, 0 for a move, 1
/// for a line and 3 for a curve.
class Outline {
  Outline(this.verbs, this.points);

  /// Reads the only three SVG commands the drawings use: M (move to), l and
  /// c (line and curve, relative). The z that ends a muscle is skipped: filling
  /// closes the shape anyway.
  factory Outline.parse(String d) {
    final verbs = <int>[];
    final points = <double>[];
    var x = 0.0, y = 0.0;
    for (final m in _command.allMatches(d)) {
      final n = [for (final v in _number.allMatches(m[2]!)) double.parse(v[0]!)];
      if (m[1] == 'M') x = y = 0;
      for (var i = 0; i + 1 < n.length; i += 2) {
        points
          ..add(x + n[i])
          ..add(y + n[i + 1]);
      }
      x = points[points.length - 2];
      y = points.last;
      verbs.add(switch (m[1]) { 'M' => 0, 'l' => 1, _ => 3 });
    }
    return Outline(Uint8List.fromList(verbs), Float32List.fromList(points));
  }

  static final _command = RegExp(r'([Mlc])([^Mlc]*)');
  static final _number = RegExp(r'-?(?:\d+\.?\d*|\.\d+)');

  final Uint8List verbs;
  final Float32List points;
}

/// Where the points of two poses in a row go: for each path of the first, the
/// way to the second, and back.
typedef Steps = ({List<Float32List> there, List<Float32List> back});

/// The steps from each of [poses] to the next. A pose is its paths, the lines
/// first; the others follow them. Null where the two are too different to find
/// the way: better the bare poses than a broken figure.
List<Steps?> stepsBetween(List<List<String>> poses) {
  final outlines = [for (final p in poses) [for (final d in p) Outline.parse(d)]];
  final samples = [for (final p in outlines) _Samples(p.first)];
  return [
    for (var i = 0; i + 1 < poses.length; i++) _steps(outlines[i], outlines[i + 1], samples[i], samples[i + 1]),
  ];
}

/// How far apart, on the 512 canvas, the two halves of a step can be where
/// they meet.
const _tolerance = 9.0;

Steps? _steps(List<Outline> a, List<Outline> b, _Samples from, _Samples to) {
  if (from.length == 0 || to.length == 0) return null;
  final there = _flow(from, to), back = _flow(to, from);
  if (_gap(from, there, to, back) > _tolerance || _gap(to, back, from, there) > _tolerance) return null;
  return (
    there: [for (final o in a) _follow(o.points, from, there)],
    back: [for (final o in b) _follow(o.points, to, back)],
  );
}

/// Points along the lines, with the direction the line has there.
class _Samples {
  _Samples(Outline outline) {
    final p = outline.points;
    final xs = <double>[], ys = <double>[], cs = <double>[], ss = <double>[];
    var at = 0;
    for (final verb in outline.verbs) {
      if (verb > 0) {
        double px(int k) => p[at - 2 + 2 * k];
        double py(int k) => p[at - 1 + 2 * k];
        final dx = px(verb) - px(0), dy = py(verb) - py(0);
        final n = (math.sqrt(dx * dx + dy * dy) / _every).ceil().clamp(1, 100);
        for (var i = 0; i < n; i++) {
          final t = (i + .5) / n, u = 1 - t;
          var x = px(0) + dx * t, y = py(0) + dy * t, tx = dx, ty = dy;
          if (verb == 3) {
            final k0 = u * u * u, k1 = 3 * u * u * t, k2 = 3 * u * t * t, k3 = t * t * t;
            x = k0 * px(0) + k1 * px(1) + k2 * px(2) + k3 * px(3);
            y = k0 * py(0) + k1 * py(1) + k2 * py(2) + k3 * py(3);
            tx = u * u * (px(1) - px(0)) + 2 * u * t * (px(2) - px(1)) + t * t * (px(3) - px(2));
            ty = u * u * (py(1) - py(0)) + 2 * u * t * (py(2) - py(1)) + t * t * (py(3) - py(2));
          }
          // Twice the angle: a line has no front and back.
          final l = math.max(tx * tx + ty * ty, 1e-9);
          xs.add(x);
          ys.add(y);
          cs.add((tx * tx - ty * ty) / l * _turn);
          ss.add(2 * tx * ty / l * _turn);
        }
      }
      at += 2 * math.max(verb, 1);
    }
    x = Float64List.fromList(xs);
    y = Float64List.fromList(ys);
    c = Float64List.fromList(cs);
    s = Float64List.fromList(ss);
  }

  static const _every = 8.0;

  /// How much a different direction counts, as distance.
  static const _turn = 14.0;

  late final Float64List x, y, c, s;
  int get length => x.length;
}

Float64List _flow(_Samples a, _Samples b) {
  final n = a.length, m = b.length;
  var move = Float64List(2 * n);
  final wish = Float64List(2 * n), trust = Float64List(n);
  for (final radius in const [120.0, 80.0, 50.0, 32.0, 20.0, 12.0, 8.0]) {
    // From far, some of the points are enough: the others follow them.
    final skip = radius >= 50 ? 4 : radius >= 20 ? 2 : 1;
    for (var round = 0; round < 2; round++) {
      final slack = radius * .6 + 4;
      for (var i = 0; i < n; i += skip) {
        final x = a.x[i] + move[2 * i], y = a.y[i] + move[2 * i + 1], c = a.c[i], s = a.s[i];
        var best = double.infinity;
        var j = 0;
        for (var k = 0; k < m; k++) {
          final dx = b.x[k] - x, dy = b.y[k] - y;
          var d = dx * dx + dy * dy;
          if (d >= best) continue;
          final dc = b.c[k] - c, ds = b.s[k] - s;
          d += dc * dc + ds * ds;
          if (d < best) {
            best = d;
            j = k;
          }
        }
        wish[2 * i] = b.x[j] - a.x[i];
        wish[2 * i + 1] = b.y[j] - a.y[i];
        trust[i] = math.exp(-best / (slack * slack)) + 1e-3;
      }
      final next = Float64List(2 * n);
      final reach = radius * radius;
      for (var i = 0; i < n; i += round == 0 ? skip : 1) {
        final x = a.x[i], y = a.y[i];
        var sum = 1e-9, sx = move[2 * i] * sum, sy = move[2 * i + 1] * sum;
        for (var k = 0; k < n; k += skip) {
          final dx = a.x[k] - x, dy = a.y[k] - y, d = dx * dx + dy * dy;
          if (d > reach) continue;
          final w = trust[k] * math.exp(-4 * d / reach);
          sum += w;
          sx += w * wish[2 * k];
          sy += w * wish[2 * k + 1];
        }
        next[2 * i] = sx / sum;
        next[2 * i + 1] = sy / sum;
      }
      move = next;
    }
  }
  return move;
}

/// The distance, at half way, that all but a few points of [a] are within.
double _gap(_Samples a, Float64List there, _Samples b, Float64List back) {
  final gaps = Float64List(a.length);
  for (var i = 0; i < a.length; i++) {
    final x = a.x[i] + there[2 * i] / 2, y = a.y[i] + there[2 * i + 1] / 2;
    var best = double.infinity;
    for (var k = 0; k < b.length; k++) {
      final dx = b.x[k] + back[2 * k] / 2 - x, dy = b.y[k] + back[2 * k + 1] / 2 - y, d = dx * dx + dy * dy;
      if (d < best) best = d;
    }
    gaps[i] = best;
  }
  gaps.sort();
  return math.sqrt(gaps[(gaps.length * .97).floor()]);
}

/// Moves the [points] of a path like the samples nearest to them.
Float32List _follow(Float32List points, _Samples near, Float64List move) {
  final out = Float32List(points.length);
  final far = Float64List(near.length);
  for (var i = 0; i < points.length; i += 2) {
    var least = double.infinity;
    for (var k = 0; k < near.length; k++) {
      final dx = near.x[k] - points[i], dy = near.y[k] - points[i + 1];
      far[k] = dx * dx + dy * dy;
      if (far[k] < least) least = far[k];
    }
    var sum = 0.0, x = 0.0, y = 0.0;
    for (var k = 0; k < near.length; k++) {
      final d = (far[k] - least) / 72;
      if (d > 6) continue;
      final w = math.exp(-d);
      sum += w;
      x += w * move[2 * k];
      y += w * move[2 * k + 1];
    }
    out[i] = x / sum;
    out[i + 1] = y / sum;
  }
  return out;
}
