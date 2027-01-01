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

  static const Color _opaque = Color(0xFFFFFFFF);
  static const Color _clear = Color(0x00FFFFFF);

  Shader _mask(Rect bounds, {required bool left, required bool right}) {
    final isVertical = widget.axis == Axis.vertical;
    final length = isVertical ? bounds.height : bounds.width;
    final run = length <= 0 ? 0.0 : (widget.width / length).clamp(0.0, 0.5);
    return LinearGradient(
      begin: isVertical ? Alignment.topCenter : Alignment.centerLeft,
      end: isVertical ? Alignment.bottomCenter : Alignment.centerRight,
      colors: [
        left ? _clear : _opaque,
        _opaque,
        _opaque,
        right ? _clear : _opaque,
      ],
      stops: [0, run, 1 - run, 1],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _read(n.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _read(n.metrics),
          // Always mounted, so the strip's scroll state survives the fade
          // coming and going; a strip that fits is masked fully opaque.
          child: _ends(
            ShaderMask(
              blendMode: BlendMode.dstIn,
              // A fresh callback per build, so a change of side repaints.
              shaderCallback: (bounds) =>
                  _mask(bounds, left: _left, right: _right),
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
