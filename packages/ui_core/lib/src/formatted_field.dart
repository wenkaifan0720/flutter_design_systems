/// Text fields that write what is typed in a format, such as a card number.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawInputDecorator;
import 'internal/decimal.dart' show digitValue;
import 'internal/typed_field.dart';
import 'internal/typed_text.dart';

/// How a [RawFormattedField] writes and reads its value.
///
/// Extend it for a format that a [RawMaskFormat] can't describe. An IBAN has as
/// many characters as its country says:
///
/// ```dart
/// class IbanFormat extends RawFieldFormat<String> {
///   const IbanFormat();
///
///   @override
///   bool keeps(String character) => RegExp('[A-Za-z0-9]').hasMatch(character);
///
///   @override
///   String? asTyped(String kept) => kept.length > 34
///       ? null
///       : kept.toUpperCase().replaceAllMapped(
///           RegExp('.{4}(?=.)'),
///           (four) => '${four[0]} ',
///         );
///
///   @override
///   String? read(String kept) => kept.length < 15 ? null : kept.toUpperCase();
///
///   @override
///   String write(String value) => value;
/// }
/// ```
///
/// {@category Forms & fields}
abstract class RawFieldFormat<T extends Object> {
  /// For subclasses.
  const RawFieldFormat();

  /// Whether [character] counts. What doesn't is dropped when it is typed or
  /// pasted: the spaces of a card number come from [asTyped] alone. Digits of any
  /// writing arrive as 0 to 9.
  bool keeps(String character);

  /// Writes [kept], all that counts so far: '4111111' becomes '4111 111'. Null if
  /// this can't be typed, such as one digit too many; the text stays as it was.
  ///
  /// Everything in [kept] has to stand in it, in the same order, and nothing else
  /// that [keeps] would keep.
  String? asTyped(String kept);

  /// The value of [kept], all that counts in the text; null while it isn't
  /// complete.
  T? read(String kept);

  /// What counts of [value]. [asTyped] writes it in the field.
  String write(T value);

  /// The keyboard for it.
  TextInputType get keyboardType => TextInputType.text;

  /// Writes the text of any other text field in this format.
  ///
  /// ```dart
  /// RawTextField(
  ///   inputFormatters: [const RawMaskFormat('## ##').formatter],
  ///   builder: (context, field) => field.editableText,
  /// )
  /// ```
  TextInputFormatter get formatter => TypedTextFormatter(_Typed(this));
}

/// A format with a place for each character: `RawMaskFormat('#### ####')`.
///
/// `#` is a digit, `A` a letter, which becomes a capital, and `*` either of them.
/// Everything else stands in the text as it is, and comes by itself. The value is
/// what was typed, without those marks, once every place is filled.
///
/// {@category Forms & fields}
class RawMaskFormat extends RawFieldFormat<String> {
  /// A format as [mask] says.
  const RawMaskFormat(this.mask);

  /// The places, such as `## ##` or `AAA-###`.
  final String mask;

  static final _letter = RegExp(r'^\p{L}$', unicode: true);
  static final _digit = RegExp(r'^[0-9]$');

  // One place holds one letter, which "SS" for "ß" isn't.
  static String _capital(String character) {
    final capital = character.toUpperCase();
    return capital.length == 1 ? capital : character;
  }

  bool get _digits => mask.contains(RegExp('[#*]'));
  bool get _letters => mask.contains(RegExp('[A*]'));

  @override
  bool keeps(String character) =>
      _digits && _digit.hasMatch(character) ||
      _letters && _letter.hasMatch(character);

  @override
  String? asTyped(String kept) {
    final text = StringBuffer();
    var at = 0;
    for (final place in mask.split('')) {
      if (at == kept.length) return '$text';
      if (!'#A*'.contains(place)) {
        assert(!keeps(place), '$place in the mask would count as typed');
        text.write(place);
        continue;
      }
      final character = kept[at++], isDigit = _digit.hasMatch(character);
      if (place == '#' && !isDigit || place == 'A' && isDigit) return null;
      text.write(_capital(character));
    }
    return at < kept.length ? null : '$text';
  }

  @override
  String? read(String kept) =>
      kept.length == mask.split('').where('#A*'.contains).length
      ? kept.split('').map(_capital).join()
      : null;

  @override
  String write(String value) => value.split('').where(keeps).join();

  @override
  TextInputType get keyboardType =>
      _letters ? TextInputType.text : TextInputType.number;

  @override
  bool operator ==(Object other) =>
      other is RawMaskFormat && other.mask == mask;

  @override
  int get hashCode => mask.hashCode;
}

// A format of the app, as the formatter wants it.
class _Typed<T extends Object> extends TypedText {
  const _Typed(this.format);

  final RawFieldFormat<T> format;

  @override
  (String, List<int>) take(String text) {
    final kept = StringBuffer();
    final places = <int>[];
    for (var i = 0; i < text.length; i++) {
      final character = '${digitValue(text[i]) ?? text[i]}';
      if (!format.keeps(character)) continue;
      kept.write(character);
      places.add(i);
    }
    return ('$kept', places);
  }

  @override
  (String, int)? put(String kept, int start, int end, String typed) {
    final more = take(typed).$1;
    if (typed.isNotEmpty && more.isEmpty) return null;
    final now = kept.replaceRange(start, end, more);
    return format.asTyped(now) == null ? null : (now, start + more.length);
  }

