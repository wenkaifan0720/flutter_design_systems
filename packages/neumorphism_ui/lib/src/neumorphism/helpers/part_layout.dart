// The look's own layout helpers: a column whose rows take up the slack, rows that share a height or can't overflow,
// a fixed-column grid, a baseline split and an object beside its words. The parts and the page grid (NeumorphicRow)
// are built on them; an app lays out with Flutter's Row, Column, Wrap and GridView.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A part with its own size keeps it, whatever its parent asks. A stretching Column or Row hands tight constraints, which a
/// SizedBox can't refuse: a paint that reads its declared size and a `Center` that reads the real width come apart. Here the
/// part stands at [alignment] in the space (the start edge unless it is centred by design: left in LTR, mirrored in RTL) and,
/// if the space is smaller than the part, scales down whole. Give one side, or none, for a part whose other side follows its
/// content.
Widget neumorphicOwnSize({
  double? width,
  double? height,
  AlignmentGeometry alignment = AlignmentDirectional.topStart,
  required Widget child,
}) {
  final box = SizedBox(width: width, height: height, child: child);
  return width != null && height != null
      ? FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: box)
      : Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: box,
        );
}

/// A part that fills the width it is given, up to [maxWidth], and past that stands in the middle of the space. With an
/// [aspect] it keeps it whatever it is handed: a stretching Row asks for a height as well, and a bare AspectRatio gives in
/// and distorts the art. A Row with no width to give gets [loneWidth], so the part stands small and leaves the row its text.
///
/// ```dart
/// NeumorphicFill(maxWidth: 640, child: Text('A bounded column'))
/// ```
class NeumorphicFill extends SingleChildRenderObjectWidget {
  /// Creates a [NeumorphicFill].
  const NeumorphicFill({
    super.key,
    required this.maxWidth,
    this.aspect,
    this.loneWidth = 240,
    this.alignment = Alignment.topCenter,
    required Widget super.child,
  }) : assert(maxWidth >= 0),
       assert(loneWidth >= 0),
       assert((aspect ?? 1) > 0);

  /// The maximum width allowed for this child.
  final double maxWidth;

  /// An optional width-to-height ratio.
  final double? aspect;

  /// The fallback width when the parent offers no bounded width.
  final double loneWidth;

  /// Where the part stands in a space wider than [maxWidth]: the middle by default (a hero), the start for a part that
  /// follows its heading (a chart).
  final AlignmentGeometry alignment;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicFill(
        maxWidth,
        aspect,
        loneWidth,
        alignment,
        Directionality.maybeOf(context),
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicFill)
      ..limit = maxWidth
      ..aspect = aspect
      ..lone = loneWidth
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth))
      ..add(DoubleProperty('aspect', aspect, defaultValue: null))
      ..add(DoubleProperty('loneWidth', loneWidth, defaultValue: 240))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.topCenter,
        ),
      );
  }
}

class _RenderNeumorphicFill extends RenderAligningShiftedBox {
  _RenderNeumorphicFill(
    this._limit,
    this._aspect,
    this._lone,
    AlignmentGeometry alignment,
    TextDirection? textDirection,
  ) : super(alignment: alignment, textDirection: textDirection);
  double _limit, _lone;
  double? _aspect;
  set limit(double v) {
    if (v == _limit) return;
    _limit = v;
    markNeedsLayout();
  }

  set aspect(double? v) {
    if (v == _aspect) return;
    _aspect = v;
    markNeedsLayout();
  }

