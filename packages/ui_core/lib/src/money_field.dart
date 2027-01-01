/// A field for an amount of money.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'internal/focus_leaving.dart';
import 'internal/typed_money.dart';
import 'internal/typed_text.dart';
import 'localizations.dart';
import 'money.dart';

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
    required this.sign,
    required this.signFirst,
    required this.onCurrencyChanged,
    required this.errorText,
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

  /// The sign of [currency] in the app's language, such as "€" or "CHF". Show it
  /// beside the text, not in it, and have a screen reader say the currency with
  /// the field's name.
  final String sign;

  /// Whether the language has [sign] before the number.
  final bool signFirst;

  /// Changes the currency, for a list beside the field; null if there is no
  /// other one, or if the field is disabled. The number stays.
  final ValueChanged<String>? onCurrencyChanged;

  /// What is wrong in the app's language, to show below the field: the amount is
  /// too low or too high, once the focus has left the field, or a pasted text
  /// isn't an amount. Null if nothing is.
  final String? errorText;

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
    this.autofocus = false,
  });

  /// The amount; null for an empty field.
  final RawMoney? value;

  /// The currencies people can choose from, by their ISO 4217 codes. An empty
  /// field begins with the first one.
  final List<String> currencies;

  /// Called with the new amount, or null when the user empties the field.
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

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What is wrong with [value] in the language of [words], for a form's
  /// validator: it is below [min] or above [max]. Null if nothing is.
  static String? errorOf(
    RawMoney? value,
    RawWidgetsLocalizations words, {
    RawMoney? min,
    RawMoney? max,
  }) {
    if (value == null) return null;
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
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawMoneyFieldState extends State<RawMoneyField> {
  TextEditingController? _ownController;
  FocusNode? _ownNode;
  bool _autofocused = false;
  // The amount last told or given.
  RawMoney? _value;
  late String _currency;
  late RawWidgetsLocalizations _words;
  // The last pasted text wasn't an amount.
  bool _refused = false;
  // The focus has left the field since its amount was last within the limits.
  bool _checked = false;
  // The field itself is writing.
  bool _writes = false;

  late final _formatter = TypedTextFormatter(_format(), onRefused: _refuse);

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _node =>
      widget.focusNode ?? (_ownNode ??= FocusNode(debugLabel: 'money field'));

  bool get _enabled => widget.onChanged != null;

  TypedMoney _format() => TypedMoney(
    currency: _currency,
    symbols: decimalSymbolsOf(_words),
    signed: (widget.min?.minorUnits ?? 0) < 0,
    currencyOf: _currencyOf,
    onCurrency: (currency) {
      _currency = currency;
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
    _node.addListener(_focusChanged);
    _controller.addListener(_textChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _words = RawWidgetsLocalizations.of(context);
    _formatter.format = _format();
    if (!_node.hasFocus) _write(_value);
    if (widget.autofocus && !_autofocused && _enabled) {
      _autofocused = true;
      FocusScope.of(context).autofocus(_node);
    }
  }

  @override
  void didUpdateWidget(RawMoneyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_textChanged);
      _controller.addListener(_textChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownNode)?.removeListener(_focusChanged);
      _node.addListener(_focusChanged);
    }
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
    if (given || oldWidget.controller != widget.controller) _write(_value);
    if (!_enabled && _node.hasFocus) _node.unfocus();
  }

  @override
  void dispose() {
    _leaving.dispose();
    _node.removeListener(_focusChanged);
    _controller.removeListener(_textChanged);
    _ownController?.dispose();
    _ownNode?.dispose();
    super.dispose();
  }

  late final RawFocusLeaving _leaving = RawFocusLeaving(
    hasFocus: () => !mounted || _node.hasFocus,
    left: _left,
  );

  void _focusChanged() {
    if (!_node.hasFocus) _leaving.lost();
    setState(() {});
  }

  void _left() {
    _write(_value);
    setState(() {
      _refused = false;
      _checked = _error != null;
    });
  }

  void _refuse() {
    if (!_refused) setState(() => _refused = true);
  }

  // What the field shows itself, which nobody has to be told of.
  void _write(RawMoney? money) {
    final text = money == null ? '' : _typed.write(money);
    if (_controller.text == text) return;
    _writes = true;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _writes = false;
  }

  void _textChanged() {
    if (_writes || !_controller.value.composing.isCollapsed) return;
    final value = _typed.read(_controller.text);
    if (value == _value) return;
    setState(() {
      _value = value;
      _refused = false;
      if (_error == null) _checked = false;
    });
    widget.onChanged?.call(value);
  }

  String? get _error =>
      RawMoneyField.errorOf(_value, _words, min: widget.min, max: widget.max);

  void _chooseCurrency(String currency) {
    if (currency == _currency) return;
    final old = _value;
    setState(() {
      _currency = currency;
      _formatter.format = _format();
      _refused = false;
      if (old == null) return;
      _value = _typed.read(_typed.show(_typed.figureOf(old)));
      _checked = _error != null;
    });
    _write(_value);
    if (old != null) widget.onChanged?.call(_value);
  }

  // The currency that people mean by [sign], the field's own before another one
  // that has the same.
  String? _currencyOf(String sign) {
    String plain(String text) => text
        .replaceAll(RegExp('[.\\s\u{A0}\u{200E}\u{200F}]'), '')
        .replaceAll('￥', '¥')
        .toUpperCase();
    final meant = plain(sign);
    final all = [_currency, ...widget.currencies];
    Iterable<String> signs(String currency) => [
      currency,
      currencySignOf(_words, currency).sign,
      currencySignOf(const DefaultRawWidgetsLocalizations(), currency).sign,
    ].map(plain);
    for (final currency in all) {
      if (signs(currency).contains(meant)) return currency;
    }
    // "$" for a dollar whose sign says which one it is.
    if (!const [r'$', '¥', '£'].contains(meant)) return null;
    for (final currency in all) {
      if (signs(currency).any((s) => s.contains(meant))) return currency;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final sign = currencySignOf(_words, _currency);
    final errorText = _refused
        ? _words.amountUnreadableLabel
        : _checked
        ? _error
        : null;
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    return ExcludeFocus(
      excluding: !_enabled,
      child: widget.fieldBuilder(
        context,
        RawMoneyFieldDetails(
          controller: _controller,
          focusNode: _node,
          keyboardType: TextInputType.numberWithOptions(
            decimal: RawMoney(0, _currency).fractionDigits > 0,
            signed: _typed.signed,
          ),
          inputFormatters: [_formatter],
          currency: _currency,
          sign: sign.sign,
          signFirst: sign.first,
          onCurrencyChanged: _enabled && widget.currencies.length > 1
              ? _chooseCurrency
              : null,
          errorText: errorText,
          states: {
            if (!_enabled) WidgetState.disabled,
            if (_enabled && _node.hasFocus) WidgetState.focused,
            if (wrong) WidgetState.error,
          },
        ),
      ),
    );
  }
}
