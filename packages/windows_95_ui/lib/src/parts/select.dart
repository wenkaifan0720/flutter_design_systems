import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'drop_down.dart';
import 'field.dart';
import 'select_face.dart';

/// An option of a [Win95Select].
///
/// {@category Forms}
@immutable
class Win95SelectItem<T> {
  /// An option with [value] and [label].
  const Win95SelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The text.
  final String label;

  /// A picture before the text, 16 pixels wide and high. With a finger there is
  /// room for 28.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field to choose one of several options in a list that opens below it. Typed
/// letters choose too. For a field to type in, use a [Win95Combobox].
///
/// ```dart
/// Win95Select<String>(
///   labelText: 'Look in:',
///   items: const [
///     Win95SelectItem(value: 'desktop', label: 'Desktop'),
///     Win95SelectItem(value: 'documents', label: 'My documents'),
///   ],
///   value: folder,
///   onChanged: (value) => setState(() => folder = value),
/// )
/// ```
///
/// {@category Forms}
class Win95Select<T extends Object> extends StatelessWidget {
  /// A select with [items] and [value] chosen.
  const Win95Select({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
    this.listStyle,
  });

  /// The options, in order.
  final List<Win95SelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The style of its list, over [Win95ThemeData.listStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `overlayColor` and
  /// `textStyle`.
  final Win95Style? listStyle;

  @override
  Widget build(BuildContext context) {
    final layers = [style, Win95Theme.of(context).selectStyle];
    return Win95Field(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: Win95DropDown<T>(
        items: items,
        value: value,
        onChanged: onChanged,
        semanticLabel: semanticLabel ?? Win95AccessWords.plain(labelText),
        isNamedOutside: labelText != null,
        focusNode: focusNode,
        statesController: statesController,
        mouseCursor: win95Cursor(layers),
        listStyle: listStyle,
        faceBuilder: (context, states, chosen, {required isOpen}) =>
            Win95SelectFace(
              label: chosen?.label,
              icon: chosen?.icon,
              isOpen: isOpen,
              states: states,
              layers: layers,
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}
