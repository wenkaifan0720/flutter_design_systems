/// Columns of a table that people make wider and narrower, and move.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/column_handling.dart';
import 'internal/column_layout.dart';
import 'motion.dart';

/// How wide a column of a [RawTableColumns] is, and what people can do with it.
///
/// {@category Data display}
@immutable
class RawTableColumn {
  /// The column [id].
  const RawTableColumn({
    required this.id,
    this.label,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
  }) : assert(minWidth >= 0 && minWidth <= maxWidth);

  /// Its name in a [RawTableLayout]. Keep it from one version of your app to the
  /// next, so that a layout someone saved still fits.
  final String id;

  /// What a screen reader calls it when a key or an action has moved it. Null:
  /// it says nothing.
  final String? label;

  /// The width it has at first. The columns without one share what the others
  /// leave, all the same width.
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Whether people can change its width.
  final bool resizable;

  /// Whether people can move it. One that they can't keeps its place: no other
  /// column goes past it.
  final bool movable;

  /// Whether people can hide it. Your app still can, in the [RawTableLayout].
  final bool hideable;

  /// Whether it is hidden until people show it, or your app does
  /// ([RawTableLayout.withColumn]).
  final bool startsHidden;

  @override
  bool operator ==(Object other) =>
      other is RawTableColumn &&
      other.id == id &&
      other.label == label &&
      other.width == width &&
      other.minWidth == minWidth &&
      other.maxWidth == maxWidth &&
      other.resizable == resizable &&
      other.movable == movable &&
      other.hideable == hideable &&
      other.startsHidden == startsHidden;

  @override
  int get hashCode => Object.hash(
    id,
    label,
    width,
    minWidth,
    maxWidth,
    resizable,
    movable,
    hideable,
    startsHidden,
  );
}

/// The widths and the order that people gave the columns of a table, and which
/// of them they hid.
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
    this.shown = const {},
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
      shown: {
        if (json['shown'] case final Map<Object?, Object?> all)
          for (final MapEntry(:key, :value) in all.entries)
            if (key is String && value is bool) key: value,
      },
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

  /// The columns that people hid or showed, by their ids: false for one that is
  /// hidden, and true for one that started hidden
  /// ([RawTableColumn.startsHidden]) and isn't any more. The others are as they
  /// started.
  ///
  /// A hidden column keeps its place in [order] and its width in [widths]. When
  /// all are hidden, the table shows the first one your app gives.
  final Map<String, bool> shown;

  /// This layout with the column [id] shown or hidden, as people do it.
  ///
  /// If the columns filled the table, the others share the room that it leaves
  /// or takes, each the same. A column that is hidden while nobody has changed a
  /// width leaves its room to those without a [RawTableColumn.width].
  RawTableLayout withColumn(String id, {required bool shown}) {
    final own = widths[id],
        others = [
          for (final other in widths.keys)
            if (other != id && (this.shown[other] ?? true)) other,
        ],
        taken = others.fold<double>(0, (sum, other) => sum + widths[other]!),
        was = own != null && (this.shown[id] ?? true);
    final fills =
        own != null &&
        was != shown &&
        room != null &&
        others.isNotEmpty &&
        (taken + (was ? own : 0) - room!).abs() < .5;
    final to = {...widths};
    if (fills) {
      var left = shown ? -own : own;
      // Those that come down to nothing stay there, and the rest give more.
      for (var open = others; open.isNotEmpty && left != 0;) {
        final each = left / open.length;
        left = 0;
        for (final other in open) {
          final width = to[other]! + each;
          if (width < 0) left += width;
          to[other] = math.max(0, width);
        }
        open = [
          for (final other in open)
            if (to[other]! > 0) other,
        ];
      }
    }
    return RawTableLayout(
      order: order,
      widths: to,
      room: room,
      shown: {...this.shown, id: shown},
    );
  }

  /// The layout as JSON.
  Map<String, Object?> toJson() => {
    'order': order,
    'widths': widths,
    'room': ?room,
    if (shown.isNotEmpty) 'shown': shown,
  };

  @override
  bool operator ==(Object other) =>
      other is RawTableLayout &&
      listEquals(other.order, order) &&
      mapEquals(other.widths, widths) &&
      other.room == room &&
      mapEquals(other.shown, shown);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(order),
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in widths.entries)
        Object.hash(key, value),
    ]),
    room,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in shown.entries)
        Object.hash(key, value),
    ]),
  );
}

