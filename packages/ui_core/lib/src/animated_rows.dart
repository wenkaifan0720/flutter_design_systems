/// A column whose rows move when its items change.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'internal/row_ends.dart';
import 'motion.dart';

/// Builds the row of [item].
///
/// {@category Data display}
typedef RawAnimatedRowBuilder<T> = Widget Function(
  BuildContext context,
  T item,
);

/// Builds the way a row [child] comes in or leaves.
///
/// {@category Data display}
typedef RawAnimatedRowTransitionBuilder = Widget Function(
  BuildContext context,
  RawAnimatedRowDetails details,
  Widget child,
);

/// What [RawAnimatedRows.transitionBuilder] gets to draw a row that comes in or
/// leaves.
///
/// {@category Data display}
@immutable
class RawAnimatedRowDetails {
  /// Made by the [RawAnimatedRows].
  const RawAnimatedRowDetails({
    required this.presence,
    required this.isLeaving,
  });

  /// From 0 to 1 as the row comes in, and back to 0 as it leaves. A spring can
  /// go past 1 for a moment.
  final Animation<double> presence;

  /// Whether the row leaves.
  final bool isLeaving;
}

/// A column with a row for each of [items], which animates when the items
/// change: new rows come in, others leave, and rows in a new order move to
/// their place.
///
/// Just give it the new list. [transitionBuilder] draws how a row comes in and
/// leaves; with Reduce Motion rows only fade in.
///
/// It builds every row, so use a `ListView` for more than a few hundred.
///
/// ```dart
/// RawAnimatedRows<String>(
///   items: tasks,
///   itemBuilder: (context, task) => Text(task),
///   transitionBuilder: (context, details, child) =>
///       FadeTransition(opacity: details.presence, child: child),
/// )
/// ```
///
/// {@category Data display}
class RawAnimatedRows<T> extends StatefulWidget {
  /// A column with a row for each of [items].
  const RawAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.transitionBuilder,
    this.keyOf,
    this.spacing = 0,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.moveMotion,
    this.extentCurve = Curves.linear,
    this.step = 0,
    this.animateFirst = false,
    this.clipBehavior = Clip.none,
  }) : assert(spacing >= 0 && step >= 0);

  /// The items, in order.
  final List<T> items;

  /// Builds the row of an item, also while the row leaves.
  final RawAnimatedRowBuilder<T> itemBuilder;

  /// Builds a row on its way in or out.
  final RawAnimatedRowTransitionBuilder transitionBuilder;

  /// Returns what tells items apart, such as an id, different for each; null
  /// uses the item itself.
  final Object? Function(T item)? keyOf;

  /// The space between two rows.
  final double spacing;

  /// How a row comes in and leaves.
  final RawMotion motion;

  /// How a row moves to a new place; null uses [motion]. A timed motion runs as
  /// a spring.
  final RawMotion? moveMotion;

  /// How the height of a row grows as it comes in. With an [Interval] the space
  /// opens before the row shows.
  final Curve extentCurve;

  /// The steps in which the rows move, for a design on a grid; 0 moves them
  /// smoothly.
  final double step;

  /// Whether the first rows come in with an animation too.
  final bool animateFirst;

  /// Whether a row is cut at the edge of its space while it comes in or leaves.
  final Clip clipBehavior;

  @override
  State<RawAnimatedRows<T>> createState() => _RawAnimatedRowsState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        ObjectFlagProperty<RawAnimatedRowBuilder<T>>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawAnimatedRowTransitionBuilder>.has(
          'transitionBuilder',
          transitionBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Object? Function(T item)?>.has('keyOf', keyOf))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(DiagnosticsProperty<RawMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'moveMotion',
          moveMotion,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Curve>(
          'extentCurve',
          extentCurve,
          defaultValue: Curves.linear,
        ),
      )
      ..add(DoubleProperty('step', step, defaultValue: 0.0))
      ..add(FlagProperty('animateFirst', value: animateFirst, ifTrue: 'comes'))
      ..add(
        EnumProperty<Clip>(
          'clipBehavior',
          clipBehavior,
          defaultValue: Clip.none,
        ),
      );
  }
}

// One item's row, there or on its way.
class _Row<T> {
  _Row(this.id, this.item, this.presence, this._newShift);

  final Object? id;
  T item;
  final AnimationController presence;

  // How far above (below 0) or below its place the row is drawn, on its way
  // to it; made when the row first moves.
  final ValueGetter<AnimationController> _newShift;
  AnimationController? _shift;
  AnimationController get shift => _shift ??= _newShift();
  double get shiftNow => _shift?.value ?? 0;

