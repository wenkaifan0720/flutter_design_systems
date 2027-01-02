import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'menu.dart';
import 'text_field.dart';
import 'value_field.dart';

/// A field for an amount of money, such as a price or a rate, with the sign of
/// its currency where the language has it.
///
/// The amount gets its separators while it is typed. Once the focus has left
/// the field, it says when an amount is below [min] or above [max].
///
/// With several [currencies], the sign is a button that opens them.
///
/// ```dart
/// SpectrumMoneyField(
///   labelText: 'Hourly rate',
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
class SpectrumMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const SpectrumMoneyField({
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

  /// The currencies to choose from, such as "EUR", in order. An empty field
  /// starts with the first one. With one, or none for that of the value, there is
  /// no button.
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

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The size. Without one it is the form's, or medium.
  final SpectrumSize? size;

  /// The text controller of the amount; null creates one.
  final TextEditingController? controller;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [SpectrumThemeData.textFieldStyle], as
  /// [SpectrumTextField.style].
  final SpectrumStyle? style;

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
      final enabled = !field.states.contains(WidgetState.disabled);
      // It is a button as long as there are others, also in a field that is off.
      final hasButton =
          !readOnly &&
          currencies.length > 1 &&
          currencies.contains(field.currency);
      return SpectrumValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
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
        style: style,
        sideFirst: field.signFirst,
        side: (context, size) => hasButton
            ? _currency(context, field, size)
            : SpectrumFieldSign(
                field.sign,
                semanticLabel: field.currencyLabel,
                size: size,
                enabled: enabled,
                isFirst: field.signFirst,
              ),
      );
    },
  );

  Widget _currency(
    BuildContext context,
    RawMoneyFieldDetails field,
    SpectrumSize size,
  ) {
    final names = RawCurrencyNames.of(context).names;
    return SpectrumMenu(
      semanticLabel: RawWidgetsLocalizations.of(context).currencyLabel,
      size: size,
      alignEnd: !field.signFirst,
      entries: [
        for (final currency in currencies)
          SpectrumMenuEntry(
            label: names[currency] ?? currency,
            checked: currency == field.currency,
            onPressed: () => field.onCurrencyChanged?.call(currency),
          ),
      ],
      builder: (context, anchor) => SpectrumFieldOpener(
        field.sign,
        semanticLabel: field.currencyLabel,
        size: size,
        isOpen: anchor.isOpen,
        onPressed: field.onCurrencyChanged == null ? null : anchor.toggle,
        isFirst: field.signFirst,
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
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [SpectrumMoneyField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the amount.
///
/// An amount below [min] or above [max], and one that can't be read, is wrong
/// without a [validator], too.
///
/// ```dart
/// SpectrumMoneyFormField(
///   labelText: 'Hourly rate',
///   currencies: const ['EUR'],
///   min: const RawMoney(100, 'EUR'),
///   onSaved: (amount) => rate = amount,
/// )
/// ```
///
/// {@category Inputs}
class SpectrumMoneyFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const SpectrumMoneyFormField({
    super.key,
    this.initialValue,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.currencies = const [],
    this.min,
    this.max,
    this.labelText,
    this.hintText,
    this.helperText,
    this.required = false,
    this.readOnly = false,
    this.enabled = true,
    this.semanticLabel,
    this.size,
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

  /// Returns the error, or null when the amount is good.
  final FormFieldValidator<RawMoney>? validator;

  /// Called with the amount when the form is saved.
  final FormFieldSetter<RawMoney>? onSaved;

  /// Called with the amount when it changes.
  final ValueChanged<RawMoney?>? onChanged;

  /// When it is checked without being asked.
  final AutovalidateMode autovalidateMode;

  /// As [SpectrumMoneyField.currencies].
  final List<String> currencies;

  /// As [SpectrumMoneyField.min].
  final RawMoney? min;

  /// As [SpectrumMoneyField.max].
  final RawMoney? max;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it can be used.
  final bool enabled;

  /// As [SpectrumMoneyField.semanticLabel].
  final String? semanticLabel;

  /// As [SpectrumMoneyField.size].
  final SpectrumSize? size;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [SpectrumThemeData.textFieldStyle], as
  /// [SpectrumTextField.style].
  final SpectrumStyle? style;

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
    builder: (context, form) => SpectrumMoneyField(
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
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      size: size,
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
