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

/// The rows that sum others up, whether the last one stays at the bottom of
/// the grid, and the columns with a total. The first cell of such a row is as wide as
/// those up to the next of these columns.
typedef GridSummaries = ({
  bool Function(int row) has,
  bool hasFoot,
  Set<int> columns,
});

/// Which of the rows from [first] to [last] couldn't be loaded.
typedef GridFailed = ({int first, int last})? Function(int first, int last);

/// Whether some of the rows from [first] to [last] aren't there, and will be in a
/// moment.
typedef GridComing = bool Function(int first, int last);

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

  /// Over the rows that couldn't be loaded, as far as they are seen.
  static const failure = field + 4;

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
    required this.summaries,
    required this.failed,
    required this.isComing,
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

  /// The rows that sum others up.
  final GridSummaries summaries;

  /// Which of the rows that are seen couldn't be loaded.
  final GridFailed failed;

  /// Whether those that are seen will be there in a moment.
  final GridComing isComing;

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
      summaries: summaries,
      failed: failed,
      isComing: isComing,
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
    required this.summaries,
    required this.failed,
    required this.isComing,
    required this.pixelRatio,
  }) : super(mainAxis: Axis.vertical);

  final ColumnLayout columns;
  final int rowCount;
  final double rowExtent, headingExtent, pixelRatio;
  final String? semanticLabel;
  final ValueListenable<GridRange?> range;
  final GridSummaries summaries;
  final GridFailed failed;
  final GridComing isComing;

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
        summaries: summaries,
        failed: failed,
        isComing: isComing,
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
    ..summaries = summaries
    ..failed = failed
    ..isComing = isComing
    ..pixelRatio = pixelRatio;
}