  set lone(double v) {
    if (v == _lone) return;
    _lone = v;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints c) {
    var w = math.min(c.hasBoundedWidth ? c.maxWidth : _lone, _limit);
    final a = _aspect;
    if (a == null) {
      return BoxConstraints(
        minWidth: w,
        maxWidth: w,
        minHeight: c.minHeight,
        maxHeight: c.maxHeight,
      );
    }
    var h = w / a;
    if (h > c.maxHeight) {
      h = c.maxHeight;
      w = h * a;
    }
    return BoxConstraints.tightFor(width: w, height: h);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_inner(constraints)));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final inner = _inner(constraints);
    final at = child!.getDryBaseline(inner, baseline);
    if (at == null) return null;
    final own = child!.getDryLayout(inner);
    final room = constraints.constrain(own) - own as Offset;
    return at + resolvedAlignment.alongOffset(room).dy;
  }

  @override
  void performLayout() {
    child!.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
    alignChild();
  }

  double _across(double height, double Function(double) read) {
    final a = _aspect;
    return math.min(
      a != null && height.isFinite ? height * a : read(height),
      _limit,
    );
  }

  double _down(double width, double Function(double) read) {
    final held = math.min(width, _limit);
    final a = _aspect;
    return a != null && held.isFinite ? held / a : read(held);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _across(height, child!.getMinIntrinsicWidth);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      _across(height, child!.getMaxIntrinsicWidth);
  @override
  double computeMinIntrinsicHeight(double width) =>
      _down(width, child!.getMinIntrinsicHeight);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      _down(width, child!.getMaxIntrinsicHeight);
}

/// Marks a child of a `NeumorphicColumn` as taking a share of the slack, as
/// `Expanded` does in a `Column`.
///
/// ```dart
/// NeumorphicColumn(children: [NeumorphicGrow(child: Text('Fills spare height'))])
/// ```
class NeumorphicGrow extends ParentDataWidget<NeumorphicColumnParentData> {
  /// Creates a [NeumorphicGrow].
  const NeumorphicGrow({super.key, required super.child});
  @override
  void applyParentData(RenderObject renderObject) {
    final d = renderObject.parentData as NeumorphicColumnParentData;
    if (!d.grow) {
      d.grow = true;
      renderObject.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => NeumorphicColumn;
}

/// What a [NeumorphicColumn] keeps on each child: whether it grows into the
/// slack ([NeumorphicGrow]), as `FlexParentData` keeps a flex.
class NeumorphicColumnParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether the child takes a share of the column's slack.
  bool grow = false;
}

/// A column that is safe everywhere. Children stretch to its width. Under a bounded height (a card in a `NeumorphicRow` on a
/// desktop) the `NeumorphicGrow` children share the slack evenly, floored at their own height; under a scroll view they just
/// take their own height, as a `Column` with an `Expanded` does, and it lays out under a scroll view too.
///
/// ```dart
/// NeumorphicColumn(gap: 16, children: [Text('First'), Text('Second')])
/// ```
class NeumorphicColumn extends MultiChildRenderObjectWidget {
  /// Creates a [NeumorphicColumn].
  const NeumorphicColumn({
    super.key,
    super.children,
    this.gap = 0,
    this.spineX,
    this.spineColor,
  }) : assert(gap >= 0);

  /// Space between children.
  final double gap;

  /// If set, a 1 px rule runs from the centre of the first child to the centre of the last, at this x from the start
  /// edge: the shaft through a list of medallions.
  final double? spineX;

  /// The colour of the optional connecting spine.
  final Color? spineColor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicColumn(
        gap,
        spineX,
        spineColor,
        Directionality.of(context),
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicColumn)
      ..gap = gap
      ..spineX = spineX
      ..spineColor = spineColor
      ..dir = Directionality.of(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap, defaultValue: 0))
      ..add(DoubleProperty('spineX', spineX, defaultValue: null))
      ..add(ColorProperty('spineColor', spineColor, defaultValue: null));
  }
}

// The render layout used by NeumorphicColumn.
class _RenderNeumorphicColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, NeumorphicColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, NeumorphicColumnParentData> {
  /// Creates the render layout with its initial configuration.
  _RenderNeumorphicColumn(this._gap, this._spineX, this._spineColor, this._dir);
  double _gap;
  double? _spineX;
  Color? _spineColor;
  TextDirection _dir;
  set gap(double v) {
    if (v != _gap) {
      _gap = v;
      markNeedsLayout();
    }
  }

