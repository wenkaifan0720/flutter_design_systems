/// A month over the list of a day, which folds to one week as the list is
/// scrolled. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How far a month is folded.
class MonthFold extends ChangeNotifier {
  /// Calls [onFolded] when [isFolded] changes.
  MonthFold(this.onFolded);

  /// Called when [isFolded] changes.
  final VoidCallback onFolded;

  ScrollPosition? _position;
  // How high the weeks are that fold away.
  double _extent = 0;

  double get _pixels => switch (_position) {
    final position? when position.hasPixels => math.max(0, position.pixels),
    _ => 0,
  };

  /// From 0, the whole month, to 1, one week.
  double get amount => _extent <= 0 ? 0 : math.min(1, _pixels / _extent);

  /// Whether only the week of the chosen day is seen.
  bool get isFolded => _isFolded;
  bool _isFolded = false;

  /// The month has another form, in which it is whole.
  void unfold() => _follow(null);

  void _follow(ScrollPosition? position) {
    if (position == _position) return;
    _position?.removeListener(_moved);
    _position = position?..addListener(_moved);
    if (position == null) _isFolded = false;
  }

  void _moved() {
    notifyListeners();
    final isFolded = _extent > 0 && _pixels > _extent - 0.5;
    if (isFolded == _isFolded) return;
    _isFolded = isFolded;
    onFolded();
  }

  // The month has [extent] to fold now. It stays as far folded as it was, and
  // the list of another day is at its top.
  void _measure(double extent, {required bool isOther}) {
    final position = _position;
    if (position != null && position.hasPixels && position.pixels > 0) {
      final under = isOther ? 0 : math.max(0, position.pixels - _extent);
      position.correctPixels(amount * extent + under);
    }
    _extent = extent;
  }

  @override
  void dispose() {
    _follow(null);
    super.dispose();
  }
}

/// A month with the list of its chosen day, in one that scrolls.
class MonthOverList extends StatelessWidget {
  /// The [month] over the [list] of [day].
  const MonthOverList({
    super.key,
    required this.fold,
    required this.row,
    required this.weeks,
    required this.day,
    required this.month,
    required this.list,
  });

  /// How far it is folded.
  final MonthFold fold;

  /// How high a week is.
  final double row;

  /// How many weeks the month has.
  final int weeks;

  /// The chosen day.
  final DateTime day;

  /// The month, with its weeks in a [FoldedWeeks].
  final Widget month;

  /// The list.
  final Widget list;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: _FoldPhysics(fold),
      child: _MonthOverList(
        fold: fold,
        row: row,
        extent: (weeks - 1) * row,
        day: day,
        // So that it folds over a short list too.
        least: math.max(0, constraints.maxHeight - row),
        month: month,
        list: list,
      ),
    ),
  );
}

// Rests with the whole month or with one week, and not between them.
class _FoldPhysics extends ScrollPhysics {
  const _FoldPhysics(this.fold, {super.parent});

  final MonthFold fold;

  @override
  _FoldPhysics applyTo(ScrollPhysics? ancestor) =>
      _FoldPhysics(fold, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final simulation = super.createBallisticSimulation(position, velocity);
    final end = simulation?.x(double.infinity) ?? position.pixels;
    // Not a number where it springs back at the other end.
    if (!(end > 0 && end < fold._extent)) return simulation;
    final tolerance = toleranceFor(position);
    final opens = velocity.abs() > tolerance.velocity
        ? velocity < 0
        : position is ScrollPosition &&
              position.userScrollDirection == ScrollDirection.forward;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      opens ? 0 : fold._extent,
      velocity,
      tolerance: tolerance,
    );
  }
}

class _MonthOverList extends StatefulWidget {
  const _MonthOverList({
    required this.fold,
    required this.row,
    required this.extent,
    required this.day,
    required this.least,
    required this.month,
    required this.list,
  });

  final MonthFold fold;
  final double row, extent, least;
  final DateTime day;
  final Widget month, list;

  @override
  State<_MonthOverList> createState() => _MonthOverListState();
}

class _MonthOverListState extends State<_MonthOverList> {
  @override
  void initState() {
    super.initState();
    widget.fold._extent = widget.extent;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.fold._follow(Scrollable.of(context).position);
  }

  @override
  void didUpdateWidget(_MonthOverList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isOther = widget.day != oldWidget.day;
    if (isOther || widget.extent != oldWidget.extent) {
      widget.fold._measure(widget.extent, isOther: isOther);
    }
  }

  @override
  void dispose() {
    widget.fold._follow(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Folding(
    fold: widget.fold,
    row: widget.row,
    least: widget.least,
    month: widget.month,
    list: widget.list,
  );
}

enum _Slot { month, list }

class _Folding extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _Folding({
    required this.fold,
    required this.row,
    required this.least,
    required this.month,
    required this.list,
  });

  final MonthFold fold;
  final double row, least;
  final Widget month, list;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget childForSlot(_Slot slot) => switch (slot) {
    _Slot.month => month,
    _Slot.list => list,
  };

  @override
  _RenderFolding createRenderObject(BuildContext context) =>
      _RenderFolding(fold, row, least);

  @override
  void updateRenderObject(BuildContext context, _RenderFolding renderObject) =>
      renderObject
        ..fold = fold
        ..row = row
        ..least = least;
}

// The month stays at the top of what is seen and gets lower; what is under it
// goes on as soon as it is one week.
class _RenderFolding extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox>
    implements RenderAbstractViewport {
  _RenderFolding(this._fold, this._row, this._least);

  MonthFold _fold;
  set fold(MonthFold value) {
    if (value == _fold) return;
    if (attached) {
      _fold.removeListener(_moved);
      value.addListener(_moved);
    }
    _fold = value;
    markNeedsLayout();
  }

  // How far it was folded when it was laid out.
  double _amount = 0;

  void _moved() {
    if (_fold.amount != _amount) {
      markNeedsLayout();
    } else {
      markNeedsPaint();
      markNeedsSemanticsUpdate();
    }
  }

  double _row;
  set row(double value) {
    if (value == _row) return;
    _row = value;
    markNeedsLayout();
  }

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  RenderBox get _month => childForSlot(_Slot.month)!;
  RenderBox get _list => childForSlot(_Slot.list)!;

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _fold.addListener(_moved);
  }

