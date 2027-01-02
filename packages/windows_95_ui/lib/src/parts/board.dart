import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Cards in columns, such as tasks by what has happened to them. The user drags
/// a card to another column, or moves it with the keyboard.
///
/// ```dart
/// Win95Board<Task>(
///   columns: [
///     RawBoardColumn(id: 'open', label: 'Open', items: open),
///     RawBoardColumn(id: 'done', label: 'Done', items: done),
///   ],
///   labelOf: (task) => task.title,
///   itemBuilder: (context, task) => Text(task.title),
///   onMove: move,
/// )
/// ```
///
/// {@category Lists}
class Win95Board<T extends Object> extends StatelessWidget {
  /// Creates a board with [columns].
  const Win95Board({
    super.key,
    required this.columns,
    required this.labelOf,
    required this.itemBuilder,
    this.onMove,
    this.canMove,
    this.keyOf,
    this.onActivate,
    this.columnWidth,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// The columns with their cards.
  final List<RawBoardColumn<T>> columns;

  /// What a screen reader calls a card.
  final String Function(T item) labelOf;

  /// Builds the content of a card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Called when the user moves a card. Without it, the cards stay.
  final ValueChanged<RawBoardMove<T>>? onMove;

  /// Whether a card may be moved to a place.
  final bool Function(RawBoardMove<T> move)? canMove;

  /// What tells an item from the others, if it isn't the item itself.
  final Object Function(T item)? keyOf;

  /// Called when the user presses a card.
  final ValueChanged<T>? onActivate;

  /// The width of a column; null is 200, and 240 for a finger.
  final double? columnWidth;

  /// The room round the columns.
  final EdgeInsets padding;

  /// The scroll position, from side to side.
  final ScrollController? controller;

  /// What a screen reader calls the board.
  final String? semanticLabel;

  /// How it differs from the theme's [Win95ThemeData.boardStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth ?? (touched ? 240 : 200),
      columnSpacing: grid.size(8),
      itemSpacing: grid.size(4),
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: RawMotion.none,
      itemsPadding: EdgeInsets.all(grid.size(4)),
      slotBuilder: (context) => Win95Paint(
        // The dotted frame of what is dragged, two dots thick.
        painter: (canvas) => canvas
          ..dots(0, 0, canvas.width, canvas.height, c.fieldText)
          ..dots(1, 1, canvas.width - 2, canvas.height - 2, c.fieldText),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => Win95Paint(
        painter: (canvas) => win95ListFrame(canvas, c),
        child: Padding(
          padding: EdgeInsets.all(grid.size(2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(context, column),
              Expanded(child: cards),
            ],
          ),
        ),
      ),
      itemBuilder: _card,
    );
  }

  Widget _heading(BuildContext context, RawBoardColumnDetails<T> details) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final touched = Win95Theme.isTouched(context);
    final column = details.column;
    return Win95Paint(
      minSize: (0, touched ? 32 : 18),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        // As the heading of a column in a table, and pressed while a card is
        // over it.
        canvas
          ..rect(0, 0, w, h, c.face)
          ..edge(details.isTarget ? Win95Edge.status : Win95Edge.button, c);
      },
      child: win95Padding(
        context,
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: win95Label(
                  context,
                  column.labelWidget ?? Text(column.label),
                  style: theme.textTheme.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  color: c.text,
                ),
              ),
            ),
            if (column.trailing case final trailing?)
              trailing
            else if (column.labelWidget == null)
              win95Label(
                context,
                Text(
                  RawWidgetsLocalizations.of(context)
                      .formatDecimal(details.count),
                ),
                style: theme.textTheme.caption,
                color: c.secondaryText,
              ),
          ],
        ),
        start: 8,
        top: 1,
        end: 8,
        bottom: 2,
      ),
    );
  }

  Widget _card(BuildContext context, T item, RawBoardItemDetails details) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final states = details.states;
    final look = Win95StyleOf([style, theme.boardStyle], states);
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 8, top: 6, right: 8, bottom: 7);
    return Win95Paint(
      minSize: look.pixelMinimumSize(grid),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final held = states.contains(WidgetState.dragged);
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.face)
          ..edge(Win95Edge.window, c);
        if (held || states.contains(WidgetState.focused)) {
          canvas.dots(3, 3, w - 6, h - 6, c.text);
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          grid.size(room.left),
          grid.size(room.top),
          grid.size(room.right),
          grid.size(room.bottom),
        ),
        child: SizedBox(
          width: double.infinity,
          child: DefaultTextStyle.merge(
            style: look
                .text(theme.textTheme.body)
                .copyWith(color: look.foregroundColor ?? c.text),
            child: itemBuilder(context, item),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(DoubleProperty('columnWidth', columnWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