/// Round a table whose columns people can make wider and narrower, and move.
///
/// In [child], put a [RawTableLine] round the row of headings and round each row
/// of the table, a [RawTableHeadings] in the first and a [RawTableCells] in the
/// others. Where the columns need more room than there is, all scroll sideways.
///
/// A mouse drags a heading to move its column, a finger after a hold. On one that
/// has the keyboard, Alt (Option on a Mac) with the left or right arrow does, and
/// Shift with them makes it wider or narrower. Escape puts back what is held. A
/// screen reader has the same as actions. No cell is built again meanwhile.
///
/// ```dart
/// RawTableColumns(
///   columns: const [
///     RawTableColumn(id: 'name'),
///     RawTableColumn(id: 'size', width: 80),
///   ],
///   layout: layout,
///   onLayoutChanged: keepLayout,
///   child: Column(
///     children: [
///       const RawTableLine(
///         child: RawTableHeadings(children: [Text('Name'), Text('Size')]),
///       ),
///       for (final file in files)
///         RawTableLine(
///           child: RawTableCells(
///             children: [Text(file.name), Text(file.size)],
///           ),
///         ),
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
    this.moveAfterHold = false,
    this.heldDecoration,
    this.heldOpacity = .5,
    this.heldOffset = Offset.zero,
    this.motion = const RawMotion.timed(
      duration: Duration(milliseconds: 100),
      curve: Curves.easeOut,
    ),
    required this.child,
  });

  /// The columns, in the order of the cells in each line.
  final List<RawTableColumn> columns;

  /// The widths and the order people chose, as [onLayoutChanged] gave them. While
  /// an edge is held, a new one waits until it is let go.
  final RawTableLayout layout;

  /// Called with the new layout when an edge or a heading is let go, and at a
  /// key, but not when Escape puts it back. Null: people can't change anything.
  final ValueChanged<RawTableLayout>? onLayoutChanged;

  /// What a line keeps free beside its cells.
  final EdgeInsetsGeometry padding;

  /// Scrolls the table sideways from outside.
  final ScrollController? controller;

  /// Whether a mouse has to hold a heading too before it moves, as a finger
  /// does: for a design system in which a mouse does what a finger does, as on an
  /// iPad.
  final bool moveAfterHold;

  /// Painted behind the cells of a column while it is moved, in each line and on
  /// to the table's end: the colour of a card, or the lines at a column's sides. A
  /// line of another colour can have its own ([RawTableLine.heldDecoration]).
  final Decoration? heldDecoration;

  /// How opaque a column is while it is moved: 1 for a card, less where the
  /// others should show through.
  final double heldOpacity;

  /// How far off their line the cells of a column are while it is moved, for one
  /// that is lifted; the [heldDecoration] stays on the line.
  final Offset heldOffset;

  /// How the columns glide to their new places.
  final RawMotion motion;

  /// The table.
  final Widget child;

  /// The id of the column that is being moved in the table round [context], for
  /// its heading to look held down; null while there is none.
  static ValueListenable<String?> movingOf(BuildContext context) =>
      ColumnScope.of(context).movingId;

  /// The columns of the table round [context] in their order, the hidden ones
  /// too, for a menu that hides and shows them.
  static List<RawTableColumnChoice> choicesOf(BuildContext context) {
    final table = ColumnScope.of(context);
    return [
      for (final i in table.model.all)
        // One with nothing to read, such as that of check boxes, can only stay.
        if (table.model.columns[i] case final column
            when column.label != null || column.hideable)
          RawTableColumnChoice._(
            table.model.columns[i],
            shown: !table.model.hidden.value.contains(i),
            onPressed: table.canHide(i)
                ? () => table.show([i], on: false)
                : table.canShow(i)
                ? () => table.show([i], on: true)
                : null,
          ),
    ];
  }

  /// Shows all columns of the table round [context] that people can show; null
  /// when none of them is hidden.
  static VoidCallback? showAllOf(BuildContext context) {
    final table = ColumnScope.of(context),
        away = table.model.all.where(table.canShow).toList();
    return away.isEmpty ? null : () => table.show(away, on: true);
  }

  @override
  State<RawTableColumns> createState() => _RawTableColumnsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('columns', [
          for (final column in columns) column.id,
        ]),
      )
      ..add(
        DiagnosticsProperty<RawTableLayout>(
          'layout',
          layout,
          defaultValue: const RawTableLayout(),
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawTableLayout>?>.has(
          'onLayoutChanged',
          onLayoutChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'moveAfterHold',
          value: moveAfterHold,
          ifTrue: 'moves after a hold',
        ),
      )
      ..add(
        DiagnosticsProperty<Decoration>(
          'heldDecoration',
          heldDecoration,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('heldOpacity', heldOpacity, defaultValue: .5))
      ..add(
        DiagnosticsProperty<Offset>(
          'heldOffset',
          heldOffset,
          defaultValue: Offset.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.timed(
            duration: Duration(milliseconds: 100),
            curve: Curves.easeOut,
          ),
        ),
      );
  }
}

