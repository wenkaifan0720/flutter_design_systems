import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'field.dart';
import 'field_button.dart';
import 'list_surface.dart';
import 'text_field.dart';
import 'unroll.dart';

/// A text field with a list of options below it, which opens while typing and
/// with the arrow button. For a list without typing, use a [Win95Select].
///
/// ```dart
/// Win95Combobox<String>(
///   labelText: 'Open:',
///   options: recent,
///   onSelected: open,
/// )
/// ```
///
/// {@category Forms}
class Win95Combobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options].
  const Win95Combobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = _words,
    this.labelText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.requireSelection = false,
    this.enabled = true,
    this.focusNode,
    this.style,
    this.listStyle,
  });

  static String _words(Object option) => option.toString();

  /// The options it suggests.
  final Iterable<T> options;

  /// Called with the option that is selected.
  final ValueChanged<T>? onSelected;

  /// The selected option.
  final T? value;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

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

  /// Whether only an option can stay in the field. When it loses the focus, any
  /// other text goes back to the selected option.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as in [Win95TextField.style].
  final Win95Style? style;

  /// The style of its list, as in [Win95Select.listStyle].
  final Win95Style? listStyle;

  @override
  State<Win95Combobox<T>> createState() => _Win95ComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

class _Win95ComboboxState<T extends Object> extends State<Win95Combobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'Win95Combobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = Win95Grid.of(context);
    final theme = Win95Theme.of(context);
    final words = Win95StyleOf([
      widget.style,
      theme.textFieldStyle,
    ], const {}).text(theme.textTheme.body);
    final button = grid.size(win95ArrowWidth(context, words));
    return Win95Field(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: RawCombobox<T>(
        options: widget.options,
        value: widget.value,
        onSelected: widget.onSelected,
        displayStringForOption: widget.displayStringForOption,
        requireSelection: widget.requireSelection,
        highlightFollowsPointer: true,
        pointerOpenPlace: RawSelectOpenPlace.chosen,
        focusedByKeysOnly: true,
        focusNode: _focus,
        semanticLabel:
            widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText),
        motion: win95MotionOf(context),
        closeMotion: RawMotion.none,
        fieldBuilder: (context, field) => Stack(
          children: [
            Win95TextField(
              controller: field.controller,
              focusNode: field.focusNode,
              enabled: widget.enabled,
              onEditingComplete: field.submit,
              style: widget.style,
              trailing: Win95AtFieldEdge(child: SizedBox(width: button)),
            ),
            PositionedDirectional(
              top: grid.size(2),
              bottom: grid.size(2),
              end: grid.size(2),
              width: button,
              child: Win95ArrowFace(
                arrow: win95ArrowFor(context),
                times: win95TimesOf(context, words),
                states: {
                  if (!widget.enabled) WidgetState.disabled,
                  if (field.isOpen) WidgetState.selected,
                },
              ),
            ),
          ],
        ),
        optionBuilder: (context, option, states) => Win95ListRow(
          label: widget.displayStringForOption(option),
          states: states,
          style: widget.listStyle,
        ),
        surfaceBuilder: (context, list) {
          final side = RawCombobox.sideOf(context);
          return Win95Unroll(
            animation: RawCombobox.animationOf(context),
            from: () => win95EdgeAt(side),
            child: Win95ListSurface(style: widget.listStyle, child: list),
          );
        },
      ),
    );
  }
}
