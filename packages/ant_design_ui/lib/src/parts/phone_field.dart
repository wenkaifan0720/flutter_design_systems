import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'country_list.dart';
import 'field.dart';
import 'joined_entry.dart';
import 'opening.dart';
import 'popup.dart';
import 'select.dart';

export 'package:ui_core/phone.dart' show RawPhoneNumber, RawPhoneProblem;

/// A field for a phone number, joined to a select for its country.
///
/// It writes the number as people in that country do. One that is typed or
/// pasted with a plus sign selects its country itself. Once the focus has left
/// the field, it says when a number is too short or too long.
///
/// The select opens all countries with a search field, on a phone in a sheet.
///
/// ```dart
/// AntPhoneField(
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
class AntPhoneField extends StatelessWidget {
  /// A field with the number [value].
  const AntPhoneField({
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
    this.variant,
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
  /// after the selected one.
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

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether the number can only be read and copied.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The size on a desktop; when null, that of its form, or [AntSize.middle]
  /// without one.
  final AntSize? size;

  /// How the field looks; when null, as in its form.
  final AntFieldVariant? variant;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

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
      fieldBuilder: (context, field) => AntJoinedEntry(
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
        size: size,
        variant: variant,
        style: style,
        buttonBuilder: (context, layers, size, variant) => _CountrySelect(
          field: field,
          readOnly: readOnly,
          direction: direction,
          layers: layers,
          size: size,
          variant: variant,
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
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'read only'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The country, which opens the list.
class _CountrySelect extends StatefulWidget {
  const _CountrySelect({
    required this.field,
    required this.readOnly,
    required this.direction,
    required this.layers,
    required this.size,
    required this.variant,
  });

  final RawPhoneFieldDetails field;
  final bool readOnly;

  // That of the language, for the list.
  final TextDirection direction;
  final AntLayers layers;
  final AntSize size;
  final AntFieldVariant variant;

  @override
  State<_CountrySelect> createState() => _CountrySelectState();
}

class _CountrySelectState extends State<_CountrySelect> {
  final MenuController _controller = MenuController();
  bool _sheet = false;

  RawPhoneFieldDetails get _field => widget.field;

  Future<void> _showSheet() async {
    if (_sheet) return;
    setState(() => _sheet = true);
    final chosen = await showAntPopup<RawPhoneCountry>(
      context: context,
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      showCloseButton: false,
      builder: (context) {
        final media = MediaQuery.of(context);
        return AntCountryList(
          countries: _field.countries,
          topCount: _field.topCount,
          value: _field.country,
          onSelected: Navigator.of(context).pop,
          // The page is seen above it, and the keyboard below.
          maxHeight: math.min(
            560,
            (media.size.height - media.viewInsets.bottom) * 0.7,
          ),
          keepsHeight: true,
        );
      },
    );
    if (!mounted) return;
    setState(() => _sheet = false);
    if (chosen != null) _field.onCountryChanged?.call(chosen.code);
  }

  Widget _button(String label, {required bool isOpen, VoidCallback? open}) {
    final country = _field.country;
    Widget face(Set<WidgetState> states) => antSelectFace(
      AntPart(context, widget.layers, states, size: widget.size),
      variant: widget.variant,
      text: '$country',
      isOpen: isOpen,
      isCompact: true,
      hasArrow: !widget.readOnly,
    );
    final value = '${country.name}, ${country.callingCode}';
    if (widget.readOnly) {
      return Semantics(
        container: true,
        label: label,
        value: value,
        excludeSemantics: true,
        child: face({
          if (RawInputDecorator.isErrorOf(context)) WidgetState.error,
        }),
      );
    }
    return RawButton(
      onPressed: open,
      expanded: isOpen,
      semanticLabel: label,
      semanticValue: value,
      isError: RawInputDecorator.isErrorOf(context),
      mouseCursor: AntPart.cursor(widget.layers, enabled: open != null),
      builder: (context, states, _) => face(
        states.difference({
          if (isOpen) ...{WidgetState.pressed, WidgetState.focused},
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = RawWidgetsLocalizations.of(context).countryLabel;
    final enabled = _field.onCountryChanged != null;
    if (widget.readOnly || AntTheme.of(context).isMobile) {
      return AntReach(
        child: _button(
          label,
          isOpen: _sheet,
          open: enabled ? _showSheet : null,
        ),
      );
    }
    return RawPopover(
      controller: _controller,
      motion: antPopoverMotion,
      semanticLabel: label,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        preferredExtent: _height,
      ),
      anchorBuilder: (context, anchor) => _button(
        label,
        isOpen: anchor.isOpen,
        open: enabled ? anchor.toggle : null,
      ),
      overlayBuilder: (context, info) => Directionality(
        textDirection: widget.direction,
        child: AntFloating(
          info: info,
          layers: [AntTheme.of(context).dropdownStyle],
          child: SizedBox(
            width: math.min(
              MediaQuery.textScalerOf(context).scale(300),
              info.maxSize.width,
            ),
            child: AntCountryList(
              countries: _field.countries,
              topCount: _field.topCount,
              value: _field.country,
              maxHeight: math.min(_height, info.maxSize.height),
              // Over the field its top would move.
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

  // The search field over as many rows as a select shows.
  static const double _height = 49 + 256 + 8;
}

/// An [AntPhoneField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the number.
///
/// A number that is too short, too long or from none of the [countries] is wrong
/// without a [validator], too. One that its country isn't known to have is not, as countries give out new
/// ones: the field only says so. To refuse it, ask for its `problem`.
///
/// ```dart
/// AntPhoneFormField(
///   labelText: 'Phone',
///   required: true,
///   validator: (number) => number == null ? 'Enter a phone number' : null,
///   onSaved: (number) => phone = number,
/// )
/// ```
///
/// {@category Inputs}
class AntPhoneFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const AntPhoneFormField({
    super.key,
    this.initialValue,
    this.initialCountry,
    this.countries,
    this.topCountries = const [],
    this.validator,
    this.onSaved,
    this.onChanged,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.labelText,
    this.hintText,
    this.helperText,
    this.required = false,
    this.enabled = true,
    this.semanticLabel,
    this.size,
    this.variant,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  });

  /// The first number; null for an empty field.
  final RawPhoneNumber? initialValue;

  /// As [AntPhoneField.initialCountry].
  final String? initialCountry;

  /// As [AntPhoneField.countries].
  final List<String>? countries;

  /// As [AntPhoneField.topCountries].
  final List<String> topCountries;

  /// Returns the error, or null when the number is good.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is saved.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  /// Called with the number when it changes.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// When it is checked without being asked.
  final AutovalidateMode autovalidateMode;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether the label has a mark. The [validator] checks that the field is
  /// filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// As [AntPhoneField.semanticLabel].
  final String? semanticLabel;

  /// As [AntPhoneField.size].
  final AntSize? size;

  /// As [AntPhoneField.variant].
  final AntFieldVariant? variant;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [AntThemeData.inputStyle].
  final AntStyle? style;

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
    builder: (context, form) => AntPhoneField(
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
      semanticLabel: semanticLabel,
      size: size,
      variant: variant,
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
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
