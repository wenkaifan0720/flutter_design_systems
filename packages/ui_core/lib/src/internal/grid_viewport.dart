// What a data grid is seen through: rows and columns that scroll, with the
// headings and the pinned columns in their places. It builds only the cells
// that are on the screen.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'column_layout.dart';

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
    required this.pixelRatio,
  }) : super(mainAxis: Axis.vertical);

  final ColumnLayout columns;
  final int rowCount;
  final double rowExtent, headingExtent, pixelRatio;
  final String? semanticLabel;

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
    required this._pixelRatio,
  }) : super(mainAxis: Axis.vertical);

  final ColumnLayout _columns;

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
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsLayout)
      ..wants.add(_wants);
  }

  @override
  void detach() {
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

  /// Whether the pinned columns stay where they are. In a narrow window they
  /// would leave too little room, so they scroll with the others.
  bool get pins => _pins;
  bool _pins = true;

  // How wide the pinned columns are at each side.
  double _before = 0, _after = 0;

  // Cells that share an edge have to share its pixel too. The edge is rounded
  // where it is in the table, so that no cell changes its size on the way.
  double _snap(double at) => (at * _pixelRatio).roundToDouble() / _pixelRatio;

  // A little more than is seen, so that a screen reader finds what comes next.
  static const _ahead = 120.0;

  int _sideOf(int column) => _pins ? _columns.zoneOf(column).sign : 0;

  @override
  void layoutChildSequence() {
    final Size(:width, :height) = viewportDimension;
    _columns.room(width);
    final ColumnLayout(:order, :starts, :widths, :total, :shifts) = _columns;
    double wide(int side) => order
        .where((i) => _columns.zoneOf(i).sign == side)
        .fold(0, (sum, i) => sum + widths[i]);
    final before = wide(-1), after = wide(1);
    _pins = before + after <= width / 2;
    _before = _pins ? _snap(before) : 0;
    _after = _pins ? _snap(after) : 0;
    final head = math.min(_snap(_headingExtent), height);
    _head = head;
    verticalOffset.applyContentDimensions(
      0,
      math.max(0, _rowCount * _rowExtent - (height - head)),
    );
    horizontalOffset.applyContentDimensions(0, math.max(0, total - width));

    final down = _snap(verticalOffset.pixels),
        along = _snap(horizontalOffset.pixels);
    final places = <({int column, double left, double width})>[];
    for (final i in order) {
      final start = _snap(starts[i]), side = _sideOf(i);
      final cell = (
        column: i,
        left:
            switch (side) {
              < 0 => start,
              > 0 => width - _snap(total) + start,
              _ => start - along,
            } +
            _snap(shifts[i] ?? 0),
        width: _snap(starts[i] + widths[i]) - start,
      );
      if (side != 0 ||
          cell.left + cell.width > _before - _ahead &&
              cell.left < width - _after + _ahead) {
        places.add(cell);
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
      final top = _snap(row * _rowExtent);
      line(row + 1, head + top - down, _snap((row + 1) * _rowExtent) - top);
    }
  }

  double _head = 0;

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
    if (child is RenderBox) {
      final ChildVicinity(:xIndex, :yIndex) = _at(child);
      reveal(
        row: yIndex > 0 ? yIndex - 1 : null,
        column: xIndex,
        duration: duration,
        curve: curve,
      );
    }
    // And the grid in the page round it.
    parent?.showOnScreen(
      descendant: this,
      rect: child == null ? rect : Offset.zero & size,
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
      > 0 => (size.width - _after, size.width),
      _ => (_before, size.width - _after),
    };
    final top = part.heading ? 0.0 : _head,
        bottom = part.heading ? _head : size.height;
    return horizontalAxisDirection == AxisDirection.right
        ? Rect.fromLTRB(left, top, right, bottom)
        : Rect.fromLTRB(size.width - right, top, size.width - left, bottom);
  }

  @override
  Rect describeApproximatePaintClip(RenderObject child) =>
      _clipOf(_partOf(child as RenderBox));

  final _clips = <_Part, LayerHandle<ClipRectLayer>>{};

  @override
  void paint(PaintingContext context, Offset offset) {
    final parts = <_Part, List<RenderBox>>{};
    final held = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!parentDataOf(child).isVisible) continue;
      if (_at(child).xIndex == _columns.held) {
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
            context.paintChild(
              child,
              offset + parentDataOf(child).paintOffset!,
            );
          }
        },
        oldLayer: clip.layer,
      );
    }
  }

  @override
  void dispose() {
    for (final clip in _clips.values) {
      clip.layer = null;
    }
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    RenderBox? hit;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (parentDataOf(child).isVisible &&
          (parentDataOf(child).paintOffset! & child.size).contains(position) &&
          _clipOf(_partOf(child)).contains(position) &&
          (hit == null || _at(child).xIndex == _columns.held)) {
        hit = child;
      }
    }
    return hit != null &&
        result.addWithPaintOffset(
          offset: parentDataOf(hit).paintOffset,
          position: position,
          hitTest: (result, at) => hit!.hitTest(result, position: at),
        );
  }

  // The rows of the table that a screen reader hears, by their y.
  final _rows = <int, SemanticsNode>{};

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..explicitChildNodes = true
      ..role = SemanticsRole.table
      ..textDirection = horizontalAxisDirection == AxisDirection.right
          ? TextDirection.ltr
          : TextDirection.rtl;
    if (_semanticLabel case final label?) config.label = label;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    // Each cell says where it is: [cellIndex].
    final lines = <int, List<SemanticsNode>>{};
    for (final child in children) {
      final y = child.indexInParent! ~/ _columns.columns.length;
      (lines[y] ??= []).add(child);
    }
    final places = {for (final (at, i) in _columns.order.indexed) i: at};
    int place(SemanticsNode cell) =>
        places[cell.indexInParent! % _columns.columns.length] ?? 0;
    _rows.removeWhere((y, _) => !lines.containsKey(y));
    final down = verticalOffset.pixels;
    node.updateWith(
      config: config,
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
  }

  /// What the cell of the column [x] in the line [y] has as its
  /// [SemanticsNode.indexInParent].
  static int cellIndex(int x, int y, int columns) => y * columns + x;

  @override
  void clearSemantics() {
    super.clearSemantics();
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
