/// Columns of a table that people make wider and narrower by their edge.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'drag_escape.dart';
import 'internal/double_click.dart';

/// How wide a column of a [RawTableColumns] is, and what people can do with it.
///
/// {@category Data display}
@immutable
class RawTableColumn {
  /// The column [id].
  const RawTableColumn({
    required this.id,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.resizable = true,
  }) : assert(minWidth >= 0 && minWidth <= maxWidth);

  /// Its name in a [RawTableLayout]. Keep it from one version of your app to the
  /// next, so that a layout someone saved still fits.
  final String id;

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width.
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Whether people can change its width.
  final bool resizable;

  double _within(double width) => width.clamp(minWidth, maxWidth);

  @override
  bool operator ==(Object other) =>
      other is RawTableColumn &&
      other.id == id &&
      other.width == width &&
      other.minWidth == minWidth &&
      other.maxWidth == maxWidth &&
      other.resizable == resizable;

  @override
  int get hashCode => Object.hash(id, width, minWidth, maxWidth, resizable);
}

/// The widths and the order that people gave the columns of a table.
///
/// Your app keeps it, and can write it down with [toJson].
///
/// {@category Data display}
@immutable
class RawTableLayout {
  /// Nothing changed yet, unless you say what is.
  const RawTableLayout({
    this.order = const [],
    this.widths = const {},
    this.room,
  });

  /// The layout that [toJson] wrote. What it doesn't know it passes over.
  factory RawTableLayout.fromJson(Map<String, Object?> json) {
    final room = json['room'];
    return RawTableLayout(
      order: [
        if (json['order'] case final List<Object?> ids) ...ids.whereType(),
      ],
      widths: {
        if (json['widths'] case final Map<Object?, Object?> all)
          for (final MapEntry(:key, :value) in all.entries)
            if (key is String && value is num && value.isFinite && value >= 0)
              key: value.toDouble(),
      },
      room: room is num && room.isFinite ? room.toDouble() : null,
    );
  }

  /// The ids of the columns in the order they show. A column that isn't in it
  /// stands after the one your app gives before it.
  final List<String> order;

  /// The width of a column by its id.
  final Map<String, double> widths;

  /// How much room the columns had when they got their [widths]. If they filled
  /// it, they fill a wider or narrower table too.
  final double? room;

  /// The layout as JSON.
  Map<String, Object?> toJson() => {
    'order': order,
    'widths': widths,
    'room': ?room,
  };

  @override
  bool operator ==(Object other) =>
      other is RawTableLayout &&
      listEquals(other.order, order) &&
      mapEquals(other.widths, widths) &&
      other.room == room;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(order),
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in widths.entries)
        Object.hash(key, value),
    ]),
    room,
  );
}

/// Round a table whose columns people can make wider and narrower.
///
/// In [child], put a [RawTableLine] round the row of headings and round each row
/// of the table, a [RawTableHeadings] in the first and a [RawTableCells] in the
/// others. Where the columns need more room than there is, all lines scroll
/// sideways together.
///
/// While an edge is dragged no cell is built again; only the lines on the screen
/// are laid out. [onLayoutChanged] is called once, when it is let go, and not at
/// all when Escape puts it back. Past a side of the table the drag scrolls it.
///
/// ```dart
/// RawTableColumns(
///   columns: const [RawTableColumn(id: 'name'), RawTableColumn(id: 'size', width: 80)],
///   layout: layout,
///   onLayoutChanged: (now) => setState(() => layout = now),
///   child: Column(
///     children: [
///       const RawTableLine(child: RawTableHeadings(children: [Text('Name'), Text('Size')])),
///       for (final file in files)
///         RawTableLine(child: RawTableCells(children: [Text(file.name), Text(file.size)])),
///     ],
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawTableColumns extends StatefulWidget {
  /// Lays out the lines in [child] by [columns] and [layout].
  const RawTableColumns({
    super.key,
    required this.columns,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.padding = EdgeInsets.zero,
    this.controller,
    required this.child,
  });

  /// The columns, in the order of the cells in each line.
  final List<RawTableColumn> columns;

  /// The widths and the order people chose, as [onLayoutChanged] gave them. While
  /// an edge is held, a new one waits until it is let go.
  final RawTableLayout layout;

  /// Called with the new layout when an edge is let go. Null: people can't
  /// change anything.
  final ValueChanged<RawTableLayout>? onLayoutChanged;

  /// What a line keeps free beside its cells.
  final EdgeInsetsGeometry padding;

  /// Scrolls the table sideways from outside.
  final ScrollController? controller;

  /// The table.
  final Widget child;

  @override
  State<RawTableColumns> createState() => _RawTableColumnsState();
}

