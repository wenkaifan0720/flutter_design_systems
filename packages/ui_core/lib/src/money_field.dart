/// A field for an amount of money.
///
/// @docImport 'form_field.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawFormFieldDetailsBuilder, RawInputDecorator;
import 'internal/decimal.dart';
import 'internal/typed_field.dart';
import 'internal/typed_form_field.dart';
import 'internal/typed_money.dart';
import 'internal/typed_text.dart';
import 'localizations.dart';
import 'money.dart';
import 'names.dart';

/// What [RawMoneyField.fieldBuilder] gets to build the field. Give the text
/// field the controller, the focus node, the keyboard type and the formatters,
/// and make it read-only while [states] has [WidgetState.disabled].
///
/// {@category Forms & fields}
@immutable
class RawMoneyFieldDetails {
  /// Made by the money field.
  const RawMoneyFieldDetails({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.inputFormatters,
    required this.currency,
    required this.currencyName,
    required this.sign,
    required this.signFirst,
    required this.onCurrencyChanged,
    required this.errorText,
    this.readOnly = false,
    this.currencyLabel = '',
    required this.states,
  });

  /// The field's controller. You dispose it only if you gave it to the money
  /// field.
  final TextEditingController controller;

  /// The field's focus node. You dispose it only if you gave it to the money
  /// field.
  final FocusNode focusNode;

  /// A number keyboard, with a decimal point or a minus only when the amount can
  /// have one.
  final TextInputType keyboardType;

  /// Write the amount in groups while it is typed, and read what is pasted.
  final List<TextInputFormatter> inputFormatters;

  /// The currency's ISO 4217 code.
  final String currency;

  /// The name of [currency] in the app's language, such as "euro", from
  /// [RawCurrencyNames]. Have a screen reader say it with the field's name, in
  /// place of [sign].
  final String currencyName;

  /// What a screen reader says for the button, such as "Currency, Euro", or the
  /// name alone where [onCurrencyChanged] is null.
  final String currencyLabel;

  /// The sign of [currency] in the app's language, such as "€" or "CHF". Show it
  /// beside the text, not in it.
  final String sign;

  /// Whether [sign] stands at the start of the line, as "€" does in English, or at
  /// the end. In a language that runs from right to left it is the end, on the
  /// left.
  final bool signFirst;

  /// Changes the currency, for a list beside the field; null if there is no
  /// other one, or if the field is disabled or read-only. The number stays.
  final ValueChanged<String>? onCurrencyChanged;

  /// What is wrong in the app's language, to show below the field: the amount is
  /// too low or too high, or can't be read, once the focus has left the field, or
  /// a pasted text isn't an amount. Null if nothing is.
  final String? errorText;

  /// Whether the text field has to be read-only, with the currency as
  /// words and not as a button.
  final bool readOnly;

  /// The field's states: [WidgetState.focused], [WidgetState.disabled], and
  /// [WidgetState.error] with an [errorText] or while a [RawInputDecorator] round
  /// it has an error.
  final Set<WidgetState> states;
}

/// Builds the field.
///
/// {@category Forms & fields}
typedef RawMoneyFieldBuilder = Widget Function(
  BuildContext context,
  RawMoneyFieldDetails details,
);

