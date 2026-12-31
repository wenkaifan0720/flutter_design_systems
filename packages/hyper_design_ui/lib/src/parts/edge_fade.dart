import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// Not exported.

/// Fades out the edges of [child] where it can scroll further sideways.
class HyperEdgeFade extends StatefulWidget {
  /// Fades the edges of [child].
  const HyperEdgeFade({super.key, this.enabled = true, required this.child});

  /// Whether [child] can scroll.
  final bool enabled;

  /// What has the scroll view in it.
  final Widget child;

  @override
  State<HyperEdgeFade> createState() => _HyperEdgeFadeState();
}

class _HyperEdgeFadeState extends State<HyperEdgeFade> {
  double _left = 0, _right = 0;

  bool _read(ScrollMetrics metrics) {
    if (metrics.axis != Axis.horizontal || !metrics.hasContentDimensions) {
      return false;
    }
    final reversed = metrics.axisDirection == AxisDirection.left;
    final before = metrics.extentBefore.clamp(0.0, _FadeBox.reach);
    final after = metrics.extentAfter.clamp(0.0, _FadeBox.reach);
    final left = reversed ? after : before, right = reversed ? before : after;
    if (left != _left || right != _right) {
      setState(() {
        _left = left;
        _right = right;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (note) => _read(note.metrics),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (note) => _read(note.metrics),
          child: _Fade(
            left: widget.enabled ? _left : 0,
            right: widget.enabled ? _right : 0,
            child: widget.child,
          ),
        ),
      );
}

class _Fade extends SingleChildRenderObjectWidget {
  const _Fade({required this.left, required this.right, required super.child});

  final double left, right;

  @override
  _FadeBox createRenderObject(BuildContext context) => _FadeBox(left, right);

  @override
  void updateRenderObject(BuildContext context, _FadeBox box) =>
      box.fade(left, right);
}

class _FadeBox extends RenderProxyBox {
  _FadeBox(this._left, this._right);

  // How far in from the edge it fades.
  static const double reach = 28;

  double _left, _right;

  bool get _fades => _left > 0 || _right > 0;

  void fade(double left, double right) {
    if (left == _left && right == _right) return;
    final was = _fades;
    _left = left;
    _right = right;
    if (was != _fades) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _fades;

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_fades || size.width < 2 * reach) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    const full = Color(0xFF000000);
    final share = reach / size.width;
    final mask = layer ??= ShaderMaskLayer();
    mask
      ..shader = RawLinearGradient(
        colors: [
          full.withValues(alpha: 1 - _left / reach),
          full,
          full,
          full.withValues(alpha: 1 - _right / reach),
        ],
        stops: [0, share, 1 - share, 1],
      ).createShader(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(mask, super.paint, offset);
  }
}

/// Scrolls a row that is too wide so that the chosen item is in the middle, as
/// far as the ends of the row allow it.
class HyperInView extends StatefulWidget {
  /// Scrolls when [index] changes.
  const HyperInView({
    super.key,
    required this.index,
    required this.isChosen,
    required this.child,
  });

  /// The index of the chosen item.
  final int index;

  /// Whether a widget in [child] is the chosen one.
  final bool Function(Widget widget) isChosen;

  /// The row, in a scroll view.
  final Widget child;

  @override
  State<HyperInView> createState() => _HyperInViewState();
}

class _HyperInViewState extends State<HyperInView> {
  @override
  void initState() {
    super.initState();
    _bring(Duration.zero);
  }

  @override
  void didUpdateWidget(HyperInView old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _bring(
      RawMotionScope.of(context) == RawMotionMode.full
          ? const Duration(milliseconds: 350)
          : Duration.zero,
    );
  }

  void _bring(Duration duration) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Element? chosen;
        void find(Element element) {
          if (widget.isChosen(element.widget)) {
            chosen = element;
          } else {
            element.visitChildren(find);
          }
        }

        context.visitChildElements(find);
        final tab = chosen?.findRenderObject();
        if (tab == null) return;
        Scrollable.of(context).position.ensureVisible(
          tab,
          alignment: 0.5,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      });

  @override
  Widget build(BuildContext context) => widget.child;
}
