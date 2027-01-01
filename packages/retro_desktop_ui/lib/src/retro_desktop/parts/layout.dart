// Layout: the 12-column grid and a column whose rows take up the slack. Cards in a row share a height and their lists
// grow, so no card ends in a hole. Neither needs IntrinsicHeight, and neither crashes under a scroll view.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import '../chrome_metrics.dart';
import '../device.dart';

/// Gives a control enough room to be pressed: 40 on each side for a finger, and less for a mouse.
///
/// The components have it already. Its drawing stays as it is.
///
/// ```dart
/// RetroDesktopReach(child: const Text('Reachable control'))
/// ```
class RetroDesktopReach extends StatelessWidget {
  /// Around [child].
  const RetroDesktopReach({
    super.key,
    this.alignment = Alignment.center,
    this.inside = false,
    this.keepsPoint = false,
    this.tapTargetSize,
    this.child,
  });

  /// Where [child] is in that room.
  final AlignmentGeometry alignment;

  /// Whether it is in another control, such as a button in a field; it then doesn't make that higher.
  final bool inside;

  /// Whether a press beside the drawing counts at the nearest place in it, as for the caret of a field, and not in its
  /// middle.
  final bool keepsPoint;

  /// The least size that can be pressed; it can't be made less than [minimumSize].
  final Size? tapTargetSize;

  /// The control.
  final Widget? child;

  /// The least size that can be pressed at [context].
  static Size minimumSize(BuildContext context, {bool inside = false}) {
    final reach = least(context);
    final RawTapTargets(:touch, :pointer) = RawTapTargets.of(context);
    if (padsAcross(context)) return Size(touch.width, reach);
    return Size(pointer.width, inside ? pointer.height : reach);
  }

  /// The least height that can be pressed at [context].
  static double least(BuildContext context) =>
      RetroDesktopChromeMetrics.targetOf(context);

  /// Whether the controls at [context] are drawn as high as a finger needs them: by the device in the theme, or else
  /// where a finger is used.
  static bool isTall(BuildContext context) =>
      switch (RetroDesktopTheme.of(context).device) {
        RetroDesktopDevice.desktop => false,
        RetroDesktopDevice.mobile => true,
        null => padsAcross(context),
      };

  /// Whether there is room at the sides too, as for a finger.
  static bool padsAcross(BuildContext context) =>
      RetroDesktopChromeMetrics.touchOf(context);

  @override
  Widget build(BuildContext context) {
    final least = minimumSize(context, inside: inside);
    final asked = tapTargetSize;
    final reach = asked == null
        ? least
        : Size(
            math.max(asked.width, least.width),
            math.max(asked.height, least.height),
          );
    // ui_core's tap target, the face at [alignment] in it on whole device pixels. A field whose caret follows the press
    // keeps the look's own reach, which lays out the same way but presses the nearest point of the field.
    if (keepsPoint || child == null) {
      return _OwnReach(
        alignment: alignment.resolve(Directionality.maybeOf(context)),
        floor: reach,
        child: child,
      );
    }
    return RawTapTargetPadding(
      minSize: reach,
      alignment: alignment,
      child: _OwnHeight(alignment: alignment, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(FlagProperty('inside', value: inside, ifTrue: 'inside'))
      ..add(FlagProperty('keepsPoint', value: keepsPoint, ifTrue: 'keepsPoint'))
      ..add(
        DiagnosticsProperty<Size>(
          'tapTargetSize',
          tapTargetSize,
          defaultValue: null,
        ),
      );
  }
}

class _OwnReach extends SingleChildRenderObjectWidget {
  const _OwnReach({required this.alignment, required this.floor, super.child});
  final Alignment alignment;
  final Size floor;
  @override
  _RenderRetroDesktopReach createRenderObject(BuildContext context) =>
      _RenderRetroDesktopReach(floor, alignment);
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRetroDesktopReach renderObject,
  ) => renderObject
    ..floor = floor
    ..alignment = alignment;
}

// A face keeps its own height in a parent that stretches it down (a row of fixed height): it is laid out with no least
// height and stands at [alignment]'s height in what it is given, on whole device pixels, and a press anywhere in that
// height reaches the nearest point of it. Under loose heights it is the face, unchanged.
class _OwnHeight extends SingleChildRenderObjectWidget {
  const _OwnHeight({required this.alignment, super.child});
  final AlignmentGeometry alignment;
  @override
  _RenderOwnHeight createRenderObject(BuildContext context) => _RenderOwnHeight(
    alignment.resolve(Directionality.maybeOf(context)).y,
    View.maybeOf(context)?.devicePixelRatio ?? 1,
  );
  @override
  void updateRenderObject(BuildContext context, _RenderOwnHeight r) => r
    ..y = alignment.resolve(Directionality.maybeOf(context)).y
    ..ratio = View.maybeOf(context)?.devicePixelRatio ?? 1;
}

class _RenderOwnHeight extends RenderShiftedBox {
  _RenderOwnHeight(this._y, this._ratio) : super(null);
  double _y;
  set y(double v) {
    if (v == _y) return;
    _y = v;
    markNeedsLayout();
  }

