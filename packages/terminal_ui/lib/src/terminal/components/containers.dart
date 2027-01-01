/// Sections, tables, dividers, scroll bars, trees, timelines, avatars, pictures
/// and lists.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../box_set.dart';
import '../grid.dart';
import '../localizations.dart';
import '../primitives/box.dart';
import '../primitives/snap_lines.dart';
import '../primitives/words.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import 'feedback.dart';

const _clear = Color(0x00000000);

/// A line across the middle of its box.
class _Rule extends StatelessWidget {
  const _Rule({required this.color, required this.stroke, this.axis});

  final Color color;
  final double stroke;
  final Axis? axis;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final box = theme.box;
    // A single painted line is a line of colour; any other box drawing
    // (doubled, dashed, glyphs) is painted.
    if (box.line == TermBoxLine.single && box.glyphs == null) {
      return Center(
        child: axis == Axis.vertical
            ? Container(width: stroke, color: color)
            : Container(height: stroke, color: color),
      );
    }
    final grid = context.termGrid;
    return CustomPaint(
      painter: TermRulePainter(
        box: box,
        grid: grid,
        glyphStyle: theme.textStyle,
        color: color,
        stroke: stroke,
        gap: termDoubleGap(grid, stroke),
        axis: axis ?? Axis.horizontal,
      ),
      child: axis == Axis.vertical
          ? SizedBox(width: grid.cellWidth, height: double.infinity)
          : SizedBox(width: double.infinity, height: grid.lineHeight),
    );
  }
}

