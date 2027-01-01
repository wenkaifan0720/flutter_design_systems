import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

import '../theme/theme.dart';
import 'moulding.dart';
import 'surface.dart';

/// The opacity of the quieter text on a selected item.
const double kPrintedSoft = 0.9;

/// The background of a selected item, in the colour of main buttons.
///
/// Its corners fit those of the component around it.
class SelectionPrint extends StatelessWidget {
  /// The background of an item with the corner radius [radius].
  const SelectionPrint({
    super.key,
    required this.radius,
    this.inset = 3,
    this.pull = kTintPull,
    this.nested = true,
  });

  /// The corner radius of the item, for when it isn't in a component or
  /// [nested] is false.
  final double radius;

  /// The space between the edge of the item and the colour.
  final double inset;

  /// How much more space there is when the item has the keyboard focus.
  final double pull;

  /// Whether its corners fit those of the component around it. Set it to false
  /// for a round item.
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    // Under the focus tint, over the whole part or over this item's box, the
    // ink pulls back, so the tint shows round it.
    return MouldPrintTint(
      builder: (context, tint) {
        final at = inset + pull * tint;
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

/// [child] on the background of a selected item.
class PrintedFace extends StatelessWidget {
  /// [child] on a background with the corner radius [radius].
  const PrintedFace({
    super.key,
    required this.radius,
    required this.child,
    this.inset = 3,
  });

  /// The corner radius of the item.
  final double radius;

  /// The space between the edge of the item and the colour.
  final double inset;

  /// The content.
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

/// A box around [child] whose corners fit those of the component around it. It
/// has a [color], or cuts [child] off at its corners with [clip].
class NestedBox extends SingleChildRenderObjectWidget {
  /// A box around [child].
  const NestedBox({
    super.key,
    this.inset = 0,
    this.radius = 0,
    this.color,
    this.clip = false,
    super.child,
  });

  /// The space between its edge and the colour.
  final double inset;

  /// The corner radius outside a component.
  final double radius;

  /// The colour behind [child]; null for none.
  final Color? color;

  /// Whether [child] is cut off at the corners.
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

/// The render object of a [NestedBox].
class RenderNestedBox extends RenderProxyBox {
  /// Creates a [RenderNestedBox].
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

  /// The colour behind [child]; null for none.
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

  /// The box with the corners that it has now.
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

/// Moves the background of a selected item from one place to the next, behind
/// [child].
class SelectionSlide extends StatefulWidget {
  /// Moves to [rect] in the time [duration]. With Reduce Motion on it is there
  /// at once.
  const SelectionSlide({
    super.key,
    required this.rect,
    required this.print,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
  });

  /// Where the selected item is; null for none.
  final Rect? rect;

  /// The background.
  final Widget print;

  /// The items, each in a [PrintPlace].
  final Widget child;

  /// How long it moves.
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
    final reduce = rawReduceMotionOf(context);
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
  Widget build(BuildContext context) => _SlideScope(
    slide: this,
    child: Stack(
      children: [
        AnimatedBuilder(
          animation: _t,
          builder: (context, print) => switch (_current) {
            final rect? => Positioned.fromRect(rect: rect, child: print!),
            null => const SizedBox.shrink(),
          },
          child: widget.print,
        ),
        widget.child,
      ],
    ),
  );
}

class _SlideScope extends InheritedWidget {
  const _SlideScope({required this.slide, required super.child});

  final _SelectionSlideState slide;

  @override
  bool updateShouldNotify(_SlideScope old) => old.slide != slide;
}

/// Where an item of a [SelectionSlide] is.
class PrintPlace extends InheritedWidget {
  /// The item [child] in [rect].
  const PrintPlace({super.key, required this.rect, required super.child});

  /// Its place in the [SelectionSlide].
  final Rect rect;

  @override
  bool updateShouldNotify(PrintPlace old) => old.rect != rect;
}

/// The content of an item of a [SelectionSlide]. It takes the colours of the
/// selected item once the background is under its middle, as a tab does.
class PrintedItem extends StatefulWidget {
  /// An item that [builder] draws.
  const PrintedItem({super.key, required this.selected, required this.builder});

  /// Whether the item is the selected one, for when it isn't in a
  /// [SelectionSlide].
  final bool selected;

  /// Draws the face, on the background of a selected item or not.
  // ignore: avoid_positional_boolean_parameters
  final Widget Function(BuildContext context, bool printed) builder;

  @override
  State<PrintedItem> createState() => _PrintedItemState();
}

class _PrintedItemState extends State<PrintedItem> {
  _SelectionSlideState? _slide;
  Rect? _place;
  bool _shown = false;

  bool get _printed => switch ((_slide, _place)) {
    (final slide?, final place?) =>
      slide._current?.contains(place.center) ?? false,
    _ => widget.selected,
  };

  void _moved() {
    if (_printed != _shown) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _place = context.dependOnInheritedWidgetOfExactType<PrintPlace>()?.rect;
    final slide = context
        .dependOnInheritedWidgetOfExactType<_SlideScope>()
        ?.slide;
    if (slide == _slide) return;
    _slide?._t.removeListener(_moved);
    _slide = slide?.._t.addListener(_moved);
  }

  @override
  void dispose() {
    _slide?._t.removeListener(_moved);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _shown = _printed);
}
