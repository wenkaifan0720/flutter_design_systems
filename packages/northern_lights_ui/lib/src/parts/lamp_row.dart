import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Items beside or below each other, with a surface behind the chosen one that
/// moves to the next.
class AuroraLampRow extends StatefulWidget {
  /// The [children], with [lamp] behind the one numbered [index].
  const AuroraLampRow({
    super.key,
    required this.index,
    required this.lamp,
    required this.children,
    this.direction = Axis.horizontal,
    this.equal = false,
    this.expand = false,
    this.stacks = false,
    this.gap = 0,
  });

  /// The index of the chosen item. Outside of the items, none is chosen.
  final int index;

  /// The surface behind the chosen item.
  final Widget lamp;

  /// The items.
  final List<Widget> children;

  /// Whether they are beside or below each other.
  final Axis direction;

  /// Whether all items are as wide as the widest one, if that fits.
  final bool equal;

  /// Whether they fill the width.
  final bool expand;

  /// Whether they are below each other where they don't fit in a row.
  final bool stacks;

  /// The space between two items.
  final double gap;

  @override
  State<AuroraLampRow> createState() => _AuroraLampRowState();
}

class _AuroraLampRowState extends State<AuroraLampRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 230),
    value: 1,
  );
  late final Animation<double> _way = _glide.drive(
    CurveTween(curve: const Cubic(0.2, 0.7, 0.2, 1)),
  );

  @override
  void didUpdateWidget(AuroraLampRow old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    if (RawMotionScope.of(context) == RawMotionMode.full) {
      (context.findRenderObject() as _RenderLampRow?)?.leave();
      _glide.forward(from: 0);
    } else {
      _glide.value = 1;
    }
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _LampRow(
    way: _way,
    index: widget.index,
    direction: widget.direction,
    equal: widget.equal,
    expand: widget.expand,
    stacks: widget.stacks,
    gap: widget.gap,
    textDirection: Directionality.of(context),
    children: [widget.lamp, ...widget.children],
  );
}

class _LampRow extends MultiChildRenderObjectWidget {
  const _LampRow({
    required this.way,
    required this.index,
    required this.direction,
    required this.equal,
    required this.expand,
    required this.stacks,
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final Animation<double> way;
  final int index;
  final Axis direction;
  final bool equal, expand, stacks;
  final double gap;
  final TextDirection textDirection;

  @override
  _RenderLampRow createRenderObject(BuildContext context) =>
      _RenderLampRow(way).._set(this);

  @override
  void updateRenderObject(BuildContext context, _RenderLampRow renderObject) =>
      renderObject._set(this);
}

class _LampRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderLampRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LampRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LampRowParentData> {
  _RenderLampRow(this._way);

  final Animation<double> _way;
  int _index = -1;
  Axis _axis = Axis.horizontal;
  bool _equal = false, _expand = false, _stacks = false;
  double _gap = 0;
  TextDirection _direction = TextDirection.ltr;
  // Where the lamp is, and where it left from.
  Rect? _lamp, _from;

  void _set(_LampRow w) {
    if (w.index == _index &&
        w.direction == _axis &&
        w.equal == _equal &&
        w.expand == _expand &&
        w.stacks == _stacks &&
        w.gap == _gap &&
        w.textDirection == _direction) {
      return;
    }
    _index = w.index;
    _axis = w.direction;
    _equal = w.equal;
    _expand = w.expand;
    _stacks = w.stacks;
    _gap = w.gap;
    _direction = w.textDirection;
    markNeedsLayout();
  }

  /// Starts the movement from where the surface is now.
  void leave() => _from = _lamp;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _way.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _way.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LampRowParentData) {
      child.parentData = _LampRowParentData();
    }
  }

  List<RenderBox> get _items {
    final all = getChildrenAsList();
    return all.sublist(1);
  }

  double _gaps(int count) => _gap * math.max(0, count - 1);