  double _ratio;
  set ratio(double v) {
    if (v == _ratio) return;
    _ratio = v;
    markNeedsLayout();
  }

  static BoxConstraints _inner(BoxConstraints c) => c.copyWith(minHeight: 0);

  double _at(double room, double face) {
    final free = room - face;
    if (free <= 0) return 0;
    return ((free * (_y + 1) / 2) * _ratio + 1e-6).floorToDouble() / _ratio;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final kid = child;
    if (kid == null) return constraints.smallest;
    return constraints.constrain(kid.getDryLayout(_inner(constraints)));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final kid = child;
    if (kid == null) return null;
    final at = kid.getDryBaseline(_inner(constraints), baseline);
    if (at == null) return null;
    final face = kid.getDryLayout(_inner(constraints));
    return at + _at(constraints.constrain(face).height, face.height);
  }

  @override
  void performLayout() {
    final kid = child;
    if (kid == null) {
      size = constraints.smallest;
      return;
    }
    kid.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(kid.size);
    (kid.parentData! as BoxParentData).offset = Offset(
      0,
      _at(size.height, kid.size.height),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final kid = child;
    if (kid == null || !kid.hasSize || kid.size.isEmpty) return false;
    final at = (kid.parentData! as BoxParentData).offset;
    final on = Offset(
      position.dx.clamp(at.dx, at.dx + kid.size.width - .01),
      position.dy.clamp(at.dy, at.dy + kid.size.height - .01),
    );
    return result.addWithPaintOffset(
      offset: at,
      position: on,
      hitTest: (result, p) => kid.hitTest(result, position: p),
    );
  }
}

/// The render object of a [RetroDesktopReach].
class _RenderRetroDesktopReach extends RenderShiftedBox {
  /// Room of at least a size.
  _RenderRetroDesktopReach(this._floor, this._alignment) : super(null);

  /// The least size.
  Size get floor => _floor;
  Size _floor;
  set floor(Size v) {
    if (v == _floor) return;
    _floor = v;
    markNeedsLayout();
  }

  /// Where the drawing is in it.
  Alignment get alignment => _alignment;
  Alignment _alignment;
  set alignment(Alignment v) {
    if (v == _alignment) return;
    _alignment = v;
    markNeedsLayout();
  }

  double get _leastAcross => _floor.width;
  double get _leastDown => _floor.height;