  set spineX(double? v) {
    if (v != _spineX) {
      _spineX = v;
      markNeedsPaint();
    }
  }

  set spineColor(Color? v) {
    if (v != _spineColor) {
      _spineColor = v;
      markNeedsPaint();
    }
  }

  set dir(TextDirection v) {
    if (v != _dir) {
      _dir = v;
      markNeedsPaint();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! NeumorphicColumnParentData) {
      child.parentData = NeumorphicColumnParentData();
    }
  }

  double _gaps() => _gap * math.max(childCount - 1, 0);

  @override
  double computeMinIntrinsicWidth(double height) {
    var w = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      w = math.max(w, c.getMinIntrinsicWidth(double.infinity));
    }
    return w;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var w = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      w = math.max(w, c.getMaxIntrinsicWidth(double.infinity));
    }
    return w;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var h = _gaps();
    for (var c = firstChild; c != null; c = childAfter(c)) {
      h += c.getMinIntrinsicHeight(width);
    }
    return h;
  }

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final w = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final natural = BoxConstraints(minWidth: w, maxWidth: w);
    final hs = <RenderBox, double>{};
    var total = _gaps();
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(natural, parentUsesSize: true);
      hs[c] = c.size.height;
      total += c.size.height;
    }
    var height = total;
    final target = constraints.hasBoundedHeight
        ? constraints.maxHeight
        : math.max(total, constraints.minHeight);
    final growers = [
      for (var c = firstChild; c != null; c = childAfter(c))
        if ((c.parentData as NeumorphicColumnParentData).grow) c,
    ];
    if (target > total && growers.isNotEmpty) {
      height = target;
      // CSS flex: 1 with min-height auto: an even share, floored at each child's own height.
      var room = target - _gaps();
      for (var c = firstChild; c != null; c = childAfter(c)) {
        if (!(c.parentData as NeumorphicColumnParentData).grow) room -= hs[c]!;
      }
      final open = [...growers];
      var settled = false;
      while (!settled && open.isNotEmpty) {
        settled = true;
        final share = room / open.length;
        for (final c in [...open]) {
          if (hs[c]! > share) {
            room -= hs[c]!;
            open.remove(c);
            settled = false;
          }
        }
      }
      final share = open.isEmpty ? 0.0 : room / open.length;
      for (final c in open) {
        c.layout(
          BoxConstraints.tightFor(width: w, height: share),
          parentUsesSize: true,
        );
      }
    }
    // Whole pixels, as a browser snaps boxes: a 1 px rule at a fractional y paints as two faint lines.
    var y = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      (c.parentData as NeumorphicColumnParentData).offset = Offset(
        0,
        y.roundToDouble(),
      );
      y += c.size.height + _gap;
    }
    size = constraints.constrain(Size(w, height.roundToDouble()));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_spineX != null && _spineColor != null && firstChild != null) {
      final first = firstChild!, last = lastChild!;
      final y0 =
          (first.parentData as NeumorphicColumnParentData).offset.dy +
          first.size.height / 2;
      final y1 =
          (last.parentData as NeumorphicColumnParentData).offset.dy +
          last.size.height / 2;
      final x = _dir == TextDirection.ltr
          ? _spineX!
          : size.width - _spineX! - 1;
      context.canvas.drawRect(
        Rect.fromLTRB(
          offset.dx + x,
          offset.dy + y0,
          offset.dx + x + 1,
          offset.dy + y1,
        ),
        Paint()..color = _spineColor!,
      );
    }
    defaultPaint(context, offset);
  }
}

/// Children side by side, widths in proportion to `flex`, all as tall as the tallest. Each child is measured first and
/// then given the row's height, so a card can hold anything, and `NeumorphicGrow` lists inside take up the slack.
///
/// ```dart
/// NeumorphicEqualRow(flex: [1, 1], gap: 12, children: [Text('Left'), Text('Right')])
/// ```
class NeumorphicEqualRow extends MultiChildRenderObjectWidget {
  /// Creates a [NeumorphicEqualRow].
  const NeumorphicEqualRow({
    super.key,
    required this.flex,
    this.gap = 0,
    this.columns,
    super.children,
  }) : assert(gap >= 0),
       assert((columns ?? 1) >= 1);

