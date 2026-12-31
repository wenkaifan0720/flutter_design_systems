import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';

/// The page of the open destination on a phone. When another one is opened,
/// both pages move sideways.
class HyperPlaces extends StatefulWidget {
  /// With [child], the page of the destination numbered [index].
  const HyperPlaces({
    super.key,
    required this.index,
    required this.page,
    this.slides = true,
    required this.child,
  });

  /// The index of the open destination.
  final int index;

  /// The colour behind the page; null if it has a backdrop of its own.
  final Color? page;

  /// Whether another destination moves in from the side. It doesn't while a
  /// page is open above it.
  final bool slides;

  /// The page.
  final Widget child;

  @override
  State<HyperPlaces> createState() => _HyperPlacesState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('index', index));
  }
}

class _HyperPlacesState extends State<HyperPlaces>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  final GlobalKey _pages = GlobalKey();

  _RenderPlaces? get _render =>
      _pages.currentContext?.findRenderObject() as _RenderPlaces?;

  @override
  void didUpdateWidget(HyperPlaces old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index || old.index < 0 || widget.index < 0) return;
    if (!widget.slides || !old.slides) return;
    if (RawMotionScope.of(context) != RawMotionMode.full) return;
    final render = _render;
    if (render == null ||
        !render.keep(
          View.of(context).devicePixelRatio,
          forward: widget.index > old.index,
          // The new page's ground lies there already.
          page: widget.page == null ? old.page : null,
        )) {
      return;
    }
    _way.value = 0;
    unawaited(
      _way
          .animateWith(
            _Later(
              0.1,
              rawSpringSimulation(
                (HyperMotion.places as RawSpringMotion).spring,
                from: 0,
                to: 1,
                velocity: 0,
              ),
            ),
          )
          .whenComplete(render.drop),
    );
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Places(
    key: _pages,
    way: _way,
    mirrors: Directionality.of(context) == TextDirection.rtl,
    child: RepaintBoundary(child: widget.child),
  );
}

// [then], after a wait.
class _Later extends Simulation {
  _Later(this.wait, this.then);

  final double wait;
  final Simulation then;

  @override
  double x(double time) => then.x(time < wait ? 0 : time - wait);

  @override
  double dx(double time) => time < wait ? 0 : then.dx(time - wait);

  @override
  bool isDone(double time) => time >= wait && then.isDone(time - wait);
}

class _Places extends SingleChildRenderObjectWidget {
  const _Places({
    super.key,
    required this.way,
    required this.mirrors,
    super.child,
  });

  final Animation<double> way;
  final bool mirrors;

  @override
  _RenderPlaces createRenderObject(BuildContext context) =>
      _RenderPlaces(way, mirrors);

  @override
  void updateRenderObject(BuildContext context, _RenderPlaces renderObject) =>
      renderObject.mirrors = mirrors;
}

class _RenderPlaces extends RenderProxyBox {
  _RenderPlaces(this._way, this._mirrors);

  final Animation<double> _way;

  bool _mirrors;
  set mirrors(bool value) {
    if (value == _mirrors) return;
    _mirrors = value;
    markNeedsPaint();
  }

  // What was here before, and whether the new page lies after it.
  ui.Image? _before;
  Color? _page;
  bool _forward = true;
  final LayerHandle<ClipRectLayer> _cut = LayerHandle();

  @override
  bool get isRepaintBoundary => true;

  /// Takes an image of what is here now, on the colour [page]; false if there
  /// is nothing yet.
  bool keep(double pixels, {required bool forward, Color? page}) {
    final shown = layer;
    if (shown is! OffsetLayer || !hasSize || size.isEmpty) return false;
    final picture = shown.toImageSync(Offset.zero & size, pixelRatio: pixels);
    _before?.dispose();
    _before = picture;
    _page = page;
    _forward = forward;
    markNeedsPaint();
    return true;
  }

  /// Removes that image, once the new page has come in.
  void drop() {
    if (_way.isAnimating) return;
    _before?.dispose();
    _before = null;
    if (attached) _moved();
  }

  void _moved() {
    markNeedsPaint();
    // A screen reader finds the new page where it is now.
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _way.addListener(_moved);
  }

  @override
  void detach() {
    _way.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _before?.dispose();
    _before = null;
    _cut.layer = null;
    super.dispose();
  }

  // Where the new page is on its way; the old one is a page's width before it.
  double get _x => _before == null
      ? 0
      : size.width * (1 - _way.value) * (_forward != _mirrors ? 1 : -1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_x, 0, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(_x, 0),
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    final before = _before;
    final child = this.child;
    if (before == null) {
      _cut.layer = null;
      if (child != null) context.paintChild(child, offset);
      return;
    }
    final x = _x;
    final past = size.width * (_forward != _mirrors ? 1 : -1);
    _cut.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        final old = (offset + Offset(x - past, 0)) & size;
        if (_page case final page?) {
          context.canvas.drawRect(old, Paint()..color = page);
        }
        context.canvas.drawImageRect(
          before,
          Rect.fromLTWH(
            0,
            0,
            before.width.toDouble(),
            before.height.toDouble(),
          ),
          old,
          Paint()..filterQuality = FilterQuality.low,
        );
        if (child != null) context.paintChild(child, offset + Offset(x, 0));
      },
      oldLayer: _cut.layer,
    );
  }
}