  BoxConstraints _inner(BoxConstraints c) => c.copyWith(minHeight: 0);
  Size _outer(BoxConstraints c, Size inner) => c.constrain(
    Size(
      math.max(inner.width, _leastAcross),
      math.max(inner.height, _leastDown),
    ),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(super.computeMinIntrinsicWidth(height), _leastAcross);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(super.computeMaxIntrinsicWidth(height), _leastAcross);
  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _leastDown);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _leastDown);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final kid = child;
    if (kid == null) {
      return constraints.constrain(Size(_leastAcross, _leastDown));
    }
    return _outer(constraints, kid.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final kid = child;
    if (kid == null) {
      size = constraints.constrain(Size(_leastAcross, _leastDown));
      return;
    }
    kid.layout(_inner(constraints), parentUsesSize: true);
    size = _outer(constraints, kid.size);
    final at = _alignment.alongOffset(size - kid.size as Offset);
    (kid.parentData! as BoxParentData).offset = Offset(
      at.dx.roundToDouble(),
      at.dy.roundToDouble(),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final kid = child;
    if (kid == null || !kid.hasSize || kid.size.isEmpty) return false;
    final at = (kid.parentData! as BoxParentData).offset;
    // Anywhere in the reach presses the drawing: the nearest point on it.
    final on = Offset(
      position.dx.clamp(at.dx, at.dx + kid.size.width - .01),
      position.dy.clamp(at.dy, at.dy + kid.size.height - .01),
    );
    return result.addWithPaintOffset(
      offset: at,
      position: on,
      hitTest: (result, p) => kid.hitTest(result, position: p),
    );
  }
}

/// Keeps [child] at its own size where its parent would stretch it, and makes it smaller where there is less space.
///
/// Give a [width], a [height] or both; without one, that side follows the content.
Widget retroDesktopOwnSize({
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

/// Makes [child] as wide as its space up to [maxWidth], and puts it in the middle of a wider one.
///
/// With an [aspect] its height follows, also where a parent would stretch it.
///
/// ```dart
/// RetroDesktopFill(maxWidth: 480, child: const Text('Readable content'))
/// ```
class RetroDesktopFill extends SingleChildRenderObjectWidget {
  /// Around a child.
  const RetroDesktopFill({
    super.key,
    required this.maxWidth,
    this.aspect,
    this.loneWidth = 240,
    required Widget super.child,
  }) : assert(maxWidth > 0);

  /// The greatest width.
  final double maxWidth;

  /// The width divided by the height; null leaves the height open.
  final double? aspect;

  /// The width where the parent gives none, as in a `Row`.
  final double loneWidth;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopFill(maxWidth, aspect, loneWidth);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopFill)
      ..limit = maxWidth
      ..aspect = aspect
      ..lone = loneWidth;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('maxWidth', maxWidth))
      ..add(DoubleProperty('aspect', aspect, defaultValue: null))
      ..add(DoubleProperty('loneWidth', loneWidth, defaultValue: 240));
  }
}

class _RenderRetroDesktopFill extends RenderAligningShiftedBox {
  _RenderRetroDesktopFill(this._limit, this._aspect, this._lone)
    : super(alignment: Alignment.topCenter, textDirection: null);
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

/// Lets a child of a `RetroDesktopColumn` take some of the height that is left.
class RetroDesktopGrow extends ParentDataWidget<RetroDesktopColumnParentData> {
  /// Around a child that grows.
  const RetroDesktopGrow({
    super.key,
    this.most,
    this.fills = false,
    required super.child,
  });

  /// How much higher it can get than it needs; null for no limit.
  final double? most;

  /// Whether the child scrolls itself and has no height of its own.
  final bool fills;
  @override
  void applyParentData(RenderObject renderObject) {
    final d = renderObject.parentData as RetroDesktopColumnParentData;
    if (!d.grow || d.most != most || d.fills != fills) {
      d.grow = true;
      d.most = most;
      d.fills = fills;
      renderObject.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => RetroDesktopColumn;
}

/// What a [RetroDesktopColumn] knows about a child.
class RetroDesktopColumnParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether it takes some of the height that is left.
  bool grow = false;

  /// Whether it has no height of its own.
  bool fills = false;

  /// How much higher it can get than it needs; null for no limit.
  double? most;
}

/// Widgets below each other, as wide as the column.
///
/// Children in a [RetroDesktopGrow] share the height that is left, if there is any. Use it in a card instead of a
/// `Column` with an `Expanded`, which fails where the height isn't limited.
///
/// ```dart
/// RetroDesktopColumn(gap: 12, children: const [Text('First'), Text('Second')])
/// ```
class RetroDesktopColumn extends MultiChildRenderObjectWidget {
  /// A column of children.
  const RetroDesktopColumn({
    super.key,
    super.children,
    this.gap = 0,
    this.spineX,
    this.spineColor,
  });

  /// The space between them.
  final double gap;

  /// Where a line from the first child to the last is, from the start; null for none.
  final double? spineX;