class _RawTableColumnsState extends State<RawTableColumns>
    with SingleTickerProviderStateMixin {
  late final _Columns _columns = _Columns(widget.columns, widget.layout);
  final _dragging = ValueNotifier<int?>(null);
  final _clicks = DoubleClick();
  ScrollController? _own;
  // The dragged edge: where the pointer took it, how wide the column was, and where the pointer is now.
  double _from = 0, _width = 0, _x = 0;
  // Scrolls on while the pointer is past a side of the table.
  late final _on = createTicker(_scrollOn);
  Duration _last = Duration.zero;

  ScrollController get _scroll =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void didUpdateWidget(RawTableColumns old) {
    super.didUpdateWidget(old);
    // What is held stays under the pointer, whatever layout the app gives meanwhile.
    _columns.set(
      widget.columns,
      _dragging.value == null ? widget.layout : null,
    );
  }

  @override
  void dispose() {
    _on.dispose();
    _clicks.cancel();
    _dragging.dispose();
    _columns.dispose();
    _own?.dispose();
    super.dispose();
  }

  bool _canSize(int i) =>
      widget.onLayoutChanged != null && _columns.columns[i].resizable;

  double _along(double x) =>
      (Directionality.of(context) == TextDirection.rtl ? -x : x) +
      (_scroll.hasClients ? _scroll.position.pixels : 0);

  void _take(int i, double x) {
    _from = _along(x);
    _width = _columns.widths[i];
    _dragging.value = i;
  }

  void _drag(double x) {
    final i = _dragging.value;
    if (i == null) return;
    _x = x;
    _columns.size(i, _width + _along(x) - _from);
    if (_past == 0) {
      _on.stop();
    } else if (!_on.isActive) {
      _last = Duration.zero;
      _on.start();
    }
  }

  // How far the pointer is past the end of the table, or below 0 past its start.
  double get _past {
    final box = context.findRenderObject()! as RenderBox,
        at = box.globalToLocal(Offset(_x, 0)).dx,
        rtl = Directionality.of(context) == TextDirection.rtl,
        along = rtl ? box.size.width - at : at;
    return along < 0 ? along : math.max(0, along - box.size.width);
  }

  // As a Mac's: 160 points a second at 10 past the side, and faster further out.
  void _scrollOn(Duration now) {
    final seconds = (now - _last).inMicroseconds / 1e6,
        table = _scroll.position;
    _last = now;
    final to = (table.pixels + _past.clamp(-60, 60) * 16 * seconds).clamp(
      table.minScrollExtent,
      table.maxScrollExtent,
    );
    if (to == table.pixels) return;
    table.jumpTo(to);
    _drag(_x);
  }

  void _letGo() {
    if (_dragging.value == null) return;
    _on.stop();
    _dragging.value = null;
    _tell();
  }

  // Escape: the app hears nothing.
  void _putBack() {
    _on.stop();
    _dragging.value = null;
    _columns.set(widget.columns, widget.layout);
  }

  // The app keeps the layout: what it doesn't take goes back.
  void _tell() {
    final now = _columns.now;
    if (now != widget.layout) widget.onLayoutChanged?.call(now);
    if (mounted) _columns.set(widget.columns, widget.layout);
  }

  void _fit(int i) {
    _columns.size(i, _columns.fitting(i));
    _tell();
  }

  @override
  Widget build(BuildContext context) => _Scope(
    state: this,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        Scrollable(
          axisDirection: textDirectionToAxisDirection(
            Directionality.of(context),
          ),
          controller: _scroll,
          viewportBuilder: (context, offset) => _View(
            columns: _columns,
            offset: offset,
            padding: widget.padding.resolve(Directionality.of(context)),
            way: Directionality.of(context),
            child: _Position(offset: offset, child: widget.child),
          ),
        ),
        // At a limit the pointer leaves the edge and keeps its look.
        Positioned.fill(
          child: ValueListenableBuilder(
            valueListenable: _dragging,
            builder: (context, i, _) => i == null
                ? const SizedBox.shrink()
                : _EdgeCursor(table: this, index: i, over: true),
          ),
        ),
      ],
    ),
  );

  MouseCursor _cursor(int i) {
    final column = _columns.columns[i],
        width = _columns.widths[i],
        rtl = Directionality.of(context) == TextDirection.rtl;
    if (width <= column.minWidth) {
      return rtl
          ? SystemMouseCursors.resizeLeft
          : SystemMouseCursors.resizeRight;
    }
    if (width >= column.maxWidth) {
      return rtl
          ? SystemMouseCursors.resizeRight
          : SystemMouseCursors.resizeLeft;
    }
    return SystemMouseCursors.resizeColumn;
  }
}