  /// Relative weights used to share the available row width.
  final List<int> flex;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// When set, `flex` counts columns of a grid of that many columns, so a span also takes the gutters it crosses.
  final int? columns;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicEqualRow(flex, gap, Directionality.of(context), columns);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicEqualRow)
      ..flex = flex
      ..gap = gap
      ..columns = columns
      ..dir = Directionality.of(context);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('flex', flex))
      ..add(DoubleProperty('gap', gap, defaultValue: 0))
      ..add(IntProperty('columns', columns, defaultValue: null));
  }
}

class _EqualRowData extends ContainerBoxParentData<RenderBox> {}

// The render layout used by NeumorphicEqualRow.
class _RenderNeumorphicEqualRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualRowData> {
  /// Creates the render layout with its initial configuration.
  _RenderNeumorphicEqualRow(this._flex, this._gap, this._dir, this._columns);
  List<int> _flex;
  double _gap;
  TextDirection _dir;
  int? _columns;
  set columns(int? v) {
    _columns = v;
    markNeedsLayout();
  }

  set flex(List<int> v) {
    _flex = v;
    markNeedsLayout();
  }

  set gap(double v) {
    _gap = v;
    markNeedsLayout();
  }

  set dir(TextDirection v) {
    _dir = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualRowData) child.parentData = _EqualRowData();
  }

  List<double> _widths(double total) {
    final n = childCount;
    final cols = _columns;
    if (cols != null) {
      return [
        for (var i = 0; i < n; i++)
          math.max(
            0.0,
            (i < _flex.length ? _flex[i] : 1) * (total + _gap) / cols - _gap,
          ),
      ];
    }
    final sum = _flex.take(n).fold<int>(0, (a, b) => a + b);
    final room = total - _gap * math.max(n - 1, 0);
    return [
      for (var i = 0; i < n; i++)
        room * (i < _flex.length ? _flex[i] : 1) / (sum == 0 ? 1 : sum),
    ];
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final ws = _widths(width);
    var h = 0.0, i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      h = math.max(h, c.getMinIntrinsicHeight(ws[i++]));
    }
    return h;
  }

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double computeMinIntrinsicWidth(double height) {
    var w = _gap * math.max(childCount - 1, 0);
    for (var c = firstChild; c != null; c = childAfter(c)) {
      w += c.getMinIntrinsicWidth(double.infinity);
    }
    return w;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var w = _gap * math.max(childCount - 1, 0);
    for (var c = firstChild; c != null; c = childAfter(c)) {
      w += c.getMaxIntrinsicWidth(double.infinity);
    }
    return w;
  }

  @override
  void performLayout() {
    final w = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);
    final raw = _widths(w);
    // Column edges on whole pixels, as a browser snaps them.
    final lefts = <double>[], ws = <double>[];
    var at = 0.0;
    for (final cw in raw) {
      final a = at.roundToDouble(), b = (at + cw).roundToDouble();
      lefts.add(a);
      ws.add(b - a);
      at += cw + _gap;
    }
    var h = constraints.minHeight, i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(BoxConstraints.tightFor(width: ws[i++]), parentUsesSize: true);
      h = math.max(h, c.size.height);
    }
    h = (h - 1e-6).ceilToDouble(); // up, never down: a child held to less than it measured would overflow
    if (constraints.hasBoundedHeight &&
        constraints.maxHeight > h &&
        constraints.isTight) {
      h = constraints.maxHeight;
    }
    if (constraints.hasBoundedHeight &&
        constraints.minHeight == constraints.maxHeight) {
      h = constraints.maxHeight;
    }
    i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final cw = ws[i];
      if (c.size.height != h) {
        c.layout(
          BoxConstraints.tightFor(width: cw, height: h),
          parentUsesSize: true,
        );
      }
      final dx = _dir == TextDirection.ltr ? lefts[i] : w - lefts[i] - cw;
      (c.parentData as _EqualRowData).offset = Offset(dx, 0);
      i++;
    }
    size = constraints.constrain(Size(w, h));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// How fitted row children align vertically.