/// A column in a menu that hides and shows the columns of a table:
/// [RawTableColumns.choicesOf].
///
/// {@category Data display}
@immutable
class RawTableColumnChoice {
  const RawTableColumnChoice._(
    this.column, {
    required this.shown,
    required this.onPressed,
  });

  /// The column.
  final RawTableColumn column;

  /// Whether it shows now.
  final bool shown;

  /// Hides it if it shows, and shows it if it doesn't; null for a column that
  /// stays as it is: one that isn't [RawTableColumn.hideable], and the last one
  /// that shows.
  final VoidCallback? onPressed;
}

class _RawTableColumnsState extends State<RawTableColumns>
    with TickerProviderStateMixin, ColumnHandling {
  ScrollController? _own;
  final _lines = <_RenderLine>{};

  @override
  List<RawTableColumn> get columns => widget.columns;

  @override
  RawTableLayout get layout => widget.layout;

  @override
  ValueChanged<RawTableLayout>? get onLayoutChanged => widget.onLayoutChanged;

  @override
  bool get moveAfterHold => widget.moveAfterHold;

  @override
  RawMotion get motion => widget.motion;

  @override
  ScrollController get sideways =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _look();
  }

  @override
  void didUpdateWidget(RawTableColumns old) {
    super.didUpdateWidget(old);
    _look();
    syncColumns(old.columns);
  }

  void _look() => model.look = (
    behind: widget.heldDecoration,
    opacity: widget.heldOpacity,
    offset: widget.heldOffset,
  );

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColumnScope(
    state: this,
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        Scrollable(
          axisDirection: textDirectionToAxisDirection(
            Directionality.of(context),
          ),
          controller: sideways,
          viewportBuilder: (context, offset) => _View(
            columns: model,
            lines: _lines,
            offset: offset,
            padding: widget.padding.resolve(Directionality.of(context)),
            way: Directionality.of(context),
            child: _Inside(
              offset: offset,
              padding: widget.padding.horizontal,
              lines: _lines,
              child: widget.child,
            ),
          ),
        ),
        Positioned.fill(child: cursorOverAll()),
      ],
    ),
  );
}

