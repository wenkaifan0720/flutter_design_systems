/// A ruled table of records, sorted by its headings, on ui_core's data table.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme.dart';
import '../../parts/cap_center.dart';
import '../checkbox/checkbox.dart';
import '../../localizations.dart';

import '../../parts/end_glyph.dart';
import '../../style.dart';
import '../../parts/styled.dart';
import '../../parts/corners.dart';

export 'package:ui_core/ui_core.dart'
    show RawSortDirection, RawDataColumn, RawDataTableController;

/// A ruled table of records (a month's entries, a statement): the headings
/// in the small capitals over the dark rule, each a press that sorts by it
/// (its arrow saying which way), the rows ruled under in the body typeface with
/// numeric columns in the figures' surface at their end. A row is a press that
/// selects it when [selectable] (its box drawn at its start, filled when
/// chosen; the box over the headings chooses the page), else opens it with
/// [onActivate]. When columns cannot fit whole words, the other fields appear
/// below the first text field with their column labels. The arrow keys move
/// along the rows, one tab stop for all
/// of them. [controller] holds the rows, the sort and the selection.
///
/// ```dart
/// LedgerDataTable<({String title, String amount})>(controller: table, cellText: (e, column) => column.id == 'amount' ? e.amount : e.title)
/// ```
class LedgerDataTable<R> extends StatelessWidget {
  /// The rows of [controller]'s page under its headings.
  const LedgerDataTable({
    required this.controller,
    required this.cellText,
    this.selectable = true,
    this.onActivate,
    this.style,
    super.key,
  });

  /// The rows, the columns and the table's view of them; the caller's.
  final RawDataTableController<R> controller;

  /// What a row says in a column.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// Whether a press selects rows.
  final bool selectable;

  /// A row's Enter, or its press when the table does not select.
  final ValueChanged<R>? onActivate;

  /// Its look, over `components.dataTable`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<Object?>.has('cellText', cellText));
    properties
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final so = LedgerStyleOf([style, t.components.dataTable], const {});
    AlignmentDirectional side(bool numeric) => numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          final columns = controller.columns;
          final wordColumns = columns.where((column) => !column.numeric).length;
          final weight = wordColumns * 3 + (columns.length - wordColumns) * 2;
          final gaps =
              math.max(0, columns.length - (selectable ? 0 : 1)) *
                  LedgerSpacing.s12 +
              (selectable ? _box : 0);
          final room = math.max(0.0, box.maxWidth - gaps);
          final unit = box.hasBoundedWidth && weight > 0 ? room / weight : 0.0;
          final amounts = <int, double>{};
          final painter = TextPainter(
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          );
          double measure(String value, TextStyle style) {
            painter.text = TextSpan(text: value, style: style);
            painter.layout();
            return painter.width.ceilToDouble();
          }