  /// The colour of that line.
  final Color? spineColor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderRetroDesktopColumn(
        gap,
        spineX,
        spineColor,
        Directionality.of(context),
      );
  @override
  void updateRenderObject(
    BuildContext context,
    RenderRetroDesktopColumn renderObject,
  ) {
    renderObject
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

/// The render object of a [RetroDesktopColumn].
class RenderRetroDesktopColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, RetroDesktopColumnParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          RetroDesktopColumnParentData
        > {
  /// A column with a gap and a line.
  RenderRetroDesktopColumn(
    this._gap,
    this._spineX,
    this._spineColor,
    this._dir,
  );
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
    if (child.parentData is! RetroDesktopColumnParentData) {
      child.parentData = RetroDesktopColumnParentData();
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
      final fills =
          (c.parentData as RetroDesktopColumnParentData).fills &&
          constraints.hasBoundedHeight;
      c.layout(
        fills ? BoxConstraints.tightFor(width: w, height: 0) : natural,
        parentUsesSize: true,
      );
      hs[c] = c.size.height;
      total += c.size.height;
    }
    var height = total;
    final target = constraints.hasBoundedHeight
        ? constraints.maxHeight
        : math.max(total, constraints.minHeight);
    final growers = [
      for (var c = firstChild; c != null; c = childAfter(c))
        if ((c.parentData as RetroDesktopColumnParentData).grow) c,
    ];
    // Bounded, a grower stands exactly its share. Under a least height alone it stands at least its share: a tight
    // height would make it a relayout boundary, and a body that grows later (a disclosure opening in a window stretched
    // to its neighbour's foot) would stand past the column, which never measured it again.
    BoxConstraints grown(double h) => constraints.hasBoundedHeight
        ? BoxConstraints.tightFor(width: w, height: h)
        : BoxConstraints(minWidth: w, maxWidth: w, minHeight: h);
    if (target > total && growers.isNotEmpty) {
      height = target;
      // CSS flex: 1 with min-height auto: an even share, floored at each child's own height.
      var room = target - _gaps();
      for (var c = firstChild; c != null; c = childAfter(c)) {
        if (!(c.parentData as RetroDesktopColumnParentData).grow) {
          room -= hs[c]!;
        }
      }
      final open = [...growers];
      var settled = false;
      while (!settled && open.isNotEmpty) {
        settled = true;
        final share = room / open.length;
        for (final c in [...open]) {
          final most = (c.parentData as RetroDesktopColumnParentData).most;
          final limit = most == null ? double.infinity : hs[c]! + most;
          if (hs[c]! > share) {
            room -= hs[c]!;
            open.remove(c);
            settled = false;
          } else if (share > limit) {
            room -= limit;
            open.remove(c);
            settled = false;
            c.layout(grown(limit), parentUsesSize: true);
          }
        }
      }
      final share = open.isEmpty ? 0.0 : room / open.length;
      for (final c in open) {
        c.layout(grown(share), parentUsesSize: true);
      }
    }
    // Whole pixels, as a browser snaps boxes: a 1 px rule at a fractional y paints as two faint lines.
    var y = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      (c.parentData as RetroDesktopColumnParentData).offset = Offset(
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
          (first.parentData as RetroDesktopColumnParentData).offset.dy +
          first.size.height / 2;
      final y1 =
          (last.parentData as RetroDesktopColumnParentData).offset.dy +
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

/// Widgets beside each other, all as high as the highest, with widths in the proportions of [flex].
///
/// ```dart
/// RetroDesktopEqualRow(flex: const [1, 1], gap: 12, children: const [Text('Left'), Text('Right')])
/// ```
class RetroDesktopEqualRow extends MultiChildRenderObjectWidget {
  /// A row of children.
  const RetroDesktopEqualRow({
    super.key,
    required this.flex,
    this.gap = 0,
    this.columns,
    super.children,
  });

  /// The share of the width for each child.
  final List<int> flex;

  /// The space between them.
  final double gap;

  /// The number of columns that [flex] counts in, for a row in a grid; the space between columns then counts too.
  final int? columns;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopEqualRow(
        flex,
        gap,
        Directionality.of(context),
        columns,
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopEqualRow)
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

/// The render object of a [RetroDesktopEqualRow].
class _RenderRetroDesktopEqualRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualRowData> {
  /// A row with shares and a gap.
  _RenderRetroDesktopEqualRow(this._flex, this._gap, this._dir, this._columns);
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

/// Widgets beside each other from 1024 wide, and below each other on a narrower screen. The width is divided into 12
/// columns.
///
/// It is for what is in a window; a `RetroDesktopDesktop` places the windows themselves.
///
/// ```dart
/// RetroDesktopRow(spans: const [1, 2], children: const [Text('Label'), Text('Value')])
/// ```
class RetroDesktopRow extends StatelessWidget {
  /// A row of [children].
  const RetroDesktopRow({
    super.key,
    required this.spans,
    required this.children,
  });

  /// How many of the 12 columns each child takes.
  final List<int> spans;

  /// The widgets.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    if (!RetroDesktopTheme.of(context).desk) {
      return RetroDesktopColumn(gap: 12, children: children);
    }
    return RetroDesktopEqualRow(
      flex: spans,
      gap: 12,
      columns: 12,
      children: children,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<int>('spans', spans));
  }
}

/// How the children of a [RetroDesktopFitRow] are aligned.
enum RetroDesktopFitAlign {
  /// In the middle.
  center,

  /// With their text on one line.
  baseline,

  /// At the bottom.
  bottom,
}

/// A row that doesn't overflow: one child, [fill], takes the width that the others leave.
///
/// It also works inside a `Row`.
///
/// ```dart
/// RetroDesktopFitRow(fill: 0, children: const [Text('A growing title'), Text('Detail')])
/// ```
class RetroDesktopFitRow extends MultiChildRenderObjectWidget {
  /// A row whose child number [fill] takes what is left.
  const RetroDesktopFitRow({
    super.key,
    required this.fill,
    this.gap = 8,
    this.align = RetroDesktopFitAlign.center,
    this.shrink = false,
    this.fillMin = 0,
    this.fillShare = 0,
    super.children,
  });

  /// Which child takes the width that is left; the first is 0.
  final int fill;

  /// The space between them.
  final double gap;

  /// The least width of that child.
  final double fillMin;

  /// The least width of that child as a share of the row, from 0 to 1.
  final double fillShare;

  /// How they are aligned.
  final RetroDesktopFitAlign align;

  /// Whether the row is only as wide as its content.
  final bool shrink;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopFitRow(this, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopFitRow)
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
        EnumProperty<RetroDesktopFitAlign>(
          'align',
          align,
          defaultValue: RetroDesktopFitAlign.center,
        ),
      )
      ..add(FlagProperty('shrink', value: shrink, ifTrue: 'shrink'));
  }
}

class _FitRowData extends ContainerBoxParentData<RenderBox> {}

/// The render object of a [RetroDesktopFitRow].
class _RenderRetroDesktopFitRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FitRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FitRowData> {
  /// A row with its settings.
  _RenderRetroDesktopFitRow(this._w, this._dir);
  RetroDesktopFitRow _w;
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
  // The heights asked at a width are the row's at that width: each child
  // measured at the width the row gives it there, so a label that wraps
  // reports its lines to an IntrinsicHeight round the row.
  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;
  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);
  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;
  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The row at [constraints], laid out and placed, or, [dry], measured; with
  // [baselineOf], the first child's baseline from the row's top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final kids = _kids;
    if (kids.isEmpty) return (size: constraints.smallest, baseline: null);
    Size lay(RenderBox kid, BoxConstraints at) => dry
        ? kid.getDryLayout(at)
        : (kid..layout(at, parentUsesSize: true)).size;
    final bounded = constraints.hasBoundedWidth;
    final total = constraints.maxWidth;
    final fillAt = _w.fill.clamp(0, kids.length - 1);
    final reserve = bounded ? math.max(_w.fillMin, _w.fillShare * total) : 0.0;
    var room = bounded ? total - _gaps() : double.infinity;
    final at = List<BoxConstraints>.filled(kids.length, const BoxConstraints());
    final sizes = List<Size>.filled(kids.length, Size.zero);
    for (var i = kids.length - 1; i >= 0; i--) {
      if (i == fillAt) continue;
      final most = bounded ? math.max(room - reserve, 0.0) : double.infinity;
      at[i] = BoxConstraints(maxWidth: most);
      sizes[i] = lay(kids[i], at[i]);
      if (bounded) room -= sizes[i].width;
    }
    final left = bounded ? math.max(room, 0.0) : double.infinity;
    at[fillAt] = _w.shrink || !bounded
        ? BoxConstraints(maxWidth: left)
        : BoxConstraints.tightFor(width: left);
    sizes[fillAt] = lay(kids[fillAt], at[fillAt]);
    final used = sizes.fold(0.0, (a, s) => a + s.width) + _gaps();
    final w = _w.shrink || !bounded ? constraints.constrainWidth(used) : total;
    double? lineOf(int i, TextBaseline baseline) => dry
        ? kids[i].getDryBaseline(at[i], baseline)
        : kids[i].getDistanceToBaseline(baseline, onlyReal: true);
    // Line them up.
    var above = 0.0, below = 0.0, tallest = 0.0;
    final ascents = List<double>.filled(kids.length, 0);
    for (var i = 0; i < kids.length; i++) {
      final h = sizes[i].height;
      tallest = math.max(tallest, h);
      if (_w.align == RetroDesktopFitAlign.baseline) {
        final a = lineOf(i, TextBaseline.alphabetic) ?? h;
        ascents[i] = a;
        above = math.max(above, a);
        below = math.max(below, h - a);
      }
    }
    final h = constraints.constrainHeight(
      _w.align == RetroDesktopFitAlign.baseline ? above + below : tallest,
    );
    double topOf(int i) => switch (_w.align) {
      RetroDesktopFitAlign.center => (h - sizes[i].height) / 2,
      RetroDesktopFitAlign.bottom => h - sizes[i].height,
      RetroDesktopFitAlign.baseline => above - ascents[i],
    };
    if (!dry) {
      var x = 0.0;
      for (var i = 0; i < kids.length; i++) {
        (kids[i].parentData as _FitRowData).offset = Offset(
          _dir == TextDirection.ltr ? x : w - x - sizes[i].width,
          topOf(i),
        );
        x += sizes[i].width + _w.gap;
      }
    }
    final firstLine = dry && baselineOf != null ? lineOf(0, baselineOf) : null;
    return (
      size: Size(w, h),
      baseline: firstLine == null ? null : firstLine + topOf(0),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// Columns as wide as their content, with the rest of the space between them. Where they don't fit, the longest texts
/// wrap.
///
/// ```dart
/// RetroDesktopAutoRow(children: const [Text('First'), Text('Second')])
/// ```
class RetroDesktopAutoRow extends MultiChildRenderObjectWidget {
  /// A row of children.
  const RetroDesktopAutoRow({super.key, this.gap = 14, super.children});

  /// The least space between them.
  final double gap;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopAutoRow(gap, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopAutoRow)
      .._gap = gap
      .._dir = Directionality.of(context)
      ..markNeedsLayout();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('gap', gap, defaultValue: 14));
  }
}

class _AutoRowData extends ContainerBoxParentData<RenderBox> {}

/// The render object of a [RetroDesktopAutoRow].
class _RenderRetroDesktopAutoRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _AutoRowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _AutoRowData> {
  /// A row with a gap.
  _RenderRetroDesktopAutoRow(this._gap, this._dir);
  double _gap;
  TextDirection _dir;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _AutoRowData) child.parentData = _AutoRowData();
  }