class _Scope extends InheritedWidget {
  const _Scope({required this.state, required super.child});

  final _RawTableColumnsState state;

  static _RawTableColumnsState of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_Scope>();
    assert(
      scope != null,
      'A ${context.widget.runtimeType} belongs in a RawTableColumns.',
    );
    return scope!.state;
  }

  @override
  bool updateShouldNotify(_Scope old) => false;
}

// How far the table is scrolled sideways.
class _Position extends InheritedWidget {
  const _Position({required this.offset, required super.child});

  final ViewportOffset offset;

  static ViewportOffset of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Position>()!.offset;

  @override
  bool updateShouldNotify(_Position old) => old.offset != offset;
}

// Where the columns are now. The lines listen, and are laid out anew when it changes.
class _Columns extends ChangeNotifier {
  _Columns(this.columns, this._layout) {
    _resolve();
  }

  List<RawTableColumn> columns;
  RawTableLayout _layout;
  double _room = 0;

  // The columns as they show; the width of each, and where it starts, in the app's order.
  List<int> order = const [];
  List<double> widths = const [], starts = const [];
  double total = 0;

  final lines = <_RenderCells>{};

  RawTableLayout get now => RawTableLayout(
    order: [for (final i in order) columns[i].id],
    widths: {for (var i = 0; i < columns.length; i++) columns[i].id: widths[i]},
    room: _room,
  );

  void set(List<RawTableColumn> columns, RawTableLayout? layout) {
    final same = listEquals(columns, this.columns);
    if (same && (layout == null || layout == _layout)) return;
    final before = (order, widths);
    // Columns that change while one is dragged keep the widths they have.
    _layout = layout ?? now;
    this.columns = columns;
    _resolve();
    if (!same ||
        !listEquals(order, before.$1) ||
        !listEquals(widths, before.$2)) {
      notifyListeners();
    }
  }

  // Told while the table is laid out, before its lines are.
  void room(double value) {
    if (value == _room) return;
    _room = value;
    _resolve();
  }

  void size(int i, double width) {
    final to = columns[i]._within(width);
    if (to == widths[i]) return;
    widths[i] = to;
    _layout = now;
    _place();
    notifyListeners();
  }

  // The width of the widest cell of the column among the lines that are built.
  double fitting(int i) =>
      lines.fold(0, (most, line) => math.max(most, line._wants(i)));

