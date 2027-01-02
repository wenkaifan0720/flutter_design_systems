import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rows.dart';

/// A list of lines in a field, to choose one or several of them.
///
/// The arrow keys, Page Up, Page Down and typed letters choose too. It fills the
/// height that it is given and scrolls in it; where nothing limits its height, as
/// in a page that scrolls, it is as high as its lines.
///
/// ```dart
/// Win95ListBox<String>(
///   items: const ['None', 'Blue Rivets', 'Forest'],
///   labelOf: (name) => name,
///   selected: {pattern},
///   onSelected: (names) => setState(() => pattern = names.single),
/// )
/// ```
///
/// {@category Lists}
class Win95ListBox<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const Win95ListBox({
    super.key,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.onActivate,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// The items, from top to bottom.
  final List<T> items;

  /// The text of an item.
  final String Function(T item) labelOf;

  /// The chosen items.
  final Set<T> selected;

  /// Called with the chosen items; null disables the list.
  final ValueChanged<Set<T>>? onSelected;

  /// Whether several can be chosen, with Ctrl or Shift and a click. On a Mac it
  /// is Cmd.
  final bool multiple;

  /// Called for an item with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// Whether it takes the focus when it first appears, on the chosen item: there it
  /// shows what is chosen.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final layers = [style, theme.listStyle];
    final words = Win95StyleOf(layers, const {}).text(theme.textTheme.body);
    final line = win95LineOf(context, words);
    final height = win95RowHeight(context, line);
    return Win95Rows<T>(
      autofocus: autofocus,
      values: items,
      selected: selected,
      onSelected: onSelected,
      multiple: multiple,
      follows: true,
      labelOf: labelOf,
      onActivate: onActivate,
      rowHeight: height,
      background:
          Win95StyleOf(layers, const {}).backgroundColor ??
          (onSelected == null ? c.face : null),
      mouseCursor: win95Cursor(layers),
      semanticLabel: semanticLabel,
      rowBuilder: (context, index, row) {
        // Unlike in a table, the chosen row stays as it is without the keyboard.
        final lit = onSelected != null;
        final look = Win95StyleOf(layers, {
          if (row.chosen) WidgetState.selected,
        });
        return Win95Paint(
          painter: (canvas) => row.paint(
            canvas,
            c,
            color: lit ? look.backgroundColor ?? c.selection : null,
            filled: false,
          ),
          child: win95Padding(
            context,
            win95Label(
              context,
              Text(labelOf(items[index])),
              style: words,
              color: onSelected == null
                  ? c.disabledText
                  : look.foregroundColor ??
                        (row.chosen ? c.onSelection : c.fieldText),
            ),
            start: 2,
            top: (height - line) ~/ 2,
            end: 2,
            bottom: (height - line + 1) ~/ 2,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
