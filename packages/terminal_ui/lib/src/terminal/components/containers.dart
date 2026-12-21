/// What holds and lays out content: a disclosure, tables, a divider, a
/// scroll area with its bar, a split view, a list you reorder, a pull to
/// refresh, a tree, a timeline, avatars, a picture in a frame and a list
/// of terms.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../box_set.dart';
import '../grid.dart';
import '../localizations.dart';
import '../primitives/box.dart';
import '../primitives/words.dart';
import '../primitives/control.dart';
import '../primitives/style_slots.dart';
import '../primitives/pointer.dart';
import '../style.dart';
import '../theme.dart';
import 'feedback.dart';

const _clear = Color(0x00000000);

bool _touch(BuildContext context) =>
    RawTapTargets.of(context).inputOn() == RawInput.touch;

/// A line of rule in [color], [stroke] thick, across the middle of
/// whatever box it is given.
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

/// A part that opens to show more: `▸ title` (`title ◂` right to left),
/// pressed `▾ title` with
/// [child] revealed under it from its top line, a short reveal with no
/// bounce (none under Reduce Motion). A screen reader hears it expanded or
/// not, and the open [child] as a region named by the title. In a
/// [TermAccordion] its [value] makes it one of the accordion's sections.
///
/// Built on ui_core's RawDisclosure.
///
/// ```dart
/// TermDisclosure(title: Text('environment'), child: Text('NODE_ENV=production'))
/// ```
class TermDisclosure extends StatefulWidget {
  /// A disclosure titled [title] over [child].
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

  /// What it shows open.
  final Widget child;

  /// Whether it starts open.
  final bool initiallyExpanded;

  /// Called with each open or close.
  final ValueChanged<bool>? onExpansionChanged;

  /// Overrides, over the theme's [TermComponentThemes.disclosure]:
  /// `foreground` (the title) and `edge` (the marker).
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final TermStyle? style;

