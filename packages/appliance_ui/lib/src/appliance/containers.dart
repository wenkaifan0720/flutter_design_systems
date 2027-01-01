/// Components that hold or arrange others: [ApplianceDisclosure] and
/// [ApplianceAccordion], [ApplianceTable] and [ApplianceDataTable],
/// [ApplianceScrollArea], [ApplianceSplitView], [ApplianceCarousel],
/// [ApplianceReorderableList], [ApplianceSwipeActions], [ApplianceRefresh],
/// [ApplianceTree] and [ApplianceTimeline].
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
import 'shared/backlight.dart';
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

/// An arrow that turns from pointing to the end ([turn] 0) to pointing down
/// ([turn] 1).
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

/// A row that opens to show more below it. Give [open] and [onChanged], or let
/// it keep its state by itself, from [initiallyOpen].
///
/// In an [ApplianceAccordion] it needs a [value], and the accordion holds which
/// ones are open.
///
/// ```dart
/// ApplianceDisclosure(title: const Text('Care and cleaning'), child: const Text('Descale monthly.'))
/// ```
class ApplianceDisclosure extends StatefulWidget {
  /// A row with [title] that opens to show [child].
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

  /// The title of the row.
  final Widget title;

  /// A second line under the title.
  final Widget? subtitle;

  /// What shows when it is open.
  final Widget child;

  /// Whether it is open; null keeps the state inside.
  final bool? open;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onChanged;

  /// Whether it is open at first, when [open] is null.
  final bool initiallyOpen;

  /// What stands for it in an [ApplianceAccordion]; null for one on its own.
  final Object? value;

  /// The level of its title as a heading for a screen reader, from 1 to 6. With
  /// null it is a heading without a level in an [ApplianceAccordion], and none
  /// on its own.
  final int? headingLevel;

  /// The style of the row, over [ApplianceThemeData.listTileStyle].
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

/// Several [ApplianceDisclosure]s on one panel, each with a
/// [ApplianceDisclosure.value]. One or, with [multiple], several can be open.
/// Give [expanded], or let it keep them by itself, from [initiallyExpanded].
///
/// While a row has the focus, the up and down arrow keys, Home and End move
/// between the rows.
///
/// ```dart
/// ApplianceAccordion<String>(multiple: false, initiallyExpanded: const {'care'}, children: const [ApplianceDisclosure(value: 'care', title: Text('Care and cleaning'), child: Text('Descale monthly.')), ApplianceDisclosure(value: 'parts', title: Text('Spare parts'), child: Text('Order filters online.'))])
/// ```
class ApplianceAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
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

  /// The [ApplianceDisclosure]s, in order, each with a value.
  final List<Widget> children;

  /// The values of the open ones; null keeps them inside.
  final Set<T>? expanded;

  /// The values of those open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open ones after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the open one can be closed, so that none is open.
  final bool collapsible;

  /// The style of the panel, over [ApplianceThemeData.panelStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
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
  /// A column with the heading [label].
  const ApplianceTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The heading: a [Text], shown in capitals, or any widget.
  final Widget label;

