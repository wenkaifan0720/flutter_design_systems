import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'field.dart';
import 'select.dart';
import 'text_field.dart';

/// A field for an amount of money, with the sign of the currency.
///
/// It separates the thousands as the user types, and fills in the cents when they
/// leave it. With more than one of [currencies] the sign is a pop-up button beside
/// the field.
///
/// ```dart
/// MacOs9MoneyField(
///   labelText: 'Hourly rate:',
///   value: rate,
///   currencies: const ['EUR', 'GBP'],
///   onChanged: (amount) => setState(() => rate = amount),
/// )
/// ```
///
/// {@category Forms}
class MacOs9MoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const MacOs9MoneyField({
    super.key,
    required this.value,
    required this.onChanged,
    this.currencies = const [],
    this.min,
    this.max,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  }) : assert(
         value != null || currencies.length > 0,
         'an empty field needs a currency',
       );

  /// The amount; null for none.
  final RawMoney? value;

  /// Called with the amount as it changes, and with null when the field is cleared
  /// or can't be read, such as "1.234" in English; null disables it.
  final ValueChanged<RawMoney?>? onChanged;

  /// The currencies to choose from, by their ISO 4217 codes. An empty field begins
  /// with the first. With none it keeps the currency of [value].
  final List<String> currencies;

  /// The lowest amount, which counts for its own currency. A minus can be typed
  /// only if this is below zero.
  final RawMoney? min;

  /// The highest amount, which counts for its own currency.
  final RawMoney? max;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node of the text; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// The label above it.
  final String? labelText;

  /// Pale text in it while it is empty.
  final String? hintText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, below the field instead of [helperText]. Null
  /// says so by itself of an amount below [min] or above [max], and of one that
  /// can't be read.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) => RawMoneyField(
    value: value,
    currencies: currencies.isEmpty ? [value!.currency] : currencies,
    min: min,
    max: max,
    onChanged: onChanged,
    controller: controller,
    focusNode: focusNode,
    fieldBuilder: (context, field) {
      final chooses = currencies.length > 1;
      final sign = chooses
          ? null
          : Text(field.sign, semanticsLabel: field.currencyName);
      final Widget text = MacOs9TextField(
        controller: field.controller,
        focusNode: field.focusNode,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        textInputAction: textInputAction,
        autofocus: autofocus,
        enabled: onChanged != null,
        hintText: hintText,
        leading: field.signFirst ? sign : null,
        trailing: field.signFirst ? null : sign,
        style: style,
      );
      final gap = SizedBox(
        width: MacOs9Grid.of(context)
            .size(MacOs9Theme.isTouched(context) ? 8 : 6),
      );
      return macOs9Named(
        labelText == null ? semanticLabel : null,
        MacOs9Field(
          labelText: labelText,
          helperText: helperText,
          errorText: errorText ?? field.errorText,
          enabled: onChanged != null,
          focusNode: field.focusNode,
          child: MacOs9Row(
            children: [
              if (chooses && field.signFirst) ...[
                _currency(context, field),
                gap,
              ],
              Expanded(child: text),
              if (chooses && !field.signFirst) ...[
                gap,
                _currency(context, field),
              ],
            ],
          ),
        ),
      );
    },
  );

  Widget _currency(BuildContext context, RawMoneyFieldDetails field) {
    final names = RawCurrencyNames.of(context).names;
    return MacOs9PopUpButton<String>(
      items: [
        for (final currency in currencies)
          MacOs9SelectItem(value: currency, label: names[currency] ?? currency),
      ],
      value: field.currency,
      onChanged: field.onCurrencyChanged,
      semanticLabel: RawWidgetsLocalizations.of(context).currencyLabel,
      signOf: (currency) => currency == field.currency ? field.sign : '',
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMoney>('value', value))
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}