enum NeumorphicFitAlign {
  /// Align child centres.
  center,

  /// Align text baselines where available.
  baseline,

  /// Align bottom edges.
  bottom,
}

/// A row that can't overflow, and works inside a plain `Row`. One child, `fill`, takes what is left; the others keep
/// their natural width, measured last to first, each leaving at least `fillMin` (or `fillShare` of the row) for it.
/// `shrink` makes the row only as wide as its content, for a mark and a label.
///
/// ```dart
/// NeumorphicFitRow(fill: 1, children: [Icon(NeumorphicGlyphs.house), Text('The flexible label')])
/// ```
class NeumorphicFitRow extends MultiChildRenderObjectWidget {
  /// Creates a [NeumorphicFitRow].
  const NeumorphicFitRow({
    super.key,
    required this.fill,
    this.gap = 8,
    this.align = NeumorphicFitAlign.center,
    this.shrink = false,
    this.fillMin = 0,
    this.fillShare = 0,
    super.children,
  }) : assert(fill >= 0),
       assert(gap >= 0),
       assert(fillMin >= 0),
       assert(fillShare >= 0 && fillShare <= 1);

  /// The index of the flexible child.
  final int fill;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// The minimum width reserved for the flexible child.
  final double fillMin;

  /// The preferred fraction of width given to the flexible child.
  final double fillShare;

  /// How the children align on the cross axis.
  final NeumorphicFitAlign align;

  /// Whether the row hugs its children when space remains.
  final bool shrink;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicFitRow(this, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicFitRow)
      .._w = this
      .._dir = Directionality.of(context)
      ..markNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('fill', fill))
      ..add(DoubleProperty('gap', gap, defaultValue: 8))
      ..add(DoubleProperty('fillMin', fillMin, defaultValue: 0))
      ..add(DoubleProperty('fillShare', fillShare, defaultValue: 0))
      ..add(
        EnumProperty<NeumorphicFitAlign>(
          'align',
          align,
          defaultValue: NeumorphicFitAlign.center,
        ),
      )
      ..add(DiagnosticsProperty<bool>('shrink', shrink, defaultValue: false));
  }
}

class _FitRowData extends ContainerBoxParentData<RenderBox> {}

