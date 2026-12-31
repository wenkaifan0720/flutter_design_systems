import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'field_rows.dart';
import 'opening.dart';
import 'option_views.dart';
import 'select.dart';
import 'text_field.dart';

/// A text field with a list of the options that match what is typed. For a few
/// options, use a [NothingSelect].
///
/// ```dart
/// NothingCombobox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingCombobox<T extends Object> extends StatelessWidget {
  /// A field for one of [options], or for what [search] finds.
  const NothingCombobox({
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

  /// The options.
  final Iterable<T> options;

  /// Finds the options for what is typed, such as on a server, in place of
  /// [options]. The list says when it is loading and when it has failed.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long to wait after the last letter before [search] is called; null
  /// calls it at every letter.
  final Duration? debounceDuration;

  /// The text of an option. What is typed is compared with it.
  final String Function(T option) displayStringForOption;

  /// Called with the chosen option; null disables it.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a text that is no option is replaced by the last chosen one when
  /// the field loses the focus.
  final bool requireSelection;

  /// Whether an option can be chosen; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [NothingThemeData.textFieldStyle]: the background, the
  /// outline, the text, the corners, the space inside and the smallest size.
  final NothingStyle? style;

  /// The style of the list, over [NothingThemeData.menuStyle].
  final NothingStyle? menuStyle;

  static String _words(Object? value) => value.toString();

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: nothingOptionsLoading,
      errorBuilder: (context, error) =>
          nothingOptionsFailed(context, error, style: menuStyle),
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => NothingTextField(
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
        trailing: NothingOpenArrow(isOpen: field.isOpen),
      ),
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => NothingMenuRow(
        label: Text(displayStringForOption(option)),
        states: states,
        // While nothing is chosen the words need no room for a tick.
        chosen: value == null ? null : option == value,
        style: menuStyle,
      ),
      motion: nothingOpeningMotion,
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: NothingMenuPanel(
          animation: RawCombobox.animationOf(context),
          alignment: RawCombobox.sideOf(context) == RawPopoverSide.above
              ? Alignment.bottomCenter
              : Alignment.topCenter,
          style: menuStyle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: NothingFieldRows(child: list),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
