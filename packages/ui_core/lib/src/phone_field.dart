/// A field for a phone number.
///
/// @docImport 'form_field.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'form_field.dart' show RawFormFieldDetailsBuilder, RawInputDecorator;
import 'internal/names_english.dart';
import 'internal/phone_text.dart';
import 'internal/typed_field.dart';
import 'internal/typed_form_field.dart';
import 'internal/typed_phone.dart';
import 'internal/typed_text.dart';
import 'localizations.dart';
import 'names.dart';
import 'phone_number.dart';

/// A country in the list of a [RawPhoneField].
///
/// {@category Forms & fields}
@immutable
class RawPhoneCountry {
  /// The country [code], whose numbers begin with [callingCode].
  const RawPhoneCountry({
    required this.code,
    required this.callingCode,
    required this.name,
  });

  /// Its ISO 3166 code, such as 'GB'.
  final String code;

  /// What its numbers begin with, such as '+44'.
  final String callingCode;

  /// Its name in the app's language, such as "United Kingdom". Have a screen
  /// reader say it in place of [code].
  final String name;

  /// Whether [query] looks for it: by its name, also the English one, its code or
  /// its calling code, with or without the plus sign.
  bool matches(String query) {
    final text = query.trim().toLowerCase();
    if (RegExp(r'^\+?[0-9]*$').hasMatch(text)) {
      return callingCode.startsWith('+${text.replaceFirst('+', '')}');
    }
    final english = RawCountryNames.english.names[code] ?? '';
    return code.toLowerCase() == text ||
        name.toLowerCase().contains(text) ||
        english.toLowerCase().contains(text);
  }

  @override
  bool operator ==(Object other) =>
      other is RawPhoneCountry && other.code == code && other.name == name;

  @override
  int get hashCode => Object.hash(code, name);

  @override
  String toString() => '$code $callingCode';
}

/// What [RawPhoneField.fieldBuilder] gets to build the field. Give the text
/// field the controller, the focus node, the keyboard type, the formatters and
/// the autofill hints, and make it read-only while [states] has
/// [WidgetState.disabled].
///
/// A phone number runs from left to right in every language: give the text field
/// [TextDirection.ltr], and [TextAlign.right] in an app that runs the other way.
///
/// {@category Forms & fields}
@immutable
class RawPhoneFieldDetails {
  /// Made by the phone field.
  const RawPhoneFieldDetails({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.inputFormatters,
    required this.autofillHints,
    required this.country,
    required this.countries,
    this.topCount = 0,
    required this.onCountryChanged,
    required this.errorText,
    required this.noticeText,
    this.readOnly = false,
    this.countryLabel = '',
    required this.states,
  });

  /// The field's controller. You dispose it only if you gave it to the phone
  /// field.
  final TextEditingController controller;

  /// The field's focus node. You dispose it only if you gave it to the phone
  /// field.
  final FocusNode focusNode;

  /// The keyboard for phone numbers.
  final TextInputType keyboardType;

  /// Write the number as its country does while it is typed, and read what is
  /// pasted.
  final List<TextInputFormatter> inputFormatters;

  /// Let the system offer the user's own number.
  final List<String> autofillHints;

  /// The country the number is from, for a button before it: "GB +44".
  final RawPhoneCountry country;

  /// What a screen reader says for the button, such as "Country, United Kingdom,
  /// +44".
  final String countryLabel;

  /// The countries one can choose: [country] first, so that Enter in a list that
  /// has just opened keeps it, then the [RawPhoneField.topCountries] or else the
  /// user's own, then the others in the alphabetical order of the app's language.
  ///
  /// [country] isn't among them if the number is from one that
  /// [RawPhoneField.countries] leaves out.
  final List<RawPhoneCountry> countries;

  /// How many of [countries] stand first, above a line. 0 without
  /// [RawPhoneField.topCountries], for no line.
  final int topCount;

  /// Changes the country, by its code, and puts the focus into the field; null if
  /// it is disabled or read-only. The digits stay. Call it in the tap itself, as Safari on an
  /// iPhone shows no keyboard later.
  final ValueChanged<String>? onCountryChanged;

  /// What is wrong in the app's language, to show below the field: the number is
  /// too short, too long or from a country that [RawPhoneField.countries] leaves
  /// out, once the focus has left the field, or a pasted text isn't a phone
  /// number. Null if nothing is.
  final String? errorText;

