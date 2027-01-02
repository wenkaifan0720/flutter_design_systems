import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'country_list.dart';
import 'menu.dart';
import 'opening.dart';
import 'sheet.dart';
import 'text_field.dart';
import 'value_field.dart';

export 'package:ui_core/phone.dart' show RawPhoneNumber, RawPhoneProblem;

/// A field for a phone number, with a button for its country.
///
/// It writes the number as people in that country do. One that is typed or
/// pasted with a plus sign chooses its country itself. Once the focus has left
/// the field, it says when a number is too short or too long.
///
/// The button opens all countries with a search field, on a phone in a sheet.
///
/// ```dart
/// SpectrumPhoneField(
///   labelText: 'Phone',
///   value: phone,
///   onChanged: (value) => setState(() => phone = value),
/// )
/// ```
///
/// The names of the countries are English until your app has
/// `RawCountryNamesDelegate` of `package:ui_core/names.dart` among its
/// `localizationsDelegates`.
///
/// {@category Inputs}
class SpectrumPhoneField extends StatelessWidget {
  /// A field with the number [value].
  const SpectrumPhoneField({
    super.key,
    required this.value,
    required this.onChanged,
    this.initialCountry,
    this.countries,
    this.topCountries = const [],
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.readOnly = false,
    this.semanticLabel,
    this.size,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  });

  /// The number; null for an empty field.
  final RawPhoneNumber? value;

  /// Called with the new number, and with null when the field is emptied; null
  /// disables it.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// The country of an empty field, such as "DE"; that of the device when null.
  final String? initialCountry;

  /// The codes of the countries to choose from, such as "AT" and "DE"; null for
  /// all.
  ///
  /// A number from another country, which the user types with its calling code
  /// or the device fills in, stays as it is and is an error.
  final List<String>? countries;

  /// The codes of the countries that come first in the list, above a line and
  /// after the chosen one.
  final List<String> topCountries;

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

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The size. Without one it is the form's, or medium.
  final SpectrumSize? size;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [SpectrumThemeData.textFieldStyle], as
  /// [SpectrumTextField.style].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return RawPhoneField(
      value: value,
      initialCountry: initialCountry,
      countries: countries,
      topCountries: topCountries,
      onChanged: onChanged,
      readOnly: readOnly,
      focusNode: focusNode,
      autofocus: autofocus,
      fieldBuilder: (context, field) => SpectrumValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: !field.states.contains(WidgetState.disabled),
        readOnly: readOnly,
        autofocus: autofocus,
        keyboardType: field.keyboardType,
        inputFormatters: field.inputFormatters,
        autofillHints: field.autofillHints,
        textInputAction: textInputAction,
        // A phone number has the same order in every language.
        textDirection: TextDirection.ltr,
        labelText: labelText,
        semanticLabel: semanticLabel,
        hintText: hintText,
        helperText: helperText,
        noticeText: field.noticeText,
        errorText: errorText ?? field.errorText,
        required: required,
        size: size,
        style: style,
        side: (context, size) => readOnly
            ? SpectrumFieldSign(
                '${field.country}',
                semanticLabel: field.countryLabel,
                size: size,
                enabled: true,
              )
            : _CountryButton(field: field, size: size, direction: direction),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPhoneNumber>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawPhoneNumber?>>.has(
          'onChanged',
          onChanged,
        ),
      )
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
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The country, which opens the list.
class _CountryButton extends StatefulWidget {
  const _CountryButton({
    required this.field,
    required this.size,
    required this.direction,
  });

  final RawPhoneFieldDetails field;
  final SpectrumSize size;

  // That of the language, for the list.
  final TextDirection direction;

  @override
  State<_CountryButton> createState() => _CountryButtonState();
}

class _CountryButtonState extends State<_CountryButton> {
  bool _sheet = false;

  RawPhoneFieldDetails get _field => widget.field;

