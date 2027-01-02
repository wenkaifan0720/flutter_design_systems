import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'joined_entry.dart';
import 'select.dart';

/// A field for an amount of money, such as a price or a rate, with the sign of
/// its currency.
///
/// The amount gets its separators while it is typed. Once the focus has left
/// the field, it says when an amount is below [min] or above [max].
///
/// With several [currencies], a select for the currency is joined to it. On a
/// phone that opens a wheel.
///
/// ```dart
/// AntMoneyField(
///   labelText: 'Rate',
///   value: rate,
///   currencies: const ['EUR', 'USD'],
///   onChanged: (value) => setState(() => rate = value),
/// )
/// ```
///
/// The names of the currencies are English until your app has
/// `RawCurrencyNamesDelegate` of `package:ui_core/names.dart` among its
/// `localizationsDelegates`.
///
/// {@category Inputs}
class AntMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const AntMoneyField({
    super.key,
    required this.value,
    required this.onChanged,
    this.currencies = const [],
    this.min,
    this.max,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.readOnly = false,
    this.semanticLabel,
    this.size,
    this.variant,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  }) : assert(
         value != null || currencies.length > 0,
         'An empty field needs a currency.',
       );

  /// The amount; null for an empty field.
  final RawMoney? value;

  /// Called with the new amount, and with null when the field is emptied or its
  /// text can't be read, such as "1.234" in English; null disables it.
  final ValueChanged<RawMoney?>? onChanged;

  /// The currencies to select from, such as "EUR", in order. An empty field
  /// starts with the first one. With one, or none for that of [value], there is
  /// no select.
  final List<String> currencies;

  /// The lowest amount, for its own currency.
  final RawMoney? min;

  /// The highest amount, for its own currency.
  final RawMoney? max;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText] and of what the field itself
  /// finds wrong; null when there is no error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether the amount can only be read and copied.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The size on a desktop; when null, that of its form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => RawMoneyField(
    value: value,
    currencies: currencies.isEmpty ? [value!.currency] : currencies,
    min: min,
    max: max,
    onChanged: onChanged,
    readOnly: readOnly,
    controller: controller,
    focusNode: focusNode,
    autofocus: autofocus,
    fieldBuilder: (context, field) {
      final hasSelect = currencies.length > 1 && !readOnly;
      return AntJoinedEntry(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: !field.states.contains(WidgetState.disabled),
        readOnly: readOnly,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        textInputAction: textInputAction,
        labelText: labelText,
        semanticLabel: semanticLabel,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText ?? field.errorText,
        required: required,
        size: size,
        variant: variant,
        style: style,
        buttonFirst: field.signFirst,
        sign: hasSelect
            ? null
            : Semantics(
                label: field.currencyName,
                excludeSemantics: true,
                child: Text(field.sign, maxLines: 1),
              ),
        buttonBuilder: !hasSelect
            ? null
            : (context, layers, size, variant) =>
                  _select(context, field, layers, size, variant),
      );
    },
  );

  Widget _select(
    BuildContext context,
    RawMoneyFieldDetails field,
    AntLayers layers,
    AntSize size,
    AntFieldVariant variant,
  ) {
    final label = RawWidgetsLocalizations.of(context).currencyLabel;
    final names = RawCurrencyNames.of(context).names;
    return AntReach(
      child: AntSelectBox<String>(
        options: [
          for (final currency in currencies)
            AntSelectOption(
              value: currency,
              label: names[currency] ?? currency,
            ),
        ],
        value: field.currency,
        onChanged: field.onCurrencyChanged,
        semanticLabel: label,
        title: label,
        shown: field.sign,
        size: size,
        variant: variant,
        layers: layers,
        popupMatchesWidth: false,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMoney>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawMoney?>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// An [AntMoneyField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the amount.
///
/// An amount below [min] or above [max], and a text that can't be read, are wrong
/// without a [validator], too.
///
/// ```dart
/// AntMoneyFormField(
///   labelText: 'Budget',
///   currencies: const ['EUR'],
///   min: const RawMoney(10000, 'EUR'),
///   onSaved: (amount) => budget = amount,
/// )
/// ```
///
/// {@category Inputs}
class AntMoneyFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const AntMoneyFormField({
    super.key,
    this.initialValue,
    this.currencies = const [],
    this.min,
    this.max,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.labelText,
    this.hintText,
    this.helperText,
    this.required = false,
    this.enabled = true,
    this.semanticLabel,
    this.size,
    this.variant,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  }) : assert(
         initialValue != null || currencies.length > 0,
         'An empty field needs a currency.',
       );

  /// The first amount; null for an empty field.
  final RawMoney? initialValue;

  /// As [AntMoneyField.currencies].
  final List<String> currencies;

  /// As [AntMoneyField.min].
  final RawMoney? min;

  /// As [AntMoneyField.max].
  final RawMoney? max;

  /// Returns the error, or null when the amount is good.
  final FormFieldValidator<RawMoney>? validator;

  /// Called with the amount when the form is saved.
  final FormFieldSetter<RawMoney>? onSaved;

  /// Called with the amount when it changes.
  final ValueChanged<RawMoney?>? onChanged;

  /// When it is checked without being asked.
  final AutovalidateMode autovalidateMode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether the label has a mark. The [validator] checks that the field is
  /// filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// As [AntMoneyField.semanticLabel].
  final String? semanticLabel;

  /// As [AntMoneyField.size].
  final AntSize? size;

  /// As [AntMoneyField.variant].
  final AntFieldVariant? variant;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => RawMoneyFormField(
    initialValue: initialValue,
    min: min,
    max: max,
    validator: validator,
    onSaved: onSaved,
    onChanged: onChanged,
    autovalidateMode: autovalidateMode,
    enabled: enabled,
    focusNode: focusNode,
    builder: (context, form) => AntMoneyField(
      value: form.value,
      onChanged: form.onChanged,
      errorText: form.errorText,
      controller: form.controller,
      focusNode: form.focusNode,
      currencies: currencies.isEmpty ? [initialValue!.currency] : currencies,
      min: min,
      max: max,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      required: required,
      semanticLabel: semanticLabel,
      size: size,
      variant: variant,
      autofocus: autofocus,
      textInputAction: textInputAction,
      style: style,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawMoney>(
          'initialValue',
          initialValue,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
