import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import 'overlays.dart' show CarbonSheet, carbonSheetRoute;
import 'parts/country_list.dart';
import 'parts/hanging_list.dart';
import 'parts/menu.dart';
import 'parts/value_field.dart';
import 'text_field.dart' show CarbonTextField;
import 'theme.dart';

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
/// CarbonPhoneField(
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
/// {@category Forms}
class CarbonPhoneField extends StatelessWidget {
  /// A field with the number [value].
  const CarbonPhoneField({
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

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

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
      fieldBuilder: (context, field) => CarbonValueField(
        controller: field.controller,
        focusNode: field.focusNode,
        enabled: !field.states.contains(WidgetState.disabled),
        readOnly: readOnly,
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
        warningText: field.noticeText,
        errorText: errorText ?? field.errorText,
        required: required,
        style: style,
        hasButton: !readOnly,
        sideBuilder: (context, boxWidth) => readOnly
            ? CarbonFieldSign(
                '${field.country}',
                semanticLabel: field.countryLabel,
                enabled: true,
                isFirst: true,
              )
            : _CountryButton(
                field: field,
                boxWidth: boxWidth,
                direction: direction,
              ),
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
      ..add(
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

// The country, which opens the list.
class _CountryButton extends StatefulWidget {
  const _CountryButton({
    required this.field,
    required this.boxWidth,
    required this.direction,
  });

  final RawPhoneFieldDetails field;
  final double Function() boxWidth;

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
      carbonSheetRoute<RawPhoneCountry>(
        context: context,
        semanticLabel: label,
        childMayScroll: true,
        builder: (context) => CarbonSheet(
          title: Text(label),
          onClose: Navigator.of(context).maybePop,
          style: CarbonStyle.from(
            padding: const EdgeInsets.only(top: CarbonSpacing.spacing03),
          ),
          child: CarbonCountryList(
            countries: _field.countries,
            topCount: _field.topCount,
            value: _field.country,
            onSelected: Navigator.of(context).pop,
            // The page is seen above it.
            maxHeight: math.min(560, MediaQuery.heightOf(context) * 0.7),
            keepsHeight: true,
            isSheet: true,
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _sheet = false);
    if (chosen != null) _field.onCountryChanged?.call(chosen.code);
  }

  Widget _button({required bool isOpen, required VoidCallback open}) =>
      CarbonFieldOpener(
        '${_field.country}',
        semanticLabel: _field.countryLabel,
        isOpen: isOpen,
        onPressed: _field.onCountryChanged == null ? null : open,
      );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.widthOf(context) < 600) {
      return _button(isOpen: _sheet, open: _showSheet);
    }
    final menu = RawStyleOf([CarbonTheme.of(context).menuStyle], const {});
    return CarbonHangingList(
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      boxWidth: widget.boxWidth,
      isFirst: true,
      textDirection: widget.direction,
      buttonBuilder: (context, anchor) =>
          _button(isOpen: anchor.isOpen, open: anchor.toggle),
      listBuilder: (context, info) => CarbonPanelReveal(
        animation: info.animation,
        below: info.side != RawPopoverSide.above,
        child: CarbonPanel(
          style: menu,
          padding: EdgeInsets.zero,
          child: CarbonCountryList(
            countries: _field.countries,
            topCount: _field.topCount,
            value: _field.country,
            maxHeight: carbonMenuHeight(menu, info.maxSize.height),
            // Above the field its top would move.
            keepsHeight: info.side == RawPopoverSide.above,
            onSelected: (country) {
              info.closeFor(RawOpenChangeReason.itemPress);
              _field.onCountryChanged?.call(country.code);
            },
          ),
        ),
      ),
    );
  }
}

/// A [CarbonPhoneField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the number.
///
/// A number that is too short, too long or from none of the [countries] is wrong
/// without a [validator], too. One that its country isn't known to have is not, as
/// countries give out new ones: the field only says so. To refuse it, ask for its
/// `problem`.
///
/// ```dart
/// CarbonPhoneFormField(
///   labelText: 'Phone',
///   required: true,
///   validator: (number) => number == null ? 'Enter a phone number' : null,
///   onSaved: (number) => phone = number,
/// )
/// ```
///
/// {@category Forms}
class CarbonPhoneFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const CarbonPhoneFormField({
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

  /// As [CarbonPhoneField.initialCountry].
  final String? initialCountry;

  /// As [CarbonPhoneField.countries].
  final List<String>? countries;

  /// As [CarbonPhoneField.topCountries].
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

  /// As [CarbonPhoneField.semanticLabel].
  final String? semanticLabel;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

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
    builder: (context, form) => CarbonPhoneField(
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