  // The row keeps its state whatever is drawn round it on its way.
  final GlobalKey body = GlobalKey();
  final FocusNode area = FocusNode(
    debugLabel: 'RawAnimatedRows row',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool leaving = false;

  bool get gone => leaving && !presence.isAnimating && presence.value <= 0;

  bool get resting => !leaving && !presence.isAnimating;

  void dispose() {
    presence.dispose();
    _shift?.dispose();
    area.dispose();
  }
}

// Tells a render object that something it reads has moved.
class _Bell extends ChangeNotifier {
  void ring() => notifyListeners();
}

class _RawAnimatedRowsState<T> extends State<RawAnimatedRows<T>>
    with TickerProviderStateMixin {
  final _Bell _opened = _Bell();
  final _Bell _shifted = _Bell();
  // In the order they stand, those on their way out among the rest.
  List<_Row<T>> _rows = [];
  int _order = 0;
  bool _started = false;

  Object? _idOf(T item) => widget.keyOf == null ? item : widget.keyOf!(item);

  _Row<T> _newRow(T item, double presence) {
    final controller =
        (widget.motion is RawTimedMotion
              ? AnimationController(vsync: this, value: presence)
              : AnimationController.unbounded(vsync: this, value: presence))
          ..addListener(_opened.ring)
          ..addStatusListener(_moved);
    return _Row(
      _idOf(item),
      item,
      controller,
      () =>
          AnimationController.unbounded(vsync: this)
            ..addListener(_shifted.ring),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final comes = widget.animateFirst;
    _rows = [for (final item in widget.items) _newRow(item, comes ? 0 : 1)];
    assert(_debugIdsDiffer(), 'two items share a key');
    if (comes) _rows.forEach(_come);
  }

  @override
  void didUpdateWidget(RawAnimatedRows<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  bool _debugIdsDiffer() =>
      {for (final item in widget.items) _idOf(item)}.length ==
      widget.items.length;

  RawMotionMode get _mode => RawMotionScope.of(context);

  void _come(_Row<T> row) {
    row.leaving = false;
    widget.motion.drive(
      row.presence,
      1,
      mode: _mode,
      effects: _mode != RawMotionMode.full,
    );
  }

  void _leave(_Row<T> row) {
    row.leaving = true;
    // Its room closes at once under Reduce Motion, so it can't fade in it.
    final mode = _mode == RawMotionMode.full ? _mode : RawMotionMode.off;
    widget.motion.drive(row.presence, 0, mode: mode);
  }

  // Works out what came, went and moved, and sets it on its way.
  void _follow() {
    assert(_debugIdsDiffer(), 'two items share a key');
    final old = _rows;
    final byId = {for (final row in old) row.id: row};
    final kept = <Object?>{};
    final next = <_Row<T>>[];
    for (final item in widget.items) {
      final id = _idOf(item);
      final row = byId[id];
      kept.add(id);
      if (row == null) {
        next.add(_newRow(item, 0));
      } else {
        row.item = item;
        next.add(row);
      }
    }
    // A row that leaves stays after the row it stood after.
    _Row<T>? focused;
    for (final (i, row) in old.indexed) {
      if (kept.contains(row.id)) continue;
      next.insert(i == 0 ? 0 : next.indexOf(old[i - 1]) + 1, row);
      if (row.area.hasFocus) focused = row;
    }
    final stood = [
      for (final row in next)
        if (byId.containsKey(row.id)) row,
    ];
    if (!listEquals(stood, old)) _order++;
    _rows = next;
    // While the row still stands among its neighbours.
    if (focused != null) _handFocusFrom(focused);
    // Over a copy: a row that goes at once is taken out of the list as it is
    // told to leave.
    for (final row in [...next]) {
      if (!kept.contains(row.id)) {
        if (!row.leaving) _leave(row);
      } else if (row.leaving || !byId.containsKey(row.id)) {
        _come(row);
      }
    }
    _clear();
  }

  void _moved(AnimationStatus status) {
    if (status.isAnimating || !mounted) return;
    setState(_clear);
  }

  // Takes away the rows that have left.
  void _clear() {
    for (final row in _rows.where((r) => r.gone).toList()) {
      _rows.remove(row);
      // Its controller may be telling us so: let it finish first.
      WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
    }
  }

  // The focus was in a row that leaves: to the first control of the next
  // row, else of the one before.
  void _handFocusFrom(_Row<T> from) {
    final at = _rows.indexOf(from);
    final near = [..._rows.skip(at + 1), ..._rows.take(at).toList().reversed];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final row in near.where((r) => !r.leaving)) {
        for (final node in row.area.descendants) {
          if (node.canRequestFocus && !node.skipTraversal) {
            node.requestFocus();
            return;
          }
        }
      }
    });
  }

