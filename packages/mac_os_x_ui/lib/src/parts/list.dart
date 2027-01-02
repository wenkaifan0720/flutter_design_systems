import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_cells.dart';
import 'rows.dart';

/// A list of lines in a frame, to choose one or several of them.
///
/// The arrow keys and typed letters choose too. Give it a height.
///
/// ```dart
/// MacOsXList<String>(
///   items: const ['Bonk', 'Frog', 'Funk'],
///   labelOf: (name) => name,
///   selected: {sound},
///   onSelected: (names) => setState(() => sound = names.single),
/// )
/// ```
///
/// {@category Lists}
class MacOsXList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const MacOsXList({
    super.key,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.iconOf,
    this.multiple = false,
    this.onActivate,
    this.autofocus = false,
    this.isFramed = true,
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

  /// A picture before the text of an item, 16 pixels large; null for none.
  final Widget? Function(T item)? iconOf;

  /// Whether several can be chosen, with Shift or Command and a click. On Windows
  /// and Linux it is Ctrl.
  final bool multiple;

  /// Called for an item with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it has a line round it. Without one it fills a window to its edges,
  /// as the files of a folder do.
  final bool isFramed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.listStyle];
    final base = RawStyleOf(layers, const {});
    final words = theme.textTheme.body.merge(base.textStyle);
    return MacOsXRowsView<T>(
      values: items,
      selected: selected,
      onSelected: onSelected,
      multiple: multiple,
      labelOf: labelOf,
      onActivate: onActivate,
      rowHeight: MacOsXRowCells.heightOf(context, words),
      background: base.backgroundColor,
      mouseCursor: macOsXCursor(layers),
      autofocus: autofocus,
      isFramed: isFramed,
      semanticLabel: semanticLabel,
      rowBuilder: (context, index, {required isLit}) => MacOsXRowCells(
        isLit: isLit,
        isDisabled: onSelected == null,
        layers: layers,
        words: words,
        icon: iconOf?.call(items[index]),
        cells: [(text: labelOf(items[index]), width: null, numeric: false)],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(IterableProperty<T>('selected', selected))
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(
        FlagProperty('isFramed', value: isFramed, ifFalse: 'without a frame'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
