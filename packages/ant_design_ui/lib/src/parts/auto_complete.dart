import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'dropdown.dart';
import 'field.dart';
import 'input.dart';
import 'opening.dart';
import 'options.dart';

/// A text field that shows the options that match the typed text.
///
/// For a few options use an [AntSelect].
///
/// ```dart
/// AntAutoComplete<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class AntAutoComplete<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options], or one that [search] finds.
  const AntAutoComplete({
    super.key,
    required this.onSelected,
    this.options = const [],
    this.search,
    this.debounceDuration,
    this.displayStringForOption = _words,
    this.descriptionOf,
    this.iconOf,
    this.value,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.prefix,
    this.allowClear = false,
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.size,
    this.variant,
    this.controller,
    this.focusNode,
    this.style,
    this.popupStyle,
  });

  /// Called with the selected option.
  final ValueChanged<T>? onSelected;

  /// The options, in order.
  final Iterable<T> options;

  /// Finds the options for the typed text, such as on a server, instead of
  /// [options].
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long it waits after a key before it calls [search]; null doesn't wait.
  final Duration? debounceDuration;

  /// The label of an option.
  final String Function(T option) displayStringForOption;

  /// A second line below an option; null for none.
  final String? Function(T option)? descriptionOf;

  /// An icon before an option; null for none.
  final Widget? Function(T option)? iconOf;

  /// The selected option.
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

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// What is before the text, such as an icon.
  final Widget? prefix;

  /// Whether a button that deletes the text is shown when there is some.
  final bool allowClear;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the field goes back to the selected option when it loses the focus
  /// and its text is no option.
  final bool requireSelection;

  /// Whether an option can be selected; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The size; when null, that of its form, or [AntSize.middle] without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  /// The style of the list, over [AntThemeData.dropdownStyle].
  final AntStyle? popupStyle;

  static String _words(Object? value) => value.toString();

  @override
  Widget build(BuildContext context) => RawCombobox<T>(
    options: options,
    search: search,
    debounceDuration: debounceDuration,
    loadingBuilder: antOptionsLoading,
    errorBuilder: (context, error) =>
        antOptionsFailed(context, error, style: popupStyle),
    emptyBuilder: antOptionsNone,
    value: value,
    onSelected: onSelected,
    displayStringForOption: displayStringForOption,
    requireSelection: requireSelection,
    isOptionEnabled: isOptionEnabled,
    highlightFollowsPointer: true,
    controller: controller,
    focusNode: focusNode,
    semanticLabel: labelText ?? semanticLabel,
    fieldBuilder: (context, field) => AntInput(
      controller: field.controller,
      focusNode: field.focusNode,
      labelText: labelText,
      semanticLabel: semanticLabel,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefix: prefix,
      allowClear: allowClear,
      required: required,
      enabled: enabled,
      size: size,
      variant: variant,
      onSubmitted: (_) => field.submit(),
      style: style,
    ),
    optionBuilder: (context, option, states) => AntRow(
      label: Text(displayStringForOption(option)),
      description: descriptionOf?.call(option),
      leading: iconOf?.call(option),
      icons: iconOf != null,
      chosen: option == value,
      strongWhenChosen: true,
      states: antOptionStates(states),
      style: popupStyle,
    ),
    motion: antPopoverMotion,
    surfaceBuilder: (context, list) =>
        AntOptionsPiece(style: popupStyle, child: list),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