  double _gaps() => _gap * math.max(childCount - 1, 0);
  List<RenderBox> get _kids => [
    for (var c = firstChild; c != null; c = childAfter(c)) c,
  ];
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
  double computeMinIntrinsicHeight(double width) =>
      _kids.fold(0.0, (a, c) => math.max(a, c.getMinIntrinsicHeight(width)));
  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final kids = _kids;
    final w = constraints.maxWidth;
    final lo = [
      for (final c in kids)
        c.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
    ];
    final hi = [
      for (var i = 0; i < kids.length; i++)
        math.max(
          lo[i],
          kids[i].getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
        ),
    ];
    final ws = [...lo];
    var room = w - _gaps() - lo.fold(0.0, (a, b) => a + b);
    // Equal shares, each capped at what the column wants.
    while (room > .01) {
      final open = [
        for (var i = 0; i < ws.length; i++)
          if (hi[i] - ws[i] > .01) i,
      ];
      if (open.isEmpty) break;
      final share = room / open.length;
      for (final i in open) {
        final take = math.min(share, hi[i] - ws[i]);
        ws[i] += take;
        room -= take;
      }
    }
    var h = 0.0;
    for (var i = 0; i < kids.length; i++) {
      kids[i].layout(
        BoxConstraints(minWidth: ws[i], maxWidth: ws[i]),
        parentUsesSize: true,
      );
      h = math.max(h, kids[i].size.height);
    }
    final spare = math.max(0.0, room);
    final between = kids.length > 1 ? spare / (kids.length - 1) + _gap : 0.0;
    var x = 0.0;
    for (var i = 0; i < kids.length; i++) {
      final dx = _dir == TextDirection.ltr ? x : w - x - ws[i];
      (kids[i].parentData as _AutoRowData).offset = Offset(
        dx,
        (h - kids[i].size.height) / 2,
      );
      x += ws[i] + between;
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

/// A grid with the same number of columns at every width.
///
/// ```dart
/// RetroDesktopGridOf(columns: 2, children: const [Text('First'), Text('Second')])
/// ```
class RetroDesktopGridOf extends StatelessWidget {
  /// A grid of [children] in [columns] columns.
  const RetroDesktopGridOf({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 8,
    this.runGap,
  });

  /// How many columns there are.
  final int columns;

  /// The space between them.
  final double gap;

  /// The space between two rows; null takes [gap].
  final double? runGap;

  /// The widgets.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final part = children.sublist(i, math.min(i + columns, children.length));
      rows.add(
        RetroDesktopEqualRow(
          flex: List.filled(columns, 1),
          gap: gap,
          children: [
            ...part,
            for (var k = part.length; k < columns; k++) const SizedBox.shrink(),
          ],
        ),
      );
    }
    return RetroDesktopColumn(gap: runGap ?? gap, children: rows);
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

/// Two widgets at the two ends of a line, or below each other where they don't fit.
///
/// ```dart
/// RetroDesktopSplit(start: const Text('Main content'), end: const Text('Details'))
/// ```
class RetroDesktopSplit extends MultiChildRenderObjectWidget {
  /// One widget at the start and one at the end.
  RetroDesktopSplit({
    super.key,
    required Widget start,
    required Widget end,
    this.gap = 14,
    this.runGap = 0,
    this.bottoms = false,
  }) : super(children: [start, end]);

  /// The least space between them on a line.
  final double gap;

  /// The space between them below each other.
  final double runGap;

  /// Whether they are aligned at the bottom, and not with their text on one line.
  final bool bottoms;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopSplit(
        gap,
        runGap,
        Directionality.of(context),
        bottoms,
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopSplit)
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
      ..add(FlagProperty('bottoms', value: bottoms, ifTrue: 'bottoms'));
  }
}

class _SplitData extends ContainerBoxParentData<RenderBox> {}

/// The render object of a [RetroDesktopSplit].
class _RenderRetroDesktopSplit extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitData> {
  /// A line with its gaps.
  _RenderRetroDesktopSplit(this._gap, this._runGap, this._dir, this._bottoms);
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

/// A text whose lines are about equally long, such as for a title.
///
/// ```dart
/// RetroDesktopBalancedText('A carefully balanced heading', style: RetroDesktopTheme.of(context).textTheme.head)
/// ```
class RetroDesktopBalancedText extends StatelessWidget {
  /// A text that says [text].
  const RetroDesktopBalancedText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  /// The text.
  final String text;

