import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Fades the edges of something that scrolls, such as a row of tabs, on the side
/// where there is more.
class MinimalEdgeFade extends StatefulWidget {
  /// Fades the edges of [child] over [width].
  const MinimalEdgeFade({
    super.key,
    required this.child,
    this.axis = Axis.horizontal,
    this.width = extent,
    this.reach = 0,
  }) : assert(
         reach == 0 || axis == Axis.horizontal,
         'reach is for a row that scrolls sideways',
       );

  /// The scroll view, or a widget around it.
  final Widget child;

  /// The direction in which [child] scrolls.
  final Axis axis;

  /// How wide the fade is.
  final double width;

  /// How far [child] may paint past an end that isn't faded, as for a focus
  /// ring. 0 doesn't clip.
  final double reach;

  /// The default width of the fade.
  static const double extent = 20;

  @override
  State<MinimalEdgeFade> createState() => _MinimalEdgeFadeState();
}

class _MinimalEdgeFadeState extends State<MinimalEdgeFade> {
  /// Whether there is more to the left, and to the right; with a vertical
  /// [MinimalEdgeFade.axis] above, and below.
  bool _left = false;
  bool _right = false;

  bool _read(ScrollMetrics metrics) {
    if (metrics.axis != widget.axis) return false;
    final before = metrics.extentBefore > _slack;
    final after = metrics.extentAfter > _slack;
    final reversed = axisDirectionIsReversed(metrics.axisDirection);
    final left = reversed ? after : before;
    final right = reversed ? before : after;
    if (left != _left || right != _right) {
      setState(() {
        _left = left;
        _right = right;
      });
    }
    return false;
  }

  /// The least scroll distance that counts as more.
  static const double _slack = 0.5;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _read(n.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _read(n.metrics),
          // Always mounted, so the strip's scroll state survives the fade
          // coming and going.
          child: _ends(
            _Fade(
              axis: widget.axis,
              width: widget.width,
              left: _left,
              right: _right,
              child: widget.child,
            ),
          ),
        ),
      );

  /// Cuts [strip] at a faded end, and [MinimalEdgeFade.reach] past the others.
  Widget _ends(Widget strip) => widget.reach <= 0
      ? strip
      : ClipRect(
          clipper: _Ends(
            left: _left ? 0 : widget.reach,
            right: _right ? 0 : widget.reach,
          ),
          child: strip,
        );
}

// Fades its child's ends. With no end to fade it paints straight to the page:
// in a layer of its own a strip that fits costs the web two programs more as
// it first comes.
class _Fade extends SingleChildRenderObjectWidget {
  const _Fade({
    required this.axis,
    required this.width,
    required this.left,
    required this.right,
    required super.child,
  });

  final Axis axis;
  final double width;
  final bool left;
  final bool right;

  @override
  _RenderFade createRenderObject(BuildContext context) =>
      _RenderFade(axis, width, left, right);

  @override
  void updateRenderObject(BuildContext context, _RenderFade renderObject) =>
      renderObject.set(axis, width, left, right);
}

class _RenderFade extends RenderProxyBox {
  _RenderFade(this._axis, this._width, this._left, this._right);

  Axis _axis;
  double _width;
  bool _left;
  bool _right;

  void set(Axis axis, double width, bool left, bool right) {
    if (axis == _axis && width == _width && left == _left && right == _right) {
      return;
    }
    final faded = _fades;
    _axis = axis;
    _width = width;
    _left = left;
    _right = right;
    if (_fades != faded) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  bool get _fades => _left || _right;

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  static const Color _opaque = Color(0xFFFFFFFF);
  static const Color _clear = Color(0x00FFFFFF);

  Shader _mask(Rect bounds) {
    final isVertical = _axis == Axis.vertical;
    final length = isVertical ? bounds.height : bounds.width;
    final run = length <= 0 ? 0.0 : (_width / length).clamp(0.0, 0.5);
    return LinearGradient(
      begin: isVertical ? Alignment.topCenter : Alignment.centerLeft,
      end: isVertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: [
        _left ? _clear : _opaque,
        _opaque,
        _opaque,
        _right ? _clear : _opaque,
      ],
      stops: [0, run, 1 - run, 1],
    ).createShader(bounds);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || !_fades) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    layer = mask
      ..shader = _mask(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(mask, super.paint, offset);
  }
}

/// Clips only at the left and the right.
class _Ends extends CustomClipper<Rect> {
  const _Ends({required this.left, required this.right});

  final double left;
  final double right;

  /// Far enough not to clip above and below.
  static const double _open = 1e4;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-left, -_open, size.width + right, size.height + _open);

  @override
  bool shouldReclip(_Ends old) => old.left != left || old.right != right;
}