// The render layout used by NeumorphicFitRow.
class _RenderNeumorphicFitRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FitRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FitRowData> {
  /// Creates the render layout with its initial configuration.
  _RenderNeumorphicFitRow(this._w, this._dir);
  NeumorphicFitRow _w;
  TextDirection _dir;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FitRowData) child.parentData = _FitRowData();
  }

  List<RenderBox> get _kids => [
    for (var c = firstChild; c != null; c = childAfter(c)) c,
  ];
  double _gaps() => _w.gap * math.max(childCount - 1, 0);
  @override
  double computeMinIntrinsicWidth(double height) => _kids.fold(
    _gaps(),
    (a, c) => a + c.getMinIntrinsicWidth(double.infinity),
  );
  @override
  double computeMaxIntrinsicWidth(double height) => _kids.fold(
    _gaps(),
    (a, c) => a + c.getMaxIntrinsicWidth(double.infinity),
  );
  @override
  double computeMinIntrinsicHeight(double width) => _kids.fold(
    0.0,
    (a, c) => math.max(a, c.getMinIntrinsicHeight(double.infinity)),
  );
  @override
  double computeMaxIntrinsicHeight(double width) => _kids.fold(
    0.0,
    (a, c) => math.max(a, c.getMaxIntrinsicHeight(double.infinity)),
  );
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    final kids = _kids;
    if (kids.isEmpty) {
      size = constraints.smallest;
      return;
    }
    final bounded = constraints.hasBoundedWidth;
    final total = constraints.maxWidth;
    final fillAt = _w.fill.clamp(0, kids.length - 1);
    final reserve = bounded ? math.max(_w.fillMin, _w.fillShare * total) : 0.0;
    var room = bounded ? total - _gaps() : double.infinity;
    final ws = List<double>.filled(kids.length, 0);
    for (var i = kids.length - 1; i >= 0; i--) {
      if (i == fillAt) continue;
      final most = bounded ? math.max(room - reserve, 0.0) : double.infinity;
      kids[i].layout(BoxConstraints(maxWidth: most), parentUsesSize: true);
      ws[i] = kids[i].size.width;
      if (bounded) room -= ws[i];
    }
    final left = bounded ? math.max(room, 0.0) : double.infinity;
    kids[fillAt].layout(
      _w.shrink || !bounded
          ? BoxConstraints(maxWidth: left)
          : BoxConstraints.tightFor(width: left),
      parentUsesSize: true,
    );
    ws[fillAt] = kids[fillAt].size.width;
    final used = ws.fold(0.0, (a, b) => a + b) + _gaps();
    final w = _w.shrink || !bounded ? constraints.constrainWidth(used) : total;
    // Line them up.
    var above = 0.0, below = 0.0, tallest = 0.0;
    final ascents = List<double>.filled(kids.length, 0);
    for (var i = 0; i < kids.length; i++) {
      final h = kids[i].size.height;
      tallest = math.max(tallest, h);
      if (_w.align == NeumorphicFitAlign.baseline) {
        final a =
            kids[i].getDistanceToBaseline(
              TextBaseline.alphabetic,
              onlyReal: true,
            ) ??
            h;
        ascents[i] = a;
        above = math.max(above, a);
        below = math.max(below, h - a);
      }
    }
    final h = constraints.constrainHeight(
      _w.align == NeumorphicFitAlign.baseline ? above + below : tallest,
    );
    var x = 0.0;
    for (var i = 0; i < kids.length; i++) {
      final kh = kids[i].size.height;
      final y = switch (_w.align) {
        NeumorphicFitAlign.center => (h - kh) / 2,
        NeumorphicFitAlign.bottom => h - kh,
        NeumorphicFitAlign.baseline => above - ascents[i],
      };
      (kids[i].parentData as _FitRowData).offset = Offset(
        _dir == TextDirection.ltr ? x : w - x - ws[i],
        y,
      );
      x += ws[i] + _w.gap;
    }
    size = Size(w, h);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A fixed number of equal columns at every width (chips, date chips, stats), each row sharing its height.
///
/// ```dart
/// NeumorphicGridOf(columns: 2, children: [Text('First'), Text('Second')])
/// ```
class NeumorphicGridOf extends StatelessWidget {
  /// Creates a [NeumorphicGridOf].
  const NeumorphicGridOf({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 8,
    this.runGap,
  }) : assert(columns >= 1),
       assert(gap >= 0),
       assert((runGap ?? 0) >= 0);

  /// The number of columns in the grid.
  final int columns;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// Space between wrapped rows, in logical pixels.
  final double? runGap;

  /// The content widgets, in reading order.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final part = children.sublist(i, math.min(i + columns, children.length));
      rows.add(
        NeumorphicEqualRow(
          flex: List.filled(columns, 1),
          gap: gap,
          children: [
            ...part,
            for (var k = part.length; k < columns; k++) const SizedBox.shrink(),
          ],
        ),
      );
    }
    return NeumorphicColumn(gap: runGap ?? gap, children: rows);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns))
      ..add(DoubleProperty('gap', gap, defaultValue: 8))
      ..add(DoubleProperty('runGap', runGap, defaultValue: null));
  }
}