  @override
  double computeMinIntrinsicWidth(double height) => _stacks
      ? _minima(_items).fold(0, math.max)
      : _width((c) => c.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _width((c) => c.getMaxIntrinsicWidth(double.infinity));

  double _width(double Function(RenderBox child) of) {
    final widths = [for (final item in _items) of(item)];
    if (widths.isEmpty) return 0;
    final widest = widths.reduce(math.max);
    if (_axis == Axis.vertical) return widest;
    final sum = _equal
        ? widest * widths.length
        : widths.reduce((a, b) => a + b);
    return sum + _gaps(widths.length);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _place(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(_place(constraints, dry: true));

  // How wide each must be for its longest word.
  static List<double> _minima(List<RenderBox> items) => [
    for (final item in items) item.getMinIntrinsicWidth(double.infinity),
  ];

  // Shares [room] out evenly, but gives none less than its own of [minima].
  static List<double> _shared(double room, List<double> minima) {
    final widths = List.filled(minima.length, 0.0);
    final open = {for (var i = 0; i < minima.length; i++) i};
    var left = room;
    while (open.isNotEmpty) {
      final each = left / open.length;
      final wide = open.where((i) => minima[i] > each).toList();
      if (wide.isEmpty || wide.length == open.length) {
        for (final i in open) {
          widths[i] = math.max(0, each);
        }
        break;
      }
      for (final i in wide) {
        widths[i] = minima[i];
        left -= minima[i];
        open.remove(i);
      }
    }
    return widths;
  }

  // Lays the items out (or measures them) and gives the room they take.
  Size _place(BoxConstraints constraints, {required bool dry}) {
    final items = _items;
    if (items.isEmpty) return Size.zero;
    Size measure(RenderBox child, BoxConstraints box) {
      if (dry) return child.getDryLayout(box);
      child.layout(box, parentUsesSize: true);
      return child.size;
    }

    void put(RenderBox child, Offset at) {
      if (!dry) (child.parentData! as _LampRowParentData).offset = at;
    }

    final most = constraints.maxWidth;
    final gaps = _gaps(items.length);
    final natural = [
      for (final item in items) item.getMaxIntrinsicWidth(double.infinity),
    ];
    final stacked =
        _stacks && _minima(items).fold(0.0, (a, b) => a + b) + gaps > most;
    if (_axis == Axis.vertical || stacked) {
      final width = _expand && constraints.hasBoundedWidth
          ? most
          : math.min(most, natural.reduce(math.max));
      var y = 0.0;
      for (final item in items) {
        if (y > 0) y += _gap;
        put(item, Offset(0, y));
        y += measure(item, BoxConstraints.tightFor(width: width)).height;
      }
      return Size(width, y);
    }

    final List<double> widths;
    if (_equal || _expand) {
      final wanted = natural.reduce(math.max) * items.length;
      final room = _expand && most.isFinite
          ? most - gaps
          : math.min(wanted, most - gaps);
      // Every name on one line where there is room for that, else none less
      // than its longest word.
      final onOneLine = natural.reduce((a, b) => a + b) <= room;
      widths = _shared(room, onOneLine ? natural : _minima(items));
    } else {
      final sum = natural.reduce((a, b) => a + b);
      final share = sum + gaps <= most ? 1.0 : math.max(0, most - gaps) / sum;
      widths = [for (final w in natural) w * share];
    }
    // As tall as the tallest, each as tall as the row.
    var height = constraints.minHeight;
    for (final (i, item) in items.indexed) {
      height = math.max(height, item.getMaxIntrinsicHeight(widths[i]));
    }
    final whole = widths.reduce((a, b) => a + b) + gaps;
    var x = 0.0;
    for (final (i, item) in items.indexed) {
      final left = _direction == TextDirection.ltr ? x : whole - x - widths[i];
      measure(item, BoxConstraints.tightFor(width: widths[i], height: height));
      put(item, Offset(left, 0));
      x += widths[i] + _gap;
    }
    return Size(whole, height);
  }

  @override
  void performLayout() {
    size = constraints.constrain(_place(constraints, dry: false));
    final lamp = firstChild!;
    final items = _items;
    if (_index < 0 || _index >= items.length) {
      _lamp = _from = null;
      lamp.layout(BoxConstraints.tight(Size.zero));
      return;
    }
    final chosen = items[_index];
    final to = (chosen.parentData! as _LampRowParentData).offset & chosen.size;
    final from = _from;
    final t = _way.value;
    if (t >= 1) _from = null;
    final rect = from == null || t >= 1 ? to : Rect.lerp(from, to, t)!;
    _lamp = rect;
    lamp.layout(BoxConstraints.tight(rect.size));
    (lamp.parentData! as _LampRowParentData).offset = rect.topLeft;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