  bool _toEnd({required bool last}) => [
    for (final row in last ? _rows.reversed : _rows)
      if (!row.leaving) row.area,
  ].any(focusRow);

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    _opened.dispose();
    _shifted.dispose();
    super.dispose();
  }

  Widget _build(BuildContext context, _Row<T> row, bool reduced) {
    Widget child = KeyedSubtree(
      key: row.body,
      child: Builder(
        builder: (context) => widget.itemBuilder(context, row.item),
      ),
    );
    if (!row.resting) {
      child = reduced
          ? FadeTransition(opacity: row.presence, child: child)
          : widget.transitionBuilder(
              context,
              RawAnimatedRowDetails(
                presence: row.presence,
                isLeaving: row.leaving,
              ),
              child,
            );
    }
    return _RowSlot(
      key: ObjectKey(row),
      row: row,
      child: Focus(
        focusNode: row.area,
        includeSemantics: false,
        child: ExcludeFocus(
          excluding: row.leaving,
          child: IgnorePointer(
            ignoring: row.leaving,
            child: ExcludeSemantics(excluding: row.leaving, child: child),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final policy = RawMotionPolicy.of(context);
    return RowEnds(
      toEnd: _toEnd,
      child: _RowsBox(
        order: _order,
        opened: _opened,
        shifted: _shifted,
        spring: policy.reduceMotion
            ? null
            : policy.springOf(widget.moveMotion ?? widget.motion),
        spacing: widget.spacing,
        extentCurve: widget.extentCurve,
        step: widget.step,
        clipBehavior: widget.clipBehavior,
        children: [
          for (final row in _rows) _build(context, row, policy.reduceMotion),
        ],
      ),
    );
  }
}

class _RowSlotData extends ContainerBoxParentData<RenderBox> {
  _Row<Object?>? row;

  // The room it has, and whether it has been laid out in the box before.
  double extent = 0;
  bool placed = false;
}

class _RowSlot extends ParentDataWidget<_RowSlotData> {
  const _RowSlot({super.key, required this.row, required super.child});

  final _Row<Object?> row;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _RowSlotData;
    if (identical(data.row, row)) return;
    data.row = row;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _RowsBox;
}

class _RowsBox extends MultiChildRenderObjectWidget {
  const _RowsBox({
    required this.order,
    required this.opened,
    required this.shifted,
    required this.spring,
    required this.spacing,
    required this.extentCurve,
    required this.step,
    required this.clipBehavior,
    required super.children,
  });

  final int order;
  final Listenable opened;
  final Listenable shifted;

  /// The spring with which a row moves to a new place; null moves it at once.
  final SpringDescription? spring;
  final double spacing;
  final Curve extentCurve;
  final double step;
  final Clip clipBehavior;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRows(
    order: order,
    opened: opened,
    shifted: shifted,
    spring: spring,
    spacing: spacing,
    extentCurve: extentCurve,
    step: step,
    clipBehavior: clipBehavior,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderRows renderObject) {
    renderObject
      ..order = order
      ..spring = spring
      ..spacing = spacing
      ..extentCurve = extentCurve
      ..step = step
      ..clipBehavior = clipBehavior;
  }
}

class _RenderRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowSlotData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowSlotData>
    implements RawPaintsNothing {
  _RenderRows({
    required this._order,
    required this.opened,
    required this.shifted,
    required this.spring,
    required this._spacing,
    required this._extentCurve,
    required this._step,
    required this._clipBehavior,
  }) : _laidOrder = _order;

  final Listenable opened;
  final Listenable shifted;
  SpringDescription? spring;

  int _order;
  int _laidOrder;
  set order(int value) {
    if (value == _order) return;
    _order = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  Curve _extentCurve;
  set extentCurve(Curve value) {
    if (value == _extentCurve) return;
    _extentCurve = value;
    markNeedsLayout();
  }

  double _step;
  set step(double value) {
    if (value == _step) return;
    _step = value;
    markNeedsLayout();
  }

  Clip _clipBehavior;
  set clipBehavior(Clip value) {
    if (value == _clipBehavior) return;
    _clipBehavior = value;
    markNeedsPaint();
  }

  static _RowSlotData _of(RenderBox child) => child.parentData! as _RowSlotData;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowSlotData) child.parentData = _RowSlotData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    opened.addListener(markNeedsLayout);
    shifted.addListener(_moved);
  }

  @override
  void detach() {
    opened.removeListener(markNeedsLayout);
    shifted.removeListener(_moved);
    super.detach();
  }

  void _moved() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  // The share of its room a row has: whole at rest, whatever the curve.
  double _shareOf(_RowSlotData data) {
    final row = data.row;
    if (row == null || row.resting) return 1;
    // Under Reduce Motion a new row fades in where it stays.
    if (spring == null) return row.leaving ? 0 : 1;
    return _extentCurve.transform(row.presence.value.clamp(0.0, 1.0));
  }

  double _stepped(double extent) =>
      _step <= 0 ? extent : (extent / _step - 1e-3).ceil() * _step;

  // Where a row is drawn beside its place: on its way there, in whole steps.
  double _shiftOf(_RowSlotData data) {
    final shift = data.row?.shiftNow ?? 0;
    return _step <= 0 ? shift : (shift / _step).round() * _step;
  }

  // Calls [place] with each row's top and room, and answers the height of
  // all. The room between two rows opens and closes with them: as wide as
  // the lower one is there, and as any row over it is.
  double _stack(
    double Function(RenderBox child) heightOf, [
    void Function(RenderBox child, double top, double extent)? place,
  ]) {
    var top = 0.0;
    var over = 0.0;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      final share = _shareOf(_of(child));
      top += _spacing * share * over;
      over = 1 - (1 - over) * (1 - share);
      final height = heightOf(child);
      final extent = share >= 1 ? height : _stepped(height * share);
      place?.call(child, top, extent);
      top += extent;
    }
    return top;
  }

  static BoxConstraints _rowsWithin(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? BoxConstraints.tightFor(width: constraints.maxWidth)
      : BoxConstraints(minWidth: constraints.minWidth);

  double _widest(double Function(RenderBox child) widthOf) {
    var width = 0.0;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      width = math.max(width, widthOf(child));
    }
    return width;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widest((child) => child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widest((child) => child.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _stack((child) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _stack((child) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final own = _rowsWithin(constraints);
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _widest((child) => child.getDryLayout(own).width);
    return constraints.constrain(
      Size(width, _stack((child) => child.getDryLayout(own).height)),
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final own = _rowsWithin(constraints);
    double? first;
    _stack((child) => child.getDryLayout(own).height, (child, top, _) {
      if (first != null) return;
      final at = child.getDryBaseline(own, baseline);
      if (at != null) first = top + at;
    });
    return first;
  }

  @override
  void performLayout() {
    final own = _rowsWithin(constraints);
    final spring = this.spring;
    // In a new order each row goes on from where it was drawn.
    final reordered = _order != _laidOrder;
    _laidOrder = _order;
    var width = 0.0;
    final height = _stack(
      (child) {
        child.layout(own, parentUsesSize: true);
        width = math.max(width, child.size.width);
        return child.size.height;
      },
      (child, top, extent) {
        final data = _of(child);
        if (reordered && data.placed && spring != null) {
          final row = data.row!;
          final from = data.offset.dy + row.shiftNow - top;
          if (from.abs() > 0.5) {
            final shift = row.shift;
            shift.animateWith(
              rawSpringSimulation(
                spring,
                from: from,
                to: 0,
                velocity: shift.velocity,
                tolerance: _within,
              ),
            );
          }
        }
        data
          ..offset = Offset(0, top)
          ..extent = extent
          ..placed = true;
      },
    );
    if (constraints.hasBoundedWidth) width = constraints.maxWidth;
    size = constraints.constrain(Size(width, height));
  }

  // Within a tenth of a pixel, and slow: there.
  static const Tolerance _within = Tolerance(distance: 0.1, velocity: 4);

  Offset _placeOf(RenderBox child) {
    final data = _of(child);
    return data.offset + Offset(0, _shiftOf(data));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      final data = _of(child);
      final at = offset + _placeOf(child);
      final row = child;
      if (_clipBehavior != Clip.none &&
          data.extent < child.size.height - 0.01) {
        if (data.extent <= 0) continue;
        context.pushClipRect(
          needsCompositing,
          at,
          Offset.zero & Size(size.width, data.extent),
          (context, at) => context.paintChild(row, at),
          clipBehavior: _clipBehavior,
        );
      } else {
        context.paintChild(child, at);
      }
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final at = _placeOf(child);
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (
      RenderBox? child = lastChild;
      child != null;
      child = childBefore(child)
    ) {
      final row = child;
      final hit = result.addWithPaintOffset(
        offset: _placeOf(row),
        position: position,
        hitTest: (result, at) => row.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }
}