/// Start and end on one baseline, pushed apart; if they don't fit on a line, end drops under start. CSS flex-wrap with
/// baseline alignment, which Wrap can't do.
///
/// ```dart
/// NeumorphicSplit(start: Text('Title'), end: Text('Details'))
/// ```
class NeumorphicSplit extends MultiChildRenderObjectWidget {
  /// Creates a [NeumorphicSplit].
  NeumorphicSplit({
    super.key,
    required Widget start,
    required Widget end,
    this.gap = 14,
    this.runGap = 0,
    this.bottoms = false,
  }) : assert(gap >= 0),
       assert(runGap >= 0),
       super(children: [start, end]);

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// Space between wrapped rows, in logical pixels.
  final double runGap;

  /// Line up the bottoms of the two instead of their baselines.
  final bool bottoms;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicSplit(gap, runGap, Directionality.of(context), bottoms);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicSplit)
      .._gap = gap
      .._runGap = runGap
      .._bottoms = bottoms
      .._dir = Directionality.of(context)
      ..markNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap, defaultValue: 14))
      ..add(DoubleProperty('runGap', runGap, defaultValue: 0))
      ..add(DiagnosticsProperty<bool>('bottoms', bottoms, defaultValue: false));
  }
}

class _SplitData extends ContainerBoxParentData<RenderBox> {}

// The render layout used by NeumorphicSplit.
class _RenderNeumorphicSplit extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitData> {
  /// Creates the render layout with its initial configuration.
  _RenderNeumorphicSplit(this._gap, this._runGap, this._dir, this._bottoms);
  double _gap, _runGap;
  TextDirection _dir;
  bool _bottoms;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitData) child.parentData = _SplitData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );
  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      _gap +
      lastChild!.getMaxIntrinsicWidth(height);
  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild!.getMinIntrinsicHeight(width) +
      lastChild!.getMinIntrinsicHeight(width);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final w = constraints.maxWidth;
    final a = firstChild!, b = lastChild!;
    final loose = BoxConstraints(maxWidth: w);
    a.layout(loose, parentUsesSize: true);
    b.layout(loose, parentUsesSize: true);
    final ad = a.parentData as _SplitData, bd = b.parentData as _SplitData;
    double h;
    if (a.size.width + _gap + b.size.width <= w) {
      final ab = _bottoms
          ? a.size.height
          : a.getDistanceToBaseline(TextBaseline.alphabetic) ?? a.size.height;
      final bb = _bottoms
          ? b.size.height
          : b.getDistanceToBaseline(TextBaseline.alphabetic) ?? b.size.height;
      final base = math.max(ab, bb);
      final ltr = _dir == TextDirection.ltr;
      ad.offset = Offset(ltr ? 0 : w - a.size.width, base - ab);
      bd.offset = Offset(ltr ? w - b.size.width : 0, base - bb);
      h = math.max(ad.offset.dy + a.size.height, bd.offset.dy + b.size.height);
    } else {
      final ltr = _dir == TextDirection.ltr;
      ad.offset = Offset(ltr ? 0 : w - a.size.width, 0);
      bd.offset = Offset(ltr ? 0 : w - b.size.width, a.size.height + _runGap);
      h = a.size.height + _runGap + b.size.height;
    }
    size = constraints.constrain(Size(w, h));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// The width of the widest word of [text] in [style]: below it, Flutter breaks a word in two.
double neumorphicWidestWord(
  String text,
  TextStyle style, {
  TextScaler textScaler = TextScaler.noScaling,
}) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'[\s/-]+'))) {
    if (word.isEmpty) continue;
    final tp = TextPainter(
      text: TextSpan(text: word, style: style),
      textScaler: textScaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (tp.width > widest) widest = tp.width;
    tp.dispose();
  }
  return widest;
}