  void _resolve() {
    final known = _layout.widths, room = _layout.room;
    final to = List<double?>.generate(
      columns.length,
      (i) => switch (known[columns[i].id] ?? columns[i].width) {
        null => null,
        final width => columns[i]._within(width),
      },
    );
    final open = [
      for (var i = 0; i < to.length; i++)
        if (to[i] == null) i,
    ];
    widths = [for (final width in to) width ?? 0];
    final taken = widths.fold<double>(0, (sum, width) => sum + width);
    if (open.isNotEmpty) {
      // A new one beside others that have their widths isn't squeezed in between them.
      final least = known.isEmpty ? 0.0 : 100.0 * open.length;
      _share(open, math.max(_room - taken, least));
    } else if (room != null && (taken - room).abs() < .5) {
      final sizable = [
        for (var i = 0; i < columns.length; i++)
          if (columns[i].resizable) i,
      ];
      _share(
        sizable,
        sizable.fold<double>(_room - taken, (sum, i) => sum + widths[i]),
      );
    }
    _place();
  }

  // Makes the columns [among] [room] wide together, each by the same more or less, as far as its limits let it.
  void _share(List<int> among, double room) {
    var open = among, left = room;
    while (open.isNotEmpty) {
      final from = open.fold<double>(0, (sum, i) => sum + widths[i]),
          each = (left - from) / open.length;
      final to = {
        for (final i in open) i: columns[i]._within(widths[i] + each),
      };
      // What the limits add or take away in all: those who stop there keep that, and the rest share anew.
      final over =
          to.values.fold<double>(0, (sum, width) => sum + width) - left;
      final next = <int>[];
      for (final MapEntry(key: i, value: width) in to.entries) {
        final own = width - widths[i] - each;
        if (over.abs() < .01 || own * over > 0) {
          widths[i] = width;
          left -= width;
        } else {
          next.add(i);
        }
      }
      open = next;
    }
  }

  void _place() {
    final at = {for (var i = 0; i < columns.length; i++) columns[i].id: i};
    final shown = [
      for (final id in {..._layout.order}) ?at[id],
    ];
    // One the layout doesn't know stands after the one the app gives before it.
    for (var i = 0; i < columns.length; i++) {
      if (!shown.contains(i)) {
        shown.insert(i == 0 ? 0 : shown.indexOf(i - 1) + 1, i);
      }
    }
    order = shown;
    starts = List.filled(columns.length, 0);
    total = 0;
    for (final i in shown) {
      starts[i] = total;
      total += widths[i];
    }
  }
}

// What the lines are seen through: tells the columns how much room there is, and the scrolling how far it goes.
class _View extends SingleChildRenderObjectWidget {
  const _View({
    required this.columns,
    required this.offset,
    required this.padding,
    required this.way,
    required Widget super.child,
  });

  final _Columns columns;
  final ViewportOffset offset;
  final EdgeInsets padding;
  final TextDirection way;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderView(columns, offset, padding, way);

  @override
  void updateRenderObject(BuildContext context, _RenderView renderObject) =>
      renderObject
        ..offset = offset
        ..padding = padding
        ..way = way;
}

class _RenderView extends RenderProxyBox implements RenderAbstractViewport {
  _RenderView(this._columns, this._offset, this._padding, this._way);

  final _Columns _columns;

  ViewportOffset _offset;
  set offset(ViewportOffset value) {
    if (value == _offset) return;
    _offset = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _columns.removeListener(markNeedsLayout);
    super.detach();
  }

