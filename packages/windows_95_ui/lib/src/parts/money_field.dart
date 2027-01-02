import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'drop_down.dart';
import 'field_button.dart';
import 'select.dart';
import 'text_field.dart';

/// A field for an amount of money, with the sign of the currency beside it.
///
/// It separates the thousands as the user types, and fills in the cents when they
/// leave it. With more than one of [currencies] the sign is a button that opens a
/// list of them.
///
/// ```dart
/// Win95MoneyField(
///   labelText: 'Hourly rate:',
///   value: rate,
///   currencies: const ['EUR', 'GBP'],
///   onChanged: (amount) => setState(() => rate = amount),
/// )
/// ```
///
/// {@category Forms}
class Win95MoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const Win95MoneyField({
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

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// Grey text in it while it is empty.
  final String? hintText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText]. Null says so by itself of an amount below [min] or above [max],
  /// and of one that can't be read.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final Win95Style? style;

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
      final sign = _sign(context, field);
      return Win95TextField(
        controller: field.controller,
        focusNode: field.focusNode,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        textInputAction: textInputAction,
        autofocus: autofocus,
        enabled: onChanged != null,
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText ?? field.errorText,
        semanticLabel: semanticLabel,
        leading: field.signFirst ? sign : null,
        trailing: field.signFirst ? null : sign,
        style: style,
      );
    },
  );

  Widget _sign(BuildContext context, RawMoneyFieldDetails field) {
    final change = field.onCurrencyChanged;
    if (currencies.length > 1) {
      final names = RawCurrencyNames.of(context).names;
      return Win95AtFieldEdge(
        child: Win95DropDown<String>(
          items: [
            for (final currency in currencies)
              Win95SelectItem(
                value: currency,
                label: names[currency] ?? currency,
              ),
          ],
          value: field.currency,
          onChanged: change,
          semanticLabel: RawWidgetsLocalizations.of(context).currencyLabel,
          isWide: false,
          mouseCursor: SystemMouseCursors.basic,
          faceBuilder: (context, states, chosen, {required isOpen}) =>
              Win95FieldListFace(
                label: field.sign,
                states: states,
                isOpen: isOpen,
              ),
        ),
      );
    }
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    return Win95InFieldLine(
      child: Semantics(
        label: field.currencyName,
        child: ExcludeSemantics(
          child: win95Label(
            context,
            Text(field.sign),
            style: theme.textTheme.body,
            color: onChanged == null ? c.disabledText : c.secondaryText,
          ),
        ),
      ),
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
