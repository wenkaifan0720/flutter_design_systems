/// Appliance's containers: [ApplianceDisclosure] (a hinged lid over more)
/// and [ApplianceAccordion] (lids on one plate),
/// [ApplianceTable] and [ApplianceDataTable] (rows ruled on the panel, a
/// data table's sorting keys and its highlighted rows), [ApplianceScrollArea] (a
/// slot and its slider), [ApplianceSplitView] (two panes and the grip
/// between), [ApplianceCarousel] (slides in a window, their lamps under
/// it), [ApplianceReorderableList], [ApplianceSwipeActions],
/// [ApplianceRefresh], [ApplianceTree] and [ApplianceTimeline].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart';
import 'button.dart';
import 'choices.dart';
import 'feedback.dart';
import 'finish.dart';
import 'lists.dart';
import 'localizations.dart';
import 'material.dart';
import 'shared/corners.dart';
import 'shared/glyphs.dart';
import 'shared/slot.dart';
import 'shared/spring_value.dart';
import 'theme.dart';
import 'wayfinding.dart';

// The ui_core types this part's API takes, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show
        RawDataTableSelection,
        RawSortDirection,
        RawDataColumn,
        RawDataTableController;
export 'package:ui_core/ui_core.dart' show RawSwipeAction;
export 'package:ui_core/ui_core.dart' show RawTreeController;

/// A chevron that turns from pointing to the end ([turn] 0) to pointing
/// down ([turn] 1), mirrored for right-to-left text.
class _Hinge extends StatelessWidget {
  const _Hinge({required this.turn, required this.color});

  final double turn;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.rotate(
      angle: (rtl ? -1 : 1) * turn * math.pi / 2,
      child: applianceGlyph(
        context,
        RawGlyph.chevronEnd,
        size: 16,
        color: color,
      ),
    );
  }
}

/// A disclosure: a row with a chevron that lifts a hinged lid on more. The
/// lid opens and shuts on the lid's spring; the chevron turns with it.
///
/// Give [open] and [onChanged] to hold it yourself; otherwise it holds its
/// own, starting at [initiallyOpen]. In an [ApplianceAccordion] it is one of
/// its sections, named by its [value]: the accordion holds which are open,
/// and the arrows move between the rows.
///
/// A screen reader hears the row as a button that says whether it is
/// expanded, a heading too in an accordion or at a [headingLevel]; the open
/// lid is a region named by the row's words.
///
/// ```dart
/// ApplianceDisclosure(title: const Text('Care and cleaning'), child: const Text('Descale monthly.'))
/// ```
class ApplianceDisclosure extends StatefulWidget {
  /// A disclosure headed [title] over [child].
  const ApplianceDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.open,
    this.onChanged,
    this.initiallyOpen = false,
    this.value,
    this.headingLevel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The row's words.
  final Widget title;

  /// A second line under them.
  final Widget? subtitle;

  /// What the lid covers.
  final Widget child;

  /// Whether it is open, when you hold it.
  final bool? open;

  /// Called with its new state.
  final ValueChanged<bool>? onChanged;

  /// Whether it starts open, when it holds its own.
  final bool initiallyOpen;

  /// The section's name in an [ApplianceAccordion]'s open set; null alone.
  final Object? value;

  /// The row's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it. Null: a heading with no level in an
  /// [ApplianceAccordion], none alone.
  final int? headingLevel;

