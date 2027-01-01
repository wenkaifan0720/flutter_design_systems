// What a data grid is seen through: rows and columns that scroll, with the
// headings and the pinned columns in their places. It builds only the cells
// that are on the screen.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'column_layout.dart';

/// The cells that are selected, from the first row to the last one, with the
/// places of their columns; and the cell that has the keyboard, which an editor
/// may cover.
typedef GridRange = ({
  int row,
  int column,
  int first,
  int last,
  Set<int> columns,
  bool isEdited,
});

/// What else stands in a grid, each with its x in the line of the headings.
abstract final class GridExtra {
  /// What has the keyboard, in the cell that people are at.
  static const field = 1 << 30;

  /// Round the cells that are selected.
  static const frame = field + 1;

  /// At the first corner of those cells.
  static const firstHandle = field + 2;

  /// At their last corner.
  static const lastHandle = field + 3;

  /// How large the place of a handle is, which a finger has to find.
  static const double handleExtent = 44;
}

/// The cells of a grid. In [delegate] x is the place of a column in
/// [ColumnLayout.columns], and y is 0 for the headings and 1 for the first row.
class GridScrollView extends TwoDimensionalScrollView {
  /// Shows [rowCount] rows, each [rowExtent] high.
  const GridScrollView({
    super.key,
    required super.delegate,
    required super.verticalDetails,
    required super.horizontalDetails,
    required this.viewportKey,
    required this.columns,
    required this.rowCount,
    required this.rowExtent,
    required this.headingExtent,
    required this.semanticLabel,
    required this.range,
  }) : super(diagonalDragBehavior: DiagonalDragBehavior.weightedContinuous);

  /// Finds the [RenderGridViewport].
  final GlobalKey viewportKey;

  /// Where the columns are.
  final ColumnLayout columns;

  /// How many rows there are.
  final int rowCount;

  /// How high a row is, and the headings.
  final double rowExtent, headingExtent;

  /// What a screen reader calls the grid.
  final String? semanticLabel;

  /// The cells that are selected.
  final ValueListenable<GridRange?> range;

  @override
  Widget buildViewport(
    BuildContext context,
    ViewportOffset verticalOffset,
    ViewportOffset horizontalOffset,
  ) => _Wheel(
    down: verticalOffset as ScrollPosition,
    along: horizontalOffset as ScrollPosition,
    child: _GridViewport(
      key: viewportKey,
      verticalOffset: verticalOffset,
      verticalAxisDirection: verticalDetails.direction,
      horizontalOffset: horizontalOffset,
      horizontalAxisDirection: horizontalDetails.direction,
      delegate: delegate,
      columns: columns,
      rowCount: rowCount,
      rowExtent: rowExtent,
      headingExtent: headingExtent,
      semanticLabel: semanticLabel,
      range: range,
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    ),
  );
}

/// Builds the cells of a [GridScrollView].
class GridDelegate extends TwoDimensionalChildDelegate {
  /// Builds each with [_build].
  GridDelegate(this._build);

  final TwoDimensionalIndexedWidgetBuilder _build;

  @override
  Widget? build(BuildContext context, ChildVicinity vicinity) =>
      _build(context, vicinity);

  /// Builds the cells on the screen again.
  void refresh() => notifyListeners();

  @override
  bool shouldRebuild(GridDelegate old) => false;
}

// A wheel and a trackpad in a browser say how far in both directions at once.
// Each of two scroll views, one in the other, would take the whole event for
// its own direction.
class _Wheel extends StatelessWidget {
  const _Wheel({required this.down, required this.along, required this.child});

