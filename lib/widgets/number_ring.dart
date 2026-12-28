import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// The numbers a [NumberRing] goes through: [start] is at the top, and a
/// whole turn is worth [turn].
class RingScale {
  const RingScale({required this.start, required this.turn, required this.end, required this.mark, this.unit = '', this.tenths = false});

  final double start;
  final double turn;

  /// Where it ends; before [start] when the numbers go down, as years do.
  final double end;

  /// The numbers written inside, one every so many.
  final int mark;
  final String unit;

  /// Whether − and + move by a tenth. The finger goes by whole numbers.
  final bool tenths;

  int get _sign => end < start ? -1 : 1;
  double get _step => tenths ? .1 : 1;

  /// How far [value] is from the top, in turns.
  double turnsAt(double value) => (value - start) * _sign / turn;
  double get turns => turnsAt(end);
  double valueAt(double turns) => limited((start + _sign * turns * turn).roundToDouble());

  /// Within the ends, to one decimal.
  double limited(double value) =>
      (value.clamp(math.min(start, end), math.max(start, end)) * 10).roundToDouble() / 10;
}

/// A number chosen by turning the workout's ring. Nothing is chosen until it
/// is touched. − and + below adjust it, and a tap on it opens the keyboard.
class NumberRing extends StatefulWidget {
  const NumberRing({super.key, required this.scale, required this.label, required this.value, required this.onChanged, this.width = 300});

  final RingScale scale;

  /// What the number is, for screen readers and over the keyboard.
  final String label;
  final double? value;
  final ValueChanged<double> onChanged;
  final double width;

  /// Below the ring: − and +.
  static const buttons = 72.0;

  @override
  State<NumberRing> createState() => _NumberRingState();
}

class _NumberRingState extends State<NumberRing> {
  /// A finger this near before the top means the start, not a whole turn.
  static const _beforeTop = math.pi / 3;

  /// Less than this is a finger that rests, not one that turns.
  static const _still = .06;

  int? _pointer;
  double _at = 0;

  /// How far the finger has turned the ring, clockwise from the top.
  double _sum = 0;
  double _moved = 0;
  double _lowest = 0;
  Timer? _repeat;

  RingScale get _scale => widget.scale;

  @override
  void dispose() {
    _repeat?.cancel();
    super.dispose();
  }

  void _set(double value) {
    final next = _scale.limited(value);
    if (next == widget.value) return;
    HapticFeedback.selectionClick();
    widget.onChanged(next);
  }

  Offset _fromCentre(Offset local, Size size) => local - size.center(Offset.zero);

  bool _onRing(Offset local) {
    final size = Size.square(widget.width);
    return (_fromCentre(local, size).distance - ProgressRing.radius(size)).abs() <= 32;
  }

  static double _angle(Offset d) => math.atan2(d.dx, -d.dy);

  void _down(PointerDownEvent e) {
    if (_pointer != null || !_onRing(e.localPosition)) return;
    _pointer = e.pointer;
    _at = _angle(_fromCentre(e.localPosition, Size.square(widget.width)));
    final value = widget.value;
    if (value != null) {
      // A touch takes hold of it; only turning changes it.
      _sum = _scale.turnsAt(value) * 2 * math.pi;
      _moved = _lowest = 0;
    } else {
      _sum = _at < -_beforeTop ? _at + 2 * math.pi : _at;
      _lowest = math.min(0, _sum);
      _moved = 1;
      _set(_scale.valueAt(_sum / 2 / math.pi));
    }
    setState(() {});
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final now = _angle(_fromCentre(e.localPosition, Size.square(widget.width)));
    final step = math.atan2(math.sin(now - _at), math.cos(now - _at));
    _at = now;
    _sum = (_sum + step).clamp(_lowest, _scale.turns * 2 * math.pi);
    _moved += step;
    if (_moved.abs() >= _still) _set(_scale.valueAt(_sum / 2 / math.pi));
  }

  void _up(PointerEvent e) {
    if (e.pointer == _pointer) setState(() => _pointer = null);
  }

  /// One step up or down. The first one, for whoever can't turn the ring,
  /// starts from the middle of the first turn.
  void _step(int by) => _set(widget.value == null
      ? _scale.start + _scale._sign * (_scale.turn / 2).roundToDouble()
      : widget.value! + by * _scale._step);