  double get _wide => _columns.total + _padding.horizontal;

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'A table needs a width.');
    _columns.room(constraints.maxWidth - _padding.horizontal);
    super.performLayout();
    _offset
      ..applyViewportDimension(size.width)
      ..applyContentDimensions(0, math.max(0, _wide - size.width));
  }

  final _clip = LayerHandle<ClipRectLayer>();

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_wide <= size.width) {
      _clip.layer = null;
      return super.paint(context, offset);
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
      _wide <= size.width ? null : Offset.zero & size;

  // What is out of sight at the sides is there for a screen reader, which scrolls to it.
  @override
  Rect? describeSemanticsClip(RenderObject? child) {
    final more = math.max(0.0, _wide - size.width);
    return Rect.fromLTRB(-more, 0, size.width + more, size.height);
  }

  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) {
    final at = MatrixUtils.transformRect(
      target.getTransformTo(this),
      rect ?? target.paintBounds,
    );
    // A line is as wide as the table: it shows wherever that is scrolled to.
    if (at.width >= size.width) {
      return RevealedOffset(offset: _offset.pixels, rect: at);
    }
    final ltr = _way == TextDirection.ltr,
        start = ltr ? at.left : size.width - at.right,
        by = start - (size.width - at.width) * alignment;
    return RevealedOffset(
      offset: _offset.pixels + by,
      rect: at.translate(ltr ? -by : by, 0),
    );
  }

  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    if (!_offset.allowImplicitScrolling) {
      return super.showOnScreen(
        descendant: descendant,
        rect: rect,
        duration: duration,
        curve: curve,
      );
    }
    super.showOnScreen(
      rect: RenderViewportBase.showInViewport(
        descendant: descendant,
        rect: rect,
        viewport: this,
        offset: _offset,
        duration: duration,
        curve: curve,
      ),
      duration: duration,
      curve: curve,
    );
  }
}

/// A line of a table in a [RawTableColumns], the headings or a row: as wide as
/// all columns together, and scrolled sideways with the other lines.
///
/// Put what a row looks like in it, such as its ground and its padding, round
/// the [RawTableCells].
///
/// {@category Data display}
class RawTableLine extends StatelessWidget {
  /// The line [child].
  const RawTableLine({super.key, required this.child});

  /// The line.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final table = _Scope.of(context);
    return _Line(
      columns: table._columns,
      offset: _Position.of(context),
      padding: table.widget.padding.horizontal,
      way: Directionality.of(context),
      child: RepaintBoundary(child: child),
    );
  }
}

class _Line extends SingleChildRenderObjectWidget {
  const _Line({
    required this.columns,
    required this.offset,
    required this.padding,
    required this.way,
    required Widget super.child,
  });

  final _Columns columns;
  final ViewportOffset offset;
  final double padding;
  final TextDirection way;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLine(columns, offset, padding, way);

  @override
  void updateRenderObject(BuildContext context, _RenderLine renderObject) =>
      renderObject
        ..offset = offset
        ..padding = padding
        ..way = way;
}

class _RenderLine extends RenderShiftedBox {
  _RenderLine(this._columns, this._offset, this._padding, this._way)
    : super(null);

  final _Columns _columns;

  ViewportOffset _offset;
  set offset(ViewportOffset value) {
    if (value == _offset) return;
    if (attached) {
      _offset.removeListener(_scrolled);
      value.addListener(_scrolled);
    }
    _offset = value;
    _scrolled();
  }

  double _padding;
  set padding(double value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    _scrolled();
  }

  void _scrolled() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns.addListener(markNeedsLayout);
    _offset.addListener(_scrolled);
  }

  @override
  void detach() {
    _columns.removeListener(markNeedsLayout);
    _offset.removeListener(_scrolled);
    super.detach();
  }

  BoxConstraints _inside(BoxConstraints box) {
    final wide = math.max(box.maxWidth, _columns.total + _padding);
    return box.copyWith(minWidth: wide, maxWidth: wide);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      child!.getDryLayout(_inside(constraints)).height,
    ),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      child!.getMinIntrinsicHeight(math.max(width, _columns.total + _padding));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child!.getMaxIntrinsicHeight(math.max(width, _columns.total + _padding));

  @override
  void performLayout() {
    final child = this.child!
      ..layout(_inside(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(constraints.maxWidth, child.size.height));
  }

  // Where it is scrolled to is read as it is painted, so that no line is laid out for it.
  Offset get _at => Offset(
    _way == TextDirection.ltr
        ? -_offset.pixels
        : size.width - child!.size.width + _offset.pixels,
    0,
  );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_at.dx, 0, 0, 1);

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset + _at);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _at,
        position: position,
        hitTest: (result, at) => child!.hitTest(result, position: at),
      );
}

