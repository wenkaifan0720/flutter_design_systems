import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'table.dart';

/// A column of an [AntDataTable].
///
/// {@category Data}
typedef AntDataColumn<R> = RawDataColumn<R>;

/// The rows of an [AntDataTable], their order, the selected ones and the
/// current page.
///
/// {@category Data}
typedef AntDataTableController<R> = RawDataTableController<R>;

/// A table whose rows can be sorted, selected and shown in pages.
///
/// The arrow keys move between the rows and Space selects one. With
/// [detailBuilder] a row can open to show more. For the pages, put an
/// [AntPagination] below it.
///
/// For a table without all this, use an [AntTable], and for thousands of rows or
/// cells that people change an [AntDataGrid].
///
/// ```dart
/// AntDataTable<Project>(
///   controller: projects,
///   cellBuilder: (context, project, column) => switch (column.id) {
///     'name' => Text(project.name),
///     _ => Text('${project.hours}'),
///   },
/// )
/// ```
///
/// {@category Data}
class AntDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const AntDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.flexOf,
    this.size,
    this.bordered = false,
    this.selectAllLabel,
    this.style,
  });

  /// The rows and the columns.
  final AntDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, AntDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be selected. Each row then has a checkbox.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Builds what a row shows below it when it is open; null for a row that
  /// can't be opened. The [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The share of the width of a column; the same for all when null.
  final int Function(AntDataColumn<R> column)? flexOf;

  /// The size of the cells. When null, it is [AntSize.large], or
  /// [AntSize.middle] on a phone.
  final AntSize? size;

  /// Whether there are lines between the columns and a border around the table.
  final bool bordered;

  /// The name of the checkbox for all rows, for a screen reader; "Select all"
  /// in the app's language when null.
  final String? selectAllLabel;

  /// Its style, over [AntThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` are for the rows, and `padding` is that of a cell.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).tableStyle];
    final look = AntTableLook(
      AntPart(context, layers, const {}),
      size,
      bordered: bordered,
    );
    final part = look.part;
    // Tab goes through the box and the headings, then the rows.
    Widget table(double? inView) => FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          detailBuilder: detailBuilder,
          viewportWidth: inView,
          motion: const RawMotion.timed(
            duration: antMid,
            curve: antEaseInOut,
            reverseCurve: FlippedCurve(antEaseInOut),
          ),
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(look, detail, animation),
          mouseCursor: AntPart.cursor(layers),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(color: look.headFill),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(border: Border(bottom: look.line)),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (detailBuilder != null)
                      SizedBox(width: _openWidth(look)),
                    if (selectable)
                      SizedBox(
                        width: _box,
                        child: Center(
                          child: AntCheckbox(
                            value: switch (controller.pageSelection) {
                              RawDataTableSelection.all => true,
                              RawDataTableSelection.some => null,
                              RawDataTableSelection.none => false,
                            },
                            tristate: true,
                            semanticLabel:
                                selectAllLabel ??
                                RawWidgetsLocalizations.of(context)
                                    .selectAllButtonLabel,
                            onChanged: (_) => controller.togglePage(),
                          ),
                        ),
                      ),
                    Expanded(child: _across(cells, stretch: true)),
                  ],
                ),
              ),
            ),
          ),
          headerBuilder: (context, column, sort, states) =>
              _heading(look, AntPart(context, layers, states), column, sort),
          cellBuilder: (context, row, column) => look.divided(
            isLast: column == controller.columns.last,
            isHead: false,
            Padding(
              padding: look.cell + const EdgeInsets.only(bottom: 1),
              child: Builder(
                builder: (context) => look.aligned(
                  numeric: column.numeric,
                  style: DefaultTextStyle.of(context).style,
                  child: cellBuilder(context, row, column),
                ),
              ),
            ),
          ),
          rowBuilder: (context, row, cells) => _row(
            look,
            AntPart(context, layers, {
              ...row.states,
              if (row.selected) WidgetState.selected,
            }),
            row,
            cells,
          ),
        ),
      ),
    );
    return look.frame(
      child: LayoutBuilder(
        builder: (context, box) {
          final least = _least(context, look);
          if (box.maxWidth >= least) return table(null);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: least,
              child: table(part.isMobile ? box.maxWidth : null),
            ),
          );
        },
      ),
    );
  }

  static const double _box = 32;

  double _openWidth(AntTableLook look) => 16 + 2 * look.part.metrics.base;

  int _flex(AntDataColumn<R> column) => flexOf?.call(column) ?? 1;

  // The least width at which every column has room for its heading, and for a
  // word or two under it.
  double _least(BuildContext context, AntTableLook look) {
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: look.part.direction,
      textScaler: scaler,
      maxLines: 1,
    );
    final all = controller.columns.fold(0, (sum, c) => sum + _flex(c));
    var least = 0.0;
    for (final column in controller.columns) {
      painter
        ..text = TextSpan(text: column.label, style: look.head)
        ..layout();
      final words =
          painter.width +
          look.cell.horizontal +
          1 +
          (column.sortable ? scaler.scale(18) : 0);
      final need = math.max(words, scaler.scale(84));
      least = math.max(least, need * all / _flex(column));
    }
    painter.dispose();
    return least +
        (selectable ? _box : 0) +
        (detailBuilder == null ? 0 : _openWidth(look));
  }

  Widget _across(List<Widget> cells, {bool stretch = false}) => Row(
    crossAxisAlignment: stretch
        ? CrossAxisAlignment.stretch
        : CrossAxisAlignment.center,
    children: [
      for (final (i, column) in controller.columns.indexed)
        Expanded(flex: _flex(column), child: cells[i]),
    ],
  );

  Widget _row(
    AntTableLook look,
    AntPart part,
    RawDataRowDetails<R> row,
    List<Widget> cells,
  ) {
    final c = part.colors;
    final active = part.isHovered || part.isPressed;
    final Color fill;
    if (part.isSelected) {
      fill = active ? c.primary.bgHover : c.primary.bg;
    } else {
      fill = c.fillQuaternary.withValues(alpha: active ? null : 0);
    }
    final own = part.look.foregroundColor;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: Border(bottom: look.line)),
      child: AntSurface(
        face: AntFace(
          fill: fill,
          radius: 0,
          focus: part.isFocused,
          focusGap: -3,
        ),
        child: DefaultTextStyle(
          style: own == null ? look.words : look.words.copyWith(color: own),
          child: Row(
            children: [
              if (detailBuilder != null)
                SizedBox(
                  width: _openWidth(look),
                  child: switch (row.toggleExpanded) {
                    null => null,
                    final toggle => Center(
                      child: AntPlus(isOpen: row.isExpanded, onTap: toggle),
                    ),
                  },
                ),
              if (selectable)
                SizedBox(
                  width: _box,
                  // The row says that it is chosen, and takes the press: its
                  // box is for the eye.
                  child: Center(
                    child: ExcludeSemantics(
                      child: antCheckFace(
                        AntPart(part.context, [
                          AntTheme.of(part.context).checkboxStyle,
                        ], const {}),
                        value: part.isSelected,
                      ),
                    ),
                  ),
                ),
              Expanded(child: _across(_tinted(look, part, cells))),
            ],
          ),
        ),
      ),
    );
  }

  // The column the rows are sorted by has a pale ground.
  List<Widget> _tinted(AntTableLook look, AntPart part, List<Widget> cells) => [
    for (final (i, column) in controller.columns.indexed)
      if (column.id == controller.sortColumn && !part.isSelected)
        ColoredBox(color: look.headFill, child: cells[i])
      else
        cells[i],
  ];

  Widget _detail(
    AntTableLook look,
    Widget detail,
    Animation<double> animation,
  ) => SizeTransition(
    sizeFactor: animation,
    alignment: Alignment.topCenter,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: look.headFill,
        border: Border(bottom: look.line),
      ),
      child: Padding(
        padding: look.cell + const EdgeInsets.only(bottom: 1),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle(style: look.words, child: detail),
        ),
      ),
    ),
  );

  Widget _heading(
    AntTableLook look,
    AntPart part,
    AntDataColumn<R> column,
    RawSortDirection? sort,
  ) {
    final c = part.colors;
    final isLast = column == controller.columns.last;
    final sorted = sort != null;
    final over = column.sortable && (part.isHovered || part.isPressed);
    final fill = Color.alphaBlend(c.fillSecondary, c.container);
    final name = Row(
      mainAxisAlignment: column.numeric
          ? MainAxisAlignment.end
          : MainAxisAlignment.spaceBetween,
      spacing: 4,
      children: [
        Flexible(child: column.labelWidget ?? Text(column.label)),
        if (column.sortable)
          AntCarets(
            sort: sort,
            on: c.primary.base,
            // Darker as the heading is.
            off: over ? c.textSecondary : c.textQuaternary,
          ),
      ],
    );
    return AntSurface(
      face: AntFace(
        fill: sorted || over ? fill : fill.withValues(alpha: 0),
        radius: 0,
        focus: part.isFocused,
        focusGap: -3,
      ),
      child: look.divided(
        isLast: isLast || sorted || over,
        isHead: true,
        Padding(
          padding: look.cell + const EdgeInsets.only(bottom: 1),
          child: DefaultTextStyle(
            style: look.head,
            textAlign: column.numeric ? TextAlign.end : TextAlign.start,
            child: Center(child: name),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifFalse: 'read only'))
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(EnumProperty<AntSize>('size', size, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