  final ScrollPosition down, along;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: (event) {
      if (event is! PointerScrollEvent) return;
      final turned =
          event.kind == PointerDeviceKind.mouse &&
          HardwareKeyboard.instance.logicalKeysPressed.any(
            ScrollConfiguration.of(context).pointerAxisModifiers.contains,
          );
      final Offset(:dx, :dy) = event.scrollDelta;
      final by = {
        down: turned ? dx : dy,
        along:
            (turned ? dy : dx) *
            (axisDirectionIsReversed(along.axisDirection) ? -1 : 1),
      }..removeWhere((position, by) => !_goes(position, by));
      if (by.isEmpty) return;
      GestureBinding.instance.pointerSignalResolver.register(event, (event) {
        by.forEach((position, by) => position.pointerScroll(by));
        (event as PointerScrollEvent).respond(allowPlatformDefault: false);
      });
    },
    child: child,
  );

  // Whether it can scroll by it, or the page round the grid may.
  static bool _goes(ScrollPosition position, double by) =>
      position.physics.shouldAcceptUserOffset(position) &&
      (by < 0 && position.pixels > position.minScrollExtent ||
          by > 0 && position.pixels < position.maxScrollExtent);
}

class _GridViewport extends TwoDimensionalViewport {
  const _GridViewport({
    super.key,
    required super.verticalOffset,
    required super.verticalAxisDirection,
    required super.horizontalOffset,
    required super.horizontalAxisDirection,
    required super.delegate,
    required this.columns,
    required this.rowCount,
    required this.rowExtent,
    required this.headingExtent,
    required this.semanticLabel,
    required this.range,
    required this.pixelRatio,
  }) : super(mainAxis: Axis.vertical);

  final ColumnLayout columns;
  final int rowCount;
  final double rowExtent, headingExtent, pixelRatio;
  final String? semanticLabel;
  final ValueListenable<GridRange?> range;

  @override
  RenderGridViewport createRenderObject(BuildContext context) =>
      RenderGridViewport(
        verticalOffset: verticalOffset,
        verticalAxisDirection: verticalAxisDirection,
        horizontalOffset: horizontalOffset,
        horizontalAxisDirection: horizontalAxisDirection,
        delegate: delegate,
        childManager: context as TwoDimensionalChildManager,
        columns: columns,
        rowCount: rowCount,
        rowExtent: rowExtent,
        headingExtent: headingExtent,
        semanticLabel: semanticLabel,
        range: range,
        pixelRatio: pixelRatio,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderGridViewport renderObject,
  ) => renderObject
    ..verticalOffset = verticalOffset
    ..horizontalOffset = horizontalOffset
    ..horizontalAxisDirection = horizontalAxisDirection
    ..delegate = delegate
    ..rowCount = rowCount
    ..rowExtent = rowExtent
    ..headingExtent = headingExtent
    ..semanticLabel = semanticLabel
    ..pixelRatio = pixelRatio;
}

// The parts of a grid that are clipped on their own: the columns that stay at
// the start, those that scroll and those that stay at the end, each with its
// headings.
typedef _Part = ({int side, bool heading});

/// The cells on the screen, in their places.
class RenderGridViewport extends RenderTwoDimensionalViewport {
  /// See [GridScrollView].
  RenderGridViewport({
    required super.verticalOffset,
    required super.verticalAxisDirection,
    required super.horizontalOffset,
    required super.horizontalAxisDirection,
    required super.delegate,
    required super.childManager,
    required this._columns,
    required this._rowCount,
    required this._rowExtent,
    required this._headingExtent,
    required this._semanticLabel,
    required this._range,
    required this._pixelRatio,
  }) : super(mainAxis: Axis.vertical);

  final ColumnLayout _columns;
  final ValueListenable<GridRange?> _range;

  int _rowCount;
  set rowCount(int value) {
    if (value == _rowCount) return;
    _rowCount = value;
    markNeedsLayout();
  }

  double _rowExtent;
  set rowExtent(double value) {
    if (value == _rowExtent) return;
    _rowExtent = value;
    markNeedsLayout();
  }

  double _headingExtent;
  set headingExtent(double value) {
    if (value == _headingExtent) return;
    _headingExtent = value;
    markNeedsLayout();
  }

  double _pixelRatio;
  set pixelRatio(double value) {
    if (value == _pixelRatio) return;
    _pixelRatio = value;
    markNeedsLayout();
  }

