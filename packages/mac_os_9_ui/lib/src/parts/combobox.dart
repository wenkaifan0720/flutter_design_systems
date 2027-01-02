import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'blink.dart';
import 'field.dart';
import 'menu_surface.dart';
import 'option_views.dart';
import 'text_field.dart';

/// A text field with a menu of options below it, which opens while typing and
/// with the button beside it. For a menu without typing, use a [MacOs9Select].
///
/// ```dart
/// MacOs9Combobox<String>(
///   labelText: 'Size:',
///   options: const ['9', '10', '12', '14'],
///   onSelected: setSize,
/// )
/// ```
///
/// {@category Forms}
class MacOs9Combobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options].
  const MacOs9Combobox({
    super.key,
    this.options = const [],
    this.onSelected,
    this.value,
    this.displayStringForOption = _words,
    this.search,
    this.debounceDuration,
    this.hintText,
    this.helperText,
    this.errorText,
    this.labelText,
    this.labelWidth,
    this.semanticLabel,
    this.requireSelection = false,
    this.enabled = true,
    this.focusNode,
    this.style,
    this.menuStyle,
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

  /// Finds the options for a text, perhaps on a server, instead of [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long the typing must rest before [search] is called.
  final Duration? debounceDuration;

  /// What the empty field shows.
  final String? hintText;

  /// What helps to choose, in small letters under the field.
  final String? helperText;

  /// What is wrong with the choice, in red under the field.
  final String? errorText;

  /// The label.
  final String? labelText;

  /// The width of the label before it, as in [MacOs9Field.labelWidth]; null puts
  /// it above.
  final int? labelWidth;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether only an option can stay in the field. When it loses the focus, any
  /// other text goes back to the selected option.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, as in [MacOs9TextField.style].
  final MacOs9Style? style;

  /// The style of its menu, over [MacOs9ThemeData.menuStyle].
  final MacOs9Style? menuStyle;

  @override
  State<MacOs9Combobox<T>> createState() => _MacOs9ComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T?>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null));
  }
}

class _MacOs9ComboboxState<T extends Object> extends State<MacOs9Combobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'MacOs9Combobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final words = MacOs9StyleOf([
      widget.style,
      theme.textFieldStyle,
    ], const {}).text(theme.textTheme.body);
    return MacOs9Field(
      labelText: widget.labelText,
      labelWidth: widget.labelWidth,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: MacOs9Blinking(
        builder: (context, blink) => RawCombobox<T>(
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: macOs9OptionsLoading,
          errorBuilder: (context, error) =>
              macOs9OptionsFailed(context, error, style: widget.menuStyle),
          value: widget.value,
          onSelected: (option) => blink.choose(
            context,
            widget.displayStringForOption(option),
            () => widget.onSelected?.call(option),
          ),
          displayStringForOption: widget.displayStringForOption,
          requireSelection: widget.requireSelection,
          highlightFollowsPointer: true,
          pointerOpenPlace: RawSelectOpenPlace.chosen,
          focusedByKeysOnly: true,
          focusNode: _focus,
          semanticLabel: widget.semanticLabel ?? widget.labelText,
          motion: RawMotion.none,
          closeMotion: MacOs9Blinking.closeMotionOf(context),
          fieldBuilder: (context, field) => MacOs9Row(
            children: [
              Expanded(
                child: MacOs9TextField(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: widget.hintText,
                  enabled: widget.enabled,
                  onEditingComplete: field.submit,
                  style: widget.style,
                ),
              ),
              SizedBox(width: grid.size(4)),
              // A press on it gives the field the focus, which opens the menu.
              Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: widget.enabled
                    ? (_) => field.focusNode.requestFocus()
                    : null,
                child: MacOs9ArrowsFace(
                  style: words,
                  isOpen: field.isOpen,
                  enabled: widget.enabled,
                ),
              ),
            ],
          ),
          optionBuilder: (context, option, states) {
            final label = widget.displayStringForOption(option);
            return ListenableBuilder(
              listenable: blink,
              builder: (context, _) => MacOs9MenuRow(
                label: label,
                isChecked: option == widget.value,
                isLit: blink.shows(label),
                states: states.difference(const {WidgetState.selected}),
                style: widget.menuStyle,
              ),
            );
          },
          surfaceBuilder: (context, list) => MacOs9BlinkingSurface(
            blink: blink,
            animation: RawCombobox.animationOf(context),
            child: MacOs9MenuSurface(
              hugs: false,
              style: widget.menuStyle,
              rows: [list],
            ),
          ),
        ),
      ),
    );
  }
}