  Future<void> _showSheet() async {
    if (_sheet) return;
    setState(() => _sheet = true);
    final label = RawWidgetsLocalizations.of(context).countryLabel;
    final chosen = await Navigator.of(context, rootNavigator: true).push(
      spectrumSheetRoute<RawPhoneCountry>(
        context: context,
        semanticLabel: label,
        title: Text(label),
        // The rows have a space of their own.
        style: SpectrumStyle.from(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        ),
        builder: (context) => _list(
          onSelected: Navigator.of(context).pop,
          // The page is seen above it.
          maxHeight: math.min(560, MediaQuery.heightOf(context) * 0.7),
          keepsHeight: true,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _sheet = false);
    if (chosen != null) _field.onCountryChanged?.call(chosen.code);
  }

  Widget _list({
    required ValueChanged<RawPhoneCountry> onSelected,
    required double maxHeight,
    required bool keepsHeight,
  }) => SpectrumCountryList(
    countries: _field.countries,
    topCount: _field.topCount,
    value: _field.country,
    onSelected: onSelected,
    size: widget.size,
    maxHeight: maxHeight,
    keepsHeight: keepsHeight,
  );

  Widget _button({required bool isOpen, required VoidCallback open}) =>
      SpectrumFieldOpener(
        '${_field.country}',
        semanticLabel: _field.countryLabel,
        size: widget.size,
        isOpen: isOpen,
        onPressed: _field.onCountryChanged == null ? null : open,
      );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.widthOf(context) < 600) {
      return _button(isOpen: _sheet, open: _showSheet);
    }
    return RawPopover(
      motion: spectrumOpeningMotion,
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      placement: const RawPopoverPlacement(
        gap: 7,
        margin: 12,
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) =>
          _button(isOpen: anchor.isOpen, open: anchor.toggle),
      overlayBuilder: (context, info) => Directionality(
        textDirection: widget.direction,
        child: SizedBox(
          width: math.min(spectrumMenuWidth, info.maxSize.width),
          child: SpectrumFloating(
            info: info,
            layers: [SpectrumTheme.of(context).menuStyle],
            clip: true,
            child: _list(
              maxHeight: math.min(360, info.maxSize.height),
              // Above the field its top would move.
              keepsHeight: info.side == RawPopoverSide.above,
              onSelected: (country) {
                info.closeFor(RawOpenChangeReason.itemPress);
                _field.onCountryChanged?.call(country.code);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A [SpectrumPhoneField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the number.
///
/// A number that is too short, too long or from none of the [countries] is wrong
/// without a [validator], too. One that its country isn't known to have is not, as
/// countries give out new ones: the field only says so. To refuse it, ask for its
/// `problem`.
///
/// ```dart
/// SpectrumPhoneFormField(
///   labelText: 'Phone',
///   required: true,
///   validator: (number) => number == null ? 'Enter a phone number' : null,
///   onSaved: (number) => phone = number,
/// )
/// ```
///
/// {@category Inputs}
class SpectrumPhoneFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const SpectrumPhoneFormField({
    super.key,
    this.initialValue,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.initialCountry,
    this.countries,
    this.topCountries = const [],
    this.labelText,
    this.hintText,
    this.helperText,
    this.required = false,
    this.readOnly = false,
    this.enabled = true,
    this.semanticLabel,
    this.size,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  });

  /// The first number; null for an empty field.
  final RawPhoneNumber? initialValue;

  /// Returns the error, or null when the number is good.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is saved.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  /// Called with the number when it changes.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// When it is checked without being asked.
  final AutovalidateMode autovalidateMode;

  /// As [SpectrumPhoneField.initialCountry].
  final String? initialCountry;

  /// As [SpectrumPhoneField.countries].
  final List<String>? countries;

  /// As [SpectrumPhoneField.topCountries].
  final List<String> topCountries;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it can be used.
  final bool enabled;

  /// As [SpectrumPhoneField.semanticLabel].
  final String? semanticLabel;

  /// As [SpectrumPhoneField.size].
  final SpectrumSize? size;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [SpectrumThemeData.textFieldStyle], as
  /// [SpectrumTextField.style].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawPhoneFormField(
    initialValue: initialValue,
    countries: countries,
    validator: validator,
    onSaved: onSaved,
    onChanged: onChanged,
    autovalidateMode: autovalidateMode,
    enabled: enabled,
    focusNode: focusNode,
    builder: (context, form) => SpectrumPhoneField(
      value: form.value,
      onChanged: form.onChanged,
      errorText: form.errorText,
      focusNode: form.focusNode,
      initialCountry: initialCountry,
      countries: countries,
      topCountries: topCountries,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      required: required,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      size: size,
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
        DiagnosticsProperty<RawPhoneNumber>(
          'initialValue',
          initialValue,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
