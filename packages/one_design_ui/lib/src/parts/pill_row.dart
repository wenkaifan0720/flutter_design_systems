import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';

/// Items in a row or a column with a background behind the chosen one. A finger
/// can drag that background to another item.
class OnePillRow extends StatefulWidget {
  /// [children] with [pill] behind the one numbered [index].
  const OnePillRow({
    super.key,
    required this.index,
    required this.pill,
    required this.children,
    this.onCarried,
    this.spread = EdgeInsets.zero,
    this.direction = Axis.horizontal,
    this.equal = false,
    this.expand = false,
    this.stacks = false,
    this.gap = 0,
  });

  /// The index of the chosen one; no background if there is no such item.
  final int index;

  /// Builds the background, as large as the chosen item. It is told whether a
  /// finger holds it.
  final Widget Function(BuildContext context, bool held) pill;

  /// The items.
  final List<Widget> children;

  /// Called with the item on which the background is released; null if it can't
  /// be dragged.
  final ValueChanged<int>? onCarried;

  /// How far the background goes beyond its item.
  final EdgeInsets spread;

  /// Whether they are beside each other or below each other.
  final Axis direction;

  /// Whether all are as wide as the widest.
  final bool equal;

  /// Whether they fill the width.
  final bool expand;

  /// Whether they are below each other where a row would break a word.
  final bool stacks;

  /// The space between two items.
  final double gap;

  @override
  State<OnePillRow> createState() => _OnePillRowState();
}

class _OnePillRowState extends State<OnePillRow> with TickerProviderStateMixin {
  // Where the pill is, in items: 1.5 is half way between the second and the
  // third.
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.index.toDouble(),
  );
  // How far it has grown where it came.
  late final AnimationController _grown = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _size = Tween<double>(
    begin: 0.94,
    end: 1,
  ).animate(_grown);
  bool _held = false;
  bool _carried = false;

  static const _follow = RawMotion.spring(dampingRatio: 1, stiffness: 900);

  final GlobalKey _key = GlobalKey();

  _RenderPillRow? get _row =>
      _key.currentContext?.findRenderObject() as _RenderPillRow?;

  bool get _hasPill =>
      widget.index >= 0 && widget.index < widget.children.length;

  @override
  void didUpdateWidget(OnePillRow old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    // Let go by a finger it is there already, or nearly.
    if (_hasPill && (_at.value - widget.index).abs() < 0.5) {
      _go();
      return;
    }
    _at.value = widget.index.toDouble();
    if (RawMotionScope.of(context) != RawMotionMode.full) return;
    _grown.value = 0;
    OneMotion.pill.drive(_grown, 1, mode: RawMotionMode.full);
  }

  void _go() => OneMotion.pill.drive(
    _at,
    widget.index.toDouble(),
    mode: RawMotionScope.of(context) == RawMotionMode.full
        ? RawMotionMode.full
        : RawMotionMode.off,
  );

  void _down(DragDownDetails details) {
    _carried = false;
    final row = _row;
    if (row == null || !_hasPill) return;
    final item = row.itemAt(row.globalToLocal(details.globalPosition).dx);
    if ((item - widget.index).abs() < 0.5) setState(() => _held = true);
  }

  void _move(DragUpdateDetails details) {
    final row = _row;
    if (row == null || !_hasPill) return;
    _carried = true;
    if (!_held) setState(() => _held = true);
    _follow.drive(
      _at,
      row.itemAt(row.globalToLocal(details.globalPosition).dx),
      mode: RawMotionScope.of(context) == RawMotionMode.full
          ? RawMotionMode.full
          : RawMotionMode.off,
    );
  }

  void _drop({required bool chooses}) {
    if (!_held) return;
    setState(() => _held = false);
    if (!_carried) return;
    _carried = false;
    final to = _at.value.round().clamp(0, widget.children.length - 1);
    if (chooses && to != widget.index) {
      widget.onCarried?.call(to);
    } else {
      _go();
    }
  }

  @override
  void dispose() {
    _at.dispose();
    _grown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = _PillRow(
      key: _key,
      at: _at,
      shows: _hasPill,
      spread: widget.spread,
      direction: widget.direction,
      equal: widget.equal,
      expand: widget.expand,
      stacks: widget.stacks,
      gap: widget.gap,
      textDirection: Directionality.of(context),
      children: [
        ScaleTransition(scale: _size, child: widget.pill(context, _held)),
        ...widget.children,
      ],
    );
    if (widget.onCarried == null) return row;
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: {
        HorizontalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<
              HorizontalDragGestureRecognizer
            >(
              () => HorizontalDragGestureRecognizer(debugOwner: this),
              (drag) => drag
                ..onDown = _down
                ..onUpdate = _move
                ..onEnd = ((_) => _drop(chooses: true))
                ..onCancel = (() => _drop(chooses: false)),
            ),
      },
      child: row,
    );
  }
}

