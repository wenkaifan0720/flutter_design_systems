import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'window_scope.dart';

/// A list whose rows the user puts in another order, by the ribbed handle, with
/// the keyboard or with a screen reader.
///
/// ```dart
/// MacOs9ReorderableListView<String>(
///   items: columns,
///   labelOf: (column) => column,
///   onReorder: (from, to) =>
///       setState(() => columns.insert(to, columns.removeAt(from))),
/// )
/// ```
///
/// {@category Lists}
class MacOs9ReorderableListView<T extends Object> extends StatelessWidget {
  /// Creates a list of [items].
  const MacOs9ReorderableListView({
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

  /// How it differs from the theme's [MacOs9ThemeData.listStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.listStyle], const {});
    final ground = look.backgroundColor ?? c.list;
    return MacOs9Paint(
      painter: (canvas) => macOs9ListFrame(canvas, c, ground: ground),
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
          proxyDecorator: (child, _, _) => MacOs9Paint(
            painter: (canvas) =>
                canvas.rect(0, 0, canvas.width, canvas.height, ground),
            foregroundPainter: (canvas) => canvas
              ..outline(0, 0, canvas.width, canvas.height, c.shades[0])
              ..rect(2, canvas.height, canvas.width, 2, const Color(0x55000000))
              ..rect(
                canvas.width,
                2,
                2,
                canvas.height - 2,
                const Color(0x55000000),
              ),
            child: child,
          ),
          itemBuilder: (context, item, row) => _row(context, item, row),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, T item, RawReorderItemDetails row) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.listTileStyle], const {});
    final words = look.text(theme.textTheme.list);
    return MacOs9Paint(
      minSize: (0, touched ? 47 : 20),
      painter: (canvas) {
        if (row.index < row.count - 1) {
          canvas.rect(0, canvas.height - 1, canvas.width, 1, c.shades[11]);
        }
      },
      child: MacOs9Row(
        children: [
          row.buildHandle(
            (context, own, _) => _handle(c, macOs9Shown(context, own), touched),
          ),
          Expanded(
            child: macOs9Padding(
              context,
              macOs9Label(
                itemBuilder?.call(context, item) ?? Text(labelOf(item)),
                style: words,
                color: look.foregroundColor ?? c.text,
                maxLines: null,
              ),
              start: touched ? 2 : 4,
              top: 2,
              end: 6,
              bottom: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _handle(MacOs9Colors c, Set<WidgetState> states, bool touched) =>
      MacOs9Paint(
        // On a phone its lines stand under the signs of other lists.
        size: touched ? (macOs9TouchHeight + 4, macOs9TouchHeight) : (20, 19),
        painter: (canvas) {
          final x = (canvas.width - 10) ~/ 2, y = (canvas.height - 9) ~/ 2;
          final pressed =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          final (ink, light) = c.isDark
              ? (pressed ? c.text : c.shades[15], c.shades[2])
              : (c.shades[pressed ? 0 : 6], c.shades[pressed ? 8 : 12]);
          for (var row = 0; row < 3; row++) {
            canvas
              ..rect(x, y + 3 * row, 10, 1, ink)
              ..rect(x, y + 3 * row + 1, 10, 1, light);
          }
          if (states.contains(WidgetState.focused)) {
            canvas
              ..outline(x - 4, y - 4, 18, 16, c.focus)
              ..outline(x - 3, y - 3, 16, 14, c.focus);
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