/// A title that opens and closes what is below it.
///
/// Several of them go into a [TermAccordion].
///
/// ```dart
/// TermDisclosure(title: Text('environment'), child: Text('NODE_ENV=production'))
/// ```
class TermDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const TermDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.style,
    this.value,
    this.headingLevel,
  });

  /// Its title.
  final Widget title;

  /// What is shown while it is open.
  final Widget child;

  /// Whether it begins open.
  final bool initiallyExpanded;

  /// Called with whether it is open when that changes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its style, over [TermComponentThemes.disclosure]. `sideColor` is the
  /// colour of the arrow.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `alignment`. Also uses `iconSize` and `tapTargetSize`.
  final TermStyle? style;

  /// What a [TermAccordion] knows this section by; null keeps it out of the
  /// accordion's open sections.
  final Object? value;

  /// The level of the title as a heading for a screen reader, from 1 to 6; null
  /// takes that of the [TermAccordion].
  final int? headingLevel;

  @override
  State<TermDisclosure> createState() => _TermDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _TermDisclosureState extends State<TermDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final rest = RawStyleOf([
      widget.style,
      theme.components.disclosure,
    ], const {});
    final section = _TermAccordionScope.maybeOf(context);
    final words = termTextOf(widget.title);
    final reveal = context.termTheme.motion.reveal;
    return RawDisclosure(
      value: widget.value,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // The reveal's spring, as a menu opens under its field.
      motion: RawMotion.spring(
        dampingRatio: reveal.dampingRatio,
        stiffness: reveal.stiffness,
      ),
      headerBuilder: (context, details) => TermTapTarget(
        size: rest.tapTargetSize,
        child: RawButton(
          onPressed: details.toggle,
          semanticLabel: words,
          // A title that is more than words says itself.
          excludeSemantics: words != null,
          mouseCursor: termMouseCursor([
            widget.style,
            theme.components.disclosure,
          ]),
          builder: (context, states, _) {
            final own = RawStyleOf([
              widget.style,
              theme.components.disclosure,
            ], states);
            final pressed = states.contains(WidgetState.pressed);
            final ink = own.foregroundColor ?? theme.foreground;
            final open = details.isExpanded;
            // A press: the title in inverse video. The keyboard's focus:
            // the cursor behind it, half a cell past it each side.
            return TermStateSprings(
              pressed: pressed,
              focused: states.contains(WidgetState.focused) && !pressed,
              // The title's line: a line tall, or the app's size.
              // A title longer than the line wraps under itself, the marker
              // on its first line.
              builder: (context, press, focus) => ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: termControlSize(
                    own,
                    Size(0, grid.lineHeight),
                  ).height,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: grid.cols(2),
                      // Closed, it points along the line; open, down at
                      // what it shows.
                      child: ExcludeSemantics(
                        child: Text(
                          open
                              ? context.termGlyphs.expanded
                              : Directionality.of(context) == TextDirection.rtl
                              ? context.termGlyphs.collapsedRtl
                              : context.termGlyphs.collapsed,
                          style: theme.textStyle
                              .merge(rest.textStyle)
                              .copyWith(color: own.sideColor ?? theme.accent),
                        ),
                      ),
                    ),
                    Flexible(
                      child: TermCursorSpan(
                        focus: focus,
                        // A press: the title in inverse video, the block
                        // as wide as the cursor's, half a cell past it each
                        // side.
                        child: CustomPaint(
                          painter: pressed
                              ? _TermPressBlock(ink, grid.cellWidth * .5)
                              : null,
                          child: termLabel(
                            context,
                            widget.title,
                            style: theme.boldStyle
                                .merge(rest.textStyle)
                                .copyWith(
                                  // Under the pointer the title takes the
                                  // accent, as its marker has it.
                                  color: pressed
                                      ? theme.background
                                      : termCursorTextColor(
                                          theme,
                                          own.foregroundColor ??
                                              termHoverTextColor(
                                                theme,
                                                theme.foreground,
                                                states,
                                              ),
                                          focus,
                                        ),
                                ),
                            iconSize: own.iconSize,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        child: Padding(
          padding:
              rest.padding(Directionality.of(context)) ??
              EdgeInsetsDirectional.only(start: grid.cols(2)),
          child: widget.child,
        ),
        builder: (context, child) {
          final t = details.animation.value;
          final v = t >= 0.995 ? 1.0 : t.clamp(0.0, 1.0);
          if (v <= 0.005) return const SizedBox.shrink();
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: v,
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// Several [TermDisclosure]s below each other.
///
/// Give each one a `value`. If [multiple] is false, opening one closes the
/// other.
///
/// ```dart
/// TermAccordion<String>(multiple: false, children: const [TermDisclosure(value: 'env', title: Text('environment'), child: Text('NODE_ENV=production')), TermDisclosure(value: 'logs', title: Text('logs'), child: Text('3 warnings'))])
/// ```
class TermAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const TermAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

  /// The sections.
  final List<Widget> children;

  /// The open sections, if you keep them yourself; null leaves that to the
  /// accordion.
  final Set<T>? expanded;

  /// The sections that begin open, for an accordion without [expanded].
  final Set<T> initiallyExpanded;

  /// Called with the open sections when one is opened or closed.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the only open section can be closed.
  final bool collapsible;

  /// The level of all titles as headings for a screen reader, from 1 to 6.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _TermAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a TermDisclosure it is a section of a TermAccordion: a heading, at
// the accordion's level.
class _TermAccordionScope extends InheritedWidget {
  const _TermAccordionScope({required this.headingLevel, required super.child});

  final int? headingLevel;

  static _TermAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TermAccordionScope>();

  @override
  bool updateShouldNotify(_TermAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A column of a [TermTable].
@immutable
class TermColumn {
  /// A column called [label].
  const TermColumn({required this.label, this.cols, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its width in cells; null shares what is left.
  final int? cols;

  /// Whether it has numbers, which are aligned at the end.
  final bool numeric;
}

Widget _cell(TermGrid grid, int? cols, bool numeric, Widget child) {
  final aligned = Align(
    alignment: numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: child,
  );
  return cols == null
      ? Expanded(child: aligned)
      : SizedBox(width: grid.cols(cols), child: aligned);
}

/// A table that is only read.
///
/// To sort, to select or to page, use a [TermDataTable].
///
/// ```dart
/// TermTable(
///   columns: const [TermColumn(label: 'run', cols: 6), TermColumn(label: 'branch'), TermColumn(label: 'took', cols: 7, numeric: true)],
///   rows: [[Text('#1482'), Text('main'), Text('2m 14s')]],
/// )
/// ```
class TermTable extends StatelessWidget {
  /// A table of [rows].
  const TermTable({
    super.key,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<TermColumn> columns;

  /// The rows, with a widget for each column.
  final List<List<Widget>> rows;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.table]. `sideColor` is the colour of
  /// the line below the headings.
  ///
  /// Doesn't use `backgroundColor`, `padding` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.table], const {});
    final gap = SizedBox(width: grid.cols(2));
    Widget line(List<Widget> cells, {Decoration? decoration}) => Container(
      height: grid.lineHeight,
      decoration: decoration,
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++) ...[
            if (i > 0) gap,
            _cell(grid, columns[i].cols, columns[i].numeric, cells[i]),
          ],
        ],
      ),
    );
    final table = DefaultTextStyle.merge(
      style: TextStyle(color: own.foregroundColor ?? theme.foreground),
      maxLines: 1,
      overflow: TextOverflow.clip,
      softWrap: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            child: line(
              [
                for (final c in columns)
                  Text(
                    c.label,
                    style: theme.boldStyle
                        .merge(own.textStyle)
                        .copyWith(color: theme.dim),
                  ),
              ],
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color:
                        termSideGiven(own)?.color ??
                        own.sideColor ??
                        theme.rule,
                    width: termSideOf(
                      own,
                      theme.rule,
                      termStrokeWidth(theme, grid),
                    ).width,
                  ),
                ),
              ),
            ),
          ),
          for (final r in rows) Semantics(container: true, child: line(r)),
        ],
      ),
    );
    final fixed = columns.every((c) => c.cols != null);
    final Widget body = fixed
        ? LayoutBuilder(
            builder: (context, c) {
              var cols = 0;
              for (final col in columns) {
                cols += col.cols!;
              }
              cols += 2 * (columns.length - 1);
              final width = grid.cols(cols);
              if (!c.maxWidth.isFinite || width <= c.maxWidth) {
                return SizedBox(width: width, child: table);
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: width, child: table),
              );
            },
          )
        : table;
    return termSized(
      own,
      Semantics(
        container: true,
        label: semanticLabel,
        explicitChildNodes: true,
        child: body,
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

/// A table that can be sorted, filtered and paged, and whose rows can be
/// selected.
///
/// You make its [controller] and dispose it.
///
/// ```dart
/// TermDataTable<Map<String, String>>(
///   controller: table,
///   widths: const {'id': 6, 'took': 7},
///   cellBuilder: (context, run, column) => Text(run[column.id] ?? ''),
/// )
/// ```
class TermDataTable<R> extends StatelessWidget {
  /// A table of the rows of [controller].
  const TermDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.widths = const {},
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.style,
  });

  /// The rows and the columns, and how they are sorted, filtered and paged.
  final RawDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// The width of a column in cells, by its id; the others share what is left.
  /// A column is never narrower than its heading.
  final Map<String, int> widths;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row when Enter is pressed on it, or when it is pressed and
  /// [selectable] is false.
  final ValueChanged<R>? onActivate;

  /// Builds what is shown below a row when it is opened; null for a row that
  /// can't be opened.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Its style, over [TermComponentThemes.table]. `backgroundColor` is that of
  /// a selected row, `sideColor` that of the line below the headings.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.table], const {});
    final grid = context.termGrid;
    final rule = RawStyleOf([
      style,
      theme.components.table,
    ], const {}).sideColor;
    // A column given a width keeps room for its heading and, if it sorts,
    // the arrow beside it, as Material's DataTable keeps its arrow's room:
    // sorting it then neither cuts its heading nor moves the columns.
    int? span(RawDataColumn<R> column) {
      final given = widths[column.id];
      if (given == null) return null;
      final heading =
          (grid.widthOf(column.label) / grid.cellWidth - 1e-6).ceil() +
          (column.sortable ? 2 : 0);
      return math.max(given, heading);
    }

    // The cells before a row's own: the cursor's, or an arrow's, which a finger
    // needs more of.
    final before = detailBuilder == null
        ? 2
        : termForFingers(context)
        ? 5
        : 3;
    List<Widget> laid(List<Widget> cells, {Widget? lead}) {
      final cols = controller.columns;
      return [
        SizedBox(width: grid.cols(before), child: lead),
        if (selectable) SizedBox(width: grid.cols(4), child: null),
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) SizedBox(width: grid.cols(2)),
          _cell(grid, span(cols[i]), cols[i].numeric, cells[i]),
        ],
      ];
    }

    // A mark in its cells; under the keyboard's focus, the cursor behind it,
    // half a cell past it each side.
    Widget mark(String m, Color ink, {bool cursor = false}) => TermCursorSpan(
      focus: cursor ? 1 : 0,
      child: Text(
        m,
        style: theme.textStyle.merge(rest.textStyle).copyWith(color: ink),
      ),
    );

    // A cell longer than its column ends in an ellipsis: it says it is cut.
    Widget table({double? width}) => DefaultTextStyle.merge(
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: RawDataTable<R>(
        controller: controller,
        selectable: selectable,
        onActivate: onActivate,
        detailBuilder: detailBuilder,
        viewportWidth: width,
        motion: RawMotion.timed(
          duration: theme.motion.screen,
          curve: Curves.linear,
        ),
        // Drawn from its top down, in from a rule as deep as it is.
        detailRowBuilder: (context, row, detail, animation) => SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            child: CustomPaint(
              painter: _DetailRule(
                box: theme.box,
                grid: grid,
                style: theme.textStyle,
                at: grid.cols(before) / 2,
                color: rule ?? theme.rule,
                stroke: termStrokeWidth(theme, grid),
                textDirection: Directionality.of(context),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: grid.cols(before),
                  end: grid.cellWidth,
                  bottom: grid.lineHeight,
                ),
                child: DefaultTextStyle(
                  style: theme.textStyle
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor),
                  child: detail,
                ),
              ),
            ),
          ),
        ),
        headerBuilder: (context, column, sort, states) {
          final lit = states.contains(WidgetState.pressed);
          final focused = !lit && states.contains(WidgetState.focused);
          Color under(Color rest) =>
              termCursorTextColor(theme, rest, focused ? 1 : 0);
          final arrow = switch (sort) {
            RawSortDirection.ascending => context.termGlyphs.sortAscending,
            RawSortDirection.descending => context.termGlyphs.sortDescending,
            null => null,
          };
          // The arrow after the words, or before them over numbers, so the
          // words still end over theirs, as Material's DataTable sets it.
          final words = arrow == null
              ? column.label
              : column.numeric
              ? '$arrow ${column.label}'
              : '${column.label} $arrow';
          // A heading is one line; what a tap reaches is the floor (a
          // finger's five cells and two lines), the words at its start, or
          // at its end over numbers.
          return TermTapTarget(
            alignment: column.numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            // A press: the heading in inverse video. The keyboard's
            // focus: the cursor behind it, half a cell past it each side.
            child: TermCursorSpan(
              focus: focused ? 1 : 0,
              child: ColoredBox(
                color: lit ? theme.foreground : _clear,
                child: Text(
                  words,
                  style: theme.boldStyle
                      .merge(rest.textStyle)
                      .copyWith(
                        // Under the pointer a heading that sorts takes
                        // the accent.
                        color: lit
                            ? theme.background
                            : under(
                                column.sortable && termHovered(states)
                                    ? theme.accent
                                    : sort != null
                                    ? theme.foreground
                                    : theme.dim,
                              ),
                        decoration: column.sortable && !lit
                            ? TextDecoration.underline
                            : null,
                        decorationColor: under(theme.rule),
                      ),
                ),
              ),
            ),
          );
        },
        headerRowBuilder: (context, cells) {
          final row = laid(cells);
          final height = termForFingers(context)
              ? grid.lines(2)
              : grid.lineHeight;
          if (selectable) {
            final page = controller.pageSelection;
            // The page's box reaches over the cursor's column before it, so
            // a finger has six cells of it.
            row[0] = const SizedBox.shrink();
            row[1] = SizedBox(
              width: grid.cols(before + 4),
              height: height,
              child: RawButton(
                onPressed: controller.togglePage,
                checked: page == RawDataTableSelection.all,
                semanticLabel: TermLocalizations.of(context).selectPageLabel,
                excludeSemantics: true,
                mouseCursor: termMouseCursor([
                  style,
                  TermTheme.of(context).components.table,
                ]),
                // Held, the box is in inverse video, as a button's cells
                // are; under the pointer its brackets take the accent.
                builder: (context, states, _) {
                  final held = states.contains(WidgetState.pressed);
                  final keys = !held && states.contains(WidgetState.focused);
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: grid.cols(before),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ColoredBox(
                        color: held ? theme.foreground : _clear,
                        child: mark(
                          switch (page) {
                            RawDataTableSelection.all =>
                              '[${context.termGlyphs.checkbox}]',
                            RawDataTableSelection.some =>
                              '[${context.termGlyphs.checkboxMixed}]',
                            RawDataTableSelection.none => '[ ]',
                          },
                          held
                              ? theme.background
                              : termCursorTextColor(
                                  theme,
                                  termHoverTextColor(theme, theme.dim, states),
                                  keys ? 1 : 0,
                                ),
                          cursor: keys,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }
          return Container(
            height: height,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: termSideGiven(rest)?.color ?? rule ?? theme.rule,
                  width: termSideOf(
                    rest,
                    theme.rule,
                    termStrokeWidth(theme, grid),
                  ).width,
                ),
              ),
            ),
            child: Row(children: row),
          );
        },
        cellBuilder: (context, row, column) =>
            cellBuilder(context, row, column),
        rowBuilder: (context, row, cells) {
          final own = RawStyleOf([style, theme.components.table], row.states);
          final pressed = row.states.contains(WidgetState.pressed);
          // The keyboard's focus: the cursor, the row in the accent, its
          // words in the ink they take on it and a `>` cut out of its
          // cursor column; a selected row's shade, and a press, stay apart
          // from it.
          final focused = !pressed && row.states.contains(WidgetState.focused);
          final ground = focused
              ? theme.accent
              : row.selected || pressed
              ? own.backgroundColor ?? termRowShade(theme)
              : _clear;
          final out = laid(
            cells,
            lead: switch (row.toggleExpanded) {
              final toggle? => _RowArrow(
                isOpen: row.isExpanded,
                onTap: toggle,
                color: focused ? theme.onAccent : null,
              ),
              null when !focused => null,
              null when before == 2 => mark('>', theme.onAccent),
              null => Center(child: mark('>', theme.onAccent)),
            },
          );
          if (selectable) {
            // Held, the row's box is in inverse video, as a button's cells
            // are; under the pointer its brackets take the accent.
            out[1] = SizedBox(
              width: grid.cols(4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ColoredBox(
                  color: pressed ? theme.foreground : _clear,
                  child: mark(
                    row.selected ? '[${context.termGlyphs.checkbox}]' : '[ ]',
                    pressed
                        ? theme.background
                        : focused
                        ? theme.onAccent
                        : row.selected
                        ? theme.accent
                        : termHoverTextColor(theme, theme.dim, row.states),
                  ),
                ),
              ),
            );
          }
          return ColoredBox(
            color: ground,
            child: SizedBox(
              height: termForFingers(context) ? grid.lines(2) : grid.lineHeight,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: focused
                      ? theme.onAccent
                      : own.foregroundColor ?? theme.foreground,
                ),
                child: Row(children: out),
              ),
            ),
          );
        },
      ),
    );
    // Where the columns given widths, each other column's heading and the
    // gaps don't fit (larger text on a phone), it scrolls sideways rather
    // than squeeze a column to nothing, as [TermTable] does, each column
    // then as wide as its widest words, as Material's DataTable is.
    return termSized(
      rest,
      termPadded(
        rest,
        Directionality.of(context),
        LayoutBuilder(
          builder: (context, box) {
            final cols = controller.columns;
            var cells = before + (selectable ? 4 : 0) + 2 * (cols.length - 1);
            for (final c in cols) {
              // A column without a width: its heading and a sort mark.
              cells += span(c) ?? grid.colsIn(grid.widthOf(c.label)) + 2;
            }
            final width = grid.cols(cells);
            if (!box.hasBoundedWidth || width <= box.maxWidth) {
              return table();
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: width),
                child: IntrinsicWidth(child: table(width: box.maxWidth)),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', controller.rows.length))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The arrow at a row's start, which turns down as the row opens. The row itself
// says whether it is open, and opens by the arrow keys.
class _RowArrow extends StatefulWidget {
  const _RowArrow({
    required this.isOpen,
    required this.onTap,
    required this.color,
  });

  final bool isOpen;
  final VoidCallback onTap;
  final Color? color;

  @override
  State<_RowArrow> createState() => _RowArrowState();
}

class _RowArrowState extends State<_RowArrow> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final glyphs = theme.glyphs;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Center(
            child: Text(
              widget.isOpen
                  ? glyphs.expanded
                  : Directionality.of(context) == TextDirection.rtl
                  ? glyphs.collapsedRtl
                  : glyphs.collapsed,
              style: theme.textStyle.copyWith(
                color: widget.color ?? (_over ? theme.accent : theme.dim),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The rule down what is inside a row, under the row's arrow; it ends half a line
// short, before the next row.
class _DetailRule extends CustomPainter {
  const _DetailRule({
    required this.box,
    required this.grid,
    required this.style,
    required this.at,
    required this.color,
    required this.stroke,
    required this.textDirection,
  });

  final TermBoxSet box;
  final TermGrid grid;
  final TextStyle style;
  final double at;
  final Color color;
  final double stroke;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final x = textDirection == TextDirection.rtl ? size.width - at : at;
    canvas
      ..save()
      ..translate(x - grid.cellWidth / 2, 0);
    TermRulePainter(
      box: box,
      grid: grid,
      glyphStyle: style,
      color: color,
      stroke: stroke,
      axis: Axis.vertical,
    ).paint(
      canvas,
      Size(grid.cellWidth, math.max(0, size.height - grid.lineHeight)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DetailRule old) =>
      old.box != box ||
      old.grid != grid ||
      old.style != style ||
      old.at != at ||
      old.color != color ||
      old.stroke != stroke ||
      old.textDirection != textDirection;
}

/// The background of a selected row.
Color termRowShade(TermThemeData theme) => Color(
  // On whole 8-bit channels, as the screen draws it, so the words measured
  // on it read on the shade the screen shows.
  Color.alphaBlend(
    theme.rule.withValues(alpha: 0.35),
    theme.background,
  ).toARGB32(),
);

/// A line across the page, with or without a label.
///
/// ```dart
/// const TermDivider(label: Text('older'))
/// ```
class TermDivider extends StatelessWidget {
  /// A line across the page.
  const TermDivider({super.key, this.label, this.style})
    : axis = Axis.horizontal;

  /// A vertical line, for between two columns.
  const TermDivider.vertical({super.key, this.style})
    : axis = Axis.vertical,
      label = null;

  /// Its direction.
  final Axis axis;

  /// The text at its start.
  final Widget? label;

  /// Its style, over [TermComponentThemes.divider]. `sideColor` is the colour
  /// of the line.
  ///
  /// Doesn't use `backgroundColor`, `borderRadius`, `corners`, `padding`,
  /// `alignment` and `mouseCursor`. Also uses `iconSize`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.divider], const {});
    final line = termSideOf(own, theme.rule, termStrokeWidth(theme, grid));
    final rule = _Rule(
      color: termSideGiven(own)?.color ?? own.sideColor ?? theme.rule,
      stroke: line.width,
      axis: axis,
    );
    // Its room across the line: a cell (a line's height), or the app's size.
    final room = termControlSize(own, Size(grid.cellWidth, grid.lineHeight));
    if (axis == Axis.vertical) {
      return ExcludeSemantics(
        child: SizedBox(width: room.width, child: rule),
      );
    }
    return SizedBox(
      height: room.height,
      child: label == null
          ? ExcludeSemantics(child: rule)
          : Row(
              children: [
                termLabel(
                  context,
                  label!,
                  style: theme.textStyle
                      .merge(own.textStyle)
                      .copyWith(color: own.foregroundColor ?? theme.dim),
                  iconSize: own.iconSize,
                ),
                SizedBox(width: grid.cellWidth),
                Expanded(child: ExcludeSemantics(child: rule)),
              ],
            ),
    );
  }
}

/// A scroll view with its own scroll bar.
///
/// Give [child] the same [controller].
///
/// ```dart
/// TermScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: lines),
/// )
/// ```
class TermScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const TermScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.visibility = RawScrollbarVisibility.auto,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Whether it scrolls down or sideways.
  final Axis axis;

  /// When the scroll bar is shown.
  final RawScrollbarVisibility visibility;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.scrollbar]. `backgroundColor` is that
  /// of the thumb, `sideColor` that of the line behind it.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `alignment`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.scrollbar], const {});
    final grid = context.termGrid;
    final vertical = axis == Axis.vertical;
    final across = vertical ? grid.cellWidth : grid.lineHeight / 2;
    // The keyboard's focus: the cursor on the bar, its cells in the accent
    // with the rule cut out of them, as on a split view's divider, and the
    // thumb a heavy rule cut out the same way, so a thumb as long as the
    // track still leaves the cursor. It stands there whether or not the bar
    // shows.
    final cursor = ColoredBox(
      color: theme.accent,
      child: _Rule(
        color: theme.onAccent,
        stroke: termStrokeWidth(theme, grid),
        axis: vertical ? Axis.vertical : Axis.horizontal,
      ),
    );
    return termSized(
      rest,
      RawScrollArea(
        controller: controller,
        axis: axis,
        visibility: visibility,
        semanticLabel: semanticLabel,
        timeToFade: const Duration(milliseconds: 900),
        thickness: across,
        minThumbLength: grid.lineHeight,
        frameBuilder: (context, states, area) {
          final keys = states.contains(WidgetState.focused);
          // With nothing to scroll the area has no bar: the cursor stands
          // where the bar would.
          final bar =
              controller.positions.length == 1 &&
              controller.position.hasContentDimensions &&
              controller.position.maxScrollExtent > 0;
          return _ScrollAreaKeys(
            on: keys,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                area,
                if (keys && !bar)
                  PositionedDirectional(
                    top: vertical ? 0 : null,
                    start: vertical ? null : 0,
                    end: 0,
                    bottom: 0,
                    width: vertical ? across : null,
                    height: vertical ? null : across,
                    child: IgnorePointer(child: cursor),
                  ),
              ],
            ),
          );
        },
        thumbBuilder: (context, thumb) {
          if (_ScrollAreaKeys.of(context)) {
            return FractionallySizedBox(
              widthFactor: vertical ? 0.5 : null,
              heightFactor: vertical ? null : 0.5,
              child: ColoredBox(color: theme.onAccent),
            );
          }
          if (!thumb.visible) return const SizedBox.shrink();
          final own = RawStyleOf([
            style,
            theme.components.scrollbar,
          ], thumb.states);
          final held = thumb.states.contains(WidgetState.pressed);
          return ColoredBox(
            color: held ? theme.accent : own.backgroundColor ?? theme.dim,
          );
        },
        trackBuilder: (context, thumb) {
          if (_ScrollAreaKeys.of(context)) return cursor;
          if (!thumb.visible) return const SizedBox.shrink();
          final own = RawStyleOf([
            style,
            theme.components.scrollbar,
          ], thumb.states);
          return _Rule(
            color: own.sideColor ?? theme.rule,
            stroke: termStrokeWidth(theme, grid),
            axis: vertical ? Axis.vertical : Axis.horizontal,
          );
        },
        child: child,
      ),
    );
  }
}

// Whether the keyboard is on the scroll area above: its bar's builders draw
// the cursor by it.
class _ScrollAreaKeys extends InheritedWidget {
  const _ScrollAreaKeys({required this.on, required super.child});

  final bool on;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ScrollAreaKeys>()?.on ??
      false;

  @override
  bool updateShouldNotify(_ScrollAreaKeys old) => old.on != on;
}

/// Makes a vertical scroll view stop on whole lines, so that none is cut.
///
/// ```dart
/// TermWholeLines(child: ListView(children: lines))
/// ```
class TermWholeLines extends StatelessWidget {
  /// Whole lines of [child].
  const TermWholeLines({super.key, required this.child});

  /// The scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final view = termSnapLines(context, child);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.maxHeight.isFinite) return view;
        // As tall as the view wants, up to whole lines of the room; as wide
        // as it was offered. Any height left over stays empty under it.
        return Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.minWidth,
              maxWidth: constraints.maxWidth,
              maxHeight: grid.lines(grid.linesIn(constraints.maxHeight)),
            ),
            child: view,
          ),
        );
      },
    );
  }
}