  /// The row's style, over [ApplianceThemeData.listTileStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  State<ApplianceDisclosure> createState() => _ApplianceDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<bool>('open', open, defaultValue: null))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _ApplianceDisclosureState extends State<ApplianceDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final inAccordion =
        context.dependOnInheritedWidgetOfExactType<_InAccordion>() != null;
    return RawDisclosure(
      value: widget.value,
      expanded: widget.open,
      initiallyExpanded: widget.initiallyOpen,
      onExpansionChanged: widget.onChanged,
      heading: inAccordion || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: applianceTextOf(widget.title),
      motion: theme.motion.lid,
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: applianceTextOf(widget.title),
        excludeSemantics: applianceTextOf(widget.title) != null,
        builder: (context, states, _) {
          final layered = RawStyleOf([
            widget.style,
            theme.listTileStyle,
          ], states);
          final pressed = states.contains(WidgetState.pressed);
          return ConstrainedBox(
            constraints: layered.boxOf(
              BoxConstraints(minHeight: theme.controlHeight + 8),
            ),
            child: AnimatedApplianceSurface(
              decoration: layered.on(
                ApplianceSurfaceDecoration(
                  top: pressed
                      ? c.keyDownTop
                      : c.keyDownTop.withValues(alpha: 0),
                  bottom: pressed
                      ? c.keyDownBottom
                      : c.keyDownBottom.withValues(alpha: 0),
                  lift: pressed ? -0.5 : 0,
                  radius: BorderRadius.circular(theme.radiusSmallKey),
                  foreground: c.text,
                  focus: states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                ),
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.regular,
                      vertical: ApplianceSpacing.small,
                    ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          applianceSlot(
                            widget.title,
                            layered.text(
                              t.body.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            (words, style) => Text(words, style: style),
                          ),
                          if (widget.subtitle case final subtitle?)
                            applianceSlot(
                              subtitle,
                              t.secondary.copyWith(color: c.textMuted),
                              (words, style) => Text(words, style: style),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ApplianceSpacing.medium),
                    AnimatedBuilder(
                      animation: details.animation,
                      builder: (context, _) => _Hinge(
                        turn: details.animation.value,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, lid) {
            final v = details.animation.value.clamp(0.0, 1.0);
            return Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: v,
              child: Opacity(opacity: v, child: lid),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ApplianceSpacing.regular,
              ApplianceSpacing.tight,
              ApplianceSpacing.regular,
              ApplianceSpacing.regular,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// An accordion: [children] ([ApplianceDisclosure]s, each with its own
/// [ApplianceDisclosure.value]) as the rows of one faceplate split by
/// hairline seams, as [ApplianceListGroup] sets rows. One or several lids
/// open at once ([multiple]); the open one shuts again when [collapsible].
/// Which are open is the caller's ([expanded], told through
/// [onExpansionChanged]) or the accordion's own from [initiallyExpanded].
///
/// Each row is a Tab stop; while one has the focus, Down and Up move to the
/// next and the previous row, round the ends, and Home and End to the first
/// and the last. Each row is a heading to a screen reader.
///
/// ```dart
/// ApplianceAccordion<String>(multiple: false, initiallyExpanded: const {'care'}, children: const [ApplianceDisclosure(value: 'care', title: Text('Care and cleaning'), child: Text('Descale monthly.')), ApplianceDisclosure(value: 'parts', title: Text('Spare parts'), child: Text('Order filters online.'))])
/// ```
class ApplianceAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
  const ApplianceAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.style,
  }) : assert(
         collapsible || !multiple,
         'every lid of a multiple accordion can shut',
       );

  /// The sections, [ApplianceDisclosure]s with values, in order.
  final List<Widget> children;

  /// The open sections' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open sections' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one section may stand open.
  final bool multiple;

  /// Whether the open section may be shut again (with none open after).
  final bool collapsible;

  /// The plate's style, over [ApplianceThemeData.panelStyle], as
  /// [ApplianceListGroup] reads it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _InAccordion(
      child: ApplianceListGroup(style: style, children: children),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// Marks the disclosures of an ApplianceAccordion: each is a heading there.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  @override
  bool updateShouldNotify(_InAccordion old) => false;
}

/// A column of an [ApplianceTable].
@immutable
class ApplianceTableColumn {
  /// A column headed [label].
  const ApplianceTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading: a [Text] printed as a legend, in capitals, or any widget as
  /// given.
  final Widget label;

  /// Whether it holds figures: set to the end, in even widths.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// The header row's legend.
Widget _heading(BuildContext context, Widget label, {bool numeric = false}) {
  final theme = ApplianceTheme.of(context);
  return applianceSlot(
    label,
    theme.textTheme.legend.copyWith(color: theme.colors.textMuted),
    (words, style) => Text(
      words.toUpperCase(),
      textAlign: numeric ? TextAlign.end : TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}

/// A cell's words.
Widget _cell(BuildContext context, String text, {bool numeric = false}) {
  final theme = ApplianceTheme.of(context);
  return Text(
    text,
    textAlign: numeric ? TextAlign.end : TextAlign.start,
    style: theme.textTheme.body.copyWith(
      color: theme.colors.text,
      fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
    ),
  );
}

/// A table: rows ruled on the panel, the columns' legends printed in small
/// capitals over a seam, figures set to the end in even widths.
///
/// ```dart
/// ApplianceTable(columns: const [ApplianceTableColumn(Text('Item')), ApplianceTableColumn(Text('Price'), numeric: true)], rows: const [['Kettle', '£48.00'], ['Toaster', '£36.00']])
/// ```
class ApplianceTable extends StatelessWidget {
  /// A table of [rows] in [columns].
  const ApplianceTable({
    super.key,
    required this.columns,
    required this.rows,
    this.cellBuilder,
    this.style,
  });

  /// The columns.
  final List<ApplianceTableColumn> columns;

  /// The rows, a text for each column: drawn in Appliance's print unless
  /// [cellBuilder] draws the cell.
  final List<List<String>> rows;

  /// What the cell at [rows]' `row` and [columns]' `column` holds (a badge,
  /// a lamp, words in two weights), laid out as given in the cell's padding
  /// and print; null: the row's text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// Its style, over [ApplianceThemeData.tableStyle].
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: a table has no surface,
  /// only rules between its rows.
  ///
  /// Reads only `side`, `padding` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: ApplianceSpacing.small,
          vertical: ApplianceSpacing.medium,
        );
    return Table(
      columnWidths: {
        for (final (i, col) in columns.indexed)
          i: FlexColumnWidth(col.flex.toDouble()),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.seamShade, width: 2)),
          ),
          children: [
            for (final col in columns)
              Padding(
                padding: pad.copyWith(top: 0, bottom: ApplianceSpacing.small),
                child: Semantics(
                  header: true,
                  child: _heading(context, col.label, numeric: col.numeric),
                ),
              ),
          ],
        ),
        for (final (r, row) in rows.indexed)
          TableRow(
            decoration: BoxDecoration(
              border: r == rows.length - 1
                  ? null
                  : Border(
                      bottom: layered.side ?? BorderSide(color: c.hairline),
                    ),
            ),
            children: [
              for (final (i, col) in columns.indexed)
                Padding(
                  padding: pad,
                  child: switch (cellBuilder) {
                    final build? => DefaultTextStyle.merge(
                      style: layered.text(
                        theme.textTheme.body.copyWith(color: c.text),
                      ),
                      textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                      child: build(context, r, i),
                    ),
                    null => _cell(
                      context,
                      i < row.length ? row[i] : '',
                      numeric: col.numeric,
                    ),
                  },
                ),
            ],
          ),
      ],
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

/// A sort's arrows: up lit when ascending, down when descending, both
/// faint when unsorted.
class _SortPainter extends CustomPainter {
  _SortPainter({required this.up, required this.down});

  final Color up;
  final Color down;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.2, h * 0.42)
          ..lineTo(w * 0.5, h * 0.12)
          ..lineTo(w * 0.8, h * 0.42)
          ..close(),
        Paint()..color = up,
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.2, h * 0.58)
          ..lineTo(w * 0.5, h * 0.88)
          ..lineTo(w * 0.8, h * 0.58)
          ..close(),
        Paint()..color = down,
      );
  }

  @override
  bool shouldRepaint(_SortPainter old) => old.up != up || old.down != down;
}

/// A data table: [ApplianceTable]'s ruled rows over a
/// [RawDataTableController]. A sortable column's legend is a key that
/// sorts it, its arrow lit; a selected row is highlighted as a key pressed into
/// the panel, its box checked. One tab stop for the rows: the arrows walk
/// them, Space selects, Enter opens.
///
/// ```dart
/// ApplianceDataTable<String>(controller: RawDataTableController<String>(rows: const ['Kettle'], columns: [RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (row) => row)]), cellText: (row, column) => row)
/// ```
class ApplianceDataTable<R> extends StatelessWidget {
  /// The table of [controller], each cell's words from [cellText].
  const ApplianceDataTable({
    super.key,
    required this.controller,
    required this.cellText,
    this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.rowLabel,
    this.style,
  });

  /// The rows, columns, sort, selection and page; yours to dispose.
  final RawDataTableController<R> controller;

  /// A cell's words: drawn in Appliance's print unless [cellBuilder] draws
  /// the cell, and read by a screen reader either way.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// What a cell holds (a badge, a lamp, words in two weights), laid out as
  /// given in the cell's padding; null: [cellText]'s words.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)?
  cellBuilder;

  /// Whether rows are selected (a box at each row's start).
  final bool selectable;

  /// Opens a row (Enter, or a press when it does not select).
  final ValueChanged<R>? onActivate;

  /// A row's name for its box, for a screen reader.
  final String Function(R row)? rowLabel;

  /// Its style, over [ApplianceThemeData.tableStyle].
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: its rows take
  /// their cells' height and its columns share its width.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  static const double _box = 48;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // The cells' room and words, at rest.
    final cellStyle = RawStyleOf([style, theme.tableStyle], const {});
    Widget cells(List<Widget> cells, {Widget? lead}) => Row(
      children: [
        if (selectable) SizedBox(width: _box, child: lead),
        for (final cell in cells) Expanded(child: cell),
      ],
    );
    return RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      headerRowBuilder: (context, header) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final page = controller.pageSelection;
          return Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.seamShade, width: 2)),
            ),
            padding: const EdgeInsets.only(bottom: ApplianceSpacing.tight),
            child: cells(
              header,
              lead: Center(
                child: ApplianceCheckbox(
                  value: switch (page) {
                    RawDataTableSelection.none => false,
                    RawDataTableSelection.some => null,
                    RawDataTableSelection.all => true,
                  },
                  tristate: true,
                  semanticLabel: ApplianceLocalizations.of(context)
                      .selectPageLabel,
                  onChanged: (_) => controller.togglePage(),
                ),
              ),
            ),
          );
        },
      ),
      headerBuilder: (context, column, sort, states) {
        final legend = Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.small,
          ),
          child: _heading(context, Text(column.label), numeric: column.numeric),
        );
        if (!column.sortable) return legend;
        final pressed = states.contains(WidgetState.pressed);
        return SizedBox(
          height: theme.controlHeight - ApplianceSpacing.tight,
          child: AnimatedApplianceSurface(
            decoration: ApplianceSurfaceDecoration(
              top: pressed ? c.keyDownTop : c.keyDownTop.withValues(alpha: 0),
              bottom: pressed
                  ? c.keyDownBottom
                  : c.keyDownBottom.withValues(alpha: 0),
              lift: pressed ? -0.5 : 0,
              radius: BorderRadius.circular(ApplianceSpacing.tight),
              foreground: c.textMuted,
              focus: states.contains(WidgetState.focused)
                  ? c.focus
                  : c.focus.withValues(alpha: 0),
            ),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(child: legend),
                CustomPaint(
                  size: const Size(10, 14),
                  painter: _SortPainter(
                    up: sort == RawSortDirection.ascending
                        ? c.signal
                        : c.textDisabled.withValues(alpha: 0.5),
                    down: sort == RawSortDirection.descending
                        ? c.signal
                        : c.textDisabled.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: ApplianceSpacing.tight),
              ],
            ),
          ),
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding:
            cellStyle.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: ApplianceSpacing.small,
              vertical: ApplianceSpacing.medium,
            ),
        child: switch (cellBuilder) {
          final build? => DefaultTextStyle.merge(
            style: cellStyle.text(theme.textTheme.body.copyWith(color: c.text)),
            child: build(context, row, column),
          ),
          null => _cell(
            context,
            cellText(row, column),
            numeric: column.numeric,
          ),
        },
      ),
      rowBuilder: (context, row, rowCells) {
        final layered = RawStyleOf([style, theme.tableStyle], row.states);
        final lit = row.selected || row.states.contains(WidgetState.pressed);
        return Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.hairline)),
          ),
          child: AnimatedApplianceSurface(
            decoration: layered.on(
              ApplianceSurfaceDecoration(
                top: lit ? c.keyDownTop : c.keyDownTop.withValues(alpha: 0),
                bottom: lit
                    ? c.keyDownBottom
                    : c.keyDownBottom.withValues(alpha: 0),
                lift: lit ? -0.4 : 0,
                radius: BorderRadius.circular(ApplianceSpacing.tight),
                foreground: c.text,
                focus: row.states.contains(WidgetState.focused)
                    ? c.focus
                    : c.focus.withValues(alpha: 0),
              ),
            ),
            child: cells(
              rowCells,
              lead: Center(
                child: ApplianceCheckbox(
                  value: row.selected,
                  semanticLabel: ApplianceLocalizations.of(context)
                      .selectRowLabel(rowLabel?.call(row.row)),
                  onChanged: (_) => row.toggle(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A scroll area: its contents with a slot at the side and a small slider
/// in it showing where you are; drag the slider, or press the slot to jump.
/// It focuses, and the arrows and Page keys scroll it.
///
/// With no [controller] it makes its own and hands it to [child] as its
/// [PrimaryScrollController]: a scroll view along [axis] with no controller
/// of its own (and `primary` left null) takes it.
///
/// ```dart
/// ApplianceScrollArea(child: ListView(children: const [Text('Flour')]))
/// ```
class ApplianceScrollArea extends StatefulWidget {
  /// A scroll area round [child], scrolled by [controller].
  const ApplianceScrollArea({
    super.key,
    this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// [child]'s scroll controller, which [child] must scroll on too; yours
  /// to dispose. Null: the area makes one, gives it to [child] as its
  /// [PrimaryScrollController], and disposes it.
  final ScrollController? controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.scrollAreaStyle]: the thumb's
  /// `fill`, `edge` and corners, by its states.
  ///
  /// `padding`, `textStyle` and `iconSize` don't apply: it draws only its bar
  /// beside what it scrolls.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  State<ApplianceScrollArea> createState() => _ApplianceScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical));
  }
}

class _ApplianceScrollAreaState extends State<ApplianceScrollArea> {
  // The area's own controller, while none is handed in.
  ScrollController? _own;

  ScrollController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = ScrollController();
  }

  @override
  void didUpdateWidget(ApplianceScrollArea old) {
    super.didUpdateWidget(old);
    if (widget.controller == null && _own == null) {
      _own = ScrollController();
    } else if (widget.controller != null && _own != null) {
      _own!.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final controller = _controller;
    final axis = widget.axis;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: 10,
      semanticLabel: widget.semanticLabel,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Padding(
          padding: const EdgeInsets.all(ApplianceMetrics.capInset),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.trough,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final down = thumb.states.contains(WidgetState.pressed);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Padding(
            padding: const EdgeInsets.all(ApplianceSpacing.hair),
            child: ApplianceSurface(
              decoration: RawStyleOf(
                [widget.style, theme.scrollAreaStyle],
                thumb.states,
              ).on(applianceKeyDecoration(c, down: down, radius: 4)),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) {
        final focused = states.contains(WidgetState.focused);
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              ApplianceTheme.of(context).radiusSmallKey,
            ),
            border: Border.all(
              color: focused ? c.focus : c.focus.withValues(alpha: 0),
              width: ApplianceTheme.of(context).moulding.focusWidth,
            ),
          ),
          child: area,
        );
      },
      child: _own == null
          ? widget.child
          : PrimaryScrollController(
              controller: controller,
              automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
              scrollDirection: axis,
              child: widget.child,
            ),
    );
  }
}

/// A split view: two panes and, on the seam between them, a moulded grip
/// that drags to share the space. It focuses; the arrows move the seam.
///
/// ```dart
/// ApplianceSplitView(first: const Text('Orders'), second: const Text('Order 1042'))
/// ```
class ApplianceSplitView extends StatelessWidget {
  /// [first] and [second], side by side (or stacked along [axis]).
  const ApplianceSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.4,
    this.onChanged,
    this.minFirst = 160,
    this.minSecond = 160,
    this.semanticLabel,
    this.style,
  });

  /// The first pane.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Side by side ([Axis.horizontal]) or stacked.
  final Axis axis;

  /// The first pane's share, when you hold it.
  final double? fraction;

  /// The first pane's share to start with.
  final double initialFraction;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// The grip's name for a screen reader; null reads the reader's word
  /// ("Resize").
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.splitViewStyle]: the grip's
  /// `fill` and corners, the seam's and the ridges' `edge`, by the grip's
  /// states.
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: its panes share
  /// the space it is given.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      dividerThickness: 12,
      hitExtent: 16,
      semanticLabel: semanticLabel,
      dividerBuilder: (context, states, axis) {
        final across = axis == Axis.horizontal;
        final down =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged);
        final look = RawStyleOf([style, theme.splitViewStyle], states);
        final seam = look.sideColor ?? c.seamShade;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: across ? 2 : double.infinity,
              height: across ? double.infinity : 2,
              color: seam,
            ),
            SizedBox(
              width: across ? 10 : 36,
              height: across ? 36 : 10,
              child: AnimatedApplianceSurface(
                decoration: look.on(
                  applianceKeyDecoration(
                    c,
                    down: down,
                    focused: states.contains(WidgetState.focused),
                    radius: 4,
                  ),
                ),
                child: Center(
                  child: Flex(
                    direction: across ? Axis.vertical : Axis.horizontal,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox.square(dimension: 3),
                        Container(
                          width: across ? 4 : 1.5,
                          height: across ? 1.5 : 4,
                          color: seam,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null));
  }
}

/// A carousel: slides in a window sunk in the panel, under it a key back,
/// a lamp for each slide (the one shown lit) and a key on. A swipe, the
/// keys and the arrows turn it.
///
/// ```dart
/// ApplianceCarousel(itemCount: 3, height: 180, itemBuilder: (context, i) => Text('Slide $i'))
/// ```
class ApplianceCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const ApplianceCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 200,
    this.loop = false,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.style,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The window's height.
  final double height;

  /// Whether the last slide turns to the first.
  final bool loop;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// ApplianceCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the slide turned to.
  final ValueChanged<int>? onPageChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.displayStyle]: fill (the window),
  /// and corners or shape (the window's; the slides follow them, a
  /// window's inset in).
  ///
  /// `textStyle` and `iconSize` don't apply: its slides are the app's own.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).displayStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final outer = applianceOuterCorners(
      theme,
      look,
      theme.radiusWell,
      direction,
    );
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      loop: loop,
      onPageChanged: onPageChanged,
      controller: controller,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: look.sizeOf(Size(0, height)).height,
            child: ApplianceSurface(
              decoration: look
                  .borderOn(
                    ApplianceSurfaceDecoration.well(
                      c,
                      fill: look.backgroundColor ?? c.trough,
                      radius: theme.radiusWell,
                    ),
                  )
                  .copyWith(
                    borderRadius: outer,
                    focus: controls.focused
                        ? c.focus
                        : c.focus.withValues(alpha: 0),
                  ),
              child: Padding(
                padding:
                    look.padding(direction) ??
                    const EdgeInsets.all(ApplianceMetrics.windowInset),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    theme.radiusWell - ApplianceMetrics.windowInset,
                  ),
                  clipper: applianceWindowClip(
                    outer,
                    theme.radiusWell - ApplianceMetrics.windowInset,
                    inset: ApplianceMetrics.windowInset,
                    direction: direction,
                  ),
                  child: viewport,
                ),
              ),
            ),
          ),
          const SizedBox(height: ApplianceSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ApplianceIconButton(
                icon: const _Arrow(back: true),
                semanticLabel: words.previousPageTooltip,
                onPressed: controls.previous,
              ),
              const SizedBox(width: ApplianceSpacing.small),
              AppliancePageDots(
                count: math.max(controls.count, 1),
                index: controls.page.clamp(0, math.max(controls.count - 1, 0)),
                onChanged: controls.goToPage,
              ),
              const SizedBox(width: ApplianceSpacing.small),
              ApplianceIconButton(
                icon: const _Arrow(),
                semanticLabel: words.nextPageTooltip,
                onPressed: controls.next,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties.add(IntProperty('itemCount', itemCount));
  }
}

