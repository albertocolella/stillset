import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'launch_ring.dart';

/// Puts a screen in the shade while the first launch leads through it, but
/// for its [GuideSpot]s and the text field being typed in. Only a look:
/// what is in the shade can be read, tapped and scrolled as ever. With no
/// spot in sight there is no shade.
///
/// A screen always arrives in full light, so that everything on it is seen
/// and can be used; the shade falls [pause] later, with the halo. It waits
/// longer for someone who is already touching, scrolling or typing.
class GuideVeil extends StatefulWidget {
  const GuideVeil({super.key, required this.active, this.shade = 0.68, required this.child});

  /// Whether the first launch is leading through [child].
  final bool active;
  final Widget child;

  /// How much of the screen's own light the shade takes away.
  final double shade;

  /// How long a screen stays in full light once it has arrived.
  static const pause = Duration(milliseconds: 1000);

  /// How much of the shade around [context] has fallen, from 0 to 1; always
  /// 1 where there is none. Halos come up with it.
  static Animation<double> fallOf(BuildContext context) =>
      context.findAncestorStateOfType<_GuideVeilState>()?._fall ?? kAlwaysCompleteAnimation;

  /// Whether the screen on top is one the first launch leads through, with
  /// no dialog or sheet over it.
  static bool get onTop => _GuideVeilState._mounted.any((v) => v.widget.active && v._current);

  @override
  State<GuideVeil> createState() => _GuideVeilState();
}

/// Sent by something that moves by itself on a screen: the shade falls only
/// once it is still.
class GuideMotion extends Notification {
  const GuideMotion();
}

/// An opening in the shade.
class _Light {
  _Light(this.rect, this.level) : from = level;

  RRect rect;

  /// How open it is, from 0 to 1, now and when it last began to change.
  double level;
  double from;
  bool on = true;
}

class _GuideVeilState extends State<GuideVeil> with TickerProviderStateMixin {
  static final _mounted = <_GuideVeilState>{};

  final _content = GlobalKey();
  final _spots = <_GuideSpotState>{};
  final _moved = _Signal();

