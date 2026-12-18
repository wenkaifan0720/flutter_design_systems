import 'dart:math' as math;
import 'dart:ui' show FontFeature, SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';
import 'wayfinding.dart' show HologramPagination;

typedef _Light = void Function(Canvas canvas, Rect rect, HologramPen pen);

// A rule of light across [rect]'s bottom: under a header, the emitter's own
// line; between rows, a faint one.
void _rule(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  Color color, {
  required bool header,
}) {
  final y = rect.bottom - 0.5;
  if (header) {
    pen.emitter(canvas, Offset(rect.left, y), Offset(rect.right, y), color);
  } else {
    pen.line(
      canvas,
      Path()
        ..moveTo(rect.left, y)
        ..lineTo(rect.right, y),
      color,
      width: 1,
      strength: 0.22,
      cap: StrokeCap.butt,
    );
  }
}

/// A column of a [HologramTable].
///
/// {@category Parts}
@immutable
class HologramTableColumn {
  /// A column named [label], [flex] shares wide.
  const HologramTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its name, in the header.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether its cells are figures: set at the end, in figures of one width.
  final bool numeric;
}

/// A table that only shows: a header of names over the emitter's line, rows
/// of cells under it with faint rules of light between them, figures at the
/// end of their column. A screen reader hears a table, its rows and cells.
/// For rows a press sorts, selects or opens, see [HologramDataTable].
///
/// ```dart
/// HologramTable(columns: const [HologramTableColumn('Task'), HologramTableColumn('Hours', numeric: true)], rows: const [[Text('Draft'), Text('3.5')]])
/// ```
///
/// {@category Parts}
class HologramTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const HologramTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<HologramTableColumn> columns;

  /// The rows: a cell for each column.
  final List<List<Widget>> rows;

  /// Whether every second row stands on a faint plane of light.
  final bool striped;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [HologramThemeData.tableStyle]: the rules' light
  /// (`sideColor`), the cells' words (`foregroundColor`, `textStyle`) and
  /// their padding (`padding`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.tableStyle], const {});
    final rule = look.sideColor ?? c.light;
    final pad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    final body = theme.textTheme.body.merge(look.textStyle);
    Widget cell(int i, Widget child, {required bool header}) => Expanded(
      flex: columns[i].flex,
      child: Semantics(
        role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
        child: Padding(
          padding: pad,
          child: Align(
            alignment: columns[i].numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: DefaultTextStyle.merge(
              style: header
                  ? theme.textTheme.caption.copyWith(color: c.inkMuted)
                  : body.copyWith(
                      color: look.foregroundColor ?? c.ink,
                      fontFeatures: columns[i].numeric
                          ? const [FontFeature.tabularFigures()]
                          : null,
                    ),
              textAlign: columns[i].numeric ? TextAlign.end : TextAlign.start,
              maxLines: header ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              child: child,
            ),
          ),
        ),
      ),
    );
    // A node of its own: merged into a card or a section round it, the
    // table would take that section's other nodes as its rows.
    return Semantics(
      container: true,
      role: SemanticsRole.table,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            role: SemanticsRole.row,
            explicitChildNodes: true,
            child: _LightFrame(
              foreground: (canvas, rect, pen) =>
                  _rule(canvas, rect, pen, rule, header: true),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, column) in columns.indexed)
                    cell(i, Text(column.label), header: true),
                ],
              ),
            ),
          ),
          for (final (r, row) in rows.indexed)
            Semantics(
              container: true,
              role: SemanticsRole.row,
              explicitChildNodes: true,
              child: _LightFrame(
                background: striped && r.isOdd
                    ? (canvas, rect, pen) => pen.plane(
                        canvas,
                        Path()..addRect(rect.deflate(0.5)),
                        rule,
                        emitterY: rect.bottom,
                        farY: rect.top,
                        fill: theme.isNight ? 0.05 : 0.22,
                      )
                    : null,
                foreground: r < rows.length - 1
                    ? (canvas, rect, pen) =>
                          _rule(canvas, rect, pen, rule, header: false)
                    : null,
                child: Row(
                  children: [
                    for (final (i, child) in row.indexed)
                      cell(i, child, header: false),
                  ],
                ),
              ),
            ),
        ],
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

// Plain-paint light behind and over [child], in its box.
class _LightFrame extends StatelessWidget {
  const _LightFrame({this.background, this.foreground, required this.child});