  void _hold(int by) {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 70), (_) => _step(by));
  }

  void _release() => _repeat?.cancel();

  String _text(BuildContext context, double value) => _scale.tenths ? Fmt.of(context).number(value) : '${value.round()}';

  Future<void> _type() async {
    final controller = TextEditingController(text: _text(context, widget.value!));
    controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.label),
        content: TextField(
          key: const Key('ring.typed'),
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: _scale.tenths),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          decoration: InputDecoration(suffixText: _scale.unit),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
          TextButton(
            key: const Key('ring.typedOk'),
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(context.l10n.ok),
          ),
        ],
      ),
    );
    // The dialog still shows it while it closes.
    Timer(const Duration(seconds: 1), controller.dispose);
    final value = double.tryParse((typed ?? '').replaceAll(',', '.'));
    if (value != null && mounted) _set(value);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final value = widget.value;
    String read(double? v) => v == null ? l.turnTheRing : '${_text(context, v)} ${_scale.unit}'.trim();
    final unit = _scale._step;

    Widget button(IconData icon, String label, int by) => GestureDetector(
          onLongPressStart: value == null ? null : (_) => _hold(by),
          onLongPressEnd: (_) => _release(),
          onLongPressCancel: _release,
          child: IconButton(
            key: Key('ring.${by < 0 ? 'less' : 'more'}'),
            tooltip: null,
            onPressed: value == null ? null : () => _step(by),
            icon: Icon(icon, semanticLabel: label, size: 26),
            style: IconButton.styleFrom(
              fixedSize: const Size.square(56),
              backgroundColor: StillsetColors.surfaceRaised,
              disabledBackgroundColor: StillsetColors.surfaceRaised.withValues(alpha: .4),
              foregroundColor: StillsetColors.work,
              disabledForegroundColor: StillsetColors.textTertiary,
            ),
          ),
        );

    return Column(
      children: [
        SizedBox.square(
          dimension: widget.width,
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  slider: true,
                  label: widget.label,
                  value: read(value),
                  increasedValue: read(value == null ? null : _scale.limited(value + unit)),
                  decreasedValue: read(value == null ? null : _scale.limited(value - unit)),
                  onIncrease: () => _step(1),
                  onDecrease: () => _step(-1),
                  child: RawGestureDetector(
                    excludeFromSemantics: true,
                    gestures: {
                      // The page does not scroll with a finger that turns the ring.
                      RingTouch: GestureRecognizerFactoryWithHandlers<RingTouch>(() => RingTouch(_onRing), (_) {}),
                    },
                    child: Listener(
                      key: const Key('ring.number'),
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: _down,
                      onPointerMove: _move,
                      onPointerUp: _up,
                      onPointerCancel: _up,
                      child: CustomPaint(
                        painter: _DialPainter(
                          scale: _scale,
                          value: value,
                          held: _pointer != null,
                          colors: StillsetColors.set.work,
                          text: DefaultTextStyle.of(context).style,
                          scaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Center(
                child: SizedBox.square(
                  dimension: widget.width * .44,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: value == null
                        ? ExcludeSemantics(
                            child: SizedBox(
                              width: widget.width * .42,
                              child: Text(l.turnTheRing, textScaler: TextScaler.noScaling, textAlign: TextAlign.center, style: StillsetFonts.heading(20)),
                            ),
                          )
                        : InkWell(
                            key: const Key('ring.value'),
                            onTap: _type,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_text(context, value), style: StillsetFonts.heading(50).copyWith(height: 1.1)),
                                  if (_scale.unit.isNotEmpty)
                                    Text(_scale.unit, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: NumberRing.buttons,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              button(Icons.remove_rounded, l.less, -1),
              const SizedBox(width: 92),
              button(Icons.add_rounded, l.more, 1),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({required this.scale, required this.value, required this.held, required this.colors, required this.text, required this.scaler});

  final RingScale scale;
  final double? value;
  final bool held;
  final List<Color> colors;
  final TextStyle text;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final u = r / 140;
    const whole = 2 * math.pi;
    Offset on(double angle, double radius) => c + Offset(math.sin(angle), -math.cos(angle)) * radius * u;
    final turns = value == null ? null : scale.turnsAt(value!);

    for (var i = 0; i < 60; i++) {
      final angle = i / 60 * whole;
      canvas.drawLine(
        on(angle, 124),
        on(angle, i % 5 == 0 ? 116 : 120),
        Paint()
          ..color = turns != null && i / 60 <= turns ? colors[1] : StillsetColors.textTertiary
          ..strokeWidth = 2 * u
          ..strokeCap = StrokeCap.round,
      );
    }
    // On the second turn the numbers are the next ones.
    final round = turns != null && turns > 1 ? 1 : 0;
    for (var q = 0; q < scale.turn; q += scale.mark) {
      final at = q / scale.turn;
      if (at + round > scale.turns) continue;
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        text: TextSpan(
          text: '${scale.valueAt(at + round).round()}',
          style: StillsetFonts.weight(text.copyWith(fontSize: 13 * u, height: 1, color: StillsetColors.textSecondary), FontWeight.w600),
        ),
      )..layout();
      painter.paint(canvas, on(at * whole, 98) - painter.size.center(Offset.zero));
      painter.dispose();
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, stroke..color = StillsetColors.surfaceRaised);
    if (turns == null) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    Paint blended(double opacity) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13 * u
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: opacity)
      ..shader = StillsetGradients.of(colors).createShader(rect.deflate(25 * u));
    // After a whole turn, the one before stays under it.
    if (round == 1) canvas.drawCircle(c, r, blended(.4));
    final angle = (turns - round) * whole;
    if (angle > .01) canvas.drawArc(rect, -math.pi / 2, angle, false, blended(1));
    final dot = on(angle, 140);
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
  bool shouldRepaint(_DialPainter old) =>
      old.value != value || old.held != held || old.scale != scale || old.colors != colors || old.scaler != scaler;
}