/// Two panes with a line between them that can be dragged.
///
/// ```dart
/// TermSplitView(first: files, second: preview, initialFraction: 0.3)
/// ```
class TermSplitView extends StatelessWidget {
  /// [first] and [second] beside each other.
  const TermSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.style,
  });

  /// What is at the start, or at the top.
  final Widget first;

  /// What is at the end, or at the bottom.
  final Widget second;

  /// Whether they are side by side or below each other.
  final Axis axis;

  /// The share of [first], if you keep it yourself; null leaves that to the
  /// view.
  final double? fraction;

  /// The share of [first] that it begins with, for a view without [fraction].
  final double initialFraction;

  /// Called with the new share of [first].
  final ValueChanged<double>? onChanged;

  /// The least size of [first], in logical pixels.
  final double minFirst;

  /// The least size of [second], in logical pixels.
  final double minSecond;

  /// The name of the line for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.splitView]. `sideColor` is the colour
  /// of the line, `backgroundColor` its colour while it is dragged.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.splitView], const {});
    final grid = context.termGrid;
    final across = axis == Axis.horizontal ? grid.cellWidth : grid.lineHeight;
    return termSized(
      rest,
      RawSplitView(
        first: first,
        second: second,
        axis: axis,
        fraction: fraction,
        initialFraction: initialFraction,
        onChanged: onChanged,
        minFirst: minFirst,
        minSecond: minSecond,
        semanticLabel: semanticLabel,
        dividerThickness: across,
        hitExtent: math.max(across, 24),
        dividerBuilder: (context, states, axis) {
          final own = RawStyleOf([style, theme.components.splitView], states);
          final held = states.contains(WidgetState.pressed);
          // The keyboard's focus: the cursor, the divider's cells in the
          // accent with its rule cut out of them; a drag doubles the rule.
          final focused = !held && states.contains(WidgetState.focused);
          final stroke = termStrokeWidth(theme, grid);
          // ui_core's split view shows the resize cursor over the divider and
          // holds it for the whole drag; a style's own shows at rest.
          final cursor = own.mouseCursor;
          final rule = ColoredBox(
            color: focused ? own.backgroundColor ?? theme.accent : _clear,
            child: _Rule(
              color: focused
                  ? theme.onAccent
                  : held
                  ? own.backgroundColor ?? theme.accent
                  : own.sideColor ?? theme.rule,
              stroke: held ? stroke * 2 : stroke,
              axis: axis == Axis.horizontal ? Axis.vertical : Axis.horizontal,
            ),
          );
          return cursor == null
              ? rule
              : MouseRegion(cursor: cursor, child: rule);
        },
      ),
    );
  }
}