/// An object beside its text: a fob, a medal, a vault, a small chart or picture. The object keeps its size up to
/// [maxObject] of the width; the text takes the rest. If the text would get under [minTextWidth], they go under the
/// object instead, so a column never crushes to a letter a line. Never write this as a `Row` with an `Expanded`.
///
/// ```dart
/// NeumorphicBeside(object: NeumorphicMonogram('AB'), child: NeumorphicKvRow(label: Text('A word'), value: Text('A value'), isFirst: true))
/// ```
class NeumorphicBeside extends MultiChildRenderObjectWidget {
  /// Creates a [NeumorphicBeside].
  NeumorphicBeside({
    super.key,
    required Widget object,
    required Widget child,
    this.gap = 16,
    double minTextWidth = 140,
    @Deprecated(
      'Use minTextWidth. This was deprecated in neumorphism_ui 4.1.0.',
    )
    double? minWords,
    this.maxObject = .42,
    this.objectAtEnd = false,
  }) : minTextWidth = minWords ?? minTextWidth,
       assert(gap >= 0),
       assert((minWords ?? minTextWidth) >= 0),
       assert(maxObject >= 0 && maxObject <= 1),
       super(children: [object, child]);

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// The minimum width reserved for the text column.
  final double minTextWidth;

  /// The minimum width reserved for the text column.
  @Deprecated('Use minTextWidth. This was deprecated in neumorphism_ui 4.1.0.')
  double get minWords => minTextWidth;

  /// The maximum fraction of width reserved for the object.
  final double maxObject;

  /// The object after the text, not before them.
  final bool objectAtEnd;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNeumorphicBeside(
        gap,
        minTextWidth,
        maxObject,
        objectAtEnd,
        Directionality.of(context),
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderNeumorphicBeside)
      .._gap = gap
      .._minWords = minTextWidth
      .._maxObject = maxObject
      .._atEnd = objectAtEnd
      .._dir = Directionality.of(context)
      ..markNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('gap', gap, defaultValue: 16))
      ..add(DoubleProperty('minTextWidth', minTextWidth, defaultValue: 140))
      ..add(DoubleProperty('maxObject', maxObject, defaultValue: .42))
      ..add(
        DiagnosticsProperty<bool>(
          'objectAtEnd',
          objectAtEnd,
          defaultValue: false,
        ),
      );
  }
}

class _BesideData extends ContainerBoxParentData<RenderBox> {}

// The render layout used by NeumorphicBeside.
class _RenderNeumorphicBeside extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideData> {
  /// Creates the render layout with its initial configuration.
  _RenderNeumorphicBeside(
    this._gap,
    this._minWords,
    this._maxObject,
    this._atEnd,
    this._dir,
  );
  double _gap, _minWords, _maxObject;
  bool _atEnd;
  TextDirection _dir;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideData) child.parentData = _BesideData();
  }

  @override
  void performLayout() {
    final w = constraints.hasBoundedWidth ? constraints.maxWidth : 390.0;
    final object = firstChild!, words = lastChild!;
    object.layout(
      BoxConstraints(maxWidth: math.min(240, math.max(88, w * _maxObject))),
      parentUsesSize: true,
    );
    final od = object.parentData as _BesideData;
    final wd = words.parentData as _BesideData;
    final ltr = _dir == TextDirection.ltr;
    final rest = w - object.size.width - _gap;
    if (rest < _minWords) {
      words.layout(BoxConstraints(maxWidth: w), parentUsesSize: true);
      od.offset = Offset(ltr ? 0 : w - object.size.width, 0);
      wd.offset = Offset(
        ltr ? 0 : w - words.size.width,
        object.size.height + 12,
      );
      size = constraints.constrain(
        Size(w, object.size.height + 12 + words.size.height),
      );
      return;
    }
    words.layout(
      BoxConstraints(minWidth: rest, maxWidth: rest),
      parentUsesSize: true,
    );
    final h = math.max(object.size.height, words.size.height);
    final objectFirst = ltr != _atEnd;
    od.offset = Offset(
      objectFirst ? 0 : w - object.size.width,
      (h - object.size.height) / 2,
    );
    wd.offset = Offset(
      objectFirst ? object.size.width + _gap : 0,
      (h - words.size.height) / 2,
    );
    size = constraints.constrain(Size(w, h));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
