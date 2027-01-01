/// A field for an amount of money.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/field_group.dart';
import 'form_field.dart';
import 'menu.dart';

/// A field for an amount of money, with the sign of the currency beside it.
///
/// It separates the thousands while you type and fills in the cents as you leave the
/// field. With more than one of [currencies] the sign is a button to choose
/// another.
///
/// ```dart
/// MinimalMoneyField(labelText: 'Hourly rate', value: rate, currencies: const ['EUR', 'GBP'], onChanged: setRate)
/// ```
class MinimalMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const MinimalMoneyField({
    super.key,
    required this.value,
    this.currencies = const [],
    this.min,
    this.max,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  }) : assert(
         value != null || currencies.length > 0,
         'an empty field needs a currency',
       );

  /// The amount; null for an empty field.
  final RawMoney? value;

  /// The currencies to choose from, by their ISO 4217 codes. An empty field
  /// begins with the first. With none it keeps the currency of [value].
  final List<String> currencies;

  /// The smallest amount, which counts for its currency alone. A minus can be
  /// typed only if this is below zero.
  final RawMoney? min;

  /// The largest amount, which counts for its currency alone.
  final RawMoney? max;

  /// Called with the amount as it changes, or null when it is emptied or can't be
  /// read, such as "1.234" in English; null disables the field.
  final ValueChanged<RawMoney?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of its own for an amount below [min] or
  /// above [max].
  final String? errorText;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// The controller of the text, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node of the text; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final MinimalStyle? style;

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
      return MinimalFieldGroup(
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText ?? field.errorText,
        required: required,
        controller: field.controller,
        focusNode: field.focusNode,
        autofocus: autofocus,
        enabled: onChanged != null,
        keyboardType: field.keyboardType,
        textInputAction: textInputAction,
        inputFormatters: field.inputFormatters,
        style: style,
        prefix: field.signFirst ? sign : null,
        suffix: field.signFirst ? null : sign,
      );
    },
  );

  Widget _sign(BuildContext context, RawMoneyFieldDetails field) {
    final change = field.onCurrencyChanged;
    if (change == null) {
      return MinimalFieldWords(field.sign, semanticsLabel: field.currencyName);
    }
    final label = RawWidgetsLocalizations.of(context).currencyLabel;
    final names = RawCurrencyNames.of(context).names;
    return MinimalFieldButton(
      field.sign,
      semanticLabel: '$label, ${field.currencyName}',
      open: (button) {
        final box = button.findRenderObject()! as RenderBox;
        return showMinimalMenu(
          button,
          anchor: box.localToGlobal(Offset.zero) & box.size,
          semanticLabel: label,
          items: [
            for (final currency in currencies)
              MinimalMenuItem(
                names[currency] ?? currency,
                selected: currency == field.currency,
                onPressed: () => change(currency),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMoney>('value', value, defaultValue: null))
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawMoney?>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A [MinimalMoneyField] for a [MinimalForm]: [validator] returns the error text
/// and [onSaved] receives the amount.
///
/// An amount below [min] or above [max], and one that can't be read, is wrong
/// without a [validator].
///
/// ```dart
/// MinimalMoneyFormField(labelText: 'Hourly rate', currencies: const ['EUR'], min: const RawMoney(1, 'EUR'), onSaved: (amount) => rate = amount)
/// ```
class MinimalMoneyFormField extends StatefulWidget {
  /// A field that belongs to its form.
  const MinimalMoneyFormField({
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
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  });

  /// The first amount; null for an empty field.
  final RawMoney? initialValue;

  /// As [MinimalMoneyField.currencies].
  final List<String> currencies;

  /// As [MinimalMoneyField.min].
  final RawMoney? min;

  /// As [MinimalMoneyField.max].
  final RawMoney? max;

  /// Returns the error text, or null when the amount is right.
  final FormFieldValidator<RawMoney>? validator;

  /// Called with the amount when the form is submitted and every field is right.
  final FormFieldSetter<RawMoney>? onSaved;

  /// Called as the amount changes.
  final ValueChanged<RawMoney?>? onChanged;

  /// When the field checks its amount by itself. After a failed submit it always
  /// does so while it changes.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// The focus node of the text; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final MinimalStyle? style;

  @override
  State<MinimalMoneyFormField> createState() => _MinimalMoneyFormFieldState();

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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalMoneyFormFieldState extends State<MinimalMoneyFormField> {
  final TextEditingController _text = TextEditingController();
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'MinimalMoneyFormField'));

  @override
  void dispose() {
    _text.dispose();
    _own?.dispose();
    super.dispose();
  }

  // A text that can't be read comes before what the app says of an empty field.
  String? _check(RawMoney? value) {
    final own = RawMoneyField.errorOf(
      value,
      RawWidgetsLocalizations.of(context),
      min: widget.min,
      max: widget.max,
      text: _text.text,
    );
    return value == null
        ? own ?? widget.validator?.call(null)
        : widget.validator?.call(value) ?? own;
  }

  @override
  Widget build(BuildContext context) => RawFormField<RawMoney>(
    initialValue: widget.initialValue,
    focusNode: _focus,
    validator: _check,
    onReset: () {
      if (widget.initialValue == null) _text.clear();
    },
    onSaved: widget.onSaved,
    autovalidateMode: widget.autovalidateMode,
    enabled: widget.enabled,
    builder: (field) => MinimalMoneyField(
      value: field.value,
      currencies: widget.currencies,
      min: widget.min,
      max: widget.max,
      onChanged: widget.enabled
          ? (value) {
              field.didChange(value);
              widget.onChanged?.call(value);
            }
          : null,
      labelText: widget.labelText,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: field.errorText,
      controller: _text,
      required: widget.required,
      focusNode: _focus,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      style: widget.style,
    ),
  );
}