// What a line has to know of the table that it is in.
class _Inside extends InheritedWidget {
  const _Inside({
    required this.offset,
    required this.padding,
    required this.lines,
    required super.child,
  });

  // How far the table is scrolled sideways.
  final ViewportOffset offset;
  final double padding;
  final Set<_RenderLine> lines;

  static _Inside of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Inside>()!;

  @override
  bool updateShouldNotify(_Inside old) =>
      old.offset != offset || old.padding != padding;
}

// What the lines are seen through: tells the columns how much room there is, and the scrolling how far it goes.
class _View extends SingleChildRenderObjectWidget {
  const _View({
    required this.columns,
    required this.lines,
    required this.offset,
    required this.padding,
    required this.way,
    required Widget super.child,
  });

  final ColumnLayout columns;
  final Set<_RenderLine> lines;
  final ViewportOffset offset;
  final EdgeInsets padding;
  final TextDirection way;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderView(columns, lines, offset, padding, way);

  @override
  void updateRenderObject(BuildContext context, _RenderView renderObject) =>
      renderObject
        ..offset = offset
        ..padding = padding
        ..way = way;
}

class _RenderView extends RenderProxyBox implements RenderAbstractViewport {
  _RenderView(
    this._columns,
    this._lines,
    this._offset,
    this._padding,
    this._way,
  );

  final ColumnLayout _columns;
  final Set<_RenderLine> _lines;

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
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..moves.removeListener(markNeedsPaint);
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
  late final _behind = HeldGround(markNeedsPaint);

  @override
  void dispose() {
    _clip.layer = null;
    _behind.dispose();
    super.dispose();
  }

  // A held column's ground between the lines and under the last one, to the table's foot.
  void _paintBetween(Canvas canvas, Offset offset) {
    final ColumnLayout(:held, :strength, :look) = _columns;
    if (held == null || look.behind == null) return;
    final start =
            _columns.starts[held] +
            (_columns.shifts[held] ?? 0) -
            _offset.pixels,
        width = _columns.widths[held],
        left = _way == TextDirection.ltr
            ? _padding.left + start
            : size.width - _padding.right - start - width;
    final lines = [
      for (final line in _lines)
        MatrixUtils.transformRect(
          line.getTransformTo(this),
          Offset.zero & line.size,
        ),
    ]..sort((a, b) => a.top.compareTo(b.top));
    var at = 0.0;
    for (final line in [...lines, Rect.fromLTWH(0, size.height, 0, 0)]) {
      final to = math.min(line.top, size.height);
      if (to > at) {
        final box = Rect.fromLTRB(left, at, left + width, to).shift(offset);
        canvas.saveLayer(box, look.paintAt(strength));
        _behind.paint(canvas, look.behind!, box, _way);
        canvas.restore();
      }
      at = math.max(at, line.bottom);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_wide <= size.width) {
      _clip.layer = null;
      _paintBetween(context.canvas, offset);
      return super.paint(context, offset);
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        _paintBetween(context.canvas, offset);
        super.paint(context, offset);
      },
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
/// Put what a row looks like in it, such as its background and its padding, round
/// the [RawTableCells].
///
/// {@category Data display}
class RawTableLine extends StatelessWidget {
  /// The line [child].
  const RawTableLine({super.key, this.heldDecoration, required this.child});

  /// Painted behind the cell of a column that is moved, in place of
  /// [RawTableColumns.heldDecoration]: for a line of another colour, such as a
  /// chosen row.
  final Decoration? heldDecoration;

  /// The line.
  final Widget child;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Decoration>(
        'heldDecoration',
        heldDecoration,
        defaultValue: null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final table = ColumnScope.of(context);
    return _Line(
      columns: table.model,
      inside: _Inside.of(context),
      way: Directionality.of(context),
      behind: heldDecoration,
      child: RepaintBoundary(child: child),
    );
  }
}

class _Line extends SingleChildRenderObjectWidget {
  const _Line({
    required this.columns,
    required this.inside,
    required this.way,
    required this.behind,
    required Widget super.child,
  });

  final ColumnLayout columns;
  final _Inside inside;
  final TextDirection way;
  final Decoration? behind;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLine(
    columns,
    inside.lines,
    inside.offset,
    inside.padding,
    way,
    behind,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderLine renderObject) =>
      renderObject
        ..offset = inside.offset
        ..padding = inside.padding
        ..way = way
        ..behind = behind;
}

class _RenderLine extends RenderShiftedBox {
  _RenderLine(
    this._columns,
    this._lines,
    this._offset,
    this._padding,
    this._way,
    this.behind,
  ) : super(null);

  final ColumnLayout _columns;
  final Set<_RenderLine> _lines;

  // Read as the held cell is painted.
  Decoration? behind;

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
    _lines.add(this);
    _offset.addListener(_scrolled);
  }

  @override
  void detach() {
    _columns.removeListener(markNeedsLayout);
    _lines.remove(this);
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
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      EnumProperty<CrossAxisAlignment>(
        'crossAxisAlignment',
        crossAxisAlignment,
        defaultValue: CrossAxisAlignment.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = ColumnScope.of(context).model;
    return ValueListenableBuilder(
      valueListenable: columns.hidden,
      builder: (context, hidden, _) => _Cells(
        columns: columns,
        way: Directionality.of(context),
        align: crossAxisAlignment,
        children: [
          for (final (i, child) in children.indexed)
            hidden.contains(i) ? const SizedBox.shrink() : child,
        ],
      ),
    );
  }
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
    this.onChooseColumns,
  });

