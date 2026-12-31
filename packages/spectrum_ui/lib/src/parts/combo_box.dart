import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'field.dart';
import 'menu.dart';
import 'opening.dart';
import 'option_views.dart';
import 'text_field.dart';

/// A text field that finds one option of a long list while the user types.
///
/// For a few options use a [SpectrumPicker].
///
/// ```dart
/// SpectrumComboBox<City>(
///   labelText: 'City',
///   options: cities,
///   displayStringForOption: (city) => city.name,
///   value: city,
///   onSelected: (next) => setState(() => city = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumComboBox<T extends Object> extends StatelessWidget {
  /// A field that finds one of [options], or one that [search] finds.
  const SpectrumComboBox({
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
    this.required = false,
    this.enabled = true,
    this.requireSelection = false,
    this.isOptionEnabled,
    this.size,
    this.controller,
    this.focusNode,
    this.style,
    this.menuStyle,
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

  /// Whether the field goes back to the selected option when it loses the focus
  /// and its text is no option.
  final bool requireSelection;

  /// Whether an option can be selected; all can when null.
  final bool Function(T option)? isOptionEnabled;

  /// The size; when null, that of its form, or medium without one.
  final SpectrumSize? size;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [SpectrumThemeData.textFieldStyle].
  ///
  /// Doesn't use `mouseCursor`.
  final SpectrumStyle? style;

  /// The style of the list, over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final columns = SpectrumMenuColumns(ticks: true, icons: iconOf != null);
    return RawCombobox<T>(
      options: options,
      search: search,
      debounceDuration: debounceDuration,
      loadingBuilder: spectrumOptionsLoading,
      errorBuilder: (context, error) =>
          spectrumOptionsFailed(context, error, style: menuStyle),
      emptyBuilder: spectrumOptionsNone,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      requireSelection: requireSelection,
      isOptionEnabled: isOptionEnabled,
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      pointerOpenPlace: RawSelectOpenPlace.chosen,
      controller: controller,
      focusNode: focusNode,
      semanticLabel: labelText,
      fieldBuilder: (context, field) => SpectrumTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        required: required,
        enabled: enabled,
        size: own,
        onEditingComplete: field.submit,
        style: style,
        suffix: SpectrumFieldKeySlot(
          // The field is what opens the list: a press here is one on it.
          child: SpectrumFieldKey(
            sign: SpectrumOpenMark(size: own),
            size: own,
            states: {
              if (!enabled) WidgetState.disabled,
              if (field.isOpen) WidgetState.hovered,
            },
          ),
        ),
      ),
      optionBuilder: (context, option, states) => SpectrumMenuRow(
        label: Text(displayStringForOption(option)),
        description: descriptionOf?.call(option),
        leading: iconOf?.call(option),
        states: states,
        chosen: option == value,
        columns: columns,
        size: own,
        style: menuStyle,
        isRingInside: true,
      ),
      motion: spectrumOpeningMotion,
      surfaceBuilder: (context, list) =>
          SpectrumOptionsPiece(style: menuStyle, child: list),
    );
  }

  static String _words(Object? value) => value.toString();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'requireSelection',
        ),
      )
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