  final _Light? background;
  final _Light? foreground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final back = background, front = foreground;
    return Stack(
      children: [
        if (back != null)
          Positioned.fill(
            child: IgnorePointer(child: HologramLightPaint(painter: back)),
          ),
        child,
        if (front != null)
          Positioned.fill(
            child: IgnorePointer(child: HologramLightPaint(painter: front)),
          ),
      ],
    );
  }
}

/// A column of a [HologramDataTable].
///
/// {@category Parts}
typedef HologramDataColumn<R> = RawDataColumn<R>;

/// The rows, columns, sort, filter, page and selection of a
/// [HologramDataTable].
///
/// {@category Parts}
typedef HologramDataTableController<R> = RawDataTableController<R>;

/// A table of rows to sort, select and open: a header whose sortable names
/// are keys (a press sorts by that column, again turns it), each row a
/// segment of light that lights when chosen, its bottom edge burning into a
/// bar while the keys hold it. The rows are one tab stop: Up and Down move,
/// Space selects, Enter opens. With a page size, the page keys sit under
/// it. Where the columns do not fit, each row stands as a block: its first
/// cell, then each column's name and its cell.
///
/// ```dart
/// HologramDataTable<Task>(controller: tasks, cellBuilder: (context, task, column) => Text(task.field(column.id)))
/// ```
///
/// {@category Parts}
class HologramDataTable<R> extends StatelessWidget {
  /// The table of [controller].
  const HologramDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = false,
    this.onActivate,
    this.sortedHint,
    this.style,
  });

  /// The model: rows, columns, sort, filter, page, selection. The caller
  /// makes it, keeps it and disposes it.
  final HologramDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(
    BuildContext context,
    R row,
    HologramDataColumn<R> column,
  )
  cellBuilder;

  /// Whether a press and Space select rows, each with a tick at its start.
  final bool selectable;

  /// A row's Enter, or its press when the table does not select.
  final ValueChanged<R>? onActivate;

  /// What a screen reader hears after a sorted header's name.
  final String Function(RawSortDirection direction)? sortedHint;

  /// Overrides, over [HologramThemeData.dataTableStyle], for each state:
  /// the rows' and the rules' light (`sideColor`), the cells' words
  /// (`foregroundColor`, `textStyle`), the corners (`borderRadius`) and the
  /// cells' padding (`padding`).
  final RawStyle? style;

  // A header name's width, its sort mark and room round it.
  double _nameWidth(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w + 24 + 16 + 24;
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.dataTableStyle];
    final rest = RawStyleOf(layers, const {});
    final rule = rest.sideColor ?? c.light;
    final names = theme.textTheme.caption;
    final body = theme.textTheme.body.merge(rest.textStyle);
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    final pad =
        rest.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 10);
    const tick = 18.0;

    Widget mark(bool on, Set<WidgetState> states) => ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        child: SizedBox.square(
          dimension: tick,
          child: HologramLightPaint(
            painter: (canvas, rect, pen) {
              final box = RRect.fromRectAndRadius(
                rect.deflate(1),
                const Radius.circular(4),
              );
              if (on) {
                pen.plane(
                  canvas,
                  Path()..addRRect(box),
                  c.light,
                  emitterY: rect.bottom,
                  farY: rect.top,
                  fill: theme.isNight ? 0.35 : 0.55,
                  body: 0.8,
                  bloom: 0.6,
                );
                final r = rect.deflate(4.5);
                final rtl = Directionality.of(context) == TextDirection.rtl;
                double x(double f) =>
                    rtl ? r.right - r.width * f : r.left + r.width * f;
                pen.line(
                  canvas,
                  Path()
                    ..moveTo(x(0.05), r.top + r.height * 0.55)
                    ..lineTo(x(0.38), r.bottom - r.height * 0.08)
                    ..lineTo(x(0.95), r.top + r.height * 0.12),
                  c.isNight ? c.ink : c.onSolid,
                  width: 1.75,
                  cap: StrokeCap.round,
                );
              } else {
                pen.line(
                  canvas,
                  Path()..addRRect(box),
                  states.contains(WidgetState.disabled)
                      ? c.inkFaint
                      : c.inkMuted,
                  width: 1.25,
                  strength: 0.8,
                );
              }
            },
          ),
        ),
      ),
    );

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final columns = controller.columns;
          final least = [
            for (final column in columns)
              math.max(96.0, _nameWidth(context, column.label, names)),
          ];
          final need =
              least.fold<double>(0, (a, b) => a + b) +
              (selectable ? tick + 16 : 0);
          final stacked = box.hasBoundedWidth && need > box.maxWidth + 0.01;

          Widget cell(int i, Widget child) => Expanded(
            child: Padding(
              padding: pad,
              child: Align(
                alignment: columns[i].numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: child,
              ),
            ),
          );

          final table = RawDataTable<R>(
            controller: controller,
            selectable: selectable,
            onActivate: onActivate,
            sortedHint: sortedHint,
            mouseCursor: hologramCursor(layers),
            headerRowBuilder: (context, cells) => _LightFrame(
              foreground: (canvas, rect, pen) =>
                  _rule(canvas, rect, pen, rule, header: true),
              child: stacked
                  // Over blocks, only the names a press sorts by.
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 4,
                          children: [
                            for (final (i, cell) in cells.indexed)
                              if (columns[i].sortable) cell,
                          ],
                        ),
                      ),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (selectable) const SizedBox(width: tick + 16),
                        for (final (i, cell) in cells.indexed)
                          Expanded(
                            child: Align(
                              alignment: columns[i].numeric
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              child: cell,
                            ),
                          ),
                      ],
                    ),
            ),
            headerBuilder: (context, column, sort, states) {
              final words = Text(
                column.label,
                maxLines: 2,
                style: names.copyWith(color: sort != null ? c.ink : c.inkMuted),
              );
              if (!column.sortable) {
                return Padding(padding: pad, child: words);
              }
              final glyph = switch (sort) {
                RawSortDirection.ascending => RawGlyph.sortAscending,
                RawSortDirection.descending => RawGlyph.sortDescending,
                null => RawGlyph.sortable,
              };
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: HologramSurface(
                  kind: HologramSurfaceKind.quiet,
                  states: states,
                  radius: radius,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: words),
                        const SizedBox(width: 4),
                        IconTheme.merge(
                          data: IconThemeData(
                            size: 16,
                            color: sort != null ? c.light : c.inkFaint,
                          ),
                          child: HologramTheme.glyph(context, glyph),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            cellBuilder: (context, row, column) => DefaultTextStyle.merge(
              style: body.copyWith(
                color: rest.foregroundColor ?? c.ink,
                fontFeatures: column.numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
              child: cellBuilder(context, row, column),
            ),
            rowBuilder: (context, row, cells) {
              final look = RawStyleOf(layers, row.states);
              final states = {
                ...row.states,
                if (row.selected) WidgetState.selected,
              };
              final content = stacked
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectable) mark(row.selected, states),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (i, cell) in cells.indexed)
                                    if (i == 0)
                                      DefaultTextStyle.merge(
                                        style: theme.textTheme.bodyStrong,
                                        child: cell,
                                      )
                                    else
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceBetween,
                                          spacing: 12,
                                          children: [
                                            Text(
                                              columns[i].label,
                                              style: names.copyWith(
                                                color: c.inkMuted,
                                              ),
                                            ),
                                            cell,
                                          ],
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        if (selectable) mark(row.selected, states),
                        for (final (i, child) in cells.indexed) cell(i, child),
                      ],
                    );
              return Padding(
                padding: const EdgeInsets.only(top: 2),
                child: HologramSurface(
                  kind: HologramSurfaceKind.segment,
                  states: states,
                  color: look.sideColor,
                  radius: radius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: content,
                  ),
                ),
              );
            },
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              table,
              if (controller.pageCount > 1) ...[
                const SizedBox(height: 10),
                Center(
                  child: HologramPagination(
                    page: controller.page,
                    pageCount: controller.pageCount,
                    onPageChanged: controller.goToPage,
                  ),
                ),
              ],
            ],
          );
        },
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