/// A list whose rows can be dragged into another order.
///
/// ```dart
/// TermReorderableList<String>(
///   items: steps,
///   labelOf: (s) => s,
///   onReorder: (from, to) => setState(() => steps.insert(to, steps.removeAt(from))),
/// )
/// ```
class TermReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const TermReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.shrinkWrap = false,
    this.style,
  });

  /// The items.
  final List<T> items;

  /// Called when the item at `from` was moved to `to`; both are counted before
  /// the move.
  final void Function(int from, int to) onReorder;

  /// The text of an item, and its name for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the row of an item, after its handle; null shows its text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What tells one item from the others; null takes the item itself.
  final Object Function(T item)? keyOf;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  /// Its style, over [TermComponentThemes.listTile]. `backgroundColor` and
  /// `sideColor` are those of the row that is dragged.
  ///
  /// Doesn't use `padding` and `alignment`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.listTile], const {});
    return RawReorderableList<T>(
      // A grab over the handles, grabbing for the whole drag (ui_core's), or
      // the app's cursor at each state.
      mouseCursor: termStateCursor(
        [style, TermTheme.of(context).components.listTile],
        standard: const WidgetStateMouseCursor.fromMap(
          <WidgetStatesConstraint, MouseCursor>{
            WidgetState.dragged: SystemMouseCursors.grabbing,
            WidgetState.any: SystemMouseCursors.grab,
          },
        ),
      ),
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      shrinkWrap: shrinkWrap,
      // Each row at least a line (two under a finger), or the app's size;
      // taller words (a subtitle, large text) grow it.
      itemBuilder: (context, item, reorder) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: termControlSize(
            own,
            Size(0, termForFingers(context) ? grid.lines(2) : grid.lineHeight),
          ).height,
        ),
        child: Row(
          // The grip stands on the row's first line; a finger's row is two
          // lines high, and it stands in their middle.
          crossAxisAlignment: termForFingers(context)
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            // The keyboard's focus: the cursor over the grip; under the
            // pointer the grip takes the accent.
            reorder.buildHandle((context, states, _) {
              final focused = states.contains(WidgetState.focused);
              return SizedBox(
                width: grid.cols(3),
                child: Center(
                  child: TermCursorSpan(
                    focus: focused ? 1 : 0,
                    child: Text(
                      '≡',
                      // The row says its name.
                      semanticsLabel: '',
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: termCursorTextColor(
                              theme,
                              termHoverTextColor(theme, theme.dim, states),
                              focused ? 1 : 0,
                            ),
                          ),
                    ),
                  ),
                ),
              );
            }),
            Expanded(
              child:
                  itemBuilder?.call(context, item) ??
                  Text(
                    labelOf(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle
                        .merge(own.textStyle)
                        .copyWith(
                          color: own.foregroundColor ?? theme.foreground,
                        ),
                  ),
            ),
          ],
        ),
      ),
      // The lifted row: in the app's outline and line, where it gives them.
      proxyDecorator: (child, index, animation) => DecoratedBox(
        decoration: termOutlined(own)
            ? ShapeDecoration(
                color: own.backgroundColor ?? theme.surface,
                shape: (termOutlineOf(own) ?? const RoundedRectangleBorder())
                    .copyWith(
                      side:
                          termSideGiven(own) ??
                          BorderSide(
                            color: own.sideColor ?? theme.accent,
                            width: termStrokeWidth(theme, grid),
                          ),
                    ),
              )
            : BoxDecoration(
                color: own.backgroundColor ?? theme.surface,
                border: Border.all(
                  color: own.sideColor ?? theme.accent,
                  width: termStrokeWidth(theme, grid),
                ),
              ),
        child: child,
      ),
    );
  }
}

