import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/local_store.dart';
import 'guide_veil.dart';

/// Shows that a row can be swiped: once it is in view, it slides a little to
/// the left by itself, uncovers the edge of [background] and goes back. Put
/// around the row's [Dismissible], with the same background.
///
/// It does so once each time the screen is opened, until the person has
/// deleted such a row with a swipe ([AppState.swipeLearned]). It stays still
/// when the phone's animations are off.
class SwipePeek extends StatefulWidget {
  const SwipePeek({
    super.key,
    required this.row,
    required this.enabled,
    required this.background,
    required this.child,
    this.onShown,
  });

  final SwipeRow row;

  /// Whether this row is the one to move. Turning it off does not cut short
  /// a slide that has started.
  final bool enabled;

  final Widget background;
  final Widget child;

  /// The row has started to move.
  final VoidCallback? onShown;

  /// How far the row slides: the icon shows, the word beside it does not.
  static const distance = 52.0;

  @override
  State<SwipePeek> createState() => _SwipePeekState();
}

class _SwipePeekState extends State<SwipePeek> with SingleTickerProviderStateMixin {
  // The still part at the start lets the screen finish opening.
  late final _slide = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))
    ..addListener(_tellShown)
    // During the first-launch guide the shade falls after the slide.
    ..addListener(() => const GuideMotion().dispatch(context));
  late final _offset = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0), weight: 600),
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: SwipePeek.distance).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 400,
    ),
    TweenSequenceItem(tween: ConstantTween(SwipePeek.distance), weight: 450),
    TweenSequenceItem(
      tween: Tween(begin: SwipePeek.distance, end: 0.0).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 450,
    ),
  ]).animate(_slide);

  /// The slide has been started, and the row has moved.
  bool _shown = false;
  bool _moved = false;
  bool _waiting = false;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _listenTo(Scrollable.maybeOf(context)?.position);
  }

  void _listenTo(ScrollPosition? position) {
    if (identical(position, _position)) return;
    _position?.removeListener(_check);
    _position = position?..addListener(_check);
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _slide.dispose();
    super.dispose();
  }

  void _tellShown() {
    if (_moved || _givingWay || _offset.value == 0) return;
    _moved = true;
    widget.onShown?.call();
  }

  /// Looks after the frame, once the row has its place.
  void _check() {
    if (!_waiting || _shown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_waiting || _shown || !_inView()) return;
      _shown = true;
      _slide.forward();
    });
  }

  /// Whether the whole row is in the visible part of the list.
  bool _inView() {
    final row = context.findRenderObject();
    final position = _position;
    if (row == null || !row.attached || position == null || !position.hasContentDimensions) return false;
    final viewport = RenderAbstractViewport.maybeOf(row);
    if (viewport == null) return false;
    return position.pixels <= viewport.getOffsetToReveal(row, 0).offset &&
        position.pixels >= viewport.getOffsetToReveal(row, 1).offset;
  }

  /// A finger on the row: it goes back at once, out of the way. If it had
  /// not moved yet, it tries again later.
  void _giveWay() {
    if (!_slide.isAnimating || _givingWay) return;
    if (!_moved) {
      _slide.reset();
      _shown = false;
      return;
    }
    _givingWay = true;
    _from = _offset.value;
    _slide
      ..value = 0
      ..animateTo(1, duration: const Duration(milliseconds: 120));
  }

  bool _givingWay = false;
  double _from = 0;

  double get _shift => _givingWay ? _from * (1 - _slide.value) : _offset.value;

  @override
  Widget build(BuildContext context) {
    _waiting = widget.enabled &&
        !_shown &&
        // Not under another screen.
        TickerMode.valuesOf(context).enabled &&
        !(AppScope.maybeOf(context)?.swipeLearned(widget.row) ?? false) &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    _check();
    return Listener(
      onPointerDown: (_) => _giveWay(),
      child: AnimatedBuilder(
        animation: _slide,
        builder: (context, child) => Stack(
          fit: StackFit.passthrough,
          children: [
            if (_shift > 0)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: ClipRect(clipper: _Uncovered(_shift), child: widget.background),
                ),
              ),
            Transform.translate(offset: Offset(-_shift, 0), child: child),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Only the strip the row has left free, as in a real swipe.
class _Uncovered extends CustomClipper<Rect> {
  const _Uncovered(this.width);

  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width - width, 0, size.width, size.height);

  @override
  bool shouldReclip(_Uncovered old) => old.width != width;
}
