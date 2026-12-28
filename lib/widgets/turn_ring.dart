import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'workout_visuals.dart';

/// A [ProgressRing] for a time that runs, turned with a finger like a kitchen
/// timer: back for more time, on for less, so the white dot always goes with
/// the finger. A turn has twelve notches, worth more when there is more time
/// left (see [notchFor]). A touch alone changes nothing.
class TurnRing extends StatefulWidget {
  const TurnRing({
    super.key,
    required this.progress,
    required this.colors,
    required this.left,
    required this.onHold,
    required this.onLeft,
    required this.onRelease,
    required this.label,
    required this.format,
    required this.builder,
    this.paused = false,
  });

  final double progress;
  final List<Color> colors;
  final bool paused;

  /// The time left.
  final Duration left;

  /// A finger is on the ring: the time stands still until [onRelease].
  final VoidCallback onHold;
  final VoidCallback onRelease;

  /// The time left that was chosen, one call for each notch.
  final ValueChanged<Duration> onLeft;

  /// For screen readers, that change the time as with any slider.
  final String label;
  final String Function(Duration) format;

  /// What the ring holds, with the time added (or taken away) while it turns.
  final Widget Function(BuildContext context, Duration? change) builder;

  static const _notch = math.pi / 6;

  /// Less than this is a finger that rests, not one that turns.
  static const _still = 0.14;
  static const _min = Duration(seconds: 5);
  static const _max = Duration(hours: 4);

  /// How much one notch is worth with [left] to go.
  static Duration notchFor(Duration left) => switch (left.inSeconds) {
        < 4 * 60 => const Duration(seconds: 5),
        < 15 * 60 => const Duration(minutes: 1),
        _ => const Duration(minutes: 5),
      };

  /// [from] with [notches] more (or fewer), on a round time.
  static Duration turned(Duration from, int notches, Duration notch) {
    if (notches == 0) return from;
    final round = const Duration(seconds: 5) * (from.inMilliseconds / 5000).round();
    var next = round + notch * notches;
    if (next < _min) next = _min;
    if (next > _max) next = _max;
    // With a few seconds left, turning on doesn't give time back.
    if (notches < 0 && next > from) return from;
    return next;
  }

  @override
  State<TurnRing> createState() => _TurnRingState();
}

class _TurnRingState extends State<TurnRing> {
  int? _pointer;
  bool _turning = false;

  /// Where the finger went down and where it is, clockwise from the top, and
  /// how far it has turned since.
  double _start = 0;
  double _at = 0;
  double _sum = 0;
  Duration _from = Duration.zero;
  Duration _chosen = Duration.zero;
  Duration _notch = Duration.zero;

  Offset _fromCentre(Offset local) => local - context.size!.center(Offset.zero);

  static double _angle(Offset d) => math.atan2(d.dx, -d.dy);

  void _down(PointerDownEvent e) {
    if (_pointer != null) return;
    final d = _fromCentre(e.localPosition);
    // On the ring, with room for large fingers; not on the number in it.
    if ((d.distance - ProgressRing.radius(context.size!)).abs() > 30) return;
    _pointer = e.pointer;
    _turning = false;
    _start = _at = _angle(d);
    _sum = 0;
    _from = _chosen = widget.left;
    _notch = TurnRing.notchFor(_from);
    widget.onHold();
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer || !mounted) return;
    final now = _angle(_fromCentre(e.localPosition));
    final step = now - _at;
    _at = now;
    _sum += math.atan2(math.sin(step), math.cos(step));
    if (!_turning && _sum.abs() < TurnRing._still) return;
    _turning = true;
    // No further than the time there is to take away.
    _sum = math.min(_sum, (_from.inMilliseconds / _notch.inMilliseconds).ceil() * TurnRing._notch);
    final next = TurnRing.turned(_from, -(_sum / TurnRing._notch).round(), _notch);
    if (next != _chosen) {
      _chosen = next;
      widget.onLeft(next);
    }
    setState(() {});
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer || !mounted) return;
    setState(() {
      _pointer = null;
      _turning = false;
    });
    widget.onRelease();
  }

  @override
  Widget build(BuildContext context) {
    final notch = TurnRing.notchFor(widget.left);
    final more = TurnRing.turned(widget.left, 1, notch);
    final less = TurnRing.turned(widget.left, -1, notch);
    void choose(Duration left) {
      widget.onHold();
      widget.onLeft(left);
      widget.onRelease();
    }

    return Semantics(
      slider: true,
      label: widget.label,
      value: widget.format(widget.left),
      increasedValue: widget.format(more),
      decreasedValue: widget.format(less),
      onIncrease: () => choose(more),
      onDecrease: () => choose(less),
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: _move,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: ProgressRing(
          progress: widget.progress,
          colors: widget.colors,
          paused: widget.paused,
          thumb: true,
          turn: _turning ? RingTurn(from: _start, by: _sum) : null,
          child: Builder(builder: (context) => widget.builder(context, _turning ? _chosen - _from : null)),
        ),
      ),
    );
  }
}
