import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How long a menu or the list of a field slides.
const Duration winXpSlideTime = Duration(milliseconds: 165);

/// How a menu or the list of a field opens above [context].
RawMotion winXpMotionOf(BuildContext context) => winXpSlides(context)
    ? const RawMotion.timed(
        duration: winXpSlideTime,
        curve: Curves.linear,
        exact: true,
      )
    : RawMotion.none;

/// Whether lists slide open and menus and tooltips fade in above [context]: not
/// when the user has asked for less motion.
bool winXpSlides(BuildContext context) =>
    !MediaQuery.disableAnimationsOf(context);

/// Lets [child], a menu or a tooltip, appear as [animation] says.
class WinXpFadeIn extends StatelessWidget {
  /// Shows [child] as much as [animation] says, from 0 to 1.
  const WinXpFadeIn({super.key, required this.animation, required this.child});

  /// From 0, when it can't be seen, to 1.
  final Animation<double> animation;

  /// What appears.
  final Widget child;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    alwaysIncludeSemantics: true,
    child: child,
  );
}

/// The edge of a list on [side] of its field that is at the field.
Alignment winXpEdgeAt(RawPopoverSide? side) =>
    side == RawPopoverSide.above ? Alignment.bottomCenter : Alignment.topCenter;

/// Slides [child] out of one of its edges or corners, in whole device pixels.
class WinXpUnroll extends SingleChildRenderObjectWidget {
  /// Shows as much of [child] as [animation] says.
  const WinXpUnroll({
    super.key,
    required this.animation,
    this.from = _top,
    required Widget super.child,
  });

  /// From 0, when nothing of it shows, to 1.
  final Animation<double> animation;

  /// The edge or the corner that stays where it is, such as
  /// [Alignment.bottomCenter]. It is asked while it slides, when the place of the
  /// child is known.
  final ValueGetter<Alignment> from;

  static Alignment _top() => Alignment.topCenter;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnroll(animation, from, MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(
    BuildContext context,
    // ignore: library_private_types_in_public_api
    _RenderUnroll renderObject,
  ) => renderObject
    ..animation = animation
    ..from = from
    ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
}

class _RenderUnroll extends RenderProxyBox {
  _RenderUnroll(this._animation, this.from, this._devicePixelRatio);

  ValueGetter<Alignment> from;
  final LayerHandle<ClipRectLayer> _clip = LayerHandle();

  Animation<double> _animation;
  set animation(Animation<double> value) {
    if (value == _animation) return;
    if (attached) {
      _animation.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _animation = value;
    markNeedsPaint();
  }

  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _animation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final left = 1 - _animation.value.clamp(0.0, 1.0);
    double whole(double length) =>
        (length * _devicePixelRatio).roundToDouble() / _devicePixelRatio;
    final edge = from();
    final hidden = Offset(
      edge.x * whole(left * size.width),
      edge.y * whole(left * size.height),
    );
    if (hidden == Offset.zero) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) => super.paint(context, offset + hidden),
      oldLayer: _clip.layer,
    );
  }
}