class _PillRow extends MultiChildRenderObjectWidget {
  const _PillRow({
    super.key,
    required this.at,
    required this.shows,
    required this.spread,
    required this.direction,
    required this.equal,
    required this.expand,
    required this.stacks,
    required this.gap,
    required this.textDirection,
    required super.children,
  });

  final Animation<double> at;
  final bool shows;
  final EdgeInsets spread;
  final Axis direction;
  final bool equal, expand, stacks;
  final double gap;
  final TextDirection textDirection;

  @override
  _RenderPillRow createRenderObject(BuildContext context) =>
      _RenderPillRow(at).._set(this);

  @override
  void updateRenderObject(BuildContext context, _RenderPillRow renderObject) =>
      renderObject._set(this);
}

class _PillRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPillRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PillRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PillRowParentData> {
  _RenderPillRow(this._at);

  final Animation<double> _at;
  bool _shows = false;
  EdgeInsets _spread = EdgeInsets.zero;
  Axis _axis = Axis.horizontal;
  bool _equal = false, _expand = false, _stacks = false;
  double _gap = 0;
  TextDirection _direction = TextDirection.ltr;

  void _set(_PillRow w) {
    if (w.shows == _shows &&
        w.spread == _spread &&
        w.direction == _axis &&
        w.equal == _equal &&
        w.expand == _expand &&
        w.stacks == _stacks &&
        w.gap == _gap &&
        w.textDirection == _direction) {
      return;
    }
    _shows = w.shows;
    _spread = w.spread;
    _axis = w.direction;
    _equal = w.equal;
    _expand = w.expand;
    _stacks = w.stacks;
    _gap = w.gap;
    _direction = w.textDirection;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _at.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _at.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PillRowParentData) {
      child.parentData = _PillRowParentData();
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
      if (!dry) (child.parentData! as _PillRowParentData).offset = at;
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
    final pill = firstChild!;
    if (!_shows) {
      pill.layout(BoxConstraints.tight(Size.zero));
      return;
    }
    final rect = _spread.inflateRect(_rectAt(_at.value));
    pill.layout(BoxConstraints.tight(rect.size));
    (pill.parentData! as _PillRowParentData).offset = rect.topLeft;
  }

  Rect _item(int index) {
    final item = _items[index];
    return (item.parentData! as _PillRowParentData).offset & item.size;
  }

  // The place of the pill at [at], between two items; a spring may take it a
  // little past the last one.
  Rect _rectAt(double at) {
    final last = childCount - 2;
    if (last <= 0) return _item(0);
    final from = at.floor().clamp(0, last - 1);
    return Rect.lerp(_item(from), _item(from + 1), at - from)!;
  }

  /// The number of the item at [x], with a fraction between two of them.
  double itemAt(double x) {
    final last = childCount - 2;
    if (last <= 0) return 0;
    final along = _direction == TextDirection.ltr ? x : size.width - x;
    double middle(int index) {
      final centre = _item(index).center.dx;
      return _direction == TextDirection.ltr ? centre : size.width - centre;
    }

    for (var i = 0; i < last; i++) {
      final a = middle(i), b = middle(i + 1);
      if (along <= b || i == last - 1) {
        return (i + (along - a) / (b - a)).clamp(0.0, last.toDouble());
      }
    }
    return last.toDouble();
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