  /// The style of the text.
  final TextStyle style;

  /// How it is aligned.
  final TextAlign textAlign;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    // Measured at the reader's text size (measured at the plain size, twice the text broke "keeping" into "keepin"
    // over "g"), its longest word whole on a line.
    return retroDesktopWholeWords(
      text,
      style,
      LayoutBuilder(
        builder: (context, c) {
          final dir = Directionality.of(context);
          final tp = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: dir,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: c.maxWidth);
          final lines = tp.computeLineMetrics().length;
          // Blink stops balancing past six lines; a long paragraph reads better set plainly.
          if (lines > 6) {
            tp.dispose();
            return Text(text, style: style, textAlign: textAlign);
          }
          var lo = math.min(
            c.maxWidth,
            retroDesktopWidestWord(
                  text,
                  style,
                  textScaler: MediaQuery.textScalerOf(context),
                ).ceilToDouble() +
                1,
          );
          var hi = c.maxWidth;
          for (var i = 0; i < 12 && hi - lo > 1; i++) {
            final mid = (lo + hi) / 2;
            tp.layout(maxWidth: mid);
            if (tp.computeLineMetrics().length > lines) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          tp.dispose();
          return Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: SizedBox(
              width: math.min(hi.ceilToDouble() + 1, c.maxWidth),
              child: Text(text, style: style, textAlign: textAlign),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(
        EnumProperty<TextAlign>(
          'textAlign',
          textAlign,
          defaultValue: TextAlign.start,
        ),
      );
  }
}

/// The width of the widest word of [text].
double retroDesktopWidestWord(
  String text,
  TextStyle style, {
  TextScaler textScaler = TextScaler.noScaling,
}) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'[\s/-]+'))) {
    if (word.isEmpty) continue;
    final tp = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    if (tp.width > widest) widest = tp.width;
    tp.dispose();
  }
  return widest;
}

/// Makes [child] smaller where the longest word of [text] would break.
Widget retroDesktopWholeWords(String text, TextStyle style, Widget child) =>
    LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) return child;
        final scaler = MediaQuery.textScalerOf(context);
        if (retroDesktopWidestWord(text, style, textScaler: scaler) <=
            box.maxWidth) {
          return child;
        }
        final plain = retroDesktopWidestWord(text, style);
        if (plain <= 0) return child;
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: math.max(1.0, box.maxWidth / plain - .01),
          child: child,
        );
      },
    );