/// The nodes, opened branches and choice of a [HologramTreeView].
///
/// {@category Parts}
typedef HologramTreeController<T extends Object> = RawTreeController<T>;

/// A tree: rows that open into their children, each level stepped in from
/// the start along faint guides of light. A branch's chevron turns down as
/// it opens; the chosen row lights; the keys move (Up, Down), open and
/// close (Right, Left in the reading direction) and choose (Enter), the
/// bottom edge of the row they hold burning into a bar. A screen reader hears each row's
/// level and place.
///
/// ```dart
/// HologramTreeView<Folder>(controller: folders, labelOf: (f) => f.name)
/// ```
///
/// {@category Parts}
class HologramTreeView<T extends Object> extends StatelessWidget {
  /// A tree of [controller]'s nodes.
  const HologramTreeView({
    super.key,
    required this.controller,
    required this.labelOf,
    this.leading,
    this.onActivate,
    this.levelHint,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, the open branches and the choice.
  final HologramTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A glyph before a node's words; null for none.
  final Widget? Function(BuildContext context, T node)? leading;

  /// Called when a node is chosen (Enter, or a press).
  final ValueChanged<T>? onActivate;

  /// What a screen reader hears of a row's level and place.
  final String Function(int level, int position, int count)? levelHint;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [HologramThemeData.treeViewStyle], for each state: the
  /// rows' and the guides' light (`sideColor`), the words
  /// (`foregroundColor`, `textStyle`) and the corners (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.treeViewStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    const step = 20.0;
    const chevron = 28.0;
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      levelHint: levelHint,
      semanticLabel: semanticLabel,
      mouseCursor: hologramCursor(layers),
      rowBuilder: (context, item) {
        final look = RawStyleOf(layers, item.states);
        final states = {
          ...item.states,
          if (item.selected) WidgetState.selected,
        };
        final depth = item.row.depth;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final lead = leading?.call(context, item.row.node);
        return Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Stack(
            children: [
              if (depth > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        // A guide for each level the row stands in.
                        for (var d = 0; d < depth; d++) {
                          final x = rtl
                              ? rect.right - (d * step + 14)
                              : rect.left + d * step + 14;
                          pen.line(
                            canvas,
                            Path()
                              ..moveTo(x, rect.top - 2)
                              ..lineTo(x, rect.bottom),
                            look.sideColor ?? c.light,
                            width: 1,
                            strength: 0.28,
                            cap: StrokeCap.butt,
                          );
                        }
                      },
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(start: depth * step),
                child: HologramSurface(
                  kind: HologramSurfaceKind.segment,
                  states: states,
                  color: look.sideColor,
                  radius: radius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      children: [
                        SizedBox(
                          width: chevron,
                          child: item.hasChildren
                              ? GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  onTap: item.toggle,
                                  child: SizedBox(
                                    height: 40,
                                    child: AnimatedRotation(
                                      turns: item.expanded
                                          ? (rtl ? -0.25 : 0.25)
                                          : 0,
                                      duration: RawMotion.durationOf(
                                        theme.motion.state,
                                        mode: RawMotionScope.of(context),
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: IconTheme.merge(
                                        data: IconThemeData(
                                          size: 16,
                                          color: hologramWords(
                                            theme,
                                            item.states,
                                            c.inkMuted,
                                          ),
                                        ),
                                        child: HologramTheme.glyph(
                                          context,
                                          RawGlyph.chevronEnd,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (lead != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: 18,
                              color: item.selected ? c.light : c.inkMuted,
                            ),
                            child: lead,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: 12,
                              top: 8,
                              bottom: 8,
                            ),
                            child: Text(
                              labelOf(item.row.node),
                              style: theme.textTheme.body
                                  .merge(look.textStyle)
                                  .copyWith(
                                    color: hologramWords(
                                      theme,
                                      item.states,
                                      look.foregroundColor ?? c.ink,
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
        );
      },
    );
  }
}

/// How far a [HologramTimelineEntry] has come.
///
/// {@category Parts}
enum HologramTimelineStatus {
  /// Over: its node lit, the line to it whole.
  done,

  /// Now: its node hot, ringed.
  current,

  /// To come: a hollow node on a dashed line.
  upcoming,
}

/// One entry of a [HologramTimeline].
///
/// {@category Parts}
@immutable
class HologramTimelineEntry {
  /// An entry reading [title].
  const HologramTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = HologramTimelineStatus.done,
    this.tone,
    this.child,
  });

  /// Its words.
  final String title;

  /// Words under the title.
  final String? subtitle;

  /// When, at the title's end, or under the title where both do not fit on
  /// its line.
  final String? time;

  /// How far it has come.
  final HologramTimelineStatus status;

  /// A status its node speaks in (a failed step, a warning).
  final HologramTone? tone;

  /// More under its words (a card, a picture).
  final Widget? child;
}

/// Events down a beam of light: a node for each, the beam whole between
/// those that are over, dashed and faint toward those to come, the one now
/// hot and ringed. A screen reader hears a list of entries.
///
/// ```dart
/// HologramTimeline(entries: const [
///   HologramTimelineEntry(title: 'Packed', time: '09:10'),
///   HologramTimelineEntry(title: 'On its way', status: HologramTimelineStatus.current),
///   HologramTimelineEntry(title: 'Delivered', status: HologramTimelineStatus.upcoming),
/// ])
/// ```
///
/// {@category Parts}
class HologramTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const HologramTimeline({super.key, required this.entries, this.style});

  /// The events, first to last.
  final List<HologramTimelineEntry> entries;

  /// Overrides, over [HologramThemeData.timelineStyle]: the beam's and the
  /// nodes' light (`sideColor`) and the titles (`foregroundColor`,
  /// `textStyle`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.timelineStyle], const {});
    final beam = look.sideColor ?? c.light;
    final title = theme.textTheme.bodyStrong.merge(look.textStyle);
    final line =
        MediaQuery.textScalerOf(context).scale(title.fontSize ?? 15) *
        (title.height ?? 1.3);
    final nodeY = line / 2 + 2;
    const rail = 28.0;
    return Semantics(
      role: SemanticsRole.list,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              child: Stack(
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: rail,
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        final x = rect.center.dx;
                        final node = Offset(x, rect.top + nodeY);
                        void run(double from, double to, bool whole) {
                          if (to - from < 1) return;
                          if (whole) {
                            pen.line(
                              canvas,
                              Path()
                                ..moveTo(x, from)
                                ..lineTo(x, to),
                              beam,
                              width: 2,
                              strength: 0.85,
                              cap: StrokeCap.butt,
                            );
                          } else {
                            final dashes = Path();
                            for (var y = from; y < to; y += 7) {
                              dashes
                                ..moveTo(x, y)
                                ..lineTo(x, math.min(to, y + 3.5));
                            }
                            pen.line(
                              canvas,
                              dashes,
                              c.inkMuted,
                              width: 1.5,
                              strength: 0.55,
                              cap: StrokeCap.butt,
                            );
                          }
                        }

                        if (i > 0) {
                          run(
                            rect.top,
                            node.dy - 9,
                            entry.status != HologramTimelineStatus.upcoming,
                          );
                        }
                        if (i < entries.length - 1) {
                          run(
                            node.dy + 9,
                            rect.bottom,
                            entries[i + 1].status !=
                                HologramTimelineStatus.upcoming,
                          );
                        }
                        final ink = entry.tone == null
                            ? beam
                            : c.toneLight(entry.tone);
                        switch (entry.status) {
                          case HologramTimelineStatus.done:
                            pen.dot(canvas, node, ink, radius: 4.5);
                          case HologramTimelineStatus.current:
                            pen.line(
                              canvas,
                              Path()..addOval(
                                Rect.fromCircle(center: node, radius: 8.5),
                              ),
                              ink,
                              width: 1.5,
                              strength: 0.7,
                            );
                            pen.dot(canvas, node, ink, radius: 4.5, hot: true);
                          case HologramTimelineStatus.upcoming:
                            pen.line(
                              canvas,
                              Path()..addOval(
                                Rect.fromCircle(center: node, radius: 5),
                              ),
                              c.inkMuted,
                              width: 1.5,
                              strength: 0.7,
                            );
                        }
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: rail + 10,
                      bottom: i < entries.length - 1 ? 18 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // The time at the title's end while both fit on its
                        // line, else on a line of its own under it.
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            Text(
                              entry.title,
                              style: title.copyWith(
                                color:
                                    entry.status ==
                                        HologramTimelineStatus.upcoming
                                    ? c.inkMuted
                                    : look.foregroundColor ?? c.ink,
                              ),
                            ),
                            if (entry.time case final time?)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  time,
                                  style: theme.textTheme.caption.copyWith(
                                    color: c.inkMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (entry.subtitle case final subtitle?)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              subtitle,
                              style: theme.textTheme.caption.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ),
                        if (entry.child case final more?)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: more,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// A list to put in order: each item a segment of light with a handle at
/// its end. A drag on the handle (or a long press on the item) lifts it into
/// a floating plane that the others make room for; Alt+Up and Alt+Down move
/// the item whose handle holds the keys, and a screen reader offers moves
/// up and down and says where it went.
///
/// ```dart
/// HologramReorderableList<Stop>(items: stops, labelOf: (s) => s.name, onReorder: (from, to) => setState(() => stops.insert(to, stops.removeAt(from))))
/// ```
///
/// {@category Parts}
class HologramReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] to put in order.
  const HologramReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = false,
    this.controller,
    this.padding,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called when an item moves from index `from` to index `to` (both counted
  /// before the move).
  final void Function(int from, int to) onReorder;

  /// An item's words, and what a screen reader hears of it.
  final String Function(T item) labelOf;

  /// An item's content; null for its words.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// An item's identity across moves; null for the item itself.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on an item lifts it.
  final bool longPressToDrag;

  /// Whether the list is as tall as its items, in a scroll view of the app's.
  final bool shrinkWrap;

  /// Its scroll controller.
  final ScrollController? controller;

  /// Room round the items.
  final EdgeInsetsGeometry? padding;

  /// Overrides, over [HologramThemeData.reorderableListStyle], for each
  /// state: the items' light (`sideColor`), the words (`foregroundColor`,
  /// `textStyle`) and the corners (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.reorderableListStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = hologramRadiusOf(rest, theme.controlRadius);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      padding: padding,
      mouseCursor: hologramCursor(layers),
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => HologramSurface(
          kind: HologramSurfaceKind.float,
          radius: radius,
          child: child,
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: HologramSurface(
          kind: HologramSurfaceKind.segment,
          color: rest.sideColor,
          radius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 14,
                      top: 10,
                      bottom: 10,
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body
                          .merge(rest.textStyle)
                          .copyWith(color: rest.foregroundColor ?? c.ink),
                      child:
                          itemBuilder?.call(context, item) ??
                          Text(labelOf(item)),
                    ),
                  ),
                ),
                reorder.buildHandle(
                  (context, states, _) => SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: HologramSurface(
                        kind: HologramSurfaceKind.quiet,
                        states: states,
                        radius: math.max(0, radius - 4),
                        child: SizedBox.square(
                          dimension: 32,
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: 18,
                              color:
                                  states.contains(WidgetState.focused) ||
                                      states.contains(WidgetState.pressed)
                                  ? c.light
                                  : c.inkMuted,
                            ),
                            child: HologramTheme.glyph(
                              context,
                              RawGlyph.dragHandle,
                            ),
                          ),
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
    );
  }
}

/// An action behind a [HologramSwipeActions] row.
///
/// {@category Parts}
typedef HologramSwipeAction = RawSwipeAction;

/// A row with actions behind its edges: a swipe from the end shows
/// [endActions], from the start [startActions], each a lit key of light (a
/// destructive one in the danger tone); a full swipe runs the outermost.
/// The keys reach the actions too: a screen reader offers each as an
/// action of the row.
///
/// ```dart
/// HologramSwipeActions(endActions: [HologramSwipeAction(label: 'Archive', onPressed: archive)], child: HologramListRow(title: Text(note.title)))
/// ```
///
/// {@category Parts}
class HologramSwipeActions extends StatelessWidget {
  /// [child] with actions behind its edges.
  const HologramSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.actionExtent = 84,
    this.fullSwipe = false,
    this.onOpenChanged,
    this.controller,
    this.style,
  });

  /// The row.
  final Widget child;

  /// Actions behind the reading start.
  final List<HologramSwipeAction> startActions;

  /// Actions behind the reading end.
  final List<HologramSwipeAction> endActions;

  /// Each action's width.
  final double actionExtent;

  /// Whether a swipe past most of the row runs the outermost action.
  final bool fullSwipe;

  /// Called as the row opens and closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Opens and closes it from outside.
  final RawSwipeActionsController? controller;

  /// Overrides, over [HologramThemeData.swipeActionsStyle], for each state:
  /// the keys' light (`sideColor`), their words (`foregroundColor`,
  /// `textStyle`) and corners (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.swipeActionsStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = math.max(
      0.0,
      hologramRadiusOf(rest, theme.controlRadius) - 2,
    );
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionExtent: actionExtent,
      fullSwipe: fullSwipe,
      onOpenChanged: onOpenChanged,
      controller: controller,
      motion: theme.motion.travel,
      mouseCursor: hologramCursor(layers),
      actionBuilder: (context, action, details) {
        final look = RawStyleOf(layers, details.states);
        final tone = action.isDestructiveAction ? HologramTone.danger : null;
        final ink = look.foregroundColor ?? c.onSolid;
        return Padding(
          padding: const EdgeInsets.all(3),
          child: HologramSurface(
            kind: HologramSurfaceKind.primary,
            tone: tone,
            states: {...details.states, if (details.armed) WidgetState.pressed},
            color: look.sideColor,
            radius: radius,
            child: SizedBox.expand(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (action.leading case final lead?) ...[
                        IconTheme.merge(
                          data: IconThemeData(size: 18, color: ink),
                          child: lead,
                        ),
                        const SizedBox(height: 2),
                      ],
                      DefaultTextStyle.merge(
                        style: theme.textTheme.label
                            .merge(look.textStyle)
                            .copyWith(color: ink),
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        child: action.labelWidget ?? Text(action.label),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}