/// A field for an amount of money, written as the user types it: 1234 becomes
/// "1,234", or "1.234" in German.
///
/// [onChanged] is called at every key. When the focus leaves, the decimals are
/// filled in. A pasted amount is read in most ways of writing it, such as
/// "€1.234,50" or "1 234,50". Its currency is taken over if it is one of
/// [currencies]; if it is another one, the field stays as it was.
///
/// ```dart
/// RawMoneyField(
///   value: const RawMoney(8500, 'EUR'),
///   currencies: const ['EUR'],
///   onChanged: (money) {},
///   fieldBuilder: (context, field) => EditableText(
///     controller: field.controller,
///     focusNode: field.focusNode,
///     keyboardType: field.keyboardType,
///     inputFormatters: field.inputFormatters,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawMoneyField extends StatefulWidget {
  /// A field with [value].
  const RawMoneyField({
    super.key,
    required this.value,
    required this.currencies,
    required this.onChanged,
    required this.fieldBuilder,
    this.min,
    this.max,
    this.controller,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
  });

  /// The amount; null for an empty field.
  final RawMoney? value;

  /// The currencies people can choose from, by their ISO 4217 codes. An empty
  /// field begins with the first one.
  final List<String> currencies;

  /// Called with the new amount, or null when the user empties the field or the
  /// text can't be read, as "1.234" in English:
  /// [RawMoneyFieldDetails.errorText] says so once the focus has left the field.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawMoney?>? onChanged;

  /// Builds the text field, with the currency beside it.
  final RawMoneyFieldBuilder fieldBuilder;

  /// The smallest amount, which counts for its currency alone; null for no
  /// limit. A minus can be typed only if this is below zero.
  final RawMoney? min;

  /// The largest amount, which counts for its currency alone; null for no limit.
  final RawMoney? max;

  /// The text field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether the amount can be read, selected and copied, but not changed.
  ///
  /// The field takes the focus then, also without an [onChanged].
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What is wrong with [value] in the language of [words], for a form's
  /// validator: it is below [min] or above [max]. Null if nothing is.
  ///
  /// With [text], that of the field's [controller], a text that can't be read is
  /// wrong too. Without it the form takes it for an empty field.
  static String? errorOf(
    RawMoney? value,
    RawWidgetsLocalizations words, {
    RawMoney? min,
    RawMoney? max,
    String text = '',
  }) {
    if (value == null) {
      final isEmpty = !text.split('').any((c) => digitValue(c) != null);
      return isEmpty ? null : words.amountUnreadableLabel;
    }
    bool counts(RawMoney? limit) => limit?.currency == value.currency;
    if (counts(min) && value.minorUnits < min!.minorUnits) {
      return words.amountTooLowLabel(words.formatMoney(min));
    }
    if (counts(max) && value.minorUnits > max!.minorUnits) {
      return words.amountTooHighLabel(words.formatMoney(max));
    }
    return null;
  }

  @override
  State<RawMoneyField> createState() => _RawMoneyFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMoney>('value', value))
      ..add(IterableProperty<String>('currencies', currencies))
      ..add(
        ObjectFlagProperty<ValueChanged<RawMoney?>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<RawMoneyFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(DiagnosticsProperty<RawMoney>('min', min, defaultValue: null))
      ..add(DiagnosticsProperty<RawMoney>('max', max, defaultValue: null))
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
      ..add(
        FlagProperty(
          'readOnly',
          value: readOnly,
          ifTrue: 'read only',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawMoneyFieldState extends State<RawMoneyField> with TypedField {
  // The amount last told or given.
  RawMoney? _value;
  late String _currency;
  late RawWidgetsLocalizations _words;
  // The last pasted text wasn't an amount.
  bool _refused = false;
  // The decimal sign in the text is from the field itself or a pasted amount.
  bool _pointKnown = false;
  // The text has digits, and isn't an amount.
  bool _unclear = false;
  // The focus has left the field since its amount was last right.
  bool _checked = false;

  late final _formatter = TypedTextFormatter(_format(), onRefused: _refuse);

  @override
  TextEditingController? get givenController => widget.controller;
  @override
  FocusNode? get givenFocusNode => widget.focusNode;
  @override
  bool get isChangeable => widget.onChanged != null;
  @override
  bool get readOnly => widget.readOnly;
  @override
  bool get autofocus => widget.autofocus;

  TypedMoney _format() => TypedMoney(
    currency: _currency,
    symbols: decimalSymbolsOf(_words),
    signed: (widget.min?.minorUnits ?? 0) < 0,
    currencyOf: _currencyOf,
    isPointKnown: _pointKnown,
    onAmount: (currency) {
      _currency = currency ?? _currency;
      _pointKnown = true;
      _formatter.format = _format();
    },
  );

  TypedMoney get _typed => _formatter.format as TypedMoney;

  @override
  void initState() {
    super.initState();
    assert(widget.currencies.isNotEmpty);
    _value = widget.value;
    _currency = _value?.currency ?? widget.currencies.first;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _words = RawWidgetsLocalizations.of(context);
    _formatter.format = _format();
    if (!focusNode.hasFocus) _show();
  }

  @override
  void didUpdateWidget(RawMoneyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final other = updateField();
    final given = widget.value != _value;
    if (given) {
      _value = widget.value;
      _currency = _value?.currency ?? _currency;
      _refused = _checked = false;
    }
    if (_value == null && !widget.currencies.contains(_currency)) {
      _currency = widget.currencies.first;
    }
    _formatter.format = _format();
    if (given || other) _show();
  }

  void _show() {
    final money = _value;
    _unclear = false;
    _knowPoint(money != null);
    write(money == null ? '' : _typed.write(money));
  }

  void _knowPoint(bool known) {
    if (known == _pointKnown) return;
    _pointKnown = known;
    _formatter.format = _format();
  }

  @override
  void left() {
    if (!_unclear) _show();
    setState(() {
      _refused = false;
      _checked = !readOnly && _error != null;
    });
  }

  void _refuse() {
    if (!_refused) setState(() => _refused = true);
  }

  @override
  void typed() {
    if (!controller.text.contains(_typed.symbols.decimalSeparator)) {
      _knowPoint(false);
    }
    final value = _typed.read(controller.text);
    final unclear = _typed.isUnclear(controller.text);
    if (value == _value && unclear == _unclear) return;
    setState(() {
      _value = value;
      _unclear = unclear;
      _refused = false;
      if (_error == null) _checked = false;
    });
    widget.onChanged?.call(value);
  }

  String? get _error => _unclear
      ? _words.amountUnreadableLabel
      : RawMoneyField.errorOf(_value, _words, min: widget.min, max: widget.max);

  void _chooseCurrency(String currency) {
    if (currency == _currency) return;
    final old = _value;
    setState(() {
      _currency = currency;
      _formatter.format = _format();
      _refused = false;
      if (old == null && !_unclear) return;
      _value = _typed.read(
        old == null ? controller.text : _typed.show(_typed.figureOf(old)),
      );
      _unclear = old == null && _value == null;
      _checked = _error != null;
    });
    if (!_unclear) _show();
    if (_value != old) widget.onChanged?.call(_value);
  }

  // The field's own currency before another one that has the same sign.
  String? _currencyOf(String sign) =>
      currencyMeant(sign, [_currency, ...widget.currencies], _words);

  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final (:sign, :first) = currencySignOf(_words, _currency);
    final name =
        RawCurrencyNames.of(context).names[_currency] ??
        RawCurrencyNames.english.names[_currency] ??
        _currency;
    final hasList = isEditable && widget.currencies.length > 1;
    final errorText = _refused
        ? _words.amountUnreadableLabel
        : _checked
        ? _error
        : null;
    return ExcludeFocus(
      excluding: !enabled,
      child: widget.fieldBuilder(
        context,
        RawMoneyFieldDetails(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.numberWithOptions(
            decimal: RawMoney(0, _currency).fractionDigits > 0,
            signed: _typed.signed,
          ),
          inputFormatters: [_formatter],
          currency: _currency,
          currencyName: name,
          currencyLabel: hasList ? '${_words.currencyLabel}, $name' : name,
          // Between right-to-left words "US$" would be drawn as "$US".
          sign: !isLtr && sign.contains(_latinLetter)
              ? '\u2066$sign\u2069'
              : sign,
          signFirst: first && isLtr,
          onCurrencyChanged: hasList ? _chooseCurrency : null,
          errorText: errorText,
          readOnly: readOnly,
          states: statesOf(
            isError: errorText != null || RawInputDecorator.isErrorOf(context),
          ),
        ),
      ),
    );
  }
}

final RegExp _latinLetter = RegExp('[A-Za-z]');

/// A [RawMoneyField] for a [RawForm], which checks it when it is submitted.
///
/// An amount below [min] or above [max] is wrong, after what [validator] says, and so
/// is a text that can't be read.
///
/// ```dart
/// RawMoneyFormField(
///   min: const RawMoney(1000, 'EUR'),
///   onSaved: (amount) {},
///   builder: (context, form) => RawMoneyField(
///     value: form.value,
///     currencies: const ['EUR'],
///     min: const RawMoney(1000, 'EUR'),
///     onChanged: form.onChanged,
///     controller: form.controller,
///     focusNode: form.focusNode,
///     fieldBuilder: (context, field) => RawInputDecorator(
///       labelText: 'Hourly rate',
///       errorText: form.errorText ?? field.errorText,
///       builder: (context, parts) =>
///           Column(children: [?parts.label, parts.control, ?parts.error]),
///       child: EditableText(
///         controller: field.controller,
///         focusNode: field.focusNode,
///         inputFormatters: field.inputFormatters,
///         style: const TextStyle(),
///         cursorColor: const Color(0xFF000000),
///         backgroundCursorColor: const Color(0xFF808080),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawMoneyFormField extends StatelessWidget {
  /// A form field that [builder] draws.
  const RawMoneyFormField({
    super.key,
    this.initialValue,
    this.min,
    this.max,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.enabled = true,
    this.focusNode,
    required this.builder,
  });

  /// The first amount; null for an empty field.
  final RawMoney? initialValue;

  /// The smallest amount. Give the field the same one.
  final RawMoney? min;

  /// The largest amount. Give the field the same one.
  final RawMoney? max;

  /// Returns what is wrong, or null when the amount is right.
  final FormFieldValidator<RawMoney>? validator;

  /// Called with the amount when the form is submitted and every field is right.
  final FormFieldSetter<RawMoney>? onSaved;

  /// Called as the amount changes.
  final ValueChanged<RawMoney?>? onChanged;

  /// When it is checked before the form is submitted. After a failed submit it
  /// always is, while it changes.
  final AutovalidateMode autovalidateMode;

  /// Whether it can be changed.
  final bool enabled;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Builds the [RawMoneyField] with what it gets.
  final RawFormFieldDetailsBuilder<RawMoney> builder;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return TypedFormField<RawMoney>(
      initialValue: initialValue,
      check: (value, text) {
        final own = RawMoneyField.errorOf(
          value,
          words,
          min: min,
          max: max,
          text: text,
        );
        // A text that can't be read comes before what the app says of an empty
        // field.
        return value == null
            ? own ?? validator?.call(null)
            : validator?.call(value) ?? own;
      },
      onSaved: onSaved,
      onChanged: onChanged,
      autovalidateMode: autovalidateMode,
      enabled: enabled,
      focusNode: focusNode,
      builder: builder,
    );
  }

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
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<RawFormFieldDetailsBuilder<RawMoney>>.has(
          'builder',
          builder,
        ),
      );
  }
}
