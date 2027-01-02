/// A field for an amount of money.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/value_field.dart';
import '../theme.dart';
import 'field/field.dart';
import 'form/form.dart';
import 'input/field_core.dart';
import 'menu/menu.dart';
import 'sheet.dart';

export 'package:ui_core/ui_core.dart' show RawMoney;

/// A field for an amount of money, with the sign of the currency beside it. For a label, put it in a [Fluent2FormField].
///
/// It separates the thousands while the user types and fills in the cents when they leave the field. With more than one
/// of [currencies] the sign is a button to choose another.
///
/// ```dart
/// Fluent2FormField(labelText: 'Hourly rate', child: Fluent2MoneyField(value: rate, currencies: const ['EUR', 'GBP'], onChanged: (v) => setState(() => rate = v)))
/// ```
class Fluent2MoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const Fluent2MoneyField({
    super.key,
    required this.value,
    required this.onChanged,
    this.currencies = const [],
    this.min,
    this.max,
    this.semanticLabel,
    this.hintText,
    this.validationMessage,
    this.invalid = false,
    this.readOnly = false,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.style,
  }) : assert(
         value != null || currencies.length > 0,
         'an empty field needs a currency',
       );

  /// The amount; null for an empty field.
  final RawMoney? value;

  /// Called with the amount as it changes, or null when it is emptied or can't be read, such as "1.234" in English; null
  /// disables the field.
  final ValueChanged<RawMoney?>? onChanged;

  /// The currencies to choose from, by their ISO 4217 codes. An empty field begins with the first. With none it keeps the
  /// currency of [value].
  final List<String> currencies;

  /// The smallest amount, which counts for its currency alone. A minus can be typed only if this is below zero.
  final RawMoney? min;

  /// The largest amount, which counts for its currency alone.
  final RawMoney? max;

  /// The name for a screen reader, where no form field names it.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// What is wrong with the amount, under the field in place of its own text for one below [min] or above [max]. A
  /// [Fluent2FormField] round it shows its own message instead.
  final String? validationMessage;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// {@macro fluent2.textController}
  final TextEditingController? controller;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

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
    fieldBuilder: (context, field) {
      final change = readOnly ? null : field.onCurrencyChanged;
      final canChoose = currencies.length > 1 && !readOnly;
      final sign = canChoose
          ? _CurrencyButton(
              field: field,
              currencies: currencies,
              onChanged: change,
              size: size,
              appearance: appearance,
              style: style,
            )
          : Fluent2FieldSign(
              field.sign,
              semanticsLabel: field.currencyName,
              size: size,
              enabled: !field.states.contains(WidgetState.disabled),
              style: style,
            );
      return Fluent2ValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: !field.states.contains(WidgetState.disabled),
        readOnly: readOnly,
        invalid: invalid,
        message: validationMessage ?? field.errorText,
        notice: null,
        semanticLabel: semanticLabel,
        hintText: hintText,
        autofocus: autofocus,
        keyboardType: field.keyboardType,
        textInputAction: textInputAction,
        inputFormatters: field.inputFormatters,
        appearance: appearance,
        size: size,
        style: style,
        before: field.signFirst ? sign : null,
        after: field.signFirst ? null : sign,
        isButton: canChoose,
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMoney>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawMoney?>>.has('onChanged', onChanged),
      )
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        StringProperty(
          'validationMessage',
          validationMessage,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// The sign of the currency, which opens the others: a menu, or a sheet on a
// phone.
class _CurrencyButton extends StatefulWidget {
  const _CurrencyButton({
    required this.field,
    required this.currencies,
    required this.onChanged,
    required this.size,
    required this.appearance,
    required this.style,
  });

  final RawMoneyFieldDetails field;
  final List<String> currencies;
  final ValueChanged<String>? onChanged;
  final Fluent2InputSize size;
  final Fluent2InputAppearance appearance;
  final Fluent2Style? style;

  @override
  State<_CurrencyButton> createState() => _CurrencyButtonState();
}

class _CurrencyButtonState extends State<_CurrencyButton> {
  bool _isOpen = false;

  Future<void> _choose() async {
    final label = RawWidgetsLocalizations.of(context).currencyLabel;
    final names = RawCurrencyNames.of(context).names;
    setState(() => _isOpen = true);
    final chosen = Fluent2Layout.popsOver(context)
        ? await Fluent2Menu.show<String>(
            context,
            semanticLabel: label,
            items: [
              for (final currency in widget.currencies)
                Fluent2MenuItem(
                  currency,
                  names[currency] ?? currency,
                  secondary: currency,
                  checked: currency == widget.field.currency,
                  isRadio: true,
                ),
            ],
          )
        : await Fluent2Sheet.show<String>(
            context,
            title: label,
            builder: (context) => [
              for (final currency in widget.currencies)
                Fluent2OptionRow(
                  label: names[currency] ?? currency,
                  secondary: currency,
                  selected: currency == widget.field.currency,
                  onPressed: () => Navigator.of(context).pop(currency),
                ),
            ],
          );
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (chosen != null) widget.onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) => Fluent2FieldOpener(
    widget.field.sign,
    semanticLabel:
        '${RawWidgetsLocalizations.of(context).currencyLabel}, '
        '${widget.field.currencyName}',
    isOpen: _isOpen,
    onPressed: widget.onChanged == null ? null : _choose,
    size: widget.size,
    appearance: widget.appearance,
    style: widget.style,
  );
}

/// A [Fluent2MoneyField] with a label and error text for a [Fluent2Form].
///
/// An amount below [min] or above [max], and one that can't be read, is wrong without a [validator].
///
/// ```dart
/// Fluent2MoneyFormField(labelText: 'Hourly rate', currencies: const ['EUR'], min: const RawMoney(1, 'EUR'), onSaved: (amount) => rate = amount)
/// ```
class Fluent2MoneyFormField extends StatelessWidget {
  /// A field that belongs to its form.
  const Fluent2MoneyFormField({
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
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.style,
  });

  /// The first amount; null for an empty field.
  final RawMoney? initialValue;

  /// As [Fluent2MoneyField.currencies].
  final List<String> currencies;

  /// As [Fluent2MoneyField.min].
  final RawMoney? min;

  /// As [Fluent2MoneyField.max].
  final RawMoney? max;

  /// Returns what is wrong, or null when the amount is fine.
  final FormFieldValidator<RawMoney>? validator;

  /// Called with the amount when the form is submitted and every field is fine.
  final FormFieldSetter<RawMoney>? onSaved;

  /// Called as the amount changes.
  final ValueChanged<RawMoney?>? onChanged;

  /// When the field checks itself before the form is submitted. After a failed submit it is checked on every change.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether a red asterisk shows that the field is required. The check itself is up to [validator].
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the amount can be selected and copied but not changed.
  final bool readOnly;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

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
    builder: (context, form) => Fluent2FormField(
      labelText: labelText,
      helperText: helperText,
      required: required,
      validationMessage: form.errorText,
      size: size,
      child: Fluent2MoneyField(
        value: form.value,
        currencies: currencies,
        min: min,
        max: max,
        onChanged: form.onChanged,
        hintText: hintText,
        readOnly: readOnly,
        controller: form.controller,
        focusNode: form.focusNode,
        autofocus: autofocus,
        textInputAction: textInputAction,
        appearance: appearance,
        size: size,
        style: style,
      ),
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
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