  /// A word of advice to show below the field, which isn't an error: no number of
  /// the country is like this one, as with [RawPhoneProblem.unknown]. Null if
  /// there is none.
  final String? noticeText;

  /// Whether the text field has to be read-only, with the country as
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
typedef RawPhoneFieldBuilder = Widget Function(
  BuildContext context,
  RawPhoneFieldDetails details,
);

/// A field for a phone number, with its country beside it.
///
/// It writes the number as its country does while the user types. A number with a
/// calling code, typed, pasted or filled in by the system, changes the country.
/// The value always has the calling code; the 0 that many countries dial at home
/// may be typed and isn't in it.
///
/// ```dart
/// RawPhoneField(
///   value: const RawPhoneNumber('+442079460018'),
///   onChanged: (number) {},
///   fieldBuilder: (context, field) => EditableText(
///     controller: field.controller,
///     focusNode: field.focusNode,
///     keyboardType: field.keyboardType,
///     inputFormatters: field.inputFormatters,
///     autofillHints: field.autofillHints,
///     textDirection: TextDirection.ltr,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawPhoneField extends StatefulWidget {
  /// A field with [value].
  const RawPhoneField({
    super.key,
    required this.value,
    this.initialCountry,
    this.countries,
    this.topCountries = const [],
    required this.onChanged,
    required this.fieldBuilder,
    this.controller,
    this.focusNode,
    this.readOnly = false,
    this.autofocus = false,
  });

  /// The number, also one that isn't complete yet; null for an empty field.
  final RawPhoneNumber? value;

  /// The ISO 3166 code of the country of an empty field, such as 'GB'; null for
  /// the user's own. One that [countries] leaves out isn't taken.
  final String? initialCountry;

  /// The codes of the countries one can choose, such as 'AT' and 'DE'; null for
  /// all.
  ///
  /// A number from elsewhere, which the user types with its calling code or the
  /// system fills in, stays as it is, with its country, and is an error.
  final List<String>? countries;

  /// The codes of the countries that stand first in the list, in this order and
  /// above a line. The chosen one stands before them.
  final List<String> topCountries;

  /// Called with the new number, or null when the user empties the field.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// Builds the text field, with the country beside it.
  final RawPhoneFieldBuilder fieldBuilder;

  /// The text field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether the number can be read, selected and copied, but not changed.
  ///
  /// The field takes the focus then, also without an [onChanged].
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What is wrong with [value] in the language of [words], for a form's
  /// validator: it is too short or too long, or from none of the [countries].
  /// Null if nothing is, or there is no number.
  ///
  /// A number with [RawPhoneProblem.unknown] passes, as countries give out new
  /// ones. To refuse it too, ask for its [RawPhoneNumber.problem].
  static String? errorOf(
    RawPhoneNumber? value,
    RawWidgetsLocalizations words, {
    List<String>? countries,
  }) {
    if (value != null && countries != null) {
      final country = _split(value, countries)?.$1.country;
      if (!countries.contains(country)) return words.phoneWrongCountryLabel;
    }
    return switch (value?.problem) {
      null || RawPhoneProblem.unknown => null,
      RawPhoneProblem.tooShort => words.phoneTooShortLabel,
      RawPhoneProblem.tooLong => words.phoneTooLongLabel,
    };
  }

  // As splitNumber. Where several countries have the number's calling code and it
  // could be from each, it is from one of [countries].
  static (PhoneRegion, String)? _split(
    RawPhoneNumber number,
    List<String>? countries, {
    PhoneRegion? now,
  }) {
    final parts = splitNumber(number, now: now);
    if (countries == null || countries.contains(parts?.$1.country)) {
      return parts;
    }
    for (final code in countries) {
      final region = PhoneRegion.of(code);
      if (region?.callingCode != parts?.$1.callingCode) continue;
      final other = splitNumber(number, now: region);
      if (other?.$1 == region) return other;
    }
    return parts;
  }

