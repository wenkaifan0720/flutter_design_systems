import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'moulding.dart';
import 'surface.dart';

/// How strong a printed face's softer words are (a selected row's second
/// line, its icons and value): over the fringes they keep 5.5:1.
const double kPrintedSoft = 0.9;

/// The selected item's face printed in the key ink, over its whole box and
/// inside it. The print has no stress of its own: the part's loads under it
/// show through the ink. Its corners are those of the part it sits in less
/// the gap between them ([nestedRadius]), so a row in a card or a segment
/// in a track keeps its holder's centres.
class SelectionPrint extends StatelessWidget {
  /// The print for an item of corner [radius].
  const SelectionPrint({
    super.key,
    required this.radius,
    this.inset = 3,
    this.nested = true,
  });

  /// The item's corner radius: the print's, less [inset], when no part holds
  /// it or it is not [nested].
  final double radius;

  /// How far inside the item's box the print keeps.
  final double inset;

  /// Whether its corners follow the part it sits in. A shape of its own (a
  /// calendar's round day) is not.
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    // Under the focus tint, over the whole part or over this item's box, the
    // ink pulls back, so the tint shows round it.
    return MouldPrintTint(
      builder: (context, tint) {
        final at = inset + kTintPull * tint;
        final r = math.max(0.0, radius - at);
        return Padding(
          padding: EdgeInsets.all(at),
          child: PolariscopeSurface(
            optics: opticsOf(context),
            mould: Mould(
              ground: theme.colors.key,
              radius: r,
              residual: 0,
              nested: nested,
              print: MouldPrint(color: theme.colors.key),
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

/// A selected face: [child] over its [SelectionPrint], kept inside the
/// print, so the halos round its letters, in the print's ink, never spill
/// onto the plastic round it (a descender at the print's edge would).
class PrintedFace extends StatelessWidget {
  /// [child] printed in an item of corner [radius].
  const PrintedFace({
    super.key,
    required this.radius,
    required this.child,
    this.inset = 3,
  });

  /// The item's corner radius.
  final double radius;

  /// How far inside the item's box the print keeps.
  final double inset;

  /// The face.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: SelectionPrint(radius: radius, inset: inset),
      ),
      NestedBox(inset: inset, radius: radius - inset, clip: true, child: child),
    ],
  );
}

/// [child] in its box less [inset], with corners nested in the part it sits
/// in ([nestedRadius]; [radius] when none holds it): filled with [color]
/// under the child (a highlighted row's), or, with [clip], clipped to them.
class NestedBox extends SingleChildRenderObjectWidget {
  /// A box of [color] or a [clip] round [child].
  const NestedBox({
    super.key,
    this.inset = 0,
    this.radius = 0,
    this.color,
    this.clip = false,
    super.child,
  });

  /// How far inside its box the fill or clip keeps.
  final double inset;

  /// The corner radius when no part holds it.
  final double radius;

  /// The fill, or null for none.
  final Color? color;

  /// Whether the child is clipped to the corners.
  final bool clip;

  @override
  RenderNestedBox createRenderObject(BuildContext context) =>
      RenderNestedBox(inset: inset, radius: radius, color: color, clip: clip);

  @override
  void updateRenderObject(BuildContext context, RenderNestedBox renderObject) {
    renderObject
      ..inset = inset
      ..radius = radius
      ..color = color
      ..clip = clip;
  }
}

/// Paints a [NestedBox].
class RenderNestedBox extends RenderProxyBox {
  /// A render object of the given values.
  RenderNestedBox({
    required this._inset,
    required this._radius,
    this._color,
    required this._clip,
  });

  double _inset;
  set inset(double v) {
    if (v == _inset) return;
    _inset = v;
    markNeedsPaint();
  }

  double _radius;
  set radius(double v) {
    if (v == _radius) return;
    _radius = v;
    markNeedsPaint();
  }

  /// The fill under the child, or null for none.
  Color? get color => _color;
  Color? _color;
  set color(Color? v) {
    if (v == _color) return;
    _color = v;
    markNeedsPaint();
  }

  bool _clip;
  set clip(bool v) {
    if (v == _clip) return;
    _clip = v;
    markNeedsPaint();
  }

  final LayerHandle<ClipRRectLayer> _clipLayer = LayerHandle<ClipRRectLayer>();

  /// The box's corners as drawn: nested in its holder, else [NestedBox.radius].
  RRect get nestedRRect {
    final rect = (Offset.zero & size).deflate(_inset);
    final r = math.min(
      nestedRadius(this, rect) ?? math.max(0.0, _radius),
      rect.shortestSide / 2,
    );
    return RRect.fromRectAndRadius(rect, Radius.circular(math.max(0.0, r)));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final rr = nestedRRect;
    final fill = _color;
    if (fill != null && fill.a > 0) {
      context.canvas.drawRRect(rr.shift(offset), Paint()..color = fill);
    }
    if (!_clip || child == null) {
      _clipLayer.layer = null;
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRRect(
      needsCompositing,
      offset,
      rr.outerRect,
      rr,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }
}

/// Eases a selected item's rect from one place to the next.
class SelectionSlide extends StatefulWidget {
  /// Slides to [rect] over [duration]; Reduce Motion jumps.
  const SelectionSlide({
    super.key,
    required this.rect,
    required this.builder,
    this.duration = const Duration(milliseconds: 220),
  });

  /// Where the selected item is, or null for none.
  final Rect? rect;

  /// Builds with the rect on the way there.
  final Widget Function(BuildContext context, Rect? rect) builder;

  /// How long the slide takes.
  final Duration duration;

  @override
  State<SelectionSlide> createState() => _SelectionSlideState();
}

class _SelectionSlideState extends State<SelectionSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _t,
    curve: const Cubic(0.2, 0.7, 0.25, 1),
  );
  Rect? _from;
  Rect? _to;

  @override
  void initState() {
    super.initState();
    _to = widget.rect;
    _t.value = 1;
  }

  @override
  void didUpdateWidget(SelectionSlide old) {
    super.didUpdateWidget(old);
    if (widget.rect == _to) return;
    final now = _current;
    _from = now ?? widget.rect;
    _to = widget.rect;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || _from == null || _to == null) {
      _t.value = 1;
    } else {
      _t.forward(from: 0);
    }
  }

  Rect? get _current {
    if (_t.value >= 1 || _from == null || _to == null) return _to;
    return Rect.lerp(_from, _to, _curve.value);
  }

  @override
  void dispose() {
    _curve.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, _) => widget.builder(context, _current),
  );
}
