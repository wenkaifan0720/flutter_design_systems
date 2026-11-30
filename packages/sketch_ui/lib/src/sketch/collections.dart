/// Sketch's collections: a disclosure, a plain table and a data table, a
/// scroll area, a split view, a carousel, a reorderable list, swipe
/// actions on a row, pull to refresh and a tree.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'choices.dart' show SketchCheckbox;
import 'display.dart' show SketchSpinner;
import 'icons.dart';
import 'parts/ink_layers.dart';
import 'parts/spring.dart';
import 'pencil.dart';
import 'theme.dart';
import 'wayfinding.dart' show SketchPageDots, SketchPagination;

void _nothing(bool? _) {}

Color? _rowWash(
  SketchColors c,
  Set<WidgetState> states, {
  bool selected = false,
}) {
  if (states.contains(WidgetState.disabled)) return null;
  if (states.contains(WidgetState.pressed)) return c.pressWash;
  if (selected) return SketchColors.mix(c.accent, 0.12, c.surface);
  if (states.contains(WidgetState.hovered)) return c.hoverWash;
  return null;
}

Widget _rule(SketchColors c, int seed, {double indent = 0}) => Padding(
  padding: EdgeInsetsDirectional.only(start: indent),
  child: SketchRule(
    color: c.hairline,
    seed: seed,
    child: const SizedBox(height: 1),
  ),
);

/// A disclosure: a heading the reader presses to show or hide what it
/// holds, a pencil chevron at its end turning down when open. A screen
/// reader hears a button that is expanded or collapsed.
///
/// ```dart
/// SketchDisclosure(title: 'About this edition', child: Text('First published in 1871.'))
/// ```
///
/// {@category Lists and data}
class SketchDisclosure extends StatefulWidget {
  /// A disclosure headed [title] holding [child].
  const SketchDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyOpen = false,
    this.onOpenChanged,
  });

  /// Its heading.
  final String title;

  /// What it holds.
  final Widget child;

  /// Whether it starts open.
  final bool initiallyOpen;

  /// Called as it opens (true) or closes.
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<SketchDisclosure> createState() => _SketchDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

class _SketchDisclosureState extends State<SketchDisclosure> {
  late bool _open = widget.initiallyOpen;