          final rows = controller.pageRows;
          var wordWidth = 0.0;
          final breaks = RegExp(r'\s+');
          for (final (index, column) in columns.indexed) {
            if (!column.numeric) {
              for (final row in rows) {
                for (final word in cellText(row, column).split(breaks)) {
                  wordWidth = math.max(wordWidth, measure(word, t.body));
                }
              }
              continue;
            }
            var width = measure(
              upperCaseFor(column.label, Localizations.maybeLocaleOf(context)),
              t.tag,
            );
            if (controller.sortColumn == column.id) {
              width += LedgerSpacing.s4 + LedgerIconSize.i14;
            }
            for (final row in rows) {
              width = math.max(
                width,
                measure(cellText(row, column), t.figureSmall),
              );
            }
            amounts[index] = math.max(width, unit * 2);
          }
          painter.dispose();
          final amountWidth = amounts.values.fold(0.0, (a, b) => a + b);
          final stacked =
              box.hasBoundedWidth &&
              wordColumns > 0 &&
              room - amountWidth < wordColumns * wordWidth;
          final minimum = gaps + amountWidth + wordColumns * scaler.scale(32);
          final tableWidth = box.hasBoundedWidth
              ? math.max(box.maxWidth, minimum)
              : minimum;
          Widget flexed(int index, Widget child) => amounts.containsKey(index)
              ? SizedBox(width: amounts[index], child: child)
              : Expanded(child: child);
          final firstText = columns.indexWhere((column) => !column.numeric);
          Widget stackedCells(List<Widget> cells) => Padding(
            padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LedgerSpacing.s4,
              children: [
                cells[firstText],
                for (final (i, cell) in cells.indexed)
                  if (i != firstText)
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: LedgerSpacing.s8,
                      children: [
                        Text(
                          upperCaseFor(
                            columns[i].label,
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: columns[i].label,
                          style: so.textStyleOver(
                            t.tag.colored(t.textSecondary),
                          ),
                        ),
                        if (columns[i].numeric)
                          FittedBox(fit: BoxFit.scaleDown, child: cell)
                        else
                          cell,
                      ],
                    ),
              ],
            ),
          );
          final table = RawDataTable<R>(
            controller: controller,
            selectable: selectable,
            onActivate: onActivate,
            headerBuilder: (context, column, sort, states) {
              final hot =
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed);
              // The heading's press spans its column; its words keep to a side.
              return ConstrainedBox(
                constraints: so.sized(const BoxConstraints(minHeight: _row)),
                child: Align(
                  alignment: side(column.numeric),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: LedgerSpacing.s4,
                    children: [
                      Flexible(
                        child: ledgerCapCenter(
                          t.tag,
                          Text(
                            upperCaseFor(
                              column.label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: column.label,
                            style: so.textStyleOver(
                              t.tag.colored(
                                hot || sort != null
                                    ? t.textPrimary
                                    : t.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (sort != null)
                        LedgerRoleGlyph(
                          sort == RawSortDirection.ascending
                              ? RawGlyph.sortAscending
                              : RawGlyph.sortDescending,
                          sort == RawSortDirection.ascending
                              ? LucideIcons.arrowUp
                              : LucideIcons.arrowDown,
                          size: so.iconSize ?? LedgerIconSize.i14,
                          color: so.foregroundColor ?? t.textPrimary,
                        ),
                    ],
                  ),
                ),
              );
            },
            headerRowBuilder: (context, cells) => DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      so.side ??
                      BorderSide(color: so.sideColor ?? t.headRule, width: 1.5),
                ),
              ),
              child: Row(
                spacing: LedgerSpacing.s12,
                children: [
                  if (selectable)
                    RawTapTargetPadding(
                      minSize: so.tapTargetSize ?? const Size.square(_box),
                      child: LedgerCheckbox(
                        value: switch (controller.pageSelection) {
                          RawDataTableSelection.all => true,
                          RawDataTableSelection.none => false,
                          _ => null,
                        },
                        tristate: true,
                        semanticLabel: LedgerLocalizations.of(context)
                            .choosePage,
                        onChanged: (_) => controller.togglePage(),
                      ),
                    ),
                  if (stacked)
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: LedgerSpacing.s8,
                        children: [
                          for (final cell in cells) IntrinsicWidth(child: cell),
                        ],
                      ),
                    )
                  else
                    for (final (i, h) in cells.indexed) flexed(i, h),
                ],
              ),
            ),
            cellBuilder: (context, row, column) {
              final style = column.numeric ? t.figureSmall : t.body;
              return ledgerCapCenter(
                style,
                Text(
                  cellText(row, column),
                  softWrap: !column.numeric,
                  textAlign: column.numeric
                      ? (rtl ? TextAlign.left : TextAlign.right)
                      : null,
                  style: so.textStyleIn(
                    style,
                    so.foregroundColor ?? t.textPrimary,
                  ),
                ),
              );
            },
            rowBuilder: (context, row, cells) {
              final focused = row.states.contains(WidgetState.focused);
              final hot =
                  row.states.contains(WidgetState.hovered) ||
                  row.states.contains(WidgetState.pressed);
              final line = LedgerStyleOf(
                [style, t.components.dataTable],
                {...row.states, if (row.selected) WidgetState.selected},
              );
              return AnimatedContainer(
                duration: LedgerMotion.of(context).fastDuration,
                constraints: line.sized(const BoxConstraints(minHeight: _row)),
                padding: line.padding(Directionality.of(context)),
                foregroundDecoration: focused
                    ? BoxDecoration(
                        border: Border.all(color: t.textPrimary, width: 1.5),
                      )
                    : null,
                decoration: BoxDecoration(
                  color:
                      line.backgroundColor ??
                      (row.selected
                          ? t.selectedFill
                          : hot
                          ? t.surfaceAlt
                          : null),
                  borderRadius: ledgerGivesCorners(line)
                      ? ledgerRadius(t, line, RawCorner.none)
                      : null,
                  border: Border(
                    bottom: BorderSide(color: line.sideColor ?? t.hairline),
                  ),
                ),
                child: Row(
                  spacing: LedgerSpacing.s12,
                  children: [
                    if (selectable)
                      // The row is the press; its box only says it is chosen.
                      ExcludeSemantics(
                        child: IgnorePointer(
                          child: SizedBox(
                            width: _box,
                            child: Center(
                              child: LedgerCheckbox(
                                value: row.selected,
                                onChanged: (_) {},
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (stacked)
                      Expanded(child: stackedCells(cells))
                    else
                      for (final (i, c) in cells.indexed)
                        flexed(
                          i,
                          Align(
                            alignment: side(controller.columns[i].numeric),
                            child: c,
                          ),
                        ),
                  ],
                ),
              );
            },
          );
          if (stacked || (box.hasBoundedWidth && tableWidth == box.maxWidth)) {
            return table;
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: tableWidth, child: table),
          );
        },
      ),
    );
  }

  static const double _row = 44;
  static const double _box = 44;
}