/// A chevron in the ambient icon colour, pointing back or on.
class _Arrow extends StatelessWidget {
  const _Arrow({this.back = false});

  final bool back;

  @override
  Widget build(BuildContext context) {
    return ApplianceTheme.of(context).glyphs
        .build(context, back ? RawGlyph.chevronStart : RawGlyph.chevronEnd);
  }
}

/// A grip: three ridges moulded in, where a row is held to move it, a
/// finger's minimum square on every input.
class _Grip extends StatelessWidget {
  const _Grip({this.lit = false});

  /// Whether the keyboard holds it: its ridges light.
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final c = ApplianceTheme.of(context).colors;
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: SizedBox.fromSize(
        size: RawTapTargets.of(context).touch,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(height: ApplianceSpacing.nudge),
                AnimatedContainer(
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 160),
                  width: 16,
                  height: 2,
                  decoration: BoxDecoration(
                    color: lit ? c.signal : c.seamShade,
                    border: Border(bottom: BorderSide(color: c.seamLight)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A reorderable list: rows with a grip at their end; drag a row by its
/// grip (or, on a phone, by a long press) and it lifts off the panel as a
/// key would. A screen reader's actions move a row up and down.
///
/// ```dart
/// ApplianceReorderableList<String>(items: const ['Milk', 'Eggs'], labelOf: (item) => item, onReorder: (from, to) {}, title: (item) => item)
/// ```
class ApplianceReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items], each row reading [title].
  const ApplianceReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.title,
    this.subtitle,
    this.itemBuilder,
    this.shrinkWrap = true,
    this.style,
  }) : assert(
         title != null || itemBuilder != null,
         'a row needs its title or an itemBuilder',
       );