  /// The headings.
  final List<Widget> children;

  /// Where a heading stands that is lower than the others.
  final CrossAxisAlignment crossAxisAlignment;

  /// Draws an edge that can be dragged, with its middle at the end of the
  /// column; [WidgetState.dragged] is in the states meanwhile. A finger needs to
  /// see a grip there. Null draws nothing, which will do for a mouse: its pointer
  /// changes over the edge.
  final Widget Function(BuildContext context, Set<WidgetState> states)?
  edgeBuilder;

  /// How far the area for an edge reaches into its column, and past it: a few
  /// pixels for a mouse, and for a finger as far as the text beside it allows.
  final double edgeBefore;

  /// See [edgeBefore].
  final double edgeAfter;

  /// Opens your menu that hides and shows columns, at the heading of a column,
  /// with what [RawTableColumns.choicesOf] gives for the heading's context.
  /// Shift+F10 and the menu key ask for it on a heading that has the keyboard,
  /// and a screen reader has it as an action. Null: there is none.
  final void Function(BuildContext heading, String id)? onChooseColumns;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<CrossAxisAlignment>(
          'crossAxisAlignment',
          crossAxisAlignment,
          defaultValue: CrossAxisAlignment.center,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)?
        >.has('edgeBuilder', edgeBuilder),
      )
      ..add(DoubleProperty('edgeBefore', edgeBefore, defaultValue: 3))
      ..add(DoubleProperty('edgeAfter', edgeAfter, defaultValue: 2))
      ..add(
        ObjectFlagProperty<void Function(BuildContext heading, String id)?>.has(
          'onChooseColumns',
          onChooseColumns,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final table = ColumnScope.of(context);
    return _EdgesUnder(
      children: [
        RawTableCells(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (final (i, child) in children.indexed)
              ColumnHeading(
                table: table,
                index: i,
                onChooseColumns: onChooseColumns,
                child: child,
              ),
          ],
        ),
        if (table.onLayoutChanged != null)
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: table.model.hidden,
              builder: (context, hidden, _) => _Cells(
                columns: table.model,
                way: Directionality.of(context),
                edges: (before: edgeBefore, after: edgeAfter),
                children: [
                  for (var i = 0; i < children.length; i++)
                    table.canSize(i) && !hidden.contains(i)
                        ? ColumnEdge(
                            table: table,
                            index: i,
                            before: edgeBefore,
                            after: edgeAfter,
                            builder: edgeBuilder,
                          )
                        : const SizedBox.shrink(),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// The edges lie over the headings for the pointer and under them to look at, so that a heading that is moved covers them.
class _EdgesUnder extends Stack {
  const _EdgesUnder({required super.children})
    : super(fit: StackFit.passthrough, clipBehavior: Clip.none);

  @override
  RenderStack createRenderObject(BuildContext context) => _RenderEdgesUnder(
    textDirection: Directionality.of(context),
    fit: fit,
    clipBehavior: clipBehavior,
  );
}

class _RenderEdgesUnder extends RenderStack {
  _RenderEdgesUnder({super.textDirection, super.fit, super.clipBehavior});

  @override
  void paintStack(PaintingContext context, Offset offset) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      context.paintChild(
        child,
        offset + (child.parentData! as StackParentData).offset,
      );
    }
  }
}

class _Cells extends MultiChildRenderObjectWidget {
  const _Cells({
    required this.columns,
    required this.way,
    this.align = CrossAxisAlignment.center,
    this.edges,
    required super.children,
  });

  final ColumnLayout columns;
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

  final ColumnLayout _columns;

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
    _columns
      ..addListener(markNeedsLayout)
      ..moves.addListener(markNeedsPaint);
    if (_edges == null) _columns.wants.add(_wants);
  }

  @override
  void detach() {
    _columns
      ..removeListener(markNeedsLayout)
      ..moves.removeListener(markNeedsPaint)
      ..wants.remove(_wants);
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

  Offset _at(int i, RenderBox child) {
    final by = _columns.shifts[i] ?? 0;
    return (child.parentData! as _CellData).offset +
        Offset(_way == TextDirection.ltr ? by : -by, 0);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    var i = 0;
    for (var one = firstChild; one != child; one = childAfter(one!)) {
      i++;
    }
    final at = _at(i, child);
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    var i = 0;
    RenderBox? held;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (i == _columns.held) {
        held = child;
      } else {
        context.paintChild(child, offset + _at(i, child));
      }
      i++;
    }
    // The edge of a column that is moved is under it.
    if (held != null && _edges == null) _paintHeld(context, offset, held);
  }

  late final _behind = HeldGround(markNeedsPaint);

  @override
  void dispose() {
    _behind.dispose();
    super.dispose();
  }

  // The held cell over the others, with what is behind it as high as the line.
  void _paintHeld(PaintingContext context, Offset offset, RenderBox child) {
    final ColumnLayout(:held!, :strength, :look) = _columns;
    RenderObject? up = parent;
    while (up != null && up is! _RenderLine) {
      up = up.parent;
    }
    final line = up as _RenderLine?,
        whole = line == null
            ? Offset.zero & size
            : MatrixUtils.transformRect(
                Matrix4.inverted(getTransformTo(line)),
                Offset.zero & line.size,
              ),
        at = offset + _at(held, child) + look.offset * strength;
    final box = Rect.fromLTWH(
      at.dx,
      offset.dy + whole.top,
      child.size.width,
      whole.height,
    );
    void draw(PaintingContext context, Offset _) {
      if (line?.behind ?? look.behind case final behind?) {
        _behind.paint(context.canvas, behind, box, _way);
      }
      context.paintChild(child, at);
    }

    final paint = look.paintAt(strength), alpha = (255 * paint.color.a).round();
    if (alpha == 255) return draw(context, offset);
    if (child.needsCompositing) {
      context.pushOpacity(offset, alpha, draw);
      return;
    }
    context.canvas.saveLayer(
      box.expandToInclude(at & child.size).inflate(box.height),
      paint,
    );
    draw(context, offset);
    context.canvas.restore();
  }
}
