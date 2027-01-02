/// The field for an amount of money.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../internal/value_field.dart';
import '../theme.dart';
import 'menus.dart';
import 'text_fields.dart';

/// A field for an amount of money, such as a price or a rate, with the sign of
/// its currency where the language has it.
///
/// The amount gets its separators while it is typed. Once the focus has left
/// the field, it says when an amount is below [min] or above [max].
///
/// With several [currencies], the sign is a button that opens them.
///
/// ```dart
/// ExpressiveMoneyField(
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
class ExpressiveMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const ExpressiveMoneyField({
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
    this.readOnly = false,
    this.semanticLabel,
    this.kind = ExpressiveTextFieldKind.filled,
    this.rounded = false,
    this.tonal = false,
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

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The text controller of the amount; null creates one.
  final TextEditingController? controller;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [ExpressiveThemeData.textFieldTheme], as
  /// [ExpressiveTextField.style].
  final ExpressiveComponentThemeData? style;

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
      // It is a button as long as there are others, also in a field that is off.
      final hasButton =
          !readOnly &&
          currencies.length > 1 &&
          currencies.contains(field.currency);
      return ExpressiveValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: !field.states.contains(WidgetState.disabled),
        readOnly: readOnly,
        autofocus: autofocus,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        textInputAction: textInputAction,
        kind: kind,
        style: style,
        rounded: rounded,
        tonal: tonal,
        labelText: labelText,
        semanticLabel: semanticLabel,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText ?? field.errorText,
        sign: field.sign,
        signLabel: field.currencyLabel,
        signFirst: field.signFirst,
        buttonBuilder: hasButton
            ? (context, _) => _currency(context, field)
            : null,
      );
    },
  );

  Widget _currency(BuildContext context, RawMoneyFieldDetails field) {
    final names = RawCurrencyNames.of(context).names;
    return ExpressiveMenu(
      label: RawWidgetsLocalizations.of(context).currencyLabel,
      entries: [
        for (final currency in currencies)
          ExpressiveMenuRadioItem(
            Text(names[currency] ?? currency),
            selected: currency == field.currency,
            check: false,
            onSelected: () => field.onCurrencyChanged?.call(currency),
          ),
      ],
      builder: (context, menu) => ExpressiveFieldOpener(
        field.sign,
        semanticLabel: field.currencyLabel,
        rounded: rounded,
        isOpen: menu.isOpen,
        onPressed: field.onCurrencyChanged == null ? null : menu.toggle,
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
      ..add(
        IterableProperty<String>(
          'currencies',
          currencies,
          defaultValue: const <String>[],
        ),
      )
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A [ExpressiveMoneyField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the amount.
///
/// An amount below [min] or above [max], and one that can't be read, is wrong
/// without a [validator], too.
///
/// ```dart
/// ExpressiveMoneyFormField(
///   labelText: 'Hourly rate',
///   currencies: const ['EUR'],
///   min: const RawMoney(100, 'EUR'),
///   onSaved: (amount) => rate = amount,
/// )
/// ```
class ExpressiveMoneyFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const ExpressiveMoneyFormField({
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
    this.readOnly = false,
    this.enabled = true,
    this.semanticLabel,
    this.kind = ExpressiveTextFieldKind.filled,
    this.rounded = false,
    this.tonal = false,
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

  /// As [ExpressiveMoneyField.currencies].
  final List<String> currencies;

  /// As [ExpressiveMoneyField.min].
  final RawMoney? min;

  /// As [ExpressiveMoneyField.max].
  final RawMoney? max;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it can be used.
  final bool enabled;

  /// As [ExpressiveMoneyField.semanticLabel].
  final String? semanticLabel;

  /// As [ExpressiveMoneyField.kind].
  final ExpressiveTextFieldKind kind;

  /// As [ExpressiveMoneyField.rounded].
  final bool rounded;

  /// As [ExpressiveMoneyField.tonal].
  final bool tonal;

  /// The focus node of the amount; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [ExpressiveThemeData.textFieldTheme], as
  /// [ExpressiveTextField.style].
  final ExpressiveComponentThemeData? style;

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
    builder: (context, form) => ExpressiveMoneyField(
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
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      kind: kind,
      rounded: rounded,
      tonal: tonal,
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
      ..add(
        ObjectFlagProperty<FormFieldValidator<RawMoney>>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<RawMoney>>.has('onSaved', onSaved),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawMoney?>>.has('onChanged', onChanged),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: AutovalidateMode.disabled,
        ),
      )
      ..add(
        IterableProperty<String>(
          'currencies',
          currencies,
          defaultValue: const <String>[],
        ),
      )
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