  /// Which section of a [TermAccordion] it is: the accordion keeps its open
  /// state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The title's level as a heading (1 to 6), as the page's outline places
  /// it; a [TermAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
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
          excludeSemantics: true,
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

/// Disclosures one under another, as a program's help prints its sections:
/// `▸ Delivery times`, `▾ Returns` and what it says. Several may be open
/// at once ([multiple], the default) or one ([multiple] false), the open one
/// shutting on its own press unless [collapsible] is false.
///
/// Give each [TermDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each title is a tab stop; with one focused, Up and
/// Down move to the previous and next title, Home and End to the first and
/// last, wrapping at the ends. A screen reader hears each title as a
/// heading (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
///
/// ```dart
/// TermAccordion<String>(multiple: false, children: const [TermDisclosure(value: 'env', title: Text('environment'), child: Text('NODE_ENV=production')), TermDisclosure(value: 'logs', title: Text('logs'), child: Text('3 warnings'))])
/// ```
class TermAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [TermDisclosure]s.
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

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps
  /// them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or shuts one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// shuts on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own
  /// `headingLevel` wins.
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
  /// A column headed [label], [cols] cells wide (null: a share of what is
  /// left); [numeric] lines its numbers up at the end.
  const TermColumn({required this.label, this.cols, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its width in cells, or null for an equal share of the rest.
  final int? cols;

  /// Whether it holds numbers.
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

/// A table as a command prints one: the headings dim over a rule, the
/// columns two cells apart, numbers lined up at the end, each row one
/// line. When every column has its width and they don't fit, it scrolls
/// sideways rather than wrap.
///
/// ```dart
/// TermTable(
///   columns: const [TermColumn(label: 'run', cols: 6), TermColumn(label: 'branch'), TermColumn(label: 'took', cols: 7, numeric: true)],
///   rows: [[Text('#1482'), Text('main'), Text('2m 14s')]],
/// )
/// ```
class TermTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const TermTable({
    super.key,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.style,
  });

  /// The columns.
  final List<TermColumn> columns;

  /// The rows, a widget per column.
  final List<List<Widget>> rows;

  /// What a screen reader calls the table.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.table]: `foreground`
  /// (the cells) and `edge` (the rule under the headings). `shape`,
  /// `borderRadius` and `corners` don't apply: a table's rules run between
  /// its rows; it has no outline.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment` and `textStyle`.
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

/// A table you work in, on [RawDataTable]: headings that sort when
/// pressed (`↑` or `↓` beside the one sorted, after its text or before
/// them over numbers), rows that select with a press or Space (`[x]` in
/// the first column) and open with Enter, the arrows moving a `>` down the
/// rows, one tab stop for them all. The page's rows come from the
/// [controller]: its filter, sort and page.
///
/// ```dart
/// TermDataTable<Map<String, String>>(
///   controller: table,
///   widths: const {'id': 6, 'took': 7},
///   cellBuilder: (context, run, column) => Text(run[column.id] ?? ''),
/// )
/// ```
class TermDataTable<R> extends StatelessWidget {
  /// A table of [controller]'s page.
  const TermDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.widths = const {},
    this.selectable = true,
    this.onActivate,
    this.style,
  });

  /// The rows, the columns and the view of them. The caller makes it,
  /// keeps it and disposes it.
  final RawDataTableController<R> controller;

  /// A cell's text.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Columns' widths in cells, by column id; a column without one takes a
  /// share of the rest. A column is never given fewer cells than its heading
  /// and, if it sorts, its arrow take, so sorting it cuts neither.
  final Map<String, int> widths;

  /// Whether rows select.
  final bool selectable;

  /// A row's Enter, or its press when the table does not select.
  final ValueChanged<R>? onActivate;

  /// Overrides, over the theme's [TermComponentThemes.table]: `fill` (a
  /// selected row), `foreground` (the cells) and `edge` (the rule under
  /// the headings). `shape`, `borderRadius` and `corners` don't apply: a
  /// table's rules run between its rows; it has no outline.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `alignment`, `textStyle` and
  /// `mouseCursor`.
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

    List<Widget> laid(List<Widget> cells, {Widget? lead}) {
      final cols = controller.columns;
      return [
        SizedBox(width: grid.cols(2), child: lead),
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
    final table = DefaultTextStyle.merge(
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: RawDataTable<R>(
        controller: controller,
        selectable: selectable,
        onActivate: onActivate,
        headerBuilder: (context, column, sort, states) {
          final lit = states.contains(WidgetState.pressed);
          final focused = !lit && states.contains(WidgetState.focused);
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
                            : focused
                            ? theme.onAccent
                            : column.sortable && termHovered(states)
                            ? theme.accent
                            : sort != null
                            ? theme.foreground
                            : theme.dim,
                        decoration: column.sortable && !lit
                            ? TextDecoration.underline
                            : null,
                        decorationColor: focused ? theme.onAccent : theme.rule,
                      ),
                ),
              ),
            ),
          );
        },
        headerRowBuilder: (context, cells) {
          final row = laid(cells);
          final height = _touch(context) ? grid.lines(2) : grid.lineHeight;
          if (selectable) {
            final page = controller.pageSelection;
            // The page's box reaches over the cursor's column before it, so
            // a finger has six cells of it.
            row[0] = const SizedBox.shrink();
            row[1] = SizedBox(
              width: grid.cols(6),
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
                    padding: EdgeInsetsDirectional.only(start: grid.cols(2)),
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
                              : keys
                              ? theme.onAccent
                              : termHoverTextColor(theme, theme.dim, states),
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
            lead: focused ? mark('>', theme.onAccent) : null,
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
              height: _touch(context) ? grid.lines(2) : grid.lineHeight,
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
            var cells = 2 + (selectable ? 4 : 0) + 2 * (cols.length - 1);
            for (final c in cols) {
              // A column without a width: its heading and a sort mark.
              cells += span(c) ?? grid.colsIn(grid.widthOf(c.label)) + 2;
            }
            final width = grid.cols(cells);
            if (!box.hasBoundedWidth || width <= box.maxWidth) return table;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: width),
                child: IntrinsicWidth(child: table),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The shade a selected row sits on: the rule's colour, faint, over the
/// background.
Color termRowShade(TermThemeData theme) => Color(
  // On whole 8-bit channels, as the screen draws it, so the words measured
  // on it read on the shade the screen shows.
  Color.alphaBlend(
    theme.rule.withValues(alpha: 0.35),
    theme.background,
  ).toARGB32(),
);

/// A rule across the line (or down it, [TermDivider.vertical]), at the
/// theme's stroke; with [label], `label ──────`.
///
/// ```dart
/// const TermDivider(label: Text('older'))
/// ```
class TermDivider extends StatelessWidget {
  /// A rule across the line.
  const TermDivider({super.key, this.label, this.style})
    : axis = Axis.horizontal;

  /// A rule down a cell's middle, for between columns.
  const TermDivider.vertical({super.key, this.style})
    : axis = Axis.vertical,
      label = null;

  /// Which way it runs.
  final Axis axis;

  /// Dim text at its start, or null.
  final Widget? label;

  /// Overrides, over the theme's [TermComponentThemes.divider]: `edge` (the
  /// rule) and `foreground` (its label).
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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

/// [child], a scroll view on [controller], with a bar one cell wide down
/// its end: a light rule for the track, a block for the thumb, lit in the
/// accent while held; it shows while scrolling and under a pointer, and
/// steps off rather than fade. The keyboard's focus is the cursor on the
/// bar: its cells in the accent the length of the area, the track's rule cut
/// out of them and, where the thumb is, a heavy one.
///
/// ```dart
/// TermScrollArea(
///   controller: scroll,
///   child: ListView(controller: scroll, children: lines),
/// )
/// ```
class TermScrollArea extends StatelessWidget {
  /// A scroll area round [child].
  const TermScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.visibility = RawScrollbarVisibility.auto,
    this.semanticLabel,
    this.style,
  });

  /// The scroll view's controller.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// When the bar shows.
  final RawScrollbarVisibility visibility;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.scrollbar]: `fill`
  /// (the thumb) and `edge` (the track).
  ///
  /// `mouseCursor` doesn't apply: the bar is Flutter's scroll bar, which keeps the arrow
  /// over its thumb.
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `alignment`.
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

/// [child], a vertical scroll view, given whole lines of the height it is
/// offered (what is left over stays empty under it) and brought to rest on
/// a whole line after every scroll, so its edges cut between lines, never
/// through one, as a terminal's window does.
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
    final lh = grid.lineHeight;
    final view = NotificationListener<ScrollEndNotification>(
      onNotification: (end) {
        final m = end.metrics;
        final at = end.context;
        if (m.axis != Axis.vertical || at == null) return false;
        final line = (m.pixels / lh).round() * lh;
        final to = line.clamp(m.minScrollExtent, m.maxScrollExtent);
        if ((to - m.pixels).abs() < 0.5) return false;
        Scrollable.maybeOf(at)?.position.animateTo(
          to,
          duration: context.termTheme.motion.screen,
          curve: Curves.easeOut,
        );
        return false;
      },
      child: child,
    );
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

/// Two panes split by a rule you drag, a cell wide: the rule turns heavy
/// and takes the accent while held, focused or under a pointer; the
/// arrows move it a step, as tmux resizes a pane.
///
/// ```dart
/// TermSplitView(first: files, second: preview, initialFraction: 0.3)
/// ```
class TermSplitView extends StatelessWidget {
  /// [first] and [second], side by side (or stacked, [axis] vertical).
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

  /// The first pane: the start (or top).
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Side by side, or stacked.
  final Axis axis;

  /// The first pane's share, when the app holds it.
  final double? fraction;

  /// Its share at first, when the view holds it.
  final double initialFraction;

  /// Called with each new share.
  final ValueChanged<double>? onChanged;

  /// The least the first pane may have, in pixels.
  final double minFirst;

  /// The least the second may have.
  final double minSecond;

  /// What a screen reader calls the divider.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.splitView]: `edge`
  /// (the rule) and `fill` (the rule while held).
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment` and `mouseCursor`.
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

/// A list you put in order: each row a `≡` handle and its text; drag the
/// handle (or long-press the row on a phone), or use the row's move up and
/// move down actions. The row on the move is drawn raised, framed in the
/// accent.
///
/// ```dart
/// TermReorderableList<String>(
///   items: steps,
///   labelOf: (s) => s,
///   onReorder: (from, to) => setState(() => steps.insert(to, steps.removeAt(from))),
/// )
/// ```
class TermReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] in order.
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

  /// The items, in order.
  final List<T> items;

  /// Called with an item's move.
  final void Function(int from, int to) onReorder;

  /// An item's text, and what a screen reader calls it.
  final String Function(T item) labelOf;

  /// An item's row after its handle; null: its text.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Tells items apart across moves.
  final Object Function(T item)? keyOf;

  /// Whether the list is only as tall as its items.
  final bool shrinkWrap;

  /// Overrides, over the theme's [TermComponentThemes.listTile]: `fill` (the
  /// row on the move), `foreground` (the text) and `edge` (its frame).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `mouseCursor`.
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
            Size(0, _touch(context) ? grid.lines(2) : grid.lineHeight),
          ).height,
        ),
        child: Row(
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
                      style: theme.textStyle
                          .merge(own.textStyle)
                          .copyWith(
                            color: focused
                                ? theme.onAccent
                                : termHoverTextColor(theme, theme.dim, states),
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

/// A scroll view refreshed by a pull: one line over the list says what
/// the pull will do (`↓ pull to refresh`, `↑ let go to refresh`), then the
/// spinner while it works and `✓ up to date` once done.
///
/// ```dart
/// TermPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
class TermPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const TermPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Refreshes; the line shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// Overrides, over the theme's [TermComponentThemes.spinner]:
  /// `foreground` (the spinner and the text).
  ///
  /// `mouseCursor` doesn't apply: it answers a drag of the list under it, not a pointer
  /// over it.
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize`,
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

/// A tree as `tree` prints one: `├─` and `└─` before each node, `│`
/// carrying each open branch down, `▸` or `▾` on a node with children;
/// the keyboard's row under the cursor, the chosen in bold accent. The
/// arrows walk it (→ opens, ← closes or climbs), Enter opens a leaf.
///
/// ```dart
/// TermTree<String>(controller: tree, labelOf: (path) => path.split('/').last)
/// ```
class TermTree<T extends Object> extends StatelessWidget {
  /// A tree of [controller]'s nodes.
  const TermTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.labelBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, which are open and which chosen. The caller makes it,
  /// keeps it and disposes it.
  final RawTreeController<T> controller;

  /// A node's text.
  final String Function(T node) labelOf;

  /// A node's row after its disclosure, in place of [labelOf]'s text: an
  /// icon and text, a count. Given the row's states (focused, pressed,
  /// selected); its default text style is the row's text's, on one line.
  /// [labelOf] still names the node for a screen reader and the typed
  /// letters.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  labelBuilder;

  /// A leaf's Enter or press.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
  final String? semanticLabel;

  /// Overrides, over the theme's [TermComponentThemes.tree]: `fill` (the
  /// keyboard's row), `foreground` (the names) and `edge` (the guides).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle` and `mouseCursor`.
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
                  height: _touch(context) ? grid.lines(2) : grid.lineHeight,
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
                                  child: termLabel(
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

/// One indent of a tree row's guides.
enum _Guide {
  /// Nothing: the ancestor there was its parent's last.
  none,

  /// A line on down, past this row (`│`).
  line,

  /// The row's branch, its siblings after it (`├─`).
  branch,

  /// The row's branch, the last of its siblings (`└─`).
  lastBranch,
}

/// A tree row's guides, drawn as a box line is, the row's whole height: two
/// cells an indent, the line down the middle of the first, a branch turning
/// from it to the row's disclosure. A row two lines tall (under a finger)
/// keeps its lines joined to the next row's; right to left the branch turns
/// the other way.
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

/// One entry of a [TermTimeline].
@immutable
class TermTimelineEntry {
  /// An entry titled [title] at [time].
  const TermTimelineEntry({
    required this.title,
    this.time,
    this.detail,
    this.tone = TermTone.neutral,
  });

  /// What happened.
  final Widget title;

  /// When, as the app writes it (`14:02`, `2m ago`).
  final String? time;

  /// More, dim, under the title.
  final String? detail;

  /// Its mark: the tone's glyph in its text colour.
  final TermTone tone;
}

/// What happened, in order: the time dim at the start, each entry's mark
/// (`✓`, `✗`, `!`, `·`) in its tone's colour on a rule that runs down to the
/// next, the title and its detail after.
///
/// ```dart
/// TermTimeline(entries: const [
///   TermTimelineEntry(time: '14:02', title: Text('build passed'), tone: TermTone.success),
///   TermTimelineEntry(time: '14:05', title: Text('deploy started')),
/// ])
/// ```
class TermTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const TermTimeline({super.key, required this.entries, this.style});

  /// The entries, oldest first (or as the app orders them).
  final List<TermTimelineEntry> entries;

  /// Overrides, over the theme's [TermComponentThemes.timeline]:
  /// `foreground` (the titles) and `edge` (the rule between marks).
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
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
              Semantics(
                container: true,
                label: [?e.time, ?termTextOf(e.title), ?e.detail].join(', '),
                excludeSemantics: true,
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
                          children: [
                            SizedBox(
                              height: grid.lineHeight,
                              child: Text(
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

/// Someone, as their initials in bold on a block of colour picked from
/// the palette by their name (the same name, the same colour), a cell
/// either side: ` AL `. [lines] 2 makes it two lines tall for a profile.
///
/// ```dart
/// TermAvatar(name: 'Ada Lovelace')
/// ```
class TermAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const TermAvatar({super.key, required this.name, this.lines = 1, this.style})
    : assert(lines >= 1, 'An avatar is a line or more.');

  /// Whose it is.
  final String name;

  /// Its height in lines: one, two for a profile, or more.
  final int lines;

  /// Overrides, over the theme's [TermComponentThemes.avatar]: `fill` (the
  /// block) and `foreground` (the initials).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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

/// A few people side by side, a cell apart, and `+3` for the rest.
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

  /// Who.
  final List<String> names;

  /// The most shown; the rest are counted.
  final int max;

  /// What a screen reader hears for the group, in place of its names.
  final String? semanticLabel;

  /// Overrides for each avatar, over the theme's
  /// [TermComponentThemes.avatar].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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
        (rest > 0 ? grid.cellWidth + grid.widthOf('+$rest') : 0);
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
                  '\u2068+$rest\u2069',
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

/// [group]'s width with as many avatars as it shows at most, as a list row
/// reads it to place the group.
double termAvatarGroupWidth(BuildContext context, TermAvatarGroup group) =>
    group.names.isEmpty
    ? 0
    : group._across(context, math.min(group.max, group.names.length));

/// A picture in a box-drawn frame, whole cells wide and [lines] tall,
/// [caption] set into the top line; until it loads (or if it can't), a
/// shade with its [alt] text dim in the middle.
///
/// ```dart
/// TermMedia(image: NetworkImage(url), alt: 'the deploy graph', lines: 10)
/// ```
class TermMedia extends StatelessWidget {
  /// A picture from [image]; null shows the shade with [alt].
  const TermMedia({
    super.key,
    this.image,
    required this.alt,
    this.caption,
    this.lines = 8,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture, such as an `AssetImage` or a `NetworkImage`; null shows the shade.
  final ImageProvider? image;

  /// What it shows, as text: for a screen reader, and shown until it
  /// loads.
  final String alt;

  /// Words set into the frame's top line, or null.
  final String? caption;

  /// Its height in lines, the frame's included.
  final int lines;

  /// How it fills the frame.
  final BoxFit fit;

  /// Overrides, over the theme's [TermComponentThemes.media]: `fill` (the
  /// shade before it loads), `edge` (the frame) and `foreground` (the alt
  /// text).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment` and `textStyle`.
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

/// Terms and their values, as `key: value` pairs print: the terms dim in
/// a column as wide as the longest, a dotted leader to each value; on a
/// narrow screen, each value under its term.
///
/// ```dart
/// TermDescriptionList(items: const [('branch', 'main'), ('commit', '4f2a91c')])
/// ```
class TermDescriptionList extends StatelessWidget {
  /// A list of [items].
  const TermDescriptionList({super.key, required this.items, this.style});

  /// Each term and its value.
  final List<(String, String)> items;

  /// Overrides, over the theme's [TermComponentThemes.descriptionList]:
  /// `foreground` (the values) and `edge` (the leaders).
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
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

/// The inverse-video block behind a pressed title: [reach] past its words on
/// each side, as the keyboard's cursor stands.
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