  @override
  State<RawPhoneField> createState() => _RawPhoneFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPhoneNumber>('value', value))
      ..add(
        StringProperty('initialCountry', initialCountry, defaultValue: null),
      )
      ..add(
        IterableProperty<String>('countries', countries, defaultValue: null),
      )
      ..add(
        IterableProperty<String>(
          'topCountries',
          topCountries,
          defaultValue: const <String>[],
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawPhoneNumber?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawPhoneFieldBuilder>.has(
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

class _RawPhoneFieldState extends State<RawPhoneField> with TypedField {
  // The number last told or given.
  RawPhoneNumber? _value;
  late PhoneRegion _region;
  // The user's own country.
  late PhoneRegion _home;
  late RawWidgetsLocalizations _words;
  // All countries by their codes, in the alphabetical order of the language.
  Map<String, RawPhoneCountry> _countries = const {};
  bool _started = false;
  // The last pasted text wasn't a phone number.
  bool _refused = false;
  // The focus has left the field since its number was last right.
  bool _checked = false;
  // The focus has left the field since its number was last changed.
  bool _rests = true;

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

  TypedPhone _format() => TypedPhone(_region, onRegion: _setRegion);

  void _setRegion(PhoneRegion region) {
    _region = region;
    _formatter.format = _format();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _words = RawWidgetsLocalizations.of(context);
    _home = _homeOf(context);
    final names = RawCountryNames.of(context).names;
    RawPhoneCountry country(String code) => RawPhoneCountry(
      code: code,
      callingCode: '+${PhoneRegion.of(code)!.callingCode}',
      name: names[code] ?? RawCountryNames.english.names[code] ?? code,
    );
    _countries = {
      for (final code in {...names.keys, ...RawCountryNames.english.names.keys})
        if (PhoneRegion.of(code) != null) code: country(code),
    };
    if (_started) return;
    _started = true;
    _region = _first;
    _take(widget.value);
  }

  bool _isTaken(String country) => widget.countries?.contains(country) ?? true;

  // The country of an empty field.
  PhoneRegion get _first {
    for (final code in [
      ?widget.initialCountry,
      _home.country,
      ...widget.topCountries,
      ...?widget.countries,
    ]) {
      final region = _isTaken(code) ? PhoneRegion.of(code) : null;
      if (region != null) return region;
    }
    return _home;
  }

  // The country of the device's settings, else one that speaks the app's
  // language.
  static PhoneRegion _homeOf(BuildContext context) {
    for (final locale in View.of(context).platformDispatcher.locales) {
      final region = PhoneRegion.of(locale.countryCode);
      if (region != null) return region;
    }
    final language = Localizations.maybeLocaleOf(context);
    return PhoneRegion.of(language?.countryCode) ??
        PhoneRegion.of(
          language == null ? null : countryOfLanguage[languageKeyOf(language)],
        ) ??
        PhoneRegion.of('US')!;
  }

  @override
  void didUpdateWidget(RawPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final other = updateField();
    final given = widget.value != _value;
    if (given) _refused = _checked = false;
    final others = !listEquals(oldWidget.countries, widget.countries);
    if (widget.value == null &&
        (oldWidget.initialCountry != widget.initialCountry ||
            (given || others) && !_isTaken(_region.country))) {
      _setRegion(_first);
    }
    if (given || other) _take(widget.value);
  }

  // Shows what the app gives.
  void _take(RawPhoneNumber? number) {
    _value = number;
    final parts = number == null ? null : _split(number);
    if (parts != null) _setRegion(parts.$1);
    write(
      number == null ? '' : _formatter.format.show(parts?.$2 ?? number.number),
    );
  }

  (PhoneRegion, String)? _split(RawPhoneNumber number) =>
      RawPhoneField._split(number, widget.countries, now: _region);

  RawPhoneNumber? _read() {
    final digits = _formatter.format.take(controller.text).$1;
    if (digits.isEmpty) return null;
    return digits.startsWith('+')
        ? RawPhoneNumber(digits)
        : numberOf(_region, digits);
  }

  @override
  void left() => setState(() {
    _refused = false;
    _checked = !readOnly && _error != null;
    _rests = true;
  });

  void _refuse() {
    if (!_refused) setState(() => _refused = true);
  }

  @override
  void typed() {
    final value = _read();
    // Whose number it is, of several countries with the same code, shows when it
    // is complete.
    final parts = value?.problem == null && value != null
        ? _split(value)
        : null;
    if (value == _value &&
        !_refused &&
        (parts == null || parts.$1 == _region)) {
      // The country alone may have changed, which the button shows.
      setState(() {});
      return;
    }
    final changed = value != _value;
    setState(() {
      _value = value;
      if (parts != null) _setRegion(parts.$1);
      _refused = _rests = false;
      if (_error == null) _checked = false;
    });
    if (changed) widget.onChanged?.call(value);
  }

  String? get _error =>
      RawPhoneField.errorOf(_value, _words, countries: widget.countries);

  void _chooseCountry(String country) {
    final region = PhoneRegion.of(country);
    if (region == null) return;
    takeFocus();
    if (region == _region) return;
    final digits = _formatter.format.take(controller.text).$1;
    final old = _value;
    setState(() {
      _setRegion(region);
      write(digits.startsWith('+') ? '' : region.write(digits));
      _value = _read();
      _refused = false;
      _checked = _checked && _error != null;
    });
    if (_value != old) widget.onChanged?.call(_value);
  }

  @override
  Widget build(BuildContext context) {
    final country = _countries[_region.country]!;
    final hasTop = widget.topCountries.isNotEmpty;
    final top = {
      for (final code in [
        country.code,
        if (hasTop) ...widget.topCountries else _home.country,
      ])
        if (_isTaken(code)) ?_countries[code],
    };
    final others = [
      for (final other in _countries.values)
        if (_isTaken(other.code) && !top.contains(other)) other,
    ];
    final errorText = _refused
        ? _words.phoneUnreadableLabel
        : _checked
        ? _error
        : null;
    return ExcludeFocus(
      excluding: !enabled,
      child: widget.fieldBuilder(
        context,
        RawPhoneFieldDetails(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.phone,
          inputFormatters: [_formatter],
          autofillHints: [if (!readOnly) AutofillHints.telephoneNumber],
          country: country,
          countries: [...top, ...others],
          topCount: hasTop && others.isNotEmpty ? top.length : 0,
          onCountryChanged: isEditable ? _chooseCountry : null,
          errorText: errorText,
          noticeText:
              _rests &&
                  !readOnly &&
                  errorText == null &&
                  _value?.problem == RawPhoneProblem.unknown
              ? _words.phoneUnknownLabel
              : null,
          readOnly: readOnly,
          countryLabel:
              '${_words.countryLabel}, ${country.name}, ${country.callingCode}',
          states: statesOf(
            isError: errorText != null || RawInputDecorator.isErrorOf(context),
          ),
        ),
      ),
    );
  }
}

/// A [RawPhoneField] for a [RawForm], which checks it when it is submitted.
///
/// A number that is too short, too long or from none of the [countries] is wrong,
/// after what [validator] says. One that no number of its country is like passes.
///
/// ```dart
/// RawPhoneFormField(
///   validator: (number) => number == null ? 'Enter a phone number' : null,
///   onSaved: (number) {},
///   builder: (context, form) => RawPhoneField(
///     value: form.value,
///     onChanged: form.onChanged,
///     controller: form.controller,
///     focusNode: form.focusNode,
///     fieldBuilder: (context, field) => RawInputDecorator(
///       labelText: 'Phone',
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
class RawPhoneFormField extends StatelessWidget {
  /// A form field that [builder] draws.
  const RawPhoneFormField({
    super.key,
    this.initialValue,
    this.countries,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.enabled = true,
    this.focusNode,
    required this.builder,
  });

  /// The first number; null for an empty field.
  final RawPhoneNumber? initialValue;

  /// The [RawPhoneField.countries]. Give them to the field too.
  final List<String>? countries;

  /// Returns what is wrong, or null when the number is right.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is submitted and every field is right.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  /// Called as the number changes.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// When it is checked before the form is submitted. After a failed submit it
  /// always is, while it changes.
  final AutovalidateMode autovalidateMode;

  /// Whether it can be changed.
  final bool enabled;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Builds the [RawPhoneField] with what it gets.
  final RawFormFieldDetailsBuilder<RawPhoneNumber> builder;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return TypedFormField<RawPhoneNumber>(
      initialValue: initialValue,
      check: (value, text) =>
          validator?.call(value) ??
          RawPhoneField.errorOf(value, words, countries: countries),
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
        DiagnosticsProperty<RawPhoneNumber>(
          'initialValue',
          initialValue,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>('countries', countries, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<RawPhoneNumber>>.has(
          'validator',
          validator,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldSetter<RawPhoneNumber>>.has(
          'onSaved',
          onSaved,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawPhoneNumber?>>.has(
          'onChanged',
          onChanged,
        ),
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
        ObjectFlagProperty<RawFormFieldDetailsBuilder<RawPhoneNumber>>.has(
          'builder',
          builder,
        ),
      );
  }
}