  void _toggle() {
    setState(() => _open = !_open);
    widget.onOpenChanged?.call(_open);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return SketchSpringValue(
      value: _open ? 1 : 0,
      spring: SketchMotion.panel,
      builder: (context, t, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          RawButton(
            onPressed: _toggle,
            expanded: _open,
            semanticLabel: widget.title,
            excludeSemantics: true,
            builder: (context, states, _) => SketchHandWash(
              color: _rowWash(c, states),
              seed: sketchSeed(widget.title),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    48,
                    RawTapTargets.of(context).touch.height,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SketchSpacing.small,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SketchScribble(
                            shown: states.contains(WidgetState.focused),
                            seed: sketchSeed(widget.title),
                            child: Text(
                              widget.title,
                              style: theme.textTheme.label.copyWith(
                                color: c.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Transform.rotate(
                        angle: math.pi / 2 * t,
                        child: SketchIcon(
                          Directionality.of(context) == TextDirection.rtl
                              ? LucideIcons.chevronLeft
                              : LucideIcons.chevronRight,
                          size: 20,
                          color: c.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: t.clamp(0.0, 1.0),
              child: Offstage(
                offstage: t == 0 && !_open,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    SketchSpacing.small,
                    SketchSpacing.tight,
                    SketchSpacing.small,
                    SketchSpacing.medium,
                  ),
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.body.copyWith(color: c.ink),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
          _rule(c, sketchSeed('rule${widget.title}')),
        ],
      ),
    );
  }
}

/// A column of a [SketchTable].
///
/// {@category Lists and data}
@immutable
class SketchTableColumn {
  /// A column headed [label]; [flex] its share of the width; [numeric]
  /// figures stand at its end.
  const SketchTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds figures.
  final bool numeric;
}

/// A plain table: small headings in the pencil's grey, a ruled line under
/// them, a light line between rows; figures stand at their column's end in
/// even widths. It scrolls sideways where the page is too narrow.
///
/// ```dart
/// SketchTable(columns: const [SketchTableColumn('Book', flex: 2), SketchTableColumn('Pages', numeric: true)], rows: const [['Orlando', '333']])
/// ```
///
/// {@category Lists and data}
class SketchTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const SketchTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 320,
  });

  /// Its columns.
  final List<SketchTableColumn> columns;

  /// Its rows, a cell's words per column.
  final List<List<String>> rows;

  /// The least width it keeps before it scrolls sideways.
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    Widget line(List<String> cells, {required bool head}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: SketchSpacing.small),
      child: Row(
        children: [
          for (final (i, col) in columns.indexed)
            Expanded(
              flex: col.flex,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SketchSpacing.small,
                ),
                child: Text(
                  i < cells.length ? cells[i] : '',
                  textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                  style: head
                      ? theme.textTheme.labelSmall.copyWith(color: c.inkMuted)
                      : theme.textTheme.body.copyWith(
                          color: c.ink,
                          fontFeatures: col.numeric
                              ? const [FontFeature.tabularFigures()]
                              : null,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: line([for (final col in columns) col.label], head: true),
        ),
        SketchRule(
          color: c.pencil,
          seed: 0x7468,
          child: const SizedBox(height: 1),
        ),
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) _rule(c, i),
          line(r, head: false),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, box) =>
          !box.hasBoundedWidth || box.maxWidth >= minWidth
          ? table
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: minWidth, child: table),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// A column of a [SketchDataTable]: [flex] its share of the width.
///
/// {@category Lists and data}
class SketchDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] headed [label]; with [sortKey] its heading sorts.
  const SketchDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// What a [SketchDataTable] shows: its rows, sorted, filtered, paged and
/// chosen. The caller makes it, keeps it and disposes it.
///
/// {@category Lists and data}
class SketchTableController<R> extends RawDataTableController<R> {
  /// A controller of [rows] under [columns].
  SketchTableController({
    required super.rows,
    required List<SketchDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A data table: headings that sort on a press (an arrow by the one the
/// rows are sorted by), a pencil rule under them, rows washed under the
/// pointer and in the ink when chosen, a box at each row's start with
/// [selectable], page keys under it when it pages.
///
/// ```dart
/// SketchDataTable<Map<String, String>>(controller: books, cell: (book, column) => book[column] ?? '')
/// ```
///
/// {@category Lists and data}
class SketchDataTable<R> extends StatelessWidget {
  /// A table over [controller]; [cell] gives a cell's words.
  const SketchDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
  });

  /// Its rows and columns.
  final SketchTableController<R> controller;

  /// A cell's words for a row and a column's id.
  final String Function(R row, String column) cell;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called when a row is opened (Enter, a double press).
  final ValueChanged<R>? onActivate;

  /// What it says with no rows; null: the app's "No results".
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    int flex(RawDataColumn<R> col) => col is SketchDataColumn<R> ? col.flex : 1;
    const pad = EdgeInsets.symmetric(
      horizontal: SketchSpacing.medium,
      vertical: SketchSpacing.medium,
    );
    const box = 48.0;
    Widget mark(bool? value) => IgnorePointer(
      child: ExcludeSemantics(
        child: SketchCheckbox(
          value: value,
          tristate: true,
          onChanged: _nothing,
        ),
      ),
    );
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      headerBuilder: (context, column, sort, states) => SketchHandWash(
        color: _rowWash(c, states),
        seed: 0x6864 + column.hashCode % 97,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).touch.height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SketchSpacing.medium,
              vertical: SketchSpacing.small,
            ),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed(column.id),
                    child: Text(
                      column.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall.copyWith(
                        color: sort != null ? c.ink : c.inkMuted,
                      ),
                    ),
                  ),
                ),
                if (column.sortable && sort != null) ...[
                  const SizedBox(width: SketchSpacing.tight),
                  SketchIcon(
                    switch (sort) {
                      RawSortDirection.ascending => LucideIcons.arrowUp,
                      RawSortDirection.descending => LucideIcons.arrowDown,
                    },
                    size: 16,
                    color: c.accent,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (selectable)
                    RawButton(
                      onPressed: controller.pageRows.isEmpty
                          ? null
                          : controller.togglePage,
                      semanticLabel: words.selectedLabel,
                      button: false,
                      checked: page == RawDataTableSelection.all,
                      mixed: page == RawDataTableSelection.some,
                      builder: (context, states, _) => SizedBox(
                        width: box,
                        child: Center(
                          child: SketchScribble(
                            shown: states.contains(WidgetState.focused),
                            seed: 0x616c,
                            child: mark(switch (page) {
                              RawDataTableSelection.all => true,
                              RawDataTableSelection.some => null,
                              RawDataTableSelection.none => false,
                            }),
                          ),
                        ),
                      ),
                    ),
                  for (final (i, cellWidget) in cells.indexed)
                    Expanded(
                      flex: flex(controller.columns[i]),
                      child: cellWidget,
                    ),
                ],
              ),
            ),
            SketchRule(
              color: c.pencil,
              seed: 0x6864,
              child: const SizedBox(height: 1),
            ),
          ],
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: Text(
          cell(row, column.id),
          textAlign: column.numeric ? TextAlign.end : TextAlign.start,
          style: t.body.copyWith(
            color: c.ink,
            fontFeatures: column.numeric
                ? const [FontFeature.tabularFigures()]
                : null,
          ),
        ),
      ),
      rowBuilder: (context, row, cells) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (row.index > 0) _rule(c, row.index),
          SketchHandWash(
            color: _rowWash(c, row.states, selected: row.selected),
            seed: row.index + 0x7277,
            child: SketchScribble(
              shown: row.states.contains(WidgetState.focused),
              seed: row.index + 0x7277,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (selectable)
                      SizedBox(
                        width: box,
                        child: Center(child: mark(row.selected)),
                      ),
                    for (final (i, cellWidget) in cells.indexed)
                      Expanded(
                        flex: flex(controller.columns[i]),
                        child: Align(
                          alignment: controller.columns[i].numeric
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: cellWidget,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final least =
                  160.0 * controller.columns.length + (selectable ? box : 0);
              if (!constraints.hasBoundedWidth ||
                  constraints.maxWidth >= least) {
                return table;
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: least, child: table),
              );
            },
          ),
          if (controller.pageRows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(SketchSpacing.regular),
              child: Text(
                emptyText ?? words.noResultsLabel,
                style: t.bodySmall.copyWith(color: c.inkMuted),
              ),
            ),
          if (controller.pageSize != null && controller.pageCount > 1) ...[
            const SizedBox(height: SketchSpacing.medium),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: SketchSpacing.medium,
              runSpacing: SketchSpacing.small,
              children: [
                Text(
                  selectable && controller.selectedCount > 0
                      ? words.selectedRowCountTitle(controller.selectedCount)
                      : words.positionLabel(
                          controller.page + 1,
                          controller.pageCount,
                        ),
                  style: t.bodySmall.copyWith(color: c.inkMuted),
                ),
                SketchPagination(
                  page: controller.page + 1,
                  pageCount: controller.pageCount,
                  onPageChanged: (p) => controller.goToPage(p - 1),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selectable', value: selectable, ifTrue: 'selectable'),
    );
  }
}

/// A scroll area: [child] scrolling inside a pencil box, its thumb a soft
/// pencil bar at the edge that shows while it moves and under the pointer.
/// The box takes the keys (the arrows and Page keys scroll it); after a
/// key its line is drawn twice in the ink.
///
/// ```dart
/// SketchScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: ListBody(children: notes)))
/// ```
///
/// {@category Lists and data}
class SketchScrollArea extends StatelessWidget {
  /// A scroll area over [controller].
  const SketchScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
  });

  /// Its scroll position; the caller makes it and disposes it.
  final ScrollController controller;

  /// What scrolls: a scroll view on [controller].
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thickness: 10,
      thumbBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: Padding(
          padding: const EdgeInsets.all(2),
          // The thumb is a pill laid by hand, as any paper with no line is.
          child: SketchFrame(
            seed: sketchSeed('thumb$semanticLabel'),
            ink: SketchInk(
              fill:
                  thumb.states.contains(WidgetState.dragged) ||
                      thumb.states.contains(WidgetState.hovered)
                  ? c.inkMuted
                  : c.inkFaint,
              round: true,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
      frameBuilder: (context, states, area) => SketchFrame(
        seed: sketchSeed('scroll$semanticLabel'),
        ink: SketchInk(
          edge: states.contains(WidgetState.focused) ? c.accent : c.hairline,
          emphasis: states.contains(WidgetState.focused) ? 1 : 0,
          stroke: theme.stroke,
        ),
        child: Padding(padding: const EdgeInsets.all(2), child: area),
      ),
      // The area draws its own thumb: the app's scroll behaviour draws none
      // over it (one bar to a scroll view).
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }
}

/// A split view: two panes and a pencil line between them with a short
/// grip; a drag on it, or the arrows once it has the keys, moves the line.
///
/// ```dart
/// SketchSplitView(first: shelves, second: book, minFirst: 200)
/// ```
///
/// {@category Lists and data}
class SketchSplitView extends StatelessWidget {
  /// [first] and [second] split along [axis].
  const SketchSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.5,
    this.minFirst = 120,
    this.minSecond = 120,
    this.onChanged,
    this.semanticLabel,
  });

  /// The start (or top) pane.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Which way the panes stand.
  final Axis axis;

  /// Where the line starts, 0 to 1.
  final double initialFraction;

  /// The first pane's least size.
  final double minFirst;

  /// The second pane's least size.
  final double minSecond;

  /// Called as the line moves.
  final ValueChanged<double>? onChanged;

  /// What a screen reader calls the line; null: the app's words.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      semanticLabel:
          semanticLabel ??
          RawWidgetsLocalizations.of(context).splitViewHandleLabel,
      dividerThickness: 1,
      hitExtent: 16,
      dividerBuilder: (context, states, axis) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged) ||
            states.contains(WidgetState.focused);
        final across = axis == Axis.horizontal;
        return CustomPaint(
          painter: _SplitPainter(
            color: lit ? c.accent : c.hairline,
            grip: lit ? c.accent : c.pencil,
            vertical: across,
            emphasis: states.contains(WidgetState.focused),
            roughness: theme.effects.line,
          ),
        );
      },
    );
  }
}

