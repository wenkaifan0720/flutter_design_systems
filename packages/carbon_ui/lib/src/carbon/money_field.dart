import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'entry.dart' show CarbonSelectItem;
import 'parts/hanging_list.dart';
import 'parts/value_field.dart';
import 'text_field.dart' show CarbonTextField;
import 'theme.dart';

/// A field for an amount of money, such as a price or a rate, with the sign of
/// its currency where the language has it.
///
/// The amount gets its separators while it is typed. Once the focus has left
/// the field, it says when an amount is below [min] or above [max].
///
/// With several [currencies], the sign is a button that opens them.
///
/// ```dart
/// CarbonMoneyField(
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
/// {@category Forms}
class CarbonMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const CarbonMoneyField({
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

  /// The text controller of the amount; null creates one.
  final TextEditingController? controller;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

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
      return CarbonValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: enabled,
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
        style: style,
        sideFirst: field.signFirst,
        hasButton: hasButton,
        sideBuilder: (context, boxWidth) => hasButton
            ? _currency(context, field, boxWidth)
            : CarbonFieldSign(
                field.sign,
                semanticLabel: field.currencyLabel,
                enabled: enabled,
                isFirst: field.signFirst,
              ),
      );
    },
  );

  Widget _currency(
    BuildContext context,
    RawMoneyFieldDetails field,
    double Function() boxWidth,
  ) {
    final names = RawCurrencyNames.of(context).names;
    return CarbonHangingList(
      semanticLabel: RawWidgetsLocalizations.of(context).currencyLabel,
      boxWidth: boxWidth,
      isFirst: field.signFirst,
      textDirection: Directionality.of(context),
      arrowKeyNavigation: true,
      buttonBuilder: (context, anchor) => CarbonFieldOpener(
        field.sign,
        semanticLabel: field.currencyLabel,
        isOpen: anchor.isOpen,
        onPressed: field.onCurrencyChanged == null ? null : anchor.toggle,
      ),
      listBuilder: (context, info) => CarbonSelectList(
        info: info,
        items: [
          for (final currency in currencies)
            CarbonSelectItem(
              value: currency,
              label: names[currency] ?? currency,
            ),
        ],
        value: field.currency,
        onChanged: field.onCurrencyChanged,
        styles: [CarbonTheme.of(context).menuStyle],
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
      ..add(
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [CarbonMoneyField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the amount.
///
/// An amount below [min] or above [max], and one that can't be read, is wrong
/// without a [validator], too.
///
/// ```dart
/// CarbonMoneyFormField(
///   labelText: 'Hourly rate',
///   currencies: const ['EUR'],
///   min: const RawMoney(100, 'EUR'),
///   onSaved: (amount) => rate = amount,
/// )
/// ```
///
/// {@category Forms}
class CarbonMoneyFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const CarbonMoneyFormField({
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

  /// As [CarbonMoneyField.currencies].
  final List<String> currencies;

  /// As [CarbonMoneyField.min].
  final RawMoney? min;

  /// As [CarbonMoneyField.max].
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

  /// As [CarbonMoneyField.semanticLabel].
  final String? semanticLabel;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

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
    builder: (context, form) => CarbonMoneyField(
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