  /// The time in full light. It is a wait and not a movement: it lasts as
  /// long when the phone's animations are off.
  late final _wait = AnimationController(
    vsync: this,
    duration: GuideVeil.pause,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _still ? _fade.value = 1 : _fade.forward();
    });
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    reverseDuration: const Duration(milliseconds: 350),
  );
  late final _fall = CurvedAnimation(parent: _fade, curve: Curves.easeInOut);

  /// Moves the light from one spot to the next, under a shade that stays.
  late final AnimationController _shift = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  /// The openings, by spot or text field. They stay while the shade goes
  /// away, so it doesn't close on what was lit.
  final _lights = <Object, _Light>{};
  bool _watching = false;

  /// The fingers on the screen.
  final _fingers = <int>{};

  /// Whether this is the screen on top, and whether animations are off.
  bool _current = true;
  bool _still = false;
  ModalRoute<Object?>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _current = ModalRoute.isCurrentOf(context) ?? true;
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void initState() {
    super.initState();
    _mounted.add(this);
    _shift.addListener(_onShift);
    _watch();
  }

  @override
  void didUpdateWidget(GuideVeil old) {
    super.didUpdateWidget(old);
    _watch();
  }

  @override
  void dispose() {
    _mounted.remove(this);
    _wait.dispose();
    _fall.dispose();
    _fade.dispose();
    _shift.dispose();
    _moved.dispose();
    super.dispose();
  }

  void _onShift() {
    final t = Curves.easeInOut.transform(_shift.value);
    for (final l in _lights.values) {
      l.level = l.from + ((l.on ? 1 : 0) - l.from) * t;
    }
    if (_shift.isCompleted) _lights.removeWhere((_, l) => !l.on);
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
    if (widget.active && !_current) {
      _wait.reset();
      // Wholly covered by another screen: it will arrive again, in full
      // light. Under a dialog or a sheet the shade stays as it was.
      // Resetting it asks for another frame even when nothing changes.
      if ((_route?.secondaryAnimation?.isCompleted ?? false) && !_fade.isDismissed) _fade.reset();
      return;
    }
    final now = widget.active ? _measure() : const <Object, RRect>{};
    if (now.isEmpty) {
      _wait.reset();
      if (_still) {
        if (!_fade.isDismissed) _fade.value = 0;
      } else if (_fade.isForwardOrCompleted) {
        _fade.reverse();
      }
      return;
    }
    if (!_fade.isForwardOrCompleted) {
      if (!_arrived || _fingers.isNotEmpty || _fieldTypedIn() != null) {
        _wait.reset();
      } else if (!_wait.isAnimating) {
        _wait.forward(from: _wait.isCompleted ? 0 : null);
      }
    }
    _light(now);
  }

  /// The screen is in its place, with nothing left over it.
  bool get _arrived =>
      LaunchRing.isOver(context) &&
      (_route?.animation?.isCompleted ?? true) &&
      (_route?.secondaryAnimation?.isDismissed ?? true);

  /// Starts the wait again: the person is doing something. With no effect
  /// once the shade has begun to fall.
  void _waitAgain() {
    if (!widget.active || _fade.isForwardOrCompleted) return;
    _wait.reset();
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Something is moving by itself: just a moment more, after it.
  void _waitForMotion() {
    if (_wait.value > 0.7) _wait.value = 0.7;
  }

  /// Opens the shade on the spots in [now], and closes it on the others.
  void _light(Map<Object, RRect> now) {
    final changed = now.keys.any((k) => !(_lights[k]?.on ?? false)) ||
        _lights.entries.any((l) => l.value.on && !now.containsKey(l.key));
    if (!changed) {
      var moved = false;
      for (final MapEntry(:key, :value) in now.entries) {
        final l = _lights[key]!;
        moved |= l.rect != value;
        l.rect = value;
      }
      if (moved) _moved.send();
      return;
    }
    for (final MapEntry(:key, :value) in now.entries) {
      _lights.putIfAbsent(key, () => _Light(value, 0));
    }
    for (final MapEntry(:key, value: l) in _lights.entries) {
      l.on = now.containsKey(key);
      l.from = l.level;
    }
    _still || _fade.isDismissed ? _shift.value = 1 : _shift.forward(from: 0);
    _moved.send();
  }

  /// The spots now, in the coordinates of the screen.
  Map<Object, RRect> _measure() {
    final screen = _content.currentContext?.findRenderObject();
    if (screen is! RenderBox || !screen.hasSize) return const {};
    final typing = _fieldTypedIn();
    final typingSpot = typing?.findAncestorStateOfType<_GuideSpotState>();
    // A spot in another one, like a halo in its section, opens the outer one.
    final open = {
      for (final s in _spots)
        if (s.widget.on) s.outermost,
      ?typingSpot?.outermost,
    };
    return {
      for (final s in open) s: ?_rectOf(s.context, screen, s.widget.radius),
      if (typing != null && typingSpot == null) typing: ?_rectOf(typing, screen, 16),
    };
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

  /// The openings, with the spots as they are laid out in this very frame,
  /// so that the shade follows a scroll without lagging.
  Iterable<_Light> _lightsToPaint() {
    if (widget.active && _current) {
      for (final MapEntry(:key, :value) in _measure().entries) {
        _lights[key]?.rect = value;
      }
    }
    return _lights.values;
  }

  @override
  Widget build(BuildContext context) {
    // The stack stays when the guide is over: taking it away would rebuild
    // the screen from scratch.
    return NotificationListener<Notification>(
      onNotification: (n) {
        if (n is ScrollUpdateNotification) {
          _moved.send();
          _waitAgain();
        } else if (n is GuideMotion) {
          _waitForMotion();
        }
        return false;
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (e) {
          _fingers.add(e.pointer);
          _waitAgain();
        },
        onPointerUp: _lift,
        onPointerCancel: _lift,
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
      ),
    );
  }

  void _lift(PointerEvent e) {
    _fingers.remove(e.pointer);
    _waitAgain();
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
  _VeilPainter(this.veil) : super(repaint: Listenable.merge([veil._fall, veil._shift, veil._moved]));

  final _GuideVeilState veil;

  /// The light runs a little past each spot, for its halo, and fades out.
  static const _margin = 9.0;
  static const _softness = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final shade = veil.widget.shade * veil._fall.value;
    if (shade == 0) return;
    final screen = Offset.zero & size;
    canvas.saveLayer(screen, Paint());
    canvas.drawRect(screen, Paint()..color = StillsetColors.background.withValues(alpha: shade));
    for (final light in veil._lightsToPaint()) {
      canvas.drawRRect(
        light.rect.inflate(_margin),
        Paint()
          ..color = Colors.black.withValues(alpha: light.level)
          ..blendMode = BlendMode.dstOut
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _softness),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VeilPainter old) => old.veil != veil;
}