/// A picture or a chart beside a text, or above it where the text would get too narrow.
///
/// ```dart
/// RetroDesktopBeside(object: const Icon(RetroDesktopGlyphs.folder), child: const RetroDesktopDescriptionList([RetroDesktopFact('Holds', '1.4 GB')]))
/// ```
class RetroDesktopBeside extends MultiChildRenderObjectWidget {
  /// A picture and a text.
  RetroDesktopBeside({
    super.key,
    required Widget object,
    required Widget child,
    this.gap = 16,
    this.minTextWidth = 140,
    this.maxObject = .42,
    this.objectAtEnd = false,
  }) : super(children: [object, child]);

  /// The space between them.
  final double gap;

  /// The least width of the text beside it.
  final double minTextWidth;

  /// How much of the width the picture can take, from 0 to 1.
  final double maxObject;

  /// Whether the picture is after the text.
  final bool objectAtEnd;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRetroDesktopBeside(
        gap,
        minTextWidth,
        maxObject,
        objectAtEnd,
        Directionality.of(context),
      );
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderRetroDesktopBeside)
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
        FlagProperty('objectAtEnd', value: objectAtEnd, ifTrue: 'objectAtEnd'),
      );
  }
}

class _BesideData extends ContainerBoxParentData<RenderBox> {}