/// The cells of a line of a [RawTableColumns], each as wide as its column.
///
/// {@category Data display}
class RawTableCells extends StatelessWidget {
  /// Lays out [children], one for each column, in the order of
  /// [RawTableColumns.columns].
  const RawTableCells({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  /// The cells.
  final List<Widget> children;

  /// Where a cell stands that is lower than the others.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => _Cells(
    columns: _Scope.of(context)._columns,
    way: Directionality.of(context),
    align: crossAxisAlignment,
    children: children,
  );
}

/// The headings of a [RawTableColumns], with an edge after each that people drag.
///
/// A double click on an edge makes the column as wide as its heading and the
/// widest of its cells that are built. A press there doesn't reach the heading.
///
/// {@category Data display}
class RawTableHeadings extends StatelessWidget {
  /// Lays out [children], one for each column, in the order of
  /// [RawTableColumns.columns].
  const RawTableHeadings({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.edgeBuilder,
    this.edgeBefore = 3,
    this.edgeAfter = 2,
  });

  /// The headings.
  final List<Widget> children;

  /// Where a heading stands that is lower than the others.
  final CrossAxisAlignment crossAxisAlignment;

  /// Draws an edge that can be dragged, in the middle of the area for it;
  /// [WidgetState.dragged] is in the states meanwhile. Null draws nothing.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  edgeBuilder;

  /// How far the area for an edge reaches into its column, and past it.
  final double edgeBefore;

  /// See [edgeBefore].
  final double edgeAfter;

  @override
  Widget build(BuildContext context) {
    final table = _Scope.of(context);
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        RawTableCells(
          crossAxisAlignment: crossAxisAlignment,
          children: children,
        ),
        if (table.widget.onLayoutChanged != null)
          Positioned.fill(
            child: _Cells(
              columns: table._columns,
              way: Directionality.of(context),
              edges: (before: edgeBefore, after: edgeAfter),
              children: [
                for (var i = 0; i < children.length; i++)
                  table._canSize(i)
                      ? _Edge(table: table, index: i, builder: edgeBuilder)
                      : const SizedBox.shrink(),
              ],
            ),
          ),
      ],
    );
  }
}

class _Edge extends StatelessWidget {
  const _Edge({required this.table, required this.index, this.builder});

  final _RawTableColumnsState table;
  final int index;
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  @override
  Widget build(BuildContext context) => RawDragEscape(
    value: null,
    onEscape: (_) => table._putBack(),
    child: _gestures(),
  );

  Widget _gestures() => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      // It is there to be dragged: it moves with the first point.
      HorizontalDragGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
            (drag) => drag
              ..dragStartBehavior = DragStartBehavior.down
              ..gestureSettings = const DeviceGestureSettings(touchSlop: 1)
              ..onStart = ((start) =>
                  table._take(index, start.globalPosition.dx))
              ..onUpdate = ((move) => table._drag(move.globalPosition.dx))
              ..onEnd = ((_) => table._letGo())
              ..onCancel = table._letGo,
          ),
      TapGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (tap) => tap
              ..onTapUp = ((up) {
                if (table._clicks.isSecond(index, mouse: true)) {
                  table._fit(index);
                }
              }),
          ),
    },
    child: _EdgeCursor(
      table: table,
      index: index,
      child: switch (builder) {
        null => null,
        final build => Center(
          child: ValueListenableBuilder(
            valueListenable: table._dragging,
            builder: (context, dragged, _) =>
                build(context, {if (dragged == index) WidgetState.dragged}),
          ),
        ),
      },
    ),
  );
}

// The pointer over an edge. It says which ways the edge can still go, which is known only once the table is laid out: so it is asked for when
// the pointer is there, and nothing is built for it.
class _EdgeCursor extends SingleChildRenderObjectWidget {
  const _EdgeCursor({
    required this.table,
    required this.index,
    this.over = false,
    super.child,
  });

  final _RawTableColumnsState table;
  final int index;

  /// Whether it lies over the whole table, which goes on answering under it.
  final bool over;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeCursor(table, index, opaque: !over);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderEdgeCursor renderObject,
  ) => renderObject.index = index;
}

class _RenderEdgeCursor extends RenderMouseRegion {
  _RenderEdgeCursor(this.table, this.index, {required super.opaque});