  @override
  String show(String kept) => format.asTyped(kept) ?? kept;
}

/// Why the text of a [RawFormattedField] isn't a value.
///
/// {@category Forms & fields}
enum RawFieldProblem {
  /// Something is missing, and the focus has left the field.
  incomplete,

  /// A pasted text doesn't fit the format, and the field stayed as it was.
  unreadable,
}

/// What [RawFormattedField.fieldBuilder] gets to build the field. Give the text
/// field the controller, the focus node, the keyboard type and the formatters,
/// and make it read-only while [states] has [WidgetState.disabled].
///
/// {@category Forms & fields}
@immutable
class RawFormattedFieldDetails {
  /// Made by the field.
  const RawFormattedFieldDetails({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.inputFormatters,
    required this.problem,
    this.readOnly = false,
    required this.states,
  });

  /// The field's controller. You dispose it only if you gave it to the field.
  final TextEditingController controller;

  /// The field's focus node. You dispose it only if you gave it to the field.
  final FocusNode focusNode;

  /// The keyboard for the format.
  final TextInputType keyboardType;

  /// Write the text in the format.
  final List<TextInputFormatter> inputFormatters;

  /// Why the text isn't a value, for your error text; null if nothing is wrong,
  /// or as long as the user is typing.
  final RawFieldProblem? problem;

  /// Whether the text field has to be read-only.
  final bool readOnly;

  /// The field's states: [WidgetState.focused], [WidgetState.disabled], and
  /// [WidgetState.error] with a [problem] or while a [RawInputDecorator] round it
  /// has an error.
  final Set<WidgetState> states;
}

/// Builds the field.
///
/// {@category Forms & fields}
typedef RawFormattedFieldBuilder = Widget Function(
  BuildContext context,
  RawFormattedFieldDetails details,
);

/// A text field that writes its text in a [format] while the user types, such as
/// a card number in fours.
///
/// The caret stays behind the character it was behind, also in the middle of the
/// text, and Backspace on a mark deletes the character before it. Marks in a
/// pasted text are dropped. For a phone number or an amount of money there are
/// fields of their own.
///
/// ```dart
/// RawFormattedField<String>(
///   format: const RawMaskFormat('#### #### #### ####'),
///   value: '4111111111111111',
///   onChanged: (digits) {},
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
class RawFormattedField<T extends Object> extends StatefulWidget {
  /// A field with [value], written as [format] says.
  const RawFormattedField({
    super.key,
    required this.format,
    required this.value,
    required this.onChanged,
    required this.fieldBuilder,
    this.controller,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
  });

  /// How the value is written and read.
  final RawFieldFormat<T> format;

  /// The value; null for an empty field, and while the text isn't complete. To
  /// empty the field then, clear the [controller].
  final T? value;

  /// Called with the new value, or with null once the text isn't complete any
  /// more.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<T?>? onChanged;

  /// Builds the text field.
  final RawFormattedFieldBuilder fieldBuilder;

  /// The text field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether the value can be read, selected and copied, but not changed.
  ///
  /// The field takes the focus then, also without an [onChanged].
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<RawFormattedField<T>> createState() => _RawFormattedFieldState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawFieldFormat<T>>('format', format))
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<T?>>.has('onChanged', onChanged))
      ..add(
        ObjectFlagProperty<RawFormattedFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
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

class _RawFormattedFieldState<T extends Object>
    extends State<RawFormattedField<T>>
    with TypedField {
  // The value last told or given.
  T? _value;
  RawFieldProblem? _problem;

  late final _formatter = TypedTextFormatter(
    _Typed(widget.format),
    onRefused: () => setState(() => _problem = RawFieldProblem.unreadable),
  );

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

  String get _kept => _formatter.format.take(controller.text).$1;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
    _show();
  }

  @override
  void didUpdateWidget(RawFormattedField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final kept = _kept, other = updateField();
    if (oldWidget.format != widget.format) {
      _formatter.format = _Typed(widget.format);
      if (_value == null && !other) write(_formatter.format.show(kept));
    }
    final given = widget.value != _value;
    if (given) {
      _value = widget.value;
      _problem = null;
    }
    if (given || other || oldWidget.format != widget.format && _value != null) {
      _show();
    }
  }

  void _show() {
    final value = _value;
    write(
      value == null ? '' : _formatter.format.show(widget.format.write(value)),
    );
  }

  @override
  void left() {
    if (_value != null) _show();
    setState(
      () => _problem = _value == null && controller.text.isNotEmpty
          ? RawFieldProblem.incomplete
          : null,
    );
  }

  @override
  void typed() {
    final value = widget.format.read(_kept);
    if (_problem != null) setState(() => _problem = null);
    if (value == _value) return;
    _value = value;
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !enabled,
    child: widget.fieldBuilder(
      context,
      RawFormattedFieldDetails(
        controller: controller,
        focusNode: focusNode,
        keyboardType: widget.format.keyboardType,
        inputFormatters: [_formatter],
        problem: _problem,
        readOnly: readOnly,
        states: statesOf(
          isError: _problem != null || RawInputDecorator.isErrorOf(context),
        ),
      ),
    ),
  );
}