  /// The items, in order.
  final List<T> items;

  /// Moves the item at the first index to the second.
  final void Function(int from, int to) onReorder;

  /// An item's name for a screen reader.
  final String Function(T item) labelOf;

  /// A row's words, in Appliance's print; [itemBuilder] wins when given.
  final String Function(T item)? title;

  /// A row's second line.
  final String? Function(T item)? subtitle;

  /// What a row holds before its grip, laid out as given; null: [title] and
  /// [subtitle].
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Whether it is as tall as its rows (inside another scroll view).
  final bool shrinkWrap;

  /// Its style, over [ApplianceThemeData.reorderableListStyle]: a row's
  /// `fill`, `foreground` (its title), `edge` (the rule between rows),
  /// `padding` and `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.reorderableListStyle], const {});
    final words = look
        .text(theme.textTheme.body)
        .copyWith(color: look.foregroundColor ?? c.text);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) => ApplianceSurface(
          // The lifted row: a key in a style's corners, rim and shadows.
          decoration: applianceCornersOn(
            look.borderOn(
              ApplianceSurfaceDecoration.key(c, radius: theme.radiusSmallKey),
            ),
            look,
          ).copyWith(lift: (look.depth ?? 1) + animation.value * 1.5),
          child: child,
        ),
      ),
      itemBuilder: (context, item, reorder) {
        final sub = itemBuilder == null ? subtitle?.call(item) : null;
        return Container(
          decoration: BoxDecoration(
            color: look.backgroundColor,
            border: reorder.index == reorder.count - 1
                ? null
                : Border(
                    bottom:
                        look.side ??
                        BorderSide(color: look.sideColor ?? c.hairline),
                  ),
          ),
          constraints: look.boxOf(
            BoxConstraints(minHeight: theme.controlHeight + 8),
          ),
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.only(start: ApplianceSpacing.regular),
          child: Row(
            children: [
              Expanded(
                child: switch (itemBuilder) {
                  final build? => DefaultTextStyle.merge(
                    style: words,
                    child: build(context, item),
                  ),
                  null => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title!(item), style: words),
                      if (sub != null)
                        Text(
                          sub,
                          style: theme.textTheme.secondary.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                    ],
                  ),
                },
              ),
              // The grip is the row's second Tab stop: its ridges light in
              // the signal while the keyboard holds it.
              reorder.buildHandle(
                (context, states, _) =>
                    _Grip(lit: states.contains(WidgetState.focused)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

/// One key behind an [ApplianceSwipeActions] row.
///
/// ```dart
/// ApplianceSwipeAction(label: const Text('Remove'), isDestructiveAction: true, onPressed: () {})
/// ```
@immutable
class ApplianceSwipeAction {
  /// A key reading [label] that does [onPressed].
  const ApplianceSwipeAction({
    required this.label,
    required this.onPressed,
    this.isDestructiveAction = false,
  });

  /// Its text: a [Text] in the key's lettering (said to a screen reader as
  /// the row's action), or any widget as given.
  final Widget label;

  /// What it does.
  final VoidCallback onPressed;

  /// Whether it destroys something: a red key, as Appliance's dialogs mark
  /// one.
  final bool isDestructiveAction;
}

/// Swipe actions: a row slid aside to show the keys behind it, a
/// destructive one red. Slid far enough, the nearest one runs. A screen
/// reader finds them among the row's actions.
///
/// ```dart
/// ApplianceSwipeActions(endActions: [ApplianceSwipeAction(label: const Text('Remove'), isDestructiveAction: true, onPressed: () {})], child: const ApplianceListTile(title: Text('Kettle')))
/// ```
class ApplianceSwipeActions extends StatelessWidget {
  /// [child], with [startActions] and [endActions] behind it.
  const ApplianceSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The keys a swipe toward the end shows.
  final List<ApplianceSwipeAction> startActions;

  /// The keys a swipe toward the start shows.
  final List<ApplianceSwipeAction> endActions;

  /// Its style, over [ApplianceThemeData.swipeActionsStyle]: a key's
  /// `fill`, `foreground` and `textStyle`, by its states (a destructive
  /// key keeps its danger plastic).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    RawSwipeAction wrap(ApplianceSwipeAction a) => RawSwipeAction(
      label: applianceTextOf(a.label) ?? '',
      labelWidget: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    return RawSwipeActions(
      startActions: [for (final a in startActions) wrap(a)],
      endActions: [for (final a in endActions) wrap(a)],
      actionExtent: 88,
      actionBuilder: (context, action, details) {
        final pressed = details.states.contains(WidgetState.pressed);
        final destructive = action.isDestructiveAction;
        final look = RawStyleOf([
          style,
          theme.swipeActionsStyle,
        ], details.states);
        final top = destructive
            ? c.danger
            : look.backgroundColor ?? c.keyDownTop;
        final bottom = destructive
            ? Color.lerp(c.danger, c.shade, 0.12)!
            : look.backgroundColor ?? c.keyDownBottom;
        final ink = destructive ? c.onDanger : look.foregroundColor ?? c.text;
        return AnimatedApplianceSurface(
          // A style's corners, rim and relief on each action's face.
          decoration: applianceCornersOn(
            look.borderOn(
              ApplianceSurfaceDecoration(
                top: pressed ? bottom : top,
                bottom: bottom,
                lift: pressed ? -0.5 : 0,
                radius: BorderRadius.zero,
                foreground: ink,
                focus: details.states.contains(WidgetState.focused)
                    ? c.focus
                    : c.focus.withValues(alpha: 0),
              ),
            ),
            look,
          ),
          child: Center(
            child: applianceSlot(
              action.labelWidget ?? Text(action.label),
              look
                  .text(theme.textTheme.label)
                  .copyWith(
                    color: ink,
                    fontWeight: details.armed ? FontWeight.w700 : null,
                  ),
              (words, style) => Text(words, style: style),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Pull to refresh: pull the list down and a dial's ring fills as you
/// pull; far enough, its lamp lights, and letting go turns it while the
/// list refreshes.
///
/// ```dart
/// ApplianceRefresh(onRefresh: () async {}, child: ListView(children: const [Text('Orders')]))
/// ```
class ApplianceRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const ApplianceRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Refreshes; the ring turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// Its style, over [ApplianceThemeData.refreshStyle]: the dial's `fill`
  /// and `edge`, its lamp's `foreground`.
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: it takes the
  /// size of the list it holds.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.refreshStyle], const {});
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final mode = details.mode;
        if (mode == RawRefreshIndicatorMode.inactive) {
          return const SizedBox.shrink();
        }
        final turning =
            mode == RawRefreshIndicatorMode.refresh ||
            mode == RawRefreshIndicatorMode.done;
        return Center(
          child: SizedBox.square(
            dimension: 40,
            child: ApplianceSurface(
              // Round, until a style gives the dial a shape.
              decoration: look.on(
                ApplianceSurfaceDecoration.key(c, circle: true),
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ApplianceProgressRing(
                      value: turning ? null : details.progress.clamp(0.0, 1.0),
                      size: 26,
                      stroke: 3,
                    ),
                    // A pill or a bar keeps within the ring.
                    ApplianceLamp(
                      lit: mode == RawRefreshIndicatorMode.armed || turning,
                      size: applianceLampFit(
                        theme.lamp.form,
                        6,
                        26 - 2 * 3 - 2 * ApplianceSpacing.tight,
                      ),
                      color: look.foregroundColor,
                    ),
                  ],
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

/// A tree: rows indented by their depth, a chevron turning on those that
/// open, the one chosen lit as a key pressed into the panel. One tab stop:
/// the arrows walk and open it.
///
/// ```dart
/// ApplianceTree<String>(controller: RawTreeController<String>(roots: const ['Kitchen'], childrenOf: (node) => const []), labelOf: (node) => node)
/// ```
class ApplianceTree<T extends Object> extends StatelessWidget {
  /// A tree view of [controller].
  const ApplianceTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.itemBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, and which are open and chosen; yours to dispose.
  final RawTreeController<T> controller;

  /// A node's words: drawn in Appliance's print unless [itemBuilder] draws
  /// the row, and read by a screen reader and the type-ahead either way.
  final String Function(T node) labelOf;

  /// What a node's row holds after its hinge, in its `states` (selected when
  /// chosen), laid out as given; null: [labelOf]'s words.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  itemBuilder;

  /// Opens a node (Enter, a press).
  final ValueChanged<T>? onActivate;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.treeStyle] and then
  /// [ApplianceThemeData.tableStyle]: foreground.
  ///
  /// Reads only `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).treeStyle,
      ApplianceTheme.of(context).tableStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final lit = item.selected || item.states.contains(WidgetState.pressed);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: ApplianceSpacing.hair),
          child: AnimatedApplianceSurface(
            // A style's corners, rim and relief on each row's highlight.
            decoration: applianceCornersOn(
              look.borderOn(
                ApplianceSurfaceDecoration(
                  top: lit ? c.keyDownTop : c.keyDownTop.withValues(alpha: 0),
                  bottom: lit
                      ? c.keyDownBottom
                      : c.keyDownBottom.withValues(alpha: 0),
                  lift: lit ? -0.5 : 0,
                  radius: BorderRadius.circular(theme.radiusSmallKey),
                  foreground: look.foregroundColor ?? c.text,
                  focus: item.states.contains(WidgetState.focused)
                      ? c.focus
                      : c.focus.withValues(alpha: 0),
                ),
              ),
              look,
            ),
            // Every depth the same height: a control's, growing with large
            // text so the words stay inside the row and its highlight.
            child: ConstrainedBox(
              constraints: look.boxOf(
                BoxConstraints(minHeight: theme.controlHeight - 4),
              ),
              child: Padding(
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      vertical: ApplianceSpacing.tight,
                    ),
                child: Row(
                  children: [
                    SizedBox(width: item.row.depth * 20.0),
                    SizedBox(
                      width: 36,
                      child: item.hasChildren
                          ? GestureDetector(
                              onTap: item.toggle,
                              behavior: HitTestBehavior.opaque,
                              child: Center(
                                child: ApplianceSpringValue(
                                  value: item.expanded ? 1 : 0,
                                  spring: applianceSpringOf(
                                    ApplianceTheme.of(context).motion.lid,
                                  ),
                                  builder: (context, v, _) =>
                                      _Hinge(turn: v, color: c.textMuted),
                                ),
                              ),
                            )
                          : null,
                    ),
                    Expanded(
                      child: switch (itemBuilder) {
                        final build? => DefaultTextStyle.merge(
                          style: look.text(
                            theme.textTheme.body.copyWith(
                              color: c.text,
                              fontWeight: item.selected
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                          child: build(context, item.row.node, {
                            if (item.selected) WidgetState.selected,
                          }),
                        ),
                        null => RawCapCenter(
                          capHeightFactor: theme.capHeightFactor,
                          child: Text(
                            labelOf(item.row.node),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: look.text(
                              theme.textTheme.body.copyWith(
                                color: c.text,
                                fontWeight: item.selected
                                    ? FontWeight.w600
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      },
                    ),
                    if (item.selected) ...[
                      const ApplianceLamp(lit: true),
                      const SizedBox(width: ApplianceSpacing.medium),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Where an [ApplianceTimelineEntry] stands.
enum ApplianceTimelineState {
  /// Done: its lamp lit.
  done,

  /// Under way: its lamp lit in a ring, its text in the print.
  current,

  /// To come: its lamp out.
  upcoming,
}

/// One entry of an [ApplianceTimeline].
@immutable
class ApplianceTimelineEntry {
  /// An entry headed [title].
  const ApplianceTimelineEntry({
    required this.title,
    this.detail,
    this.time,
    this.state = ApplianceTimelineState.done,
  });

  /// Its heading: a [Text] in Appliance's print, or any widget as given.
  final Widget title;

  /// A line under it.
  final Widget? detail;

  /// When ("Mon 16 Nov, 09:40"), set at the heading's end.
  final Widget? time;

  /// Where it stands.
  final ApplianceTimelineState state;
}

/// A timeline: lamps down one seam, an entry beside each: the entries done
/// lit, the one under way lit in a ring, those to come out. An order's
/// tracking reads as one.
///
/// ```dart
/// ApplianceTimeline(entries: const [ApplianceTimelineEntry(title: Text('Ordered'), time: Text('Mon 09:40')), ApplianceTimelineEntry(title: Text('Out for delivery'), state: ApplianceTimelineState.current)])
/// ```
class ApplianceTimeline extends StatelessWidget {
  /// A timeline of [entries], the first at the top.
  const ApplianceTimeline({super.key, required this.entries, this.style});

  /// The entries.
  final List<ApplianceTimelineEntry> entries;

  static const double _rail = 28;

  /// Its style, over [ApplianceThemeData.listTileStyle]: textStyle (titles).
  ///
  /// `depth` and `shadows` don't apply: its rings are printed on the panel.
  ///
  /// Reads only `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).listTileStyle,
    ], const {});
    // Each entry's ring: round, 22 across, unless a style sizes or shapes
    // it.
    final ring = look.squareOf(22);
    final outer = applianceOuterCorners(
      ApplianceTheme.of(context),
      look,
      ring / 2,
      Directionality.of(context),
    );
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final headingStrut = StrutStyle.fromTextStyle(look.text(t.body));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          Semantics(
            container: true,
            label: [
              ?applianceTextOf(e.title),
              ?applianceTextOf(e.detail),
              ?applianceTextOf(e.time),
              switch (e.state) {
                ApplianceTimelineState.done => 'done',
                ApplianceTimelineState.current => 'under way',
                ApplianceTimelineState.upcoming => 'to come',
              },
            ].join(', '),
            child: ExcludeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: _rail,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          if (i < entries.length - 1)
                            Positioned(
                              top: 11,
                              bottom: 0,
                              child: Container(
                                width: 2,
                                color:
                                    entries[i + 1].state ==
                                        ApplianceTimelineState.upcoming
                                    ? c.seamShade
                                    : c.signal,
                              ),
                            ),
                          if (i > 0)
                            Positioned(
                              top: 0,
                              height: 11,
                              child: Container(
                                width: 2,
                                color:
                                    e.state == ApplianceTimelineState.upcoming
                                    ? c.seamShade
                                    : c.signal,
                              ),
                            ),
                          Container(
                            width: ring,
                            height: ring,
                            decoration: BoxDecoration(
                              shape: outer == null
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              borderRadius: outer,
                              color: c.surface,
                              border: Border.all(
                                color: e.state == ApplianceTimelineState.current
                                    ? look.side?.color ?? c.signal
                                    : c.seamShade,
                                width: look.side?.width ?? 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            // A pill or a bar keeps within the ring.
                            child: ApplianceLamp(
                              lit: e.state != ApplianceTimelineState.upcoming,
                              size: applianceLampFit(
                                ApplianceTheme.of(context).lamp.form,
                                10 * ring / 22,
                                ring - 2 * ApplianceSpacing.tight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ApplianceSpacing.medium),
                    Expanded(
                      child: Padding(
                        padding:
                            look.padding(Directionality.of(context)) ??
                            EdgeInsets.only(
                              bottom: i == entries.length - 1
                                  ? 0
                                  : ApplianceSpacing.large,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: ApplianceSpacing.small,
                                children: [
                                  applianceSlot(
                                    e.title,
                                    look
                                        .text(t.body)
                                        .copyWith(
                                          color:
                                              e.state ==
                                                  ApplianceTimelineState
                                                      .upcoming
                                              ? c.textMuted
                                              : c.text,
                                          fontWeight:
                                              e.state ==
                                                  ApplianceTimelineState.current
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                    (words, style) => Text(
                                      words,
                                      strutStyle: headingStrut,
                                      style: style,
                                    ),
                                  ),
                                  if (e.time case final time?)
                                    applianceSlot(
                                      time,
                                      t.secondary.copyWith(color: c.textMuted),
                                      (words, style) => Text(
                                        words,
                                        strutStyle: headingStrut,
                                        style: style,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (e.detail case final detail?)
                              applianceSlot(
                                detail,
                                t.secondary.copyWith(color: c.textMuted),
                                (words, style) => Text(words, style: style),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}
