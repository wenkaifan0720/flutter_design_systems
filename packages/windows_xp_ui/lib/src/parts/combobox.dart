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
import 'list_surface.dart';
import 'text_field.dart';
import 'unroll.dart';

/// A text field with a list of options below it, which opens while typing and
/// with the arrow button. For a list without typing, use a [WinXpSelect].
///
/// ```dart
/// WinXpCombobox<String>(
///   labelText: 'Open:',
///   options: recent,
///   onSelected: open,
/// )
/// ```
///
/// {@category Forms}
class WinXpCombobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options].
  const WinXpCombobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = _words,
    this.labelText,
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
  /// [WinXpAccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether only an option can stay in the field. When it loses the focus, any
  /// other text goes back to the selected option.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as in [WinXpTextField.style].
  final WinXpStyle? style;

  /// The style of its list, as in [WinXpSelect.listStyle].
  final WinXpStyle? listStyle;

  @override
  State<WinXpCombobox<T>> createState() => _WinXpComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _WinXpComboboxState<T extends Object> extends State<WinXpCombobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'WinXpCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = WinXpGrid.of(context);
    final theme = WinXpTheme.of(context);
    final words = WinXpStyleOf([
      widget.style,
      theme.textFieldStyle,
    ], const {}).text(theme.textTheme.body);
    final button = grid.size(winXpArrowWidth(context, words));
    return WinXpField(
      labelText: widget.labelText,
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
            widget.semanticLabel ?? WinXpAccessWords.plain(widget.labelText),
        motion: winXpMotionOf(context),
        closeMotion: RawMotion.none,
        fieldBuilder: (context, field) => Stack(
          children: [
            WinXpTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              enabled: widget.enabled,
              onEditingComplete: field.submit,
              style: widget.style,
              trailing: SizedBox(width: button),
            ),
            PositionedDirectional(
              top: grid.size(2),
              bottom: grid.size(2),
              end: grid.size(2),
              width: button,
              child: WinXpArrowFace(
                arrow: WinXpArrow.open,
                times: winXpTimesOf(context, words),
                states: {
                  if (!widget.enabled) WidgetState.disabled,
                  if (field.isOpen) WidgetState.selected,
                },
              ),
            ),
          ],
        ),
        optionBuilder: (context, option, states) => WinXpListRow(
          label: widget.displayStringForOption(option),
          states: states,
          style: widget.listStyle,
        ),
        surfaceBuilder: (context, list) {
          final side = RawCombobox.sideOf(context);
          return WinXpUnroll(
            animation: RawCombobox.animationOf(context),
            from: () => winXpEdgeAt(side),
            child: WinXpListSurface(style: widget.listStyle, child: list),
          );
        },
      ),
    );
  }
}