/// The render object of a [RetroDesktopBeside].
class _RenderRetroDesktopBeside extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideData> {
  /// A picture and a text with their settings.
  _RenderRetroDesktopBeside(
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

/// A widget that fills the window it is in, which then adds no space around it.
abstract class RetroDesktopFlush {}

/// The width of a window from which buttons and fields are only as wide as their content.
const double retroDesktopHugFrom = 600;

/// The greatest width that a button fills from a window width of 600.
const double retroDesktopHugMost = 320;

/// Whether controls are only as wide as their content at [context].
bool retroDesktopHugs(BuildContext context) =>
    (MediaQuery.maybeSizeOf(context)?.width ?? 0) >= retroDesktopHugFrom;

/// Makes a button as wide as its space on a phone, and as wide as its label in a wide window; with [always] it is that
/// everywhere.
Widget retroDesktopButtonFill({required Widget child, bool always = false}) =>
    _ButtonWidth(always: always, child: child);

// Fill finite room without a LayoutBuilder, so a parent may also ask for
// intrinsic width. In an unbounded row the face takes its content width.
class _ButtonWidth extends SingleChildRenderObjectWidget {
  const _ButtonWidth({required this.always, required super.child});
  final bool always;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderButtonWidth(
    retroDesktopHugs(context),
    Directionality.maybeOf(context) ?? TextDirection.ltr,
  ).._always = always;
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderButtonWidth renderObject,
  ) => renderObject
    ..hug = retroDesktopHugs(context)
    ..always = always
    ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
}

class _RenderButtonWidth extends RenderShiftedBox {
  _RenderButtonWidth(this._hug, this._direction) : super(null);

  bool _hug;
  set hug(bool v) {
    if (v == _hug) return;
    _hug = v;
    markNeedsLayout();
  }

  bool _always = false;
  set always(bool v) {
    if (v == _always) return;
    _always = v;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection v) {
    if (v == _direction) return;
    _direction = v;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints box) {
    if (!box.hasBoundedWidth) return box;
    if (!_always && (!_hug || box.maxWidth <= retroDesktopHugMost + .5)) {
      return box.tighten(width: box.maxWidth);
    }
    final own = child!.getMaxIntrinsicWidth(
      box.hasBoundedHeight ? box.maxHeight : double.infinity,
    );
    final width = own.clamp(0.0, box.maxWidth);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: box.minHeight,
      maxHeight: box.maxHeight,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_inner(constraints)));

  @override
  void performLayout() {
    final kid = child!;
    kid.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(kid.size);
    final room = size.width - kid.size.width;
    (kid.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? room : 0,
      ((size.height - kid.size.height) / 2).roundToDouble(),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final kid = child;
    if (kid == null || !kid.hasSize || kid.size.isEmpty) return false;
    final at = (kid.parentData! as BoxParentData).offset;
    final on = Offset(
      position.dx.clamp(at.dx, at.dx + kid.size.width - .01),
      position.dy.clamp(at.dy, at.dy + kid.size.height - .01),
    );
    return result.addWithPaintOffset(
      offset: at,
      position: on,
      hitTest: (result, p) => kid.hitTest(result, position: p),
    );
  }
}
