import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rows.dart';

/// A list of lines in a field, to choose one or several of them.
///
/// The arrow keys and typed letters choose too. Give it a height; otherwise it is
/// as high as its lines.
///
/// ```dart
/// MacOs9ListBox<String>(
///   items: const ['None', 'Stripes', 'Forest'],
///   labelOf: (name) => name,
///   selected: {pattern},
///   onSelected: (names) => setState(() => pattern = names.single),
/// )
/// ```
///
/// {@category Lists}
class MacOs9ListBox<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const MacOs9ListBox({
    super.key,
    required this.items,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.multiple = false,
    this.onActivate,
    this.hasFrame = true,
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

  /// Whether several can be chosen, with Shift or Command and a click; outside a
  /// Mac it is Ctrl.
  final bool multiple;

  /// Called for an item with a double click or Enter.
  final ValueChanged<T>? onActivate;

  /// Whether there is a line round it. Without one it fills a [MacOs9Window],
  /// whose own line it shares.
  final bool hasFrame;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final layers = [style, theme.listStyle];
    final words = MacOs9StyleOf(layers, const {}).text(theme.textTheme.body);
    final line = macOs9LineOf(context, words);
    final height = macOs9RowHeight(context, line + 2);
    final above = (height - line) ~/ 2;
    final enabled = onSelected != null;
    final ground =
        MacOs9StyleOf(layers, const {}).backgroundColor ??
        (enabled ? c.field : c.face);
    return MacOs9Rows<T>(
      autofocus: autofocus,
      values: items,
      selected: selected,
      onSelected: onSelected,
      enabled: enabled,
      hasFrame: hasFrame,
      multiple: multiple,
      follows: true,
      labelOf: labelOf,
      onActivate: onActivate,
      rowHeight: height,
      ground: (canvas) =>
          canvas.rect(0, 0, canvas.width, canvas.height, ground),
      mouseCursor: macOs9Cursor(layers),
      semanticLabel: semanticLabel,
      rowBuilder: (context, index, {required chosen}) {
        final look = MacOs9StyleOf(layers, {
          if (chosen) WidgetState.selected,
          if (!enabled) WidgetState.disabled,
        });
        return MacOs9Paint(
          painter: (canvas) {
            if (!chosen) return;
            canvas.rect(
              0,
              0,
              canvas.width,
              canvas.height,
              look.backgroundColor ?? (enabled ? c.selection : c.frame),
            );
          },
          child: macOs9Padding(
            context,
            macOs9Label(
              Text(labelOf(items[index])),
              style: words,
              color:
                  look.foregroundColor ??
                  (enabled ? c.fieldText : c.disabledText),
            ),
            start: MacOs9Theme.isTouched(context) ? 12 : 4,
            top: above,
            end: 4,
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
