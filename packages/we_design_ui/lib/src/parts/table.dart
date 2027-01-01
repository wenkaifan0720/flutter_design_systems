import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A column of a [WeTable].
///
/// {@category Containers}
@immutable
class WeTableColumn {
  /// A column with [label].
  const WeTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0);

  /// The heading.
  final Widget label;

  /// Whether it has numbers. They are at the end of the column.
  final bool numeric;

  /// The share of the space that is left when every column has the width of its
  /// longest cell.
  final double flex;
}

/// Rows and columns of values.
///
/// To sort, select or open rows, use a [WeDataTable].
///
/// It scrolls sideways when it is too wide.
///
/// ```dart
/// const WeTable(
///   columns: [
///     WeTableColumn(label: Text('Plan')),
///     WeTableColumn(label: Text('A month'), numeric: true),
///   ],
///   rows: [
///     [Text('Studio'), Text('24')],
///     [Text('Team'), Text('60')],
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const WeTable({
    super.key,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.style,
  });

  /// The columns, in order.
  final List<WeTableColumn> columns;

  /// The rows, each with a cell for every column.
  final List<List<Widget>> rows;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.tableStyle]. `padding` is that of a cell.
  ///
  /// Uses only this, `foregroundColor`, `textStyle` and the height of
  /// `minimumSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'every row needs a cell for every column',
    );
    final part = WePart(context, [
      style,
      WeTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors;
    final type = part.type;
    final head = type.secondary;
    final body = part.text(type.body, part.ink(c.ink));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
            ),
            // As wide as its place, or as its words where they need more.
            child: IntrinsicWidth(
              child: Table(
                columnWidths: {
                  for (final (i, column) in columns.indexed)
                    i: _ByWords(flex: column.flex),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      for (final column in columns)
                        Semantics(
                          role: SemanticsRole.columnHeader,
                          child: _cell(
                            part,
                            column,
                            column.label,
                            head,
                            height: part.headHeight,
                          ),
                        ),
                    ],
                  ),
                  for (final row in rows)
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: c.line, width: weLine),
                        ),
                      ),
                      children: [
                        for (final (k, cell) in row.indexed)
                          _cell(
                            part,
                            columns[k],
                            cell,
                            body,
                            height:
                                part.look.minimumSize?.height ?? part.rowHeight,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    WePart part,
    WeTableColumn column,
    Widget child,
    TextStyle style, {
    required double height,
  }) => Container(
    constraints: BoxConstraints(minHeight: height),
    padding: part.padding(
      EdgeInsetsDirectional.only(
        start: column == columns.first ? weSide : 8,
        end: column == columns.last ? weSide : 8,
        top: 8,
        bottom: 8,
      ),
    ),
    child: Align(
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: DefaultTextStyle(
        style: column.numeric
            ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
            : style,
        softWrap: false,
        textAlign: column.numeric ? TextAlign.end : TextAlign.start,
        child: child,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// As wide as the longest cell, and more by its share.
class _ByWords extends IntrinsicColumnWidth {
  const _ByWords({super.flex});

  // Room that others need goes back from what a column has to spare, not from
  // its words.
  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      maxIntrinsicWidth(cells, containerWidth);
}
