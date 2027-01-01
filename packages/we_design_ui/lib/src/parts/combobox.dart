import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart' show WePart, weSide;
import 'opening.dart';
import 'option_views.dart';
import 'select.dart';
import 'text_field.dart';

/// A text field that finds one option of a long list while the user types.
///
/// For a few options, use a [WeSelect].
///
/// ```dart
/// WeCombobox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class WeCombobox<T extends Object> extends StatelessWidget {
  /// A field with [options], or with those that [search] finds.
  const WeCombobox({
    super.key,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _words,
    required this.onSelected,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.controller,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server, instead of
  /// [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long it waits after a key before it calls [search]; null doesn't wait.
  final Duration? debounceDuration;

  /// The label of a value, which is also what the typed text is compared with.
  final String Function(T option) displayStringForOption;

  /// Called with the selected option; when null, none can be selected.
  final ValueChanged<T>? onSelected;

  /// The selected option; null for none.
  final T? value;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a text that isn't an option is replaced by the last selected one
  /// when the field loses the focus.
  final bool requireSelection;

  /// Whether an option can be selected; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  /// The style of the list, over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  static String _words(Object? value) => value.toString();

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: weOptionsLoading,
      errorBuilder: (context, error) =>
          weOptionsFailed(context, error, style: menuStyle),
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => WeTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        enabled: enabled,
        onEditingComplete: field.submit,
        style: style,
        // It ends where the arrow of a select does.
        trailing: Align(
          widthFactor: 0.75,
          heightFactor: 1,
          child: WeTheme.glyph(
            context,
            field.isOpen ? RawGlyph.collapse : RawGlyph.expand,
          ),
        ),
      ),
      optionBuilder: (context, option, states) => WeMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        chosen: option == value,
        lined: true,
        style: menuStyle,
      ),
      motion: weOpeningMotion,
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: weOptions(
          list,
          animation: RawCombobox.animationOf(context),
          style: menuStyle,
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: weSide,
          vertical: WePart(context, const [], const {}).rowRoom,
        ),
        child: Text(
          RawWidgetsLocalizations.of(context).noResultsLabel,
          style: theme.textTheme.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