  String? _semanticLabel;
  set semanticLabel(String? value) {
    if (value == _semanticLabel) return;
    _semanticLabel = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _range.addListener(markNeedsLayout);
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsLayout)
      ..wants.add(_wants);
  }

  @override
  void detach() {
    _range.removeListener(markNeedsLayout);
    _columns
      ..removeListener(markNeedsLayout)
      ..moves.removeListener(markNeedsLayout)
      ..wants.remove(_wants);
    super.detach();
  }

  // How wide the widest cell of the column [i] would like to be.
  double _wants(int i) {
    var most = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_at(child).xIndex == i) {
        most = math.max(most, child.getMaxIntrinsicWidth(double.infinity));
      }
    }
    return most;
  }

  ChildVicinity _at(RenderBox child) => parentDataOf(child).vicinity;

  /// Whether the pinned columns at each side stay where they are. In a narrow
  /// window, where they would leave too little room, they scroll with the others:
  /// those at the end first.
  ({bool start, bool end}) get pins => _pins;
  ({bool start, bool end}) _pins = (start: true, end: true);

  // How wide the pinned columns are at each side, and where the last one ends:
  // in a wide window before the grid does.
  double _before = 0, _after = 0, _end = 0;

  // Cells that share an edge have to share its pixel too. The edge is rounded
  // where it is in the table, so that no cell changes its size on the way.
  double _snap(double at) => (at * _pixelRatio).roundToDouble() / _pixelRatio;

  // A little more than is seen, so that a screen reader finds what comes next.
  static const _ahead = 120.0;

  int _sideOf(int column) => switch (_columns.zoneOf(column)) {
    < 0 when _pins.start => -1,
    > 0 when _pins.end => 1,
    _ => 0,
  };

  // Where the column [i] begins and ends, counted from the start of the grid.
  ({double left, double right}) _spanOf(int i) {
    final ColumnLayout(:starts, :widths, :total, :shifts) = _columns;
    final by =
        switch (_sideOf(i)) {
          < 0 => 0.0,
          > 0 => _end - _snap(total),
          _ => -_snap(horizontalOffset.pixels),
        } +
        _snap(shifts[i] ?? 0);
    return (
      left: by + _snap(starts[i]),
      right: by + _snap(starts[i] + widths[i]),
    );
  }

  double _topOf(int row) =>
      _head + _snap(row * _rowExtent) - _snap(verticalOffset.pixels);

  /// The column whose heading has the keyboard: it is there even when it isn't
  /// seen.
  int? kept;

  @override
  void layoutChildSequence() {
    final Size(:width, :height) = viewportDimension;
    _columns.room(width);
    final ColumnLayout(:order, :widths, :total) = _columns;
    double wide(int side) => order
        .where((i) => _columns.zoneOf(i).sign == side)
        .fold(0, (sum, i) => sum + widths[i]);
    final before = wide(-1), after = wide(1);
    final start = before <= width / 2;
    _pins = (start: start, end: (start ? before : 0) + after <= width / 2);
    _before = _pins.start ? _snap(before) : 0;
    _after = _pins.end ? _snap(after) : 0;
    _end = math.min(width, _snap(total));
    final head = math.min(_snap(_headingExtent), height);
    _head = head;
    verticalOffset.applyContentDimensions(
      0,
      math.max(0, _rowCount * _rowExtent - (height - head)),
    );
    horizontalOffset.applyContentDimensions(0, math.max(0, total - width));

    final down = _snap(verticalOffset.pixels);
    final places = <({int column, double left, double width})>[];
    for (final i in order) {
      final (:left, :right) = _spanOf(i);
      if (_sideOf(i) != 0 ||
          i == kept ||
          right > _before - _ahead && left < _end - _after + _ahead) {
        places.add((column: i, left: left, width: right - left));
      }
    }

    void line(int y, double top, double height) {
      for (final (:column, :left, :width) in places) {
        final child = buildOrObtainChildFor(
          ChildVicinity(xIndex: column, yIndex: y),
        );
        if (child == null) continue;
        child.layout(BoxConstraints.tightFor(width: width, height: height));
        parentDataOf(child).layoutOffset = Offset(left, top);
      }
    }

    line(0, 0, head);
    final first = math.max(0, (down - _ahead) ~/ _rowExtent),
        last = math.min(
          _rowCount,
          ((down + height - head + _ahead) / _rowExtent).ceil(),
        );
    for (var row = first; row < last; row++) {
      final top = _topOf(row);
      line(row + 1, top, _topOf(row + 1) - top);
    }
    _layoutExtras();
  }

  double _head = 0;

  // Where the frame is seen: not under a pinned column that isn't in it.
  Rect _framed = Rect.zero;

  void _layoutExtras() {
    final Size(:width, :height) = viewportDimension;
    void put(int x, Rect place) {
      final child = buildOrObtainChildFor(ChildVicinity(xIndex: x, yIndex: 0));
      if (child == null) return;
      child.layout(BoxConstraints.tight(place.size));
      parentDataOf(child).layoutOffset = place.topLeft;
    }

    final range = _range.value;
    final shown = [
      for (final i in _columns.order)
        if (range?.columns.contains(i) ?? false) i,
    ];
    if (range == null || shown.isEmpty) {
      put(
        GridExtra.field,
        Rect.fromLTWH(
          0,
          _head,
          math.min(width, _rowExtent),
          math.min(height, _rowExtent),
        ),
      );
      return;
    }
    final cell = _cellRect(range.row, range.column);
    if (range.isEdited) {
      _layoutEditor(cell);
    } else {
      // It stays on the screen, where the browser looks for what has its focus.
      put(
        GridExtra.field,
        Offset(
              clampDouble(cell.left, 0, math.max(0, width - cell.width)),
              clampDouble(
                cell.top,
                _head,
                math.max(_head, height - cell.height),
              ),
            ) &
            cell.size,
      );
    }

    final first = _sideOf(shown.first), last = _sideOf(shown.last);
    final seen = _framed = Rect.fromLTRB(
      first < 0 ? 0 : _before,
      _head,
      last > 0 ? width : _end - _after,
      math.max(_head, height),
    );
    var left = _spanOf(shown.first).left, right = _spanOf(shown.last).right;
    // Where it goes from pinned columns to the others it has no gap.
    if (first < 0 && last == 0) right = math.max(right, _before);
    if (first == 0 && last > 0) left = math.min(left, _end - _after);
    // Thousands of rows are too high to be painted, so it ends soon after what
    // is seen of it.
    final around = seen.inflate(GridExtra.handleExtent);
    final frame = Rect.fromLTRB(
      clampDouble(left, around.left, around.right),
      clampDouble(_topOf(range.first), around.top, around.bottom),
      clampDouble(right, around.left, around.right),
      clampDouble(_topOf(range.last + 1), around.top, around.bottom),
    );
    put(GridExtra.frame, frame);
    for (final (x, corner) in [
      (GridExtra.firstHandle, frame.topLeft),
      (GridExtra.lastHandle, frame.bottomRight),
    ]) {
      // At the edge of the grid it is seen whole. With its corner out of sight
      // it is too, but it is still there for a finger that pulls it.
      final at = seen.inflate(1).contains(corner)
          ? Offset(
              clampDouble(corner.dx, 8, math.max(8, width - 8)),
              clampDouble(corner.dy, 8, math.max(8, height - 8)),
            )
          : const Offset(-GridExtra.handleExtent, -GridExtra.handleExtent);
      put(
        x,
        Rect.fromCenter(
          center: at,
          width: GridExtra.handleExtent,
          height: GridExtra.handleExtent,
        ),
      );
    }
  }

  // As high as its words, over the rows below; or up from the last ones, where
  // there is no more room.
  void _layoutEditor(Rect cell) {
    final editor = buildOrObtainChildFor(
      const ChildVicinity(xIndex: GridExtra.field, yIndex: 0),
    );
    if (editor == null) return;
    final bottom = viewportDimension.height;
    editor.layout(
      BoxConstraints(
        minWidth: cell.width,
        maxWidth: cell.width,
        minHeight: cell.height,
        maxHeight: math.max(cell.height, bottom - _head),
      ),
      parentUsesSize: true,
    );
    final top = cell.top + cell.height > bottom
        ? cell.top
        : math.min(cell.top, math.max(_head, bottom - editor.size.height));
    parentDataOf(editor).layoutOffset = Offset(cell.left, top);
  }

  // Where the editor is seen: not under a pinned column.
  Rect? get _editorClip => switch (_range.value) {
    final range? when range.isEdited => _clipOf((
      side: _sideOf(range.column),
      heading: false,
    )),
    _ => null,
  };

  /// Whether [position] is on the editor.
  bool isOnField(Offset position) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_at(child).xIndex == GridExtra.field) {
        return (parentDataOf(child).paintOffset! & child.size).contains(
              position,
            ) &&
            (_editorClip?.contains(position) ?? true);
      }
    }
    return false;
  }

  Rect _cellRect(int row, int column) {
    final (:left, :right) = _spanOf(column);
    return Rect.fromLTRB(left, _topOf(row), right, _topOf(row + 1));
  }

  // What is counted from the start of the grid, as it is on the screen.
  Rect _onScreen(Rect rect) => horizontalAxisDirection == AxisDirection.right
      ? rect
      : Rect.fromLTRB(
          size.width - rect.right,
          rect.top,
          size.width - rect.left,
          rect.bottom,
        );

  double _fromStart(double x) =>
      horizontalAxisDirection == AxisDirection.right ? x : size.width - x;

  int? _columnAt(double x) {
    int? found;
    for (final i in _columns.order) {
      final (:left, :right) = _spanOf(i);
      // A pinned one lies over those that scroll.
      if (x >= left && x < right && (found == null || _sideOf(i) != 0)) {
        found = i;
      }
    }
    return found;
  }

  /// The cell at [position], and null where there is none.
  ({int row, int column})? cellAt(Offset position) {
    final row = rowAt(position), column = _columnAt(_fromStart(position.dx));
    return row == null || column == null ? null : (row: row, column: column);
  }

  /// The cell that is nearest to [position]; null only without cells.
  ({int row, int column})? cellNearest(Offset position) {
    if (_rowCount == 0 || _columns.order.isEmpty) return null;
    final x = clampDouble(_fromStart(position.dx), 0, size.width - .01),
        y = clampDouble(position.dy, _head, math.max(_head, size.height - .01)),
        row = (y - _head + _snap(verticalOffset.pixels)) ~/ _rowExtent;
    return (
      row: math.min(row, _rowCount - 1),
      column: _columnAt(x) ?? _columns.order.last,
    );
  }

  /// The first row that is seen whole.
  int get firstSeen => math.min(
    (verticalOffset.pixels / _rowExtent - .01).ceil(),
    math.max(0, _rowCount - 1),
  );

  /// How many rows are seen whole.
  int get rowsSeen => math.max(1, (size.height - _head) ~/ _rowExtent);

  /// Scrolls as little as it takes for the cell to be seen, and so does the page
  /// round the grid.
  void showCell(int row, int column) {
    reveal(row: row, column: column);
    final cell = _onScreen(_cellRect(row, column)), all = Offset.zero & size;
    if (!cell.overlaps(all)) return;
    parent?.showOnScreen(descendant: this, rect: cell.intersect(all));
  }

  /// The row at [position], and null outside of the rows.
  int? rowAt(Offset position) {
    if (position.dy < _head || !(Offset.zero & size).contains(position)) {
      return null;
    }
    final row =
        (position.dy - _head + _snap(verticalOffset.pixels)) ~/ _rowExtent;
    return row < _rowCount ? row : null;
  }

  /// Scrolls as little as it takes for the cell to be seen.
  void reveal({
    int? row,
    int? column,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    void show(ViewportOffset offset, double start, double end, double room) {
      final at = offset.pixels,
          to = start < at || end - start > room
              ? start
              : end > at + room
              ? end - room
              : at;
      if (to != at) offset.moveTo(to, duration: duration, curve: curve);
    }

    if (row != null) {
      show(
        verticalOffset,
        row * _rowExtent,
        (row + 1) * _rowExtent,
        size.height - _head,
      );
    }
    if (column != null && _sideOf(column) == 0) {
      final start = _columns.starts[column] - _before;
      show(
        horizontalOffset,
        start,
        start + _columns.widths[column],
        size.width - _before - _after,
      );
    }
  }

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    var child = descendant;
    while (child != null && child.parent != this) {
      child = child.parent;
    }
    if (child is RenderBox && _at(child).xIndex < GridExtra.field) {
      final ChildVicinity(:xIndex, :yIndex) = _at(child);
      reveal(
        row: yIndex > 0 ? yIndex - 1 : null,
        column: xIndex,
        duration: duration,
        curve: curve,
      );
    }
    // And the grid in the page round it, or only the caret in the editor.
    final isEdited = child is RenderBox && _at(child).xIndex == GridExtra.field;
    parent?.showOnScreen(
      descendant: this,
      rect: child == null
          ? rect
          : isEdited && rect != null
          ? MatrixUtils.transformRect(
              descendant!.getTransformTo(this),
              rect,
            ).intersect(Offset.zero & size)
          : Offset.zero & size,
      duration: duration,
      curve: curve,
    );
  }

  _Part _partOf(RenderBox child) {
    final ChildVicinity(:xIndex, :yIndex) = _at(child);
    return (side: _sideOf(xIndex), heading: yIndex == 0);
  }

  Rect _clipOf(_Part part) {
    final (left, right) = switch (part.side) {
      < 0 => (0.0, _before),
      > 0 => (_end - _after, size.width),
      _ => (_before, _end - _after),
    };
    final top = part.heading ? 0.0 : _head,
        bottom = part.heading ? _head : size.height;
    return _onScreen(Rect.fromLTRB(left, top, right, bottom));
  }

  @override
  Rect describeApproximatePaintClip(RenderObject child) =>
      _at(child as RenderBox).xIndex < GridExtra.field
      ? _clipOf(_partOf(child))
      : Offset.zero & size;

  final _clips = <_Part, LayerHandle<ClipRectLayer>>{};
  final _frameClip = LayerHandle<ClipRectLayer>(),
      _editorLayer = LayerHandle<ClipRectLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintAt(PaintingContext context, RenderBox child, Offset offset) =>
        context.paintChild(child, offset + parentDataOf(child).paintOffset!);
    final parts = <_Part, List<RenderBox>>{};
    final held = <RenderBox>[], over = <RenderBox>[];
    RenderBox? frame, editor;
    final editorClip = _editorClip;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!parentDataOf(child).isVisible) continue;
      final x = _at(child).xIndex;
      if (x == GridExtra.frame) {
        frame = child;
      } else if (x == GridExtra.field && editorClip != null) {
        editor = child;
      } else if (x >= GridExtra.field) {
        over.add(child);
      } else if (x == _columns.held) {
        held.add(child);
      } else {
        (parts[_partOf(child)] ??= []).add(child);
      }
    }
    // A column that is moved lies over the others.
    for (final child in held) {
      (parts[_partOf(child)] ??= []).add(child);
    }
    for (final part in _clips.keys) {
      if (!parts.containsKey(part)) _clips[part]!.layer = null;
    }
    for (final MapEntry(key: part, value: children) in parts.entries) {
      final clip = _clips[part] ??= LayerHandle<ClipRectLayer>();
      clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        _clipOf(part),
        (context, offset) {
          for (final child in children) {
            paintAt(context, child, offset);
          }
        },
        oldLayer: clip.layer,
      );
    }
    _frameClip.layer = frame == null
        ? null
        : context.pushClipRect(
            needsCompositing,
            offset,
            _onScreen(_framed),
            (context, offset) => paintAt(context, frame!, offset),
            oldLayer: _frameClip.layer,
          );
    _editorLayer.layer = editor == null
        ? null
        : context.pushClipRect(
            needsCompositing,
            offset,
            editorClip!,
            (context, offset) => paintAt(context, editor!, offset),
            oldLayer: _editorLayer.layer,
          );
    for (final child in over) {
      paintAt(context, child, offset);
    }
  }

  @override
  void dispose() {
    for (final clip in _clips.values) {
      clip.layer = null;
    }
    _frameClip.layer = null;
    _editorLayer.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool reaches(RenderBox child) => result.addWithPaintOffset(
      offset: parentDataOf(child).paintOffset,
      position: position,
      hitTest: (result, at) => child.hitTest(result, position: at),
    );
    RenderBox? hit;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!parentDataOf(child).isVisible) continue;
      if (_at(child).xIndex == GridExtra.field && _editorClip != null) {
        if (isOnField(position) && reaches(child)) return true;
      } else if (_at(child).xIndex >= GridExtra.field) {
        if (reaches(child)) return true;
      } else if ((parentDataOf(child).paintOffset! & child.size).contains(
            position,
          ) &&
          _clipOf(_partOf(child)).contains(position) &&
          (hit == null || _at(child).xIndex == _columns.held)) {
        hit = child;
      }
    }
    return hit != null && reaches(hit);
  }

  // The table that a screen reader hears, and its rows by their y.
  SemanticsNode? _table;
  final _rows = <int, SemanticsNode>{};

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    // Each cell says where it is: [cellIndex]. The field isn't one.
    final lines = <int, List<SemanticsNode>>{}, others = <SemanticsNode>[];
    for (final child in children) {
      if (child.indexInParent case final index?) {
        (lines[index ~/ _columns.columns.length] ??= []).add(child);
      } else {
        others.add(child);
      }
    }
    final places = {for (final (at, i) in _columns.order.indexed) i: at};
    int place(SemanticsNode cell) =>
        places[cell.indexInParent! % _columns.columns.length] ?? 0;
    _rows.removeWhere((y, _) => !lines.containsKey(y));
    final down = verticalOffset.pixels;
    final named = SemanticsConfiguration()
      ..role = SemanticsRole.table
      ..explicitChildNodes = true
      ..textDirection = horizontalAxisDirection == AxisDirection.right
          ? TextDirection.ltr
          : TextDirection.rtl;
    if (_semanticLabel case final label?) named.label = label;
    final table = (_table ??= SemanticsNode(showOnScreen: showOnScreen))
      ..rect = Offset.zero & size;
    table.updateWith(
      config: named,
      childrenInInversePaintOrder: [
        for (final y in lines.keys.toList()..sort())
          (_rows[y] ??= SemanticsNode(
              showOnScreen: () => reveal(row: y > 0 ? y - 1 : null),
            ))
            // The cells keep the places that they have in the grid.
            ..rect = y == 0
                ? Rect.fromLTWH(0, 0, size.width, _head)
                : Rect.fromLTWH(
                    0,
                    _head + (y - 1) * _rowExtent - down,
                    size.width,
                    _rowExtent,
                  )
            ..updateWith(
              config: SemanticsConfiguration()
                ..role = SemanticsRole.row
                ..indexInParent = y,
              childrenInInversePaintOrder: lines[y]!
                ..sort((a, b) => place(a).compareTo(place(b))),
            ),
      ],
    );
    node.updateWith(
      config: config,
      childrenInInversePaintOrder: [table, ...others],
    );
  }

  /// What the cell of the column [x] in the line [y] has as its
  /// [SemanticsNode.indexInParent].
  static int cellIndex(int x, int y, int columns) => y * columns + x;

  @override
  void clearSemantics() {
    super.clearSemantics();
    _table = null;
    _rows.clear();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rowCount', _rowCount))
      ..add(DoubleProperty('rowExtent', _rowExtent))
      ..add(DoubleProperty('headingExtent', _headingExtent));
  }
}
