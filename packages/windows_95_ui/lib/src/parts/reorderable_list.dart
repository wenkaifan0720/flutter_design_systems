import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A list whose rows the user puts in another order, by the ribbed handle, with
/// the keyboard or with a screen reader.
///
/// ```dart
/// Win95ReorderableListView<String>(
///   items: columns,
///   labelOf: (column) => column,
///   onReorder: (from, to) =>
///       setState(() => columns.insert(to, columns.removeAt(from))),
/// )
/// ```
///
/// {@category Lists}
class Win95ReorderableListView<T extends Object> extends StatelessWidget {
  /// Creates a list of [items].
  const Win95ReorderableListView({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.dragWithMouse = false,
    this.shrinkWrap = true,
    this.controller,
    this.style,
  });

  /// What the rows are about, in order.
  final List<T> items;

  /// Called with the old and the new place of a row that was moved.
  final void Function(int from, int to) onReorder;

  /// The name of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a row, if it is more than its name.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What tells an item from the others, if it isn't the item itself.
  final Object Function(T item)? keyOf;

  /// Whether a mouse can also drag a row by its content.
  final bool dragWithMouse;

  /// Whether the list is as high as its rows.
  final bool shrinkWrap;

  /// The scroll position, if the list is not as high as its rows.
  final ScrollController? controller;

  /// How it differs from the theme's [Win95ThemeData.listStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.listStyle], const {});
    final ground = look.backgroundColor ?? c.field;
    return Win95Paint(
      painter: (canvas) => win95ListFrame(canvas, c, ground: ground),
      child: Padding(
        padding: EdgeInsets.all(grid.size(2)),
        child: RawReorderableList<T>(
          items: items,
          onReorder: onReorder,
          labelOf: labelOf,
          keyOf: keyOf,
          dragWithMouse: dragWithMouse,
          shrinkWrap: shrinkWrap,
          controller: controller,
          mouseCursor: SystemMouseCursors.basic,
          proxyDecorator: (child, _, _) => Win95Paint(
            painter: (canvas) =>
                canvas.rect(0, 0, canvas.width, canvas.height, ground),
            foregroundPainter: (canvas) =>
                canvas..dots(0, 0, canvas.width, canvas.height, c.fieldText),
            child: child,
          ),
          itemBuilder: (context, item, row) => _row(context, item, row),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, T item, RawReorderItemDetails row) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.listTileStyle], const {});
    final words = look.text(theme.textTheme.body);
    return Win95Paint(
      minSize: (0, touched ? 44 : 20),
      painter: (canvas) {
        if (row.index < row.count - 1) {
          canvas.rect(0, canvas.height - 1, canvas.width, 1, c.divider);
        }
      },
      child: Row(
        children: [
          row.buildHandle((context, own, _) => _handle(c, own, touched)),
          Expanded(
            child: win95Padding(
              context,
              win95Label(
                context,
                itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                style: words,
                color: look.foregroundColor ?? c.fieldText,
                maxLines: null,
              ),
              start: 4,
              top: 2,
              end: 6,
              bottom: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _handle(Win95Colors c, Set<WidgetState> states, bool touched) =>
      Win95Paint(
        size: touched ? (44, 43) : (20, 19),
        painter: (canvas) {
          // Two raised bars, as at the start of a toolbar.
          final x = canvas.width ~/ 2 - 4, y = (canvas.height - 14) ~/ 2;
          final pressed =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          for (final at in [x, x + 4]) {
            canvas
              ..rect(at, y, 3, 14, pressed ? c.shadow : c.light)
              ..rect(at + 1, y + 1, 2, 13, pressed ? c.light : c.shadow)
              ..rect(at + 1, y + 1, 1, 12, c.face);
          }
          if (states.contains(WidgetState.focused)) {
            canvas.dots(x - 3, y - 3, 13, 20, c.fieldText);
          }
        },
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        FlagProperty(
          'dragWithMouse',
          value: dragWithMouse,
          ifTrue: 'drags with a mouse',
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
