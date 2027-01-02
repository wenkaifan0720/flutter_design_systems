import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'window_scope.dart';

export 'package:ui_core/ui_core.dart'
    show RawBoardColumn, RawBoardMove, RawBoardPlace;

/// Cards in columns, such as tasks by what has happened to them. The user drags
/// a card to another column, or moves it with the keyboard.
///
/// ```dart
/// MacOs9Board<Task>(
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
class MacOs9Board<T extends Object> extends StatelessWidget {
  /// Creates a board with [columns].
  const MacOs9Board({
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

  /// How it differs from the theme's [MacOs9ThemeData.boardStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    return RawBoard<T>(
      columns: columns,
      labelOf: labelOf,
      onMove: onMove,
      canMove: canMove,
      keyOf: keyOf,
      onActivate: onActivate,
      columnWidth: columnWidth ?? (MacOs9Theme.isTouched(context) ? 240 : 200),
      columnSpacing: grid.size(10),
      itemSpacing: grid.size(6),
      padding: padding,
      controller: controller,
      semanticLabel: semanticLabel,
      motion: RawMotion.none,
      itemsPadding: EdgeInsets.all(grid.size(7)),
      slotBuilder: (context) => MacOs9Paint(
        painter: (canvas) => canvas
          ..outline(0, 0, canvas.width, canvas.height, c.accent.deep)
          ..outline(1, 1, canvas.width - 2, canvas.height - 2, c.accent.deep),
        child: const SizedBox.expand(),
      ),
      columnBuilder: (context, column, cards) => MacOs9Paint(
        painter: (canvas) => macOs9ListFrame(canvas, c, ground: c.shades[12]),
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final touched = MacOs9Theme.isTouched(context);
    final column = details.column;
    return MacOs9Paint(
      minSize: (0, touched ? 32 : 19),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h - 1, s[details.isTarget ? 10 : 13])
          ..rect(0, 0, w - 1, 1, s[15])
          ..rect(0, 1, 1, h - 3, s[15])
          ..rect(1, h - 2, w - 1, 1, s[10])
          ..rect(0, h - 1, w, 1, s[0]);
      },
      child: macOs9Padding(
        context,
        MacOs9Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: macOs9Label(
                  column.labelWidget ?? Text(column.label),
                  style: macOs9SmallTitle(context),
                  color: c.text,
                ),
              ),
            ),
            if (column.trailing case final trailing?)
              trailing
            else if (column.labelWidget == null)
              macOs9Label(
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final states = macOs9Shown(context, details.states);
    final look = MacOs9StyleOf([style, theme.boardStyle], states);
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 8, top: 6, right: 8, bottom: 7);
    return MacOs9Paint(
      minSize: look.pixelMinimumSize(grid),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final held = states.contains(WidgetState.dragged);
        canvas
          ..rect(1, h, w, 1, held ? const Color(0x77000000) : s[9])
          ..rect(w, 1, 1, h - 1, held ? const Color(0x77000000) : s[9])
          ..rect(0, 0, w, h, s[states.contains(WidgetState.pressed) ? 4 : 0])
          ..rect(1, 1, w - 2, h - 2, look.backgroundColor ?? c.field);
        if (states.contains(WidgetState.focused)) {
          macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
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
                .text(theme.textTheme.list)
                .copyWith(color: look.foregroundColor ?? c.fieldText),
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