// The parts of a grid that are clipped on their own: the columns that stay at
// the start (-1), those that scroll and those that stay at the end (1), each in
// the headings (-1), in the rows that scroll and at the foot (1). A cell that goes
// from the first ones on over the second is a side of its own (2).
typedef _Part = ({int side, int band});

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
    required this._summaries,
    required this._failed,
    required this._isComing,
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

  GridSummaries _summaries;
  set summaries(GridSummaries value) {
    _summaries = value;
    markNeedsLayout();
  }

  GridFailed _failed;
  set failed(GridFailed value) {
    _failed = value;
    markNeedsLayout();
  }

  GridComing _isComing;
  set isComing(GridComing value) {
    _isComing = value;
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
      final ChildVicinity(:xIndex, :yIndex) = _at(child);
      // What is wider than its column has room in the others.
      if (xIndex == i && !(covered.length > 1 && _coversAt(yIndex - 1, i))) {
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

  double _topOf(int row) => _head + _snap(row * _rowExtent) - _down;

  // How far down the rows are seen.
  double get _down => _held ?? _snap(verticalOffset.pixels);

  // That, while the rows further on are on their way; where it was last; and where
  // people have scrolled since.
  double? _held;
  double _drawn = 0;
  final _passed = <double>[];

  // Rows of a database come in a few milliseconds, and often a frame is sooner.
  // It shows those from before, or the last ones on the way that are there, and
  // nothing flickers.
  void _hold(double room) {
    bool isComing(double down) => _isComing(
      math.max(0, down) ~/ _rowExtent,
      math.min(_scrolled, ((down + room) / _rowExtent).ceil()) - 1,
    );
    _held = null;
    final to = _down;
    if (isComing(to)) {
      _passed.add(to);
      final there = _passed.lastIndexWhere((down) => !isComing(down));
      _held = there < 0
          ? math.min(_drawn, math.max(0, _rowCount * _rowExtent - room))
          : _passed[there];
      if (there > 0) _passed.removeRange(0, there);
    } else {
      _passed.clear();
    }
    _drawn = _down;
  }

  // Where the row is seen. The last one stays at the foot.
  ({double top, double bottom}) _lineOf(int row) => isFoot(row)
      ? (top: _foot, bottom: _footEnd)
      : (top: _topOf(row), bottom: _topOf(row + 1));

  /// Whether [row] is the one that stays at the bottom.
  bool isFoot(int row) => _summaries.hasFoot && row == _rowCount - 1;

  // How many rows scroll.
  int get _scrolled => _rowCount - (_summaries.hasFoot ? 1 : 0);

  /// The columns that the first cell covers in a row that sums others up.
  List<int> get covered => _covered;
  List<int> _covered = const [];

  bool _coversAt(int row, int column) =>
      row >= 0 && _summaries.has(row) && _covered.contains(column);

  // Where that cell begins and ends. It stays with a pinned column, and goes on
  // over those that scroll up to the next total. Without one it stays in view,
  // until the next total comes and pushes it out.
  ({double left, double right}) get _wide {
    final (:left, right: own) = _spanOf(_covered.first);
    final right = _spanOf(_covered.last).right, seen = _end - _after;
    return switch ((_sideOf(_covered.first), _sideOf(_covered.last))) {
      (0, _) => (
        left: math.max(left, math.min(0, right - (own - left))),
        right: math.min(right, seen),
      ),
      (final first, final last) when first == last => (
        left: left,
        right: right,
      ),
      _ => (left: left, right: clampDouble(right, _before, seen)),
    };
  }

  /// Whether the next total has gone under that cell, which is no longer wider
  /// than the pinned columns.
  bool get isNarrow =>
      _covered.isEmpty ||
      _sideOf(_covered.first) == _sideOf(_covered.last) ||
      _wide.right <= _before;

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
    _pins = (start: start, end: start && before + after <= width / 2);
    _before = _pins.start ? _snap(before) : 0;
    _after = _pins.end ? _snap(after) : 0;
    _end = math.min(width, _snap(total));
    final head = math.min(_snap(_headingExtent), height);
    _head = head;
    _covered = const [];
    if (order.firstOrNull case final lead?) {
      final side = _sideOf(lead);
      _covered = [
        lead,
        ...order
            .skip(1)
            .takeWhile(
              (i) =>
                  !_summaries.columns.contains(i) &&
                  // From the columns at the start on over those that scroll.
                  (_sideOf(i) == side || side < 0 && _sideOf(i) == 0),
            ),
      ];
    }
    verticalOffset.applyContentDimensions(
      0,
      math.max(0, _rowCount * _rowExtent - (height - head)),
    );
    horizontalOffset.applyContentDimensions(0, math.max(0, total - width));

    _hold(height - head);
    final down = _down;
    final extent = _snap(_rowExtent);
    _foot = _footEnd = height;
    if (_summaries.hasFoot) {
      _foot = clampDouble(
        _topOf(_rowCount - 1),
        head,
        math.max(head, _snap(height) - extent),
      );
      _footEnd = _foot + extent;
    }
    List<({int column, double left, double width})> placesOf(
      Iterable<int> columns,
      ({double left, double right}) Function(int column) spanOf,
    ) => [
      for (final i in columns)
        if (spanOf(i) case (:final left, :final right)
            when _sideOf(i) != 0 ||
                i == kept ||
                right > _before - _ahead && left < _end - _after + _ahead)
          (column: i, left: left, width: math.max(0, right - left)),
    ];
    final places = placesOf(order, _spanOf);
    final summed = [
      ...placesOf(_covered.take(1), (_) => _wide),
      for (final place in places)
        if (!_covered.contains(place.column)) place,
    ];

    void line(int y, double top, double height) {
      for (final (:column, :left, :width)
          in y > 0 && _summaries.has(y - 1) ? summed : places) {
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
          _scrolled,
          ((down + height - head + _ahead) / _rowExtent).ceil(),
        );
    for (var row = first; row < last; row++) {
      final top = _topOf(row);
      line(row + 1, top, _topOf(row + 1) - top);
    }
    if (_summaries.hasFoot) line(_rowCount, _foot, extent);
    _layoutExtras();
    _layoutFailure();
  }

  // Over those of the rows that are seen, so that it stays as long as they do.
  void _layoutFailure() {
    final down = _down;
    final rows = _failed(
      down ~/ _rowExtent,
      math.min(_scrolled, ((down + _foot - _head) / _rowExtent).ceil()) - 1,
    );
    if (rows == null) return;
    final top = math.max(_head, _topOf(rows.first)),
        height = math.min(_foot, _topOf(rows.last + 1)) - top;
    if (height <= 0) return;
    final child = buildOrObtainChildFor(
      const ChildVicinity(xIndex: GridExtra.failure, yIndex: 0),
    );
    child?.layout(BoxConstraints.tight(Size(_end, height)));
    if (child != null) parentDataOf(child).layoutOffset = Offset(0, top);
  }

  // Where the headings end, and where the foot begins and ends: without one,
  // where the grid does.
  double _head = 0, _foot = 0, _footEnd = 0;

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
    // One row may be a summary, with a cell that is wider.
    final alone = range.first == range.last;
    final wide = alone && _coversAt(range.first, shown.first);
    final seen = _framed = Rect.fromLTRB(
      first < 0 || wide && _sideOf(_covered.first) < 0 ? 0 : _before,
      isFoot(range.first) ? _foot : _head,
      last > 0 ? width : _end - _after,
      math.max(_head, isFoot(range.last) ? height : _foot),
    );
    var left = alone
            ? _cellRect(range.first, shown.first).left
            : _spanOf(shown.first).left,
        right = alone
            ? _cellRect(range.first, shown.last).right
            : _spanOf(shown.last).right;
    // Where it goes from pinned columns to the others it has no gap.
    if (first < 0 && last == 0) right = math.max(right, _before);
    if (first == 0 && last > 0) left = math.min(left, _end - _after);
    // Thousands of rows are too high to be painted, so it ends soon after what
    // is seen of it.
    final around = seen.inflate(GridExtra.handleExtent);
    final frame = Rect.fromLTRB(
      clampDouble(left, around.left, around.right),
      clampDouble(_lineOf(range.first).top, around.top, around.bottom),
      clampDouble(right, around.left, around.right),
      clampDouble(_lineOf(range.last).bottom, around.top, around.bottom),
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
    final bottom = _foot;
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
      band: 0,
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
    final (:left, :right) = _coversAt(row, column) ? _wide : _spanOf(column);
    final (:top, :bottom) = _lineOf(row);
    return Rect.fromLTRB(left, top, right, bottom);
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

  /// The cell that is nearest to [position], among those that scroll or those at
  /// the [foot]; null only without cells.
  ({int row, int column})? cellNearest(Offset position, {bool foot = false}) {
    if (_rowCount == 0 || _columns.order.isEmpty) return null;
    final x = clampDouble(_fromStart(position.dx), 0, size.width - .01),
        y = clampDouble(position.dy, _head, math.max(_head, _foot - .01)),
        row = (y - _head + _down) ~/ _rowExtent;
    return (
      row: foot ? _rowCount - 1 : math.min(row, _scrolled - 1),
      column: _columnAt(x) ?? _columns.order.last,
    );
  }

  /// The first row that is seen whole.
  int get firstSeen => math.min(
    (verticalOffset.pixels / _rowExtent - .01).ceil(),
    math.max(0, _scrolled - 1),
  );

  /// How many rows are seen whole.
  int get rowsSeen => math.max(1, (_foot - _head) ~/ _rowExtent);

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
    if (position.dy >= _foot) {
      return position.dy < _footEnd ? _rowCount - 1 : null;
    }
    final row = (position.dy - _head + _down) ~/ _rowExtent;
    return row < _scrolled ? row : null;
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
      if (to == at) return;
      _held = null;
      offset.moveTo(to, duration: duration, curve: curve);
    }

    if (row != null && !isFoot(row)) {
      show(
        verticalOffset,
        row * _rowExtent,
        (row + 1) * _rowExtent,
        size.height - _head - (_footEnd - _foot),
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
    return (
      side: _coversAt(yIndex - 1, xIndex) && !isNarrow ? 2 : _sideOf(xIndex),
      band: yIndex == 0
          ? -1
          : isFoot(yIndex - 1)
          ? 1
          : 0,
    );
  }

  // Where the cells of [part] are. They [paint] further where others scroll away
  // under them: their shadow, or the line above the totals, lies over those.
  Rect _clipOf(_Part part, {bool paint = false}) {
    final (left, right) = switch (part.side) {
      2 => (0.0, _end - _after),
      < 0 => (0.0, paint ? _end - _after : _before),
      > 0 => (paint ? _before : _end - _after, size.width),
      _ => (_before, _end - _after),
    };
    final (top, bottom) = switch (part.band) {
      < 0 => (0.0, _head),
      > 0 => (paint ? _head : _foot, size.height),
      _ => (_head, _foot),
    };
    return _onScreen(Rect.fromLTRB(left, top, right, bottom));
  }

  // The totals lie over all rows, and the pinned ones over the others.
  static int _depthOf(_Part part) =>
      (part.band > 0 ? 3 : 0) +
      switch (part.side) {
        0 => 0,
        2 => 1,
        _ => 2,
      };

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
    RenderBox? frame, editor, failure;
    final editorClip = _editorClip;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!parentDataOf(child).isVisible) continue;
      final x = _at(child).xIndex;
      if (x == GridExtra.frame) {
        frame = child;
      } else if (x == GridExtra.field && editorClip != null) {
        editor = child;
      } else if (x == GridExtra.failure) {
        failure = child;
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
    final inOrder = parts.entries.toList()
      ..sort((a, b) => _depthOf(a.key).compareTo(_depthOf(b.key)));
    for (final MapEntry(key: part, value: children) in inOrder) {
      final clip = _clips[part] ??= LayerHandle<ClipRectLayer>();
      clip.layer = context.pushClipRect(
        needsCompositing,
        offset,
        _clipOf(part, paint: true),
        (context, offset) {
          for (final child in children) {
            paintAt(context, child, offset);
          }
        },
        oldLayer: clip.layer,
      );
    }
    // Under the frame: people see which cell they are at.
    if (failure != null) paintAt(context, failure, offset);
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
                : Rect.fromLTRB(
                    0,
                    _lineOf(y - 1).top,
                    size.width,
                    _lineOf(y - 1).bottom,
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