  /// Whether it holds numbers, which stand at the end and line up.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// The heading of a column.
Widget _heading(BuildContext context, Widget label, {bool numeric = false}) {
  final theme = ApplianceTheme.of(context);
  return applianceSlot(
    label,
    theme.textTheme.legend.copyWith(color: theme.colors.textMuted),
    (words, style) => Text(
      upperCaseFor(words, Localizations.maybeLocaleOf(context)),
      semanticsLabel: words,
      textAlign: numeric ? TextAlign.end : TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}

/// The text of a cell.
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

/// A table with a line between the rows. For sorting and selection, use
/// [ApplianceDataTable].
///
/// ```dart
/// ApplianceTable(columns: const [ApplianceTableColumn(Text('Item')), ApplianceTableColumn(Text('Price'), numeric: true)], rows: const [['Kettle', '£48.00'], ['Toaster', '£36.00']])
/// ```
class ApplianceTable extends StatelessWidget {
  /// A table with [rows] in [columns].
  const ApplianceTable({
    super.key,
    required this.columns,
    required this.rows,
    this.cellBuilder,
    this.style,
  });

  /// The columns, in order.
  final List<ApplianceTableColumn> columns;

  /// The rows, each with a text for every column.
  final List<List<String>> rows;

  /// Builds the content of a cell in place of its text; null shows the text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// Its style, over [ApplianceThemeData.tableStyle].
  ///
  /// Uses only `side`, `padding` and `textStyle`.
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

/// The arrows of a column that can be sorted: the one for its order is lit, and
/// both are faint when it isn't sorted.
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

/// A table whose rows can be sorted by a press on a heading, selected and
/// opened. A [RawDataTableController] holds the rows, the columns, the order
/// and the selection.
///
/// The rows are one Tab stop: the arrow keys move between them, Space selects
/// one and Enter opens one.
///
/// ```dart
/// ApplianceDataTable<String>(controller: RawDataTableController<String>(rows: const ['Kettle'], columns: [RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (row) => row)]), cellText: (row, column) => row)
/// ```
class ApplianceDataTable<R> extends StatelessWidget {
  /// A table for [controller], with the text of each cell from [cellText].
  const ApplianceDataTable({
    super.key,
    required this.controller,
    required this.cellText,
    this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.rowLabel,
    this.style,
  });

  /// The rows, columns, order, selection and page. You create it and dispose
  /// it.
  final RawDataTableController<R> controller;

  /// The text of a cell, which a screen reader reads also when [cellBuilder]
  /// draws the cell.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// Builds the content of a cell in place of its text; null shows [cellText].
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)?
  cellBuilder;

  /// Builds what shows below a row when it is opened, by the arrow at its start
  /// or the arrow keys; null for a row without more. Rows stay open when the
  /// table is sorted or shows another page.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be selected, with a checkbox in each.
  final bool selectable;

  /// Called when the user opens a row: with Enter, or with a press when rows
  /// can't be selected.
  final ValueChanged<R>? onActivate;

  /// The name of a row for a screen reader, read at its checkbox.
  final String Function(R row)? rowLabel;

  /// Its style, over [ApplianceThemeData.tableStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ApplianceStyle? style;

  static const double _box = 48;
  static const double _opener = 40;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    // The cells' room and words, at rest.
    final cellStyle = RawStyleOf([style, theme.tableStyle], const {});
    final opens = detailBuilder != null;
    Widget cells(List<Widget> cells, {Widget? lead, Widget? opener}) => Row(
      children: [
        if (opens) SizedBox(width: _opener, child: opener),
        if (selectable) SizedBox(width: _box, child: lead),
        for (final cell in cells) Expanded(child: cell),
      ],
    );
    return RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      motion: theme.motion.lid,
      // Sunk under its row, as the inside of a drawer.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(ApplianceSpacing.tight),
            child: ApplianceSurface(
              decoration: ApplianceSurfaceDecoration.well(
                c,
                radius: theme.radiusWell,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  // In line with the first cell's words.
                  start:
                      _opener - ApplianceSpacing.tight + ApplianceSpacing.small,
                  end: ApplianceSpacing.regular,
                  top: ApplianceSpacing.medium,
                  bottom: ApplianceSpacing.medium,
                ),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.secondary.copyWith(color: c.text),
                  child: detail,
                ),
              ),
            ),
          ),
        ),
      ),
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
              radius: BorderRadius.circular(
                applianceTightCorner(theme, ApplianceSpacing.tight),
              ),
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
                radius: BorderRadius.circular(
                  applianceTightCorner(theme, ApplianceSpacing.tight),
                ),
                foreground: c.text,
                focus: row.states.contains(WidgetState.focused)
                    ? c.focus
                    : c.focus.withValues(alpha: 0),
              ),
            ),
            child: cells(
              rowCells,
              opener: _open(context, row),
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

  // The chevron a press opens the row by; a row with nothing inside keeps its room.
  // The row itself says whether it is open.
  Widget? _open(BuildContext context, RawDataRowDetails<R> row) =>
      switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: SizedBox(
                height: 36,
                child: Center(
                  child: applianceGlyph(
                    context,
                    row.isExpanded ? RawGlyph.expand : RawGlyph.chevronEnd,
                    size: 18,
                    color: ApplianceTheme.of(context).colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      );
  }
}

/// A scroll view with a scroll bar beside it that can be dragged. It can have
/// the focus, and the arrow and Page keys scroll it.
///
/// Without a [controller] it makes one and gives it to [child] as its
/// [PrimaryScrollController]; a scroll view there without a controller of its
/// own uses it.
///
/// ```dart
/// ApplianceScrollArea(child: ListView(children: const [Text('Flour')]))
/// ```
class ApplianceScrollArea extends StatefulWidget {
  /// A scroll bar beside [child].
  const ApplianceScrollArea({
    super.key,
    this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The controller, which the scroll view in [child] must use too; you create
  /// it and dispose it. Null creates one.
  final ScrollController? controller;

  /// The scroll view.
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the scroll bar's thumb, over
  /// [ApplianceThemeData.scrollAreaStyle].
  ///
  /// Doesn't use `padding`, `textStyle`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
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
      // With the keys in it the area is backlit, as a display is: no line
      // round it.
      frameBuilder: (context, states, area) => ApplianceBacklit(
        lit: states.contains(WidgetState.focused),
        radius: ApplianceTheme.of(context).radiusSmallKey,
        child: area,
      ),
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

/// Two panes with a handle between them that sets how they share the space. The
/// arrow keys move it too.
///
/// ```dart
/// ApplianceSplitView(first: const Text('Orders'), second: const Text('Order 1042'))
/// ```
class ApplianceSplitView extends StatelessWidget {
  /// [first] and [second] side by side, or one above the other with a vertical
  /// [axis].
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

  /// The pane at the start or the top.
  final Widget first;

  /// The pane at the end or the bottom.
  final Widget second;

  /// Whether the panes stand side by side or one above the other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1; null keeps it inside.
  final double? fraction;

  /// The share of the first pane at first, when [fraction] is null.
  final double initialFraction;

  /// Called with the new share of the first pane.
  final ValueChanged<double>? onChanged;

  /// The least width or height of the first pane.
  final double minFirst;

  /// The least width or height of the second pane.
  final double minSecond;

  /// The name of the handle for a screen reader; null says "Resize" in the
  /// user's language.
  final String? semanticLabel;

  /// The style of the handle, over [ApplianceThemeData.splitViewStyle].
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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

/// A carousel: one slide at a time, with buttons and a light for each slide
/// below. A swipe and the arrow keys change the slide too.
///
/// ```dart
/// ApplianceCarousel(itemCount: 3, height: 180, itemBuilder: (context, i) => Text('Slide $i'))
/// ```
class ApplianceCarousel extends StatelessWidget {
  /// A carousel with [itemCount] slides.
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

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The height of the slides.
  final double height;

  /// Whether the first slide follows the last.
  final bool loop;

  /// Controls the carousel from outside, as a [PageController] does a
  /// [PageView]: [RawCarouselController.nextPage] and
  /// [RawCarouselController.animateToPage] change the slide, and
  /// [RawCarouselController.page] is the current one. You create it and dispose
  /// it.
  ///
  /// ```dart
  /// ApplianceCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.displayStyle]; the slides follow its
  /// corners.
  ///
  /// Doesn't use `foregroundColor` and `textStyle`.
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

/// An arrow that points back or forward.
class _Arrow extends StatelessWidget {
  const _Arrow({this.back = false});

  final bool back;

  @override
  Widget build(BuildContext context) {
    return ApplianceTheme.of(context).glyphs
        .build(context, back ? RawGlyph.chevronStart : RawGlyph.chevronEnd);
  }
}

/// The handle of a row that can be moved.
class _Grip extends StatelessWidget {
  const _Grip({this.lit = false});

  /// Whether the keyboard holds it.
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

/// A list whose rows can be moved: by the handle at their end, by a long press
/// on a phone, or with the keyboard. A screen reader has actions to move a row
/// up and down.
///
/// ```dart
/// ApplianceReorderableList<String>(items: const ['Milk', 'Eggs'], labelOf: (item) => item, onReorder: (from, to) {}, title: (item) => item)
/// ```
class ApplianceReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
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

  /// Called with the index a row had and its new one.
  final void Function(int from, int to) onReorder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// The title of a row; [itemBuilder] comes before it.
  final String Function(T item)? title;

  /// A second line under the title; null for none.
  final String? Function(T item)? subtitle;

  /// Builds the content of a row; null shows [title] and [subtitle].
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Whether it is as high as its rows, as in another scroll view.
  final bool shrinkWrap;

  /// The style of a row, over [ApplianceThemeData.reorderableListStyle].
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

/// An action of [ApplianceSwipeActions].
///
/// ```dart
/// ApplianceSwipeAction(label: const Text('Remove'), isDestructiveAction: true, onPressed: () {})
/// ```
@immutable
class ApplianceSwipeAction {
  /// An action with [label].
  const ApplianceSwipeAction({
    required this.label,
    required this.onPressed,
    this.isDestructiveAction = false,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Called when it is pressed, or when the row was swiped all the way.
  final VoidCallback onPressed;

  /// Whether the action destroys something; it is then in the danger colour.
  final bool isDestructiveAction;
}

/// A row that shows actions when it is swiped. A swipe all the way runs the
/// action nearest to the edge. A screen reader has the actions too.
///
/// ```dart
/// ApplianceSwipeActions(endActions: [ApplianceSwipeAction(label: const Text('Remove'), isDestructiveAction: true, onPressed: () {})], child: const ApplianceListTile(title: Text('Kettle')))
/// ```
class ApplianceSwipeActions extends StatelessWidget {
  /// [child] with [startActions] and [endActions] behind it.
  const ApplianceSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row, as an [ApplianceListTile].
  final Widget child;

  /// The actions that a swipe towards the end shows.
  final List<ApplianceSwipeAction> startActions;

  /// The actions that a swipe towards the start shows.
  final List<ApplianceSwipeAction> endActions;

  /// The style of the actions, over [ApplianceThemeData.swipeActionsStyle]. One
  /// that destroys something keeps the danger colour.
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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
      actionExtent: _SwipedWords.width,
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
          child: _SwipedWords(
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

/// The words of an action behind a row. They have the place they will have when
/// the row is open, and the row uncovers them: in the room that shows they would
/// be broken letter by letter. Words too long for it are set smaller.
class _SwipedWords extends StatelessWidget {
  const _SwipedWords({required this.child});

  /// The width of an action.
  static const double width = 88;

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: OverflowBox(
      minWidth: width,
      maxWidth: width,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ApplianceSpacing.tight,
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}

/// Refreshes a list when it is pulled down. A ring shows how far, and turns
/// while [onRefresh] runs.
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

  /// Refreshes the content; the ring turns until the Future completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The style of the ring, over [ApplianceThemeData.refreshStyle];
  /// `foregroundColor` is for its light.
  ///
  /// Doesn't use `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(ApplianceSpacing.small),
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
                          value: turning
                              ? null
                              : details.progress.clamp(0.0, 1.0),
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
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// A tree: rows that open to show others below them, as folders. It is one Tab
/// stop; the arrow keys move between the rows and open and close them.
///
/// ```dart
/// ApplianceTree<String>(controller: RawTreeController<String>(roots: const ['Kitchen'], childrenOf: (node) => const []), labelOf: (node) => node)
/// ```
class ApplianceTree<T extends Object> extends StatelessWidget {
  /// A tree for [controller].
  const ApplianceTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.itemBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, with which ones are open and selected. You create it and
  /// dispose it.
  final RawTreeController<T> controller;

  /// The text of a node, which a screen reader reads also when [itemBuilder]
  /// draws the row. Typing it jumps to the node.
  final String Function(T node) labelOf;

  /// Builds the content of a row after its arrow, for its states; null shows
  /// [labelOf].
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  itemBuilder;

  /// Called when the user opens a node: with Enter, or with a press on one
  /// without children.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.treeStyle] and
  /// [ApplianceThemeData.tableStyle].
  ///
  /// Doesn't use `backgroundColor`.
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

/// The state of an [ApplianceTimelineEntry].
enum ApplianceTimelineState {
  /// Done, with its light on.
  done,

  /// The current one, with its light on in a ring.
  current,

  /// Still to come, with its light off.
  upcoming,
}

/// An entry of an [ApplianceTimeline].
@immutable
class ApplianceTimelineEntry {
  /// An entry with [title].
  const ApplianceTimelineEntry({
    required this.title,
    this.detail,
    this.time,
    this.state = ApplianceTimelineState.done,
    this.mark,
  });

  /// The title: a [Text] or any widget.
  final Widget title;

  /// A line under the title.
  final Widget? detail;

  /// When it happened, as "Mon 16 Nov, 09:40", after the title.
  final Widget? time;

  /// Whether it is done, current or still to come.
  final ApplianceTimelineState state;

  /// A small widget in place of the light, 20 wide, as an `ApplianceWorkMark`.
  /// A screen reader then reads its text in place of [state].
  final Widget? mark;
}

/// A timeline: entries below each other, each with a light that shows whether
/// it is done, as for the delivery of an order.
///
/// ```dart
/// ApplianceTimeline(entries: const [ApplianceTimelineEntry(title: Text('Ordered'), time: Text('Mon 09:40')), ApplianceTimelineEntry(title: Text('Out for delivery'), state: ApplianceTimelineState.current)])
/// ```
class ApplianceTimeline extends StatelessWidget {
  /// A timeline of [entries], the first at the top.
  const ApplianceTimeline({super.key, required this.entries, this.style});

  /// The entries, in order.
  final List<ApplianceTimelineEntry> entries;

  static const double _rail = 28;

  /// Its style, over [ApplianceThemeData.listTileStyle].
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor`, `sideColor`, `depth` and
  /// `shadows`.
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
    final words = ApplianceLocalizations.of(context);
    final marked = MediaQuery.textScalerOf(context).scale(20);
    final rail = entries.any((e) => e.mark != null)
        ? math.max(_rail, marked + 8)
        : _rail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          _entrySemantics(
            e,
            [
              ?applianceTextOf(e.title),
              ?applianceTextOf(e.detail),
              ?applianceTextOf(e.time),
              switch (e.state) {
                ApplianceTimelineState.done => words.doneLabel,
                ApplianceTimelineState.current => words.underWayLabel,
                ApplianceTimelineState.upcoming => words.toComeLabel,
              },
            ].join(', '),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: rail,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (i < entries.length - 1)
                          Positioned(
                            top: e.mark == null ? 11 : marked + 3,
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
                            height: e.mark == null ? 11 : 0,
                            child: Container(
                              width: 2,
                              color: e.state == ApplianceTimelineState.upcoming
                                  ? c.seamShade
                                  : c.signal,
                            ),
                          ),
                        if (e.mark case final mark?)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: ApplianceSpacing.hair,
                            ),
                            child: mark,
                          )
                        else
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
                                                ApplianceTimelineState.upcoming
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
      ],
    );
  }

  // One entry's words: composed for it, or its own with its mark's.
  static Widget _entrySemantics(
    ApplianceTimelineEntry entry,
    String words,
    Widget child,
  ) => entry.mark == null
      ? Semantics(
          container: true,
          label: words,
          child: ExcludeSemantics(child: child),
        )
      : MergeSemantics(child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}