  final _RawTableColumnsState table;
  int index;

  @override
  MouseCursor get cursor => table._cursor(index);
}

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.columns,
    required this.way,
    this.align = CrossAxisAlignment.center,
    this.edges,
    required super.children,
  });

  final _Columns columns;
  final TextDirection way;
  final CrossAxisAlignment align;

  /// With it the children are what lies over the end of each column.
  final ({double before, double after})? edges;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCells(columns, way, align, edges);

  @override
  void updateRenderObject(BuildContext context, _RenderCells renderObject) =>
      renderObject
        ..way = way
        ..align = align
        ..edges = edges;
}

class _CellData extends ContainerBoxParentData<RenderBox> {}

class _RenderCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellData> {
  _RenderCells(this._columns, this._way, this._align, this._edges);

  final _Columns _columns;

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  CrossAxisAlignment _align;
  set align(CrossAxisAlignment value) {
    if (value == _align) return;
    _align = value;
    markNeedsLayout();
  }

  ({double before, double after})? _edges;
  set edges(({double before, double after})? value) {
    if (value == _edges) return;
    _edges = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellData) child.parentData = _CellData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _columns.addListener(markNeedsLayout);
    if (_edges == null) _columns.lines.add(this);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..lines.remove(this);
    super.detach();
  }

  // How wide the cell [i] would like to be.
  double _wants(int i) {
    var n = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (n++ == i) return child.getMaxIntrinsicWidth(double.infinity);
    }
    return 0;
  }

  BoxConstraints _cell(int i, BoxConstraints box) {
    final width = _columns.widths[i];
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      minHeight: _align == CrossAxisAlignment.stretch && box.hasBoundedHeight
          ? box.maxHeight
          : 0,
      maxHeight: box.maxHeight,
    );
  }

  double _tallest(double Function(int i, RenderBox child) of) {
    var most = 0.0, i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      most = math.max(most, of(i++, child));
    }
    return most;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _columns.total;

  @override
  double computeMaxIntrinsicWidth(double height) => _columns.total;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest((i, child) => child.getMinIntrinsicHeight(_columns.widths[i]));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest((i, child) => child.getMaxIntrinsicHeight(_columns.widths[i]));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  Size _size(BoxConstraints box, double height) => box.constrain(
    Size(box.hasBoundedWidth ? box.maxWidth : _columns.total, height),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) => _edges != null
      ? constraints.biggest
      : _size(
          constraints,
          _tallest(
            (i, child) => child.getDryLayout(_cell(i, constraints)).height,
          ),
        );

  @override
  void performLayout() {
    assert(
      childCount == _columns.columns.length,
      'A line has a cell for each column: ${_columns.columns.length}, not '
      '$childCount.',
    );
    final edges = _edges;
    if (edges != null) {
      size = constraints.biggest;
      var i = 0;
      for (var child = firstChild; child != null; child = childAfter(child)) {
        final reach = edges.before + edges.after;
        child.layout(BoxConstraints.tight(Size(reach, size.height)));
        _put(
          child,
          _columns.starts[i] + _columns.widths[i] - edges.before,
          reach,
          0,
        );
        i++;
      }
      return;
    }
    size = _size(
      constraints,
      _tallest((i, child) {
        child.layout(_cell(i, constraints), parentUsesSize: true);
        return child.size.height;
      }),
    );
    var i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final free = size.height - child.size.height;
      _put(child, _columns.starts[i], _columns.widths[i], switch (_align) {
        CrossAxisAlignment.start => 0,
        CrossAxisAlignment.end => free,
        _ => free / 2,
      });
      i++;
    }
  }

  void _put(RenderBox child, double start, double width, double top) =>
      (child.parentData! as _CellData).offset = Offset(
        _way == TextDirection.ltr ? start : size.width - start - width,
        top,
      );

  // A screen reader hears the cells as they show.
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    final cells = getChildrenAsList();
    for (final i in _columns.order) {
      if (i < cells.length) visitor(cells[i]);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