/// Loads a list again when it is pulled down from its top.
///
/// ```dart
/// TermPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
class TermPullToRefresh extends StatelessWidget {
  /// Lets [child] be pulled down.
  const TermPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Loads the list; the line above it is shown until it is done.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// Its style, over [TermComponentThemes.spinner].
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.spinner], const {});
    final grid = context.termGrid;
    final ink =
        RawStyleOf([
          style,
          theme.components.spinner,
        ], const {}).foregroundColor ??
        theme.accent;
    return termSized(
      rest,
      RawRefreshIndicator(
        onRefresh: onRefresh,
        triggerDistance: grid.lines(3),
        restExtent: grid.lines(2),
        child: child,
        indicatorBuilder: (context, details) {
          final say = TermLocalizations.of(context);
          final words = switch (details.mode) {
            RawRefreshIndicatorMode.inactive => null,
            RawRefreshIndicatorMode.drag => (
              context.termGlyphs.down,
              say.pullToRefreshLabel,
              theme.dim,
            ),
            RawRefreshIndicatorMode.armed => (
              context.termGlyphs.up,
              say.releaseToRefreshLabel,
              ink,
            ),
            RawRefreshIndicatorMode.refresh => (null, say.refreshingLabel, ink),
            RawRefreshIndicatorMode.done => (
              context.termGlyphs.check,
              say.refreshedLabel,
              theme.success,
            ),
          };
          if (words == null) return const SizedBox.shrink();
          return SizedBox(
            height: details.extent,
            child: ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: grid.lines(2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (words.$1 == null)
                        TermSpinner(color: ink)
                      else
                        Text(
                          words.$1!,
                          style: theme.textStyle
                              .merge(rest.textStyle)
                              .copyWith(color: words.$3),
                        ),
                      SizedBox(width: grid.cellWidth),
                      Text(
                        words.$2,
                        style: theme.textStyle
                            .merge(rest.textStyle)
                            .copyWith(color: words.$3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A tree, such as of folders and files.
///
/// You make its [controller] and dispose it.
///
/// ```dart
/// TermTree<String>(controller: tree, labelOf: (path) => path.split('/').last)
/// ```
class TermTree<T extends Object> extends StatelessWidget {
  /// A tree of the entries of [controller].
  const TermTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.labelBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The entries, and which are open and selected.
  final RawTreeController<T> controller;

  /// The name of an entry.
  final String Function(T node) labelOf;

  /// Builds what is shown for an entry in place of its name, such as an icon
  /// with a text. A screen reader still reads the name.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  labelBuilder;

  /// Called with an entry without children when it is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.tree]. `backgroundColor` is that of
  /// the row with the focus, `sideColor` that of the lines of the tree.
  ///
  /// Doesn't use `side`, `shape`, `borderRadius`, `corners` and `padding`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final rest = RawStyleOf([style, theme.components.tree], const {});
    final grid = context.termGrid;
    return termSized(
      rest,
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final byNode = {for (final r in controller.rows) r.node: r};
          final rtl = Directionality.of(context) == TextDirection.rtl;
          bool last(RawTreeRow<T> r) => r.position == r.siblingCount - 1;
          // Each indent's mark, start to end: the row's own branch at the end,
          // a line on for each ancestor with a sibling still to come.
          List<_Guide> guides(RawTreeRow<T> row) {
            if (row.depth == 0) return const [];
            final out = <_Guide>[last(row) ? _Guide.lastBranch : _Guide.branch];
            var up = row.parent == null ? null : byNode[row.parent];
            while (up != null && up.depth > 0) {
              out.add(last(up) ? _Guide.none : _Guide.line);
              up = up.parent == null ? null : byNode[up.parent];
            }
            return out.reversed.toList();
          }

          return RawTree<T>(
            controller: controller,
            labelOf: labelOf,
            onActivate: onActivate,
            semanticLabel: semanticLabel,
            rowBuilder: (context, item) {
              final own = RawStyleOf([
                style,
                theme.components.tree,
              ], item.states);
              final lit = item.states.contains(WidgetState.pressed);
              final focused = !lit && item.states.contains(WidgetState.focused);
              final ink = own.foregroundColor ?? theme.foreground;
              // Under the pointer a row's name takes the accent; the chosen
              // row's is bold in it.
              final name = item.selected
                  ? theme.accent
                  : own.foregroundColor ??
                        termHoverTextColor(
                          theme,
                          theme.foreground,
                          item.states,
                        );
              // The keyboard's focus: the cursor over the row from its
              // disclosure to its end, as a list's row has it, the name cut out
              // of it; the guides stay clear of it, so a branch's line runs on
              // unbroken past the row the keys are on. A press: the name alone
              // in inverse video. A row at any depth is a top row's height;
              // only where it starts moves.
              return termCursorOver(
                [style, theme.components.tree],
                item.states,
                SizedBox(
                  height: termForFingers(context)
                      ? grid.lines(2)
                      : grid.lineHeight,
                  child: Row(
                    children: [
                      SizedBox(
                        width: grid.cols(2 * item.row.depth),
                        height: double.infinity,
                        child: CustomPaint(
                          painter: _TreeGuides(
                            marks: guides(item.row),
                            cell: grid.cellWidth,
                            color: own.sideColor ?? theme.rule,
                            stroke: termStrokeWidth(theme, grid),
                            rtl: rtl,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: focused ? theme.accent : _clear,
                          child: Row(
                            children: [
                              SizedBox(
                                width: grid.cols(2),
                                child: item.hasChildren
                                    ? GestureDetector(
                                        onTap: item.toggle,
                                        child: Text(
                                          item.expanded
                                              ? context.termGlyphs.expanded
                                              : rtl
                                              ? context.termGlyphs.collapsedRtl
                                              : context.termGlyphs.collapsed,
                                          style: theme.textStyle
                                              .merge(rest.textStyle)
                                              .copyWith(
                                                color: focused
                                                    ? theme.onAccent
                                                    : theme.dim,
                                              ),
                                        ),
                                      )
                                    : null,
                              ),
                              Flexible(
                                child: ColoredBox(
                                  color: lit
                                      ? own.backgroundColor ?? ink
                                      : _clear,
                                  // Signs and marks in the name are in
                                  // the cursor's one ink with it.
                                  child: TermTheme(
                                    data: termUnderCursor(
                                      theme,
                                      focused ? 1 : 0,
                                      block: theme.accent,
                                      fills: true,
                                    ),
                                    child: Builder(
                                      builder: (context) => termLabel(
                                        context,
                                        labelBuilder?.call(
                                              context,
                                              item.row.node,
                                              item.states,
                                            ) ??
                                            Text(labelOf(item.row.node)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            (item.selected
                                                    ? theme.boldStyle.merge(
                                                        rest.textStyle,
                                                      )
                                                    : theme.textStyle.merge(
                                                        rest.textStyle,
                                                      ))
                                                .copyWith(
                                                  color: lit
                                                      ? theme.background
                                                      : focused
                                                      ? theme.onAccent
                                                      : name,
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
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// The lines before a row of a tree.
enum _Guide {
  /// None.
  none,

  /// A line that goes on, `│`.
  line,

  /// A branch, `├─`.
  branch,

  /// The last branch, `└─`.
  lastBranch,
}

/// Paints the lines before a row of a tree.
class _TreeGuides extends CustomPainter {
  _TreeGuides({
    required this.marks,
    required this.cell,
    required this.color,
    required this.stroke,
    required this.rtl,
  });

  final List<_Guide> marks;
  final double cell;
  final Color color;
  final double stroke;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final middle = size.height / 2;
    double x(double fromStart) => rtl ? size.width - fromStart : fromStart;
    for (final (i, mark) in marks.indexed) {
      if (mark == _Guide.none) continue;
      final down = x(cell * 2 * i + cell / 2);
      final bottom = mark == _Guide.lastBranch
          ? middle + stroke / 2
          : size.height;
      canvas.drawRect(
        Rect.fromLTRB(down - stroke / 2, 0, down + stroke / 2, bottom),
        paint,
      );
      if (mark == _Guide.line) continue;
      final end = x(cell * 2 * (i + 1));
      canvas.drawRect(
        Rect.fromLTRB(
          math.min(down, end),
          middle - stroke / 2,
          math.max(down, end),
          middle + stroke / 2,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TreeGuides old) =>
      !listEquals(old.marks, marks) ||
      old.cell != cell ||
      old.color != color ||
      old.stroke != stroke ||
      old.rtl != rtl;
}

/// An entry of a [TermTimeline].
@immutable
class TermTimelineEntry {
  /// An entry that says [title].
  const TermTimelineEntry({
    required this.title,
    this.time,
    this.detail,
    this.tone = TermTone.neutral,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// When it was, as text.
  final String? time;

  /// The text below the title.
  final String? detail;

  /// What it means, which sets its mark and its colour.
  final TermTone tone;

  /// A mark of your own, one cell wide, such as a `TermWorkMark`; null shows
  /// the one of [tone].
  final Widget? mark;
}

/// What happened, in order.
///
/// ```dart
/// TermTimeline(entries: const [
///   TermTimelineEntry(time: '14:02', title: Text('build passed'), tone: TermTone.success),
///   TermTimelineEntry(time: '14:05', title: Text('deploy started')),
/// ])
/// ```
class TermTimeline extends StatelessWidget {
  /// The [entries] below each other.
  const TermTimeline({super.key, required this.entries, this.style});

  /// The entries.
  final List<TermTimelineEntry> entries;

  /// Its style, over [TermComponentThemes.timeline]. `sideColor` is the colour
  /// of the line between the marks.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.timeline], const {});
    var timeCols = 0;
    for (final e in entries) {
      timeCols = math.max(timeCols, e.time?.characters.length ?? 0);
    }
    return termSized(
      own,
      termPadded(
        own,
        Directionality.of(context),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, e) in entries.indexed)
              _entrySemantics(
                e,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (timeCols > 0)
                        SizedBox(
                          width: grid.cols(timeCols + 1),
                          child: Text(
                            e.time ?? '',
                            style: theme.dimStyle.merge(own.textStyle),
                          ),
                        ),
                      SizedBox(
                        width: grid.cols(2),
                        child: Column(
                          // The mark stands in the cell its line runs in.
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: grid.lineHeight,
                              child:
                                  e.mark ??
                                  Text(
                                    e.tone.glyphOf(context.termGlyphs),
                                    style: theme.boldStyle
                                        .merge(own.textStyle)
                                        .copyWith(
                                          color: e.tone == TermTone.neutral
                                              ? theme.foreground
                                              : e.tone.colorIn(theme),
                                        ),
                                  ),
                            ),
                            if (i < entries.length - 1)
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: SizedBox(
                                    width: grid.cellWidth,
                                    child: _Rule(
                                      color: own.sideColor ?? theme.rule,
                                      stroke: termStrokeWidth(theme, grid),
                                      axis: Axis.vertical,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: i < entries.length - 1
                                ? grid.lineHeight
                                : 0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              termLabel(
                                context,
                                e.title,
                                style: theme.textStyle
                                    .merge(own.textStyle)
                                    .copyWith(
                                      color:
                                          own.foregroundColor ??
                                          theme.foreground,
                                    ),
                              ),
                              if (e.detail != null)
                                Text(
                                  e.detail!,
                                  style: theme.dimStyle.merge(own.textStyle),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// One node an entry: its words, or with a mark the mark's among its words.
Widget _entrySemantics(TermTimelineEntry e, {required Widget child}) =>
    e.mark != null
    ? MergeSemantics(child: child)
    : Semantics(
        container: true,
        label: [?e.time, ?termTextOf(e.title), ?e.detail].join(', '),
        excludeSemantics: true,
        child: child,
      );

const _avatarSlots = [
  TermAnsi.red,
  TermAnsi.green,
  TermAnsi.yellow,
  TermAnsi.blue,
  TermAnsi.magenta,
  TermAnsi.cyan,
];

String _initials(String name, Locale? locale) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return [
    for (final w in words.take(2)) upperCaseFor(w.characters.first, locale),
  ].join();
}

/// A person's initials on a coloured background, which comes from the name.
///
/// ```dart
/// TermAvatar(name: 'Ada Lovelace')
/// ```
class TermAvatar extends StatelessWidget {
  /// The avatar of [name].
  const TermAvatar({super.key, required this.name, this.lines = 1, this.style})
    : assert(lines >= 1, 'An avatar is a line or more.');

  /// The person's name.
  final String name;

  /// Its height, in lines of the grid.
  final int lines;

  /// Its style, over [TermComponentThemes.avatar].
  ///
  /// Doesn't use `sideColor`, `padding`, `alignment` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.avatar], const {});
    var hash = 0;
    for (final c in name.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    final ground =
        own.backgroundColor ??
        _avatarSlots[hash % _avatarSlots.length].of(theme.palette);
    final words =
        own.foregroundColor ??
        (RawPalette.contrastRatio(theme.background, ground) >=
                RawPalette.contrastRatio(theme.foreground, ground)
            ? theme.background
            : theme.foreground);
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: termBackground(
        own,
        ground,
        SizedBox(
          width: termControlSize(
            own,
            Size(grid.cols(4), grid.lines(lines)),
          ).width,
          height: termControlSize(
            own,
            Size(grid.cols(4), grid.lines(lines)),
          ).height,
          child: Center(
            child: Text(
              _initials(name, Localizations.maybeLocaleOf(context)),
              style: theme.boldStyle
                  .merge(own.textStyle)
                  .copyWith(color: words),
            ),
          ),
        ),
      ),
    );
  }
}

/// Several avatars side by side, with a number for the rest.
///
/// ```dart
/// TermAvatarGroup(names: const ['Ada Lovelace', 'Alan Turing', 'Grace Hopper'])
/// ```
class TermAvatarGroup extends StatelessWidget {
  /// The avatars of [names].
  const TermAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.semanticLabel,
    this.style,
  });

  /// The names.
  final List<String> names;

  /// The most avatars that are shown.
  final int max;

  /// The name for a screen reader; null reads the names.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.avatar]. It is that of each avatar.
  ///
  /// Doesn't use `sideColor`, `padding`, `alignment` and `mouseCursor`.
  final TermStyle? style;

  // Its width with [n] avatars shown: each four cells (or the app's size)
  // and one between, the count of the rest after.
  double _across(BuildContext context, int n) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.avatar], const {});
    final each = termControlSize(
      own,
      Size(grid.cols(4), grid.lineHeight),
    ).width;
    final rest = names.length - n;
    return each * n +
        grid.cols(n - 1) +
        (rest > 0
            ? grid.cellWidth +
                  grid.widthOf(
                    '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                  )
            : 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.avatar], const {});
    // At most [max], and no more than the width holds (larger text on a
    // phone).
    return Semantics(
      label:
          semanticLabel ??
          TermLocalizations.of(context).avatarGroupLabel(names),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          var n = math.min(max, names.length);
          while (n > 1 &&
              box.hasBoundedWidth &&
              _across(context, n) > box.maxWidth) {
            n--;
          }
          final rest = names.length - n;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, name) in names.take(n).indexed) ...[
                if (i > 0) SizedBox(width: grid.cellWidth),
                TermAvatar(name: name, style: style),
              ],
              if (rest > 0) ...[
                SizedBox(width: grid.cellWidth),
                // Isolated, so a right-to-left line keeps it `+3`.
                Text(
                  '\u2068+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}\u2069',
                  style: theme.dimStyle.merge(own.textStyle),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// The width of [group].
double termAvatarGroupWidth(BuildContext context, TermAvatarGroup group) =>
    group.names.isEmpty
    ? 0
    : group._across(context, math.min(group.max, group.names.length));

/// A picture in a frame.
///
/// ```dart
/// TermMedia(image: NetworkImage(url), alt: 'the deploy graph', lines: 10)
/// ```
class TermMedia extends StatelessWidget {
  /// A picture of [image].
  const TermMedia({
    super.key,
    this.image,
    required this.alt,
    this.caption,
    this.lines = 8,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null shows [alt].
  final ImageProvider? image;

  /// What it shows: for a screen reader, and as text until it is loaded.
  final String alt;

  /// The text in the top of the frame.
  final String? caption;

  /// Its height in lines of the grid, with the frame.
  final int lines;

  /// How it fills the frame.
  final BoxFit fit;

  /// Its style, over [TermComponentThemes.media]. `backgroundColor` is shown
  /// until the picture is loaded, `sideColor` is the colour of the frame.
  ///
  /// Doesn't use `side`, `shape`, `borderRadius`, `corners` and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.media], const {});
    final cw = grid.cellWidth;
    final ground = own.backgroundColor ?? termRowShade(theme);
    final shade = ColoredBox(
      color: ground,
      child: Center(
        child: Padding(
          padding:
              own.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(horizontal: cw),
          child: Text(
            alt,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            // The dim words, the theme's for a shade.
            style: theme.textStyle
                .merge(own.textStyle)
                .copyWith(color: own.foregroundColor ?? theme.dimOnShade),
          ),
        ),
      ),
    );
    final picture = image != null
        ? Image(
            image: image!,
            fit: fit,
            excludeFromSemantics: true,
            frameBuilder: (context, child, frame, sync) =>
                frame == null && !sync ? shade : child,
            errorBuilder: (context, error, stack) => shade,
          )
        : shade;
    final wordsAt = cw * 2;
    return termSized(
      own,
      Semantics(
        image: true,
        label: alt,
        excludeSemantics: true,
        child: LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth.isFinite
                ? grid.cols(grid.colsIn(c.maxWidth))
                : grid.cols(40);
            return SizedBox(
              width: width,
              height: grid.lines(lines),
              child: CustomPaint(
                foregroundPainter: TermFramePainter(
                  box: theme.box,
                  glyphStyle: theme.textStyle,
                  grid: grid,
                  color: own.sideColor ?? theme.rule,
                  stroke: termStrokeWidth(theme, grid),
                  textDirection: Directionality.of(context),
                  topGaps: [
                    if (caption != null)
                      (
                        start: wordsAt - cw / 2,
                        end: wordsAt + grid.widthOf(caption!) + cw / 2,
                      ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      left: cw / 2,
                      right: cw / 2,
                      top: grid.lineHeight / 2,
                      bottom: grid.lineHeight / 2,
                      child: ClipRect(child: picture),
                    ),
                    if (caption != null)
                      PositionedDirectional(
                        top: 0,
                        start: wordsAt,
                        child: ColoredBox(
                          color: theme.background,
                          child: Text(
                            caption!,
                            style: theme.dimStyle.merge(own.textStyle),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A list of names with their values, such as the details of an account.
///
/// ```dart
/// TermDescriptionList(items: const [('branch', 'main'), ('commit', '4f2a91c')])
/// ```
class TermDescriptionList extends StatelessWidget {
  /// A list of [items].
  const TermDescriptionList({super.key, required this.items, this.style});

  /// Each name with its value.
  final List<(String, String)> items;

  /// Its style, over [TermComponentThemes.descriptionList]. `sideColor` is the
  /// colour of the dots.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `mouseCursor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.descriptionList], const {});
    var termCols = 0;
    for (final (t, _) in items) {
      termCols = math.max(termCols, t.characters.length);
    }
    final valueStyle = theme.textStyle
        .merge(own.textStyle)
        .copyWith(color: own.foregroundColor ?? theme.foreground);
    // Every line one grid line tall, whatever face draws a glyph: one the
    // bundled face lacks (★) comes from a fallback whose own line is taller.
    final line = StrutStyle.fromTextStyle(
      theme.textStyle.merge(own.textStyle),
      forceStrutHeight: true,
    );
    return termSized(
      own,
      termPadded(
        own,
        Directionality.of(context),
        LayoutBuilder(
          builder: (context, c) {
            final narrow =
                c.maxWidth.isFinite && grid.colsIn(c.maxWidth) < termCols + 20;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (t, v) in items)
                  Semantics(
                    container: true,
                    label: '$t: $v',
                    excludeSemantics: true,
                    child: narrow
                        ? Padding(
                            padding: EdgeInsets.only(
                              bottom: grid.lineHeight / 2,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t,
                                  style: theme.dimStyle.merge(own.textStyle),
                                  strutStyle: line,
                                ),
                                Text(v, style: valueStyle, strutStyle: line),
                              ],
                            ),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: grid.cols(termCols + 3),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: t,
                                        style: theme.dimStyle.merge(
                                          own.textStyle,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            ' ${'·' * (termCols + 1 - t.characters.length)}',
                                        style: theme.textStyle
                                            .merge(own.textStyle)
                                            .copyWith(
                                              color:
                                                  own.sideColor ?? theme.rule,
                                            ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  softWrap: false,
                                  strutStyle: line,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  v,
                                  style: valueStyle,
                                  strutStyle: line,
                                ),
                              ),
                            ],
                          ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Paints the background of a title while it is pressed.
class _TermPressBlock extends CustomPainter {
  const _TermPressBlock(this.color, this.reach);

  final Color color;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(-reach, 0, size.width + reach, size.height),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TermPressBlock old) =>
      old.color != color || old.reach != reach;
}
