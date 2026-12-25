import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// Puts a screen in the shade while the first launch leads through it, but
/// for its [GuideSpot]s and the text field being typed in. Only a look:
/// what is in the shade can be read, tapped and scrolled as ever. With no
/// spot in sight there is no shade.
class GuideVeil extends StatefulWidget {
  const GuideVeil({super.key, required this.active, this.shade = 0.68, required this.child});

  /// Whether the first launch is leading through [child].
  final bool active;
  final Widget child;

  /// How much of the screen's own light the shade takes away.
  final double shade;

  @override
  State<GuideVeil> createState() => _GuideVeilState();
}

class _GuideVeilState extends State<GuideVeil> with SingleTickerProviderStateMixin {
  final _content = GlobalKey();
  final _spots = <_GuideSpotState>{};
  final _moved = _Signal();
  late final _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  /// Where the shade opened the last time it was painted. Kept while it
  /// fades away, so it doesn't close on what was lit.
  List<RRect> _holes = const [];
  bool _watching = false;

  /// Whether this is the screen on top, and whether animations are off.
  bool _current = true;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) ?? true;
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void initState() {
    super.initState();
    _watch();
  }

  @override
  void didUpdateWidget(GuideVeil old) {
    super.didUpdateWidget(old);
    _watch();
  }

  @override
  void dispose() {
    _fade.dispose();
    _moved.dispose();
    super.dispose();
  }

  /// Checks the spots after every frame drawn while [GuideVeil.active]. It
  /// asks for no frames of its own.
  void _watch() {
    if (_watching || !widget.active && _fade.isDismissed) return;
    _watching = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _watching = false;
      if (!mounted) return;
      _check();
      _watch();
    });
  }

  void _check() {
    // Under another screen, or on its way there, it stays as it was.
    if (widget.active && !_current) return;
    final now = widget.active ? _measure() : const <RRect>[];
    final shown = now.isNotEmpty;
    if (_still) {
      // Setting it asks for another frame even when nothing changes.
      if (_fade.value != (shown ? 1 : 0)) _fade.value = shown ? 1 : 0;
    } else if (shown && !_fade.isForwardOrCompleted) {
      _fade.forward();
    } else if (!shown && _fade.isForwardOrCompleted) {
      _fade.reverse();
    }
    if (shown && !listEquals(now, _holes)) _moved.send();
  }

  /// The spots now, in the coordinates of the screen.
  List<RRect> _measure() {
    final screen = _content.currentContext?.findRenderObject();
    if (screen is! RenderBox || !screen.hasSize) return const [];
    final typing = _fieldTypedIn();
    final typingSpot = typing?.findAncestorStateOfType<_GuideSpotState>();
    // A spot in another one, like a halo in its section, opens the outer one.
    final open = {
      for (final s in _spots)
        if (s.widget.on) s.outermost,
      ?typingSpot?.outermost,
    };
    return [
      for (final s in open) ?_rectOf(s.context, screen, s.widget.radius),
      if (typing != null && typingSpot == null) ?_rectOf(typing, screen, 16),
    ];
  }

  /// The text field of this screen with the focus, whole.
  BuildContext? _fieldTypedIn() {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || focused.findAncestorStateOfType<_GuideVeilState>() != this) return null;
    BuildContext? field;
    focused.visitAncestorElements((e) {
      if (e.widget is TextField) field = e;
      return field == null && e.widget is! GuideVeil;
    });
    return field;
  }

  static RRect? _rectOf(BuildContext context, RenderBox screen, double radius) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    var rect = MatrixUtils.transformRect(box.getTransformTo(screen), Offset.zero & box.size);
    // Only the part that hasn't scrolled out of its list.
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport is RenderBox) {
      final list = viewport as RenderBox;
      rect = rect.intersect(MatrixUtils.transformRect(list.getTransformTo(screen), Offset.zero & list.size));
    }
    rect = rect.intersect(Offset.zero & screen.size);
    return rect.width <= 0 || rect.height <= 0 ? null : RRect.fromRectAndRadius(rect, Radius.circular(radius));
  }

  /// The spots as they are laid out in this very frame, so that the shade
  /// follows a scroll without lagging.
  List<RRect> _holesToPaint() {
    if (widget.active && _current) {
      final now = _measure();
      if (now.isNotEmpty) _holes = now;
    }
    return _holes;
  }

  @override
  Widget build(BuildContext context) {
    // The stack stays when the guide is over: taking it away would rebuild
    // the screen from scratch.
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (_) {
        _moved.send();
        return false;
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          KeyedSubtree(key: _content, child: widget.child),
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  key: const Key('guide.veil'),
                  painter: _VeilPainter(this),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Signal extends ChangeNotifier {
  void send() => notifyListeners();
}

/// A part of the screen that the [GuideVeil] around leaves in full light
/// while [on], and whenever a halo or the text field being typed in is
/// inside it: a field with its label, or a list to choose from.
class GuideSpot extends StatefulWidget {
  const GuideSpot({super.key, this.on = false, this.radius = 16, required this.child});

  final bool on;
  final double radius;
  final Widget child;

  @override
  State<GuideSpot> createState() => _GuideSpotState();
}

class _GuideSpotState extends State<GuideSpot> {
  _GuideVeilState? _veil;

  _GuideSpotState get outermost {
    final outer = context.findAncestorStateOfType<_GuideSpotState>();
    return outer == null ? this : outer.outermost;
  }

  @override
  void activate() {
    super.activate();
    _join();
  }

  @override
  void initState() {
    super.initState();
    _join();
  }

  @override
  void deactivate() {
    _veil?._spots.remove(this);
    super.deactivate();
  }

  void _join() => _veil = context.findAncestorStateOfType<_GuideVeilState>()?.._spots.add(this);

  @override
  Widget build(BuildContext context) => widget.child;
}

class _VeilPainter extends CustomPainter {
  _VeilPainter(this.veil) : super(repaint: Listenable.merge([veil._fade, veil._moved]));

  final _GuideVeilState veil;

  /// The light runs a little past each spot, for its halo, and fades out.
  static const _margin = 9.0;
  static const _softness = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final shade = veil.widget.shade * veil._fade.value;
    if (shade == 0) return;
    final screen = Offset.zero & size;
    canvas.saveLayer(screen, Paint());
    canvas.drawRect(screen, Paint()..color = StillsetColors.background.withValues(alpha: shade));
    final light = Paint()
      ..blendMode = BlendMode.dstOut
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _softness);
    for (final hole in veil._holesToPaint()) {
      canvas.drawRRect(hole.inflate(_margin), light);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VeilPainter old) => old.veil != veil;
}