class _SplitPainter extends CustomPainter {
  const _SplitPainter({
    required this.color,
    required this.grip,
    required this.vertical,
    required this.emphasis,
    required this.roughness,
  });

  final Color color;
  final Color grip;
  final bool vertical;
  final bool emphasis;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(0x7370);
    final p = Path();
    final mid = size.center(Offset.zero);
    if (vertical) {
      SketchPencil.stroke(
        p,
        r,
        Offset(mid.dx, 0),
        Offset(mid.dx, size.height),
        1.4 * roughness,
        0,
      );
    } else {
      SketchPencil.stroke(
        p,
        r,
        Offset(0, mid.dy),
        Offset(size.width, mid.dy),
        1.4 * roughness,
        0,
      );
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = emphasis ? 2 : 1.2;
    canvas.drawPath(p, pen);
    final g = Path();
    for (var i = -1; i <= 1; i++) {
      if (vertical) {
        final y = mid.dy + i * 5;
        SketchPencil.stroke(
          g,
          r,
          Offset(mid.dx - 4, y),
          Offset(mid.dx + 4, y),
          0.4 * roughness,
          0,
        );
      } else {
        final x = mid.dx + i * 5;
        SketchPencil.stroke(
          g,
          r,
          Offset(x, mid.dy - 4),
          Offset(x, mid.dy + 4),
          0.4 * roughness,
          0,
        );
      }
    }
    canvas.drawPath(
      g,
      pen
        ..color = grip
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_SplitPainter old) =>
      old.color != color ||
      old.grip != grip ||
      old.vertical != vertical ||
      old.emphasis != emphasis ||
      old.roughness != roughness;
}

/// A carousel: slides one at a time in a pencil frame, keys back and on
/// and page dots under it. A swipe, the arrows and a screen reader turn
/// it.
///
/// ```dart
/// SketchCarousel(itemCount: covers.length, itemBuilder: (context, i) => covers[i], semanticLabel: 'New this week')
/// ```
///
/// {@category Lists and data}
class SketchCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const SketchCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.onPageChanged,
  });

  /// How many slides.
  final int itemCount;

  /// Builds slide i.
  final IndexedWidgetBuilder itemBuilder;

  /// The slides' width over their height.
  final double aspectRatio;

  /// What a screen reader calls it; null: the app's word for a carousel.
  final String? semanticLabel;

  /// Called as a slide comes to rest.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      semanticLabel: semanticLabel ?? words.carouselLabel,
      onPageChanged: onPageChanged,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: aspectRatio,
            child: SketchFrame(
              seed: 0x6361,
              ink: SketchInk(
                edge: controls.focused ? c.accent : c.pencil,
                emphasis: controls.focused ? 1 : 0,
                stroke: theme.stroke,
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: ClipRect(child: viewport),
              ),
            ),
          ),
          const SizedBox(height: SketchSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SketchIconButton(
                onPressed: controls.previous,
                semanticLabel: words.previousPageTooltip,
                icon: SketchIcon(
                  rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                ),
              ),
              Flexible(
                child: SketchPageDots(
                  pageCount: controls.count,
                  page: controls.page.clamp(0, math.max(0, controls.count - 1)),
                  onPageChanged: controls.goToPage,
                ),
              ),
              SketchIconButton(
                onPressed: controls.next,
                semanticLabel: words.nextPageTooltip,
                icon: SketchIcon(
                  rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A list the reader puts in order: each row with a grip at its start
/// (drag it, or a long press anywhere on the row); a screen reader and the
/// keys move a row up and down through its actions.
///
/// ```dart
/// SketchReorderableList<String>(items: queue, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
///
/// {@category Lists and data}
class SketchReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order.
  const SketchReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
  });

  /// The items, in order.
  final List<T> items;

  /// Called with an item's old place and its new one.
  final void Function(int from, int to) onReorder;

  /// Builds an item's row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// An item's name, for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list sizes itself to its rows.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final rowHeight = math.max(52.0, RawTapTargets.of(context).touch.height);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Transform.rotate(
          angle: -0.01 * animation.value,
          child: SketchFrame(
            seed: index + 0x7072,
            ink: SketchInk(
              fill: c.raised,
              edge: c.pencil,
              stroke: theme.stroke,
            ),
            child: child,
          ),
        ),
      ),
      itemBuilder: (context, item, reorder) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reorder.index > 0) _rule(c, reorder.index, indent: 48),
          DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.ink),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: rowHeight),
              child: Row(
                children: [
                  reorder.handle(
                    MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: SizedBox(
                        width: 48,
                        height: rowHeight,
                        child: SketchIcon(
                          LucideIcons.gripVertical,
                          size: 20,
                          color: c.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: itemBuilder(context, item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An action behind a [SketchSwipeRow].
///
/// {@category Lists and data}
@immutable
class SketchSwipeAction {
  /// An action named [label] that does [onPressed].
  const SketchSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its words.
  final String label;

  /// What it does.
  final VoidCallback onPressed;

  /// Its glyph, over the words.
  final IconData? icon;

  /// Whether it destroys something: on the danger ink.
  final bool isDestructiveAction;
}

/// A row with actions behind it: a swipe from the end shows [endActions]
/// (from the start, [startActions]) as inked panels; a full swipe runs the
/// outermost. A screen reader and the keys reach them as the row's
/// actions.
///
/// ```dart
/// SketchSwipeRow(endActions: [SketchSwipeAction(label: 'Remove', onPressed: remove, isDestructiveAction: true)], child: row)
/// ```
///
/// {@category Lists and data}
class SketchSwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const SketchSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
  });

  /// The row.
  final Widget child;

  /// The actions a swipe from the start shows.
  final List<SketchSwipeAction> startActions;

  /// The actions a swipe from the end shows.
  final List<SketchSwipeAction> endActions;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    RawSwipeAction raw(SketchSwipeAction a) => RawSwipeAction(
      label: a.label,
      onPressed: a.onPressed,
      destructive: a.isDestructiveAction,
      data: a,
    );
    return RawSwipeActions(
      startActions: [for (final a in startActions) raw(a)],
      endActions: [for (final a in endActions) raw(a)],
      actionExtent: 88,
      dampingRatio: SketchMotion.panel.dampingRatio,
      stiffness: SketchMotion.panel.stiffness,
      actionBuilder: (context, action, details) {
        final given = action.data! as SketchSwipeAction;
        final fill = given.isDestructiveAction ? c.danger : c.accent;
        final on = given.isDestructiveAction ? c.onDanger : c.onAccent;
        return ColoredBox(
          color: details.states.contains(WidgetState.pressed)
              ? SketchColors.mix(fill, 0.85, c.ink)
              : fill,
          child: SketchScribble(
            shown: details.states.contains(WidgetState.focused),
            color: on,
            seed: details.index,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (given.icon != null)
                    SketchIcon(given.icon, size: 20, color: on),
                  Text(
                    given.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall.copyWith(color: on),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: ColoredBox(color: c.surface, child: child),
    );
  }
}

/// Pull to refresh: pulled down at its top, a pencil circle draws itself
/// round as the pull grows, turns while [onRefresh] runs, and leaves a
/// tick. A screen reader gets a refresh action and hears when it is done.
///
/// ```dart
/// SketchPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Lists and data}
class SketchPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const SketchPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// What a pull does; the circle turns until it completes.
  final Future<void> Function() onRefresh;

  /// A scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        child: Center(
          child: switch (details.mode) {
            RawRefreshIndicatorMode.refresh => const SketchSpinner(size: 24),
            RawRefreshIndicatorMode.done => SketchIcon(
              LucideIcons.check,
              size: 22,
              color: c.success,
            ),
            RawRefreshIndicatorMode.inactive => const SizedBox.shrink(),
            _ => SketchSpinner(
              size: 24,
              value: details.progress.clamp(0.0, 1.0),
            ),
          },
        ),
      ),
      child: child,
    );
  }
}

/// What a [SketchTree] shows: its roots, what each holds, which are open
/// and which chosen. The caller makes it and disposes it.
///
/// {@category Lists and data}
class SketchTreeController<T extends Object> extends RawTreeController<T> {
  /// A tree of [roots]; [childrenOf] gives what a node holds.
  SketchTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

// A tree level's indent, and the chevron's column at each row's start:
// the guide under a parent's chevron stands clear of its children's wash.
const double _treeIndent = 22;
const double _treeChevron = 32;

/// A tree: each level indented with a faint pencil guide, a chevron by
/// each node that holds others, the chosen node washed in the ink. The
/// arrows walk it (Right opens, Left closes); Enter opens a node's page.
///
/// ```dart
/// SketchTree<String>(controller: shelves, labelOf: (shelf) => shelf)
/// ```
///
/// {@category Lists and data}
class SketchTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller].
  const SketchTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// Its nodes.
  final SketchTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's glyph; null: none.
  final IconData? Function(T node)? iconOf;

  /// Called when a node is opened.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final rowHeight = math.max(40.0, theme.controlHeight - 4);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final icon = iconOf?.call(item.row.node);
        // Every depth: one row height (growing with the text) and one wash
        // inset; the indent moves only where the row starts. Each
        // ancestor's guide stands under its chevron's middle, clear of the
        // row's wash, so a child's words start right of its parent's.
        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: rowHeight),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < item.row.depth; d++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: _treeChevron / 2 - 0.5,
                    ),
                    child: SizedBox(
                      width: _treeIndent - _treeChevron / 2 + 0.5,
                      child: SketchRule(
                        color: c.hairline,
                        side: AxisDirection.left,
                        seed: d * 13 + item.row.position,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                Expanded(
                  child: SketchHandWash(
                    color: _rowWash(c, item.states, selected: item.selected),
                    seed: item.row.position + 0x7472,
                    radius: 4,
                    // Room above and below the words, so the focus zigzag
                    // under them stays inside the wash at any text size.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          SizedBox(
                            width: _treeChevron,
                            child: item.hasChildren
                                ? MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: item.toggle,
                                      behavior: HitTestBehavior.opaque,
                                      excludeFromSemantics: true,
                                      child: Center(
                                        child: Transform.rotate(
                                          angle: item.expanded
                                              ? (rtl ? -1 : 1) * math.pi / 2
                                              : 0,
                                          child: SketchIcon(
                                            rtl
                                                ? LucideIcons.chevronLeft
                                                : LucideIcons.chevronRight,
                                            size: 18,
                                            color: c.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          if (icon != null) ...[
                            SketchIcon(
                              icon,
                              size: 18,
                              color: item.selected ? c.accent : c.inkMuted,
                            ),
                            const SizedBox(width: SketchSpacing.small),
                          ],
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: SketchScribble(
                                shown: item.states.contains(
                                  WidgetState.focused,
                                ),
                                seed: sketchSeed(labelOf(item.row.node)),
                                child: Text(
                                  labelOf(item.row.node),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.body.copyWith(
                                    color: item.selected ? c.accent : c.ink,
                                    fontWeight: item.selected
                                        ? FontWeight.w600
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