  @override
  void detach() {
    _fold.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  Size _sizeOf(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final wide = BoxConstraints.tightFor(width: constraints.maxWidth);
    final month = measure(_month, wide).height;
    final list = measure(_list, wide.copyWith(minHeight: _least)).height;
    final whole = _row + _fold._extent;
    final open = month + _fold._extent * _fold.amount;
    return Size(
      constraints.maxWidth,
      // Always the same, to the last digit, or what scrolls it stops.
      ((open - whole).abs() < 0.01 ? whole : open) + list,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeOf(
    constraints,
    (child, constraints) => child.getDryLayout(constraints),
  );

  @override
  void performLayout() {
    size = _sizeOf(constraints, (child, constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    });
    _amount = _fold.amount;
  }

  Offset _offsetOf(RenderObject child) => Offset(
    0,
    child == _month ? _fold._pixels : size.height - _list.size.height,
  );

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final Offset(:dx, :dy) = _offsetOf(child);
    transform.translateByDouble(dx, dy, 0, 1);
  }

  // Where the list is not under the month.
  Rect get _seen => Rect.fromLTRB(
    0,
    _fold._pixels + _month.size.height,
    size.width,
    size.height,
  );

  bool get _isUnder => _fold._pixels > _fold._extent;

  @override
  void paint(PaintingContext context, Offset offset) {
    void paint(RenderBox child, PaintingContext context, Offset offset) =>
        context.paintChild(child, offset + _offsetOf(child));
    if (_isUnder) {
      _clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        _seen,
        (context, offset) => paint(_list, context, offset),
        oldLayer: _clip.layer,
      );
    } else {
      _clip.layer = null;
      paint(_list, context, offset);
    }
    paint(_month, context, offset);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      child == _list && _isUnder ? _seen : null;

  // A screen reader goes back to what is under the month.
  @override
  Rect? describeSemanticsClip(RenderObject? child) =>
      child == _list ? Offset.zero & size : null;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [_month, if (_seen.contains(position)) _list]) {
      final isHit = result.addWithPaintOffset(
        offset: _offsetOf(child),
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      );
      if (isHit) return true;
    }
    return false;
  }

  // Where [target] is, and for one in the list the week that lies over it, so
  // that it is brought out from under that.
  Rect _toReveal(RenderObject target, Rect? rect) {
    final place = MatrixUtils.transformRect(
      target.getTransformTo(this),
      rect ?? target.paintBounds,
    );
    RenderObject? child = target;
    while (child != null && child.parent != this) {
      child = child.parent;
    }
    return child == _list
        ? Rect.fromLTRB(place.left, place.top - _row, place.right, place.bottom)
        : place;
  }

  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) => RenderAbstractViewport.of(parent).getOffsetToReveal(
    this,
    alignment,
    rect: _toReveal(target, rect),
    axis: axis,
  );

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) => super.showOnScreen(
    descendant: this,
    rect: descendant == null || descendant == this
        ? rect
        : _toReveal(descendant, rect),
    duration: duration,
    curve: curve,
  );
}

/// The weeks of a month, of which only one is left as it folds.
class FoldedWeeks extends SingleChildRenderObjectWidget {
  /// The weeks in [child], of which the one at [index] stays.
  const FoldedWeeks({
    super.key,
    required this.fold,
    required this.index,
    required this.row,
    super.child,
  });

  /// How far they are folded.
  final MonthFold fold;

  /// Which week stays.
  final int index;

  /// How high a week is.
  final double row;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFoldedWeeks(fold, index, row);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderFoldedWeeks)
    ..fold = fold
    ..index = index
    ..row = row;
}

class _RenderFoldedWeeks extends RenderShiftedBox {
  _RenderFoldedWeeks(this._fold, this._index, this._row) : super(null);

  MonthFold _fold;
  set fold(MonthFold value) {
    if (value == _fold) return;
    if (attached) {
      _fold.removeListener(_moved);
      value.addListener(_moved);
    }
    _fold = value;
    markNeedsLayout();
  }

  // How far it was folded when it was laid out.
  double _amount = 0;

  void _moved() {
    if (_fold.amount != _amount) markNeedsLayout();
  }

  int _index;
  set index(int value) {
    if (value == _index) return;
    _index = value;
    markNeedsLayout();
  }

  double _row;
  set row(double value) {
    if (value == _row) return;
    _row = value;
    markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _fold.addListener(_moved);
  }

  @override
  void detach() {
    _fold.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  Size _folded(Size size) =>
      Size(size.width, size.height - (size.height - _row) * _fold.amount);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _folded(child!.getDryLayout(constraints));

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    _amount = _fold.amount;
    size = _folded(child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      -_index * _row * _fold.amount,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_fold.amount == 0) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _fold.amount == 0 ? null : Offset.zero & size;
}
