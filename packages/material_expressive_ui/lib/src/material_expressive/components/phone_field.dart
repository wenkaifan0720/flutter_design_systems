/// The field for a phone number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../internal/country_list.dart';
import '../internal/value_field.dart';
import '../parts/entering.dart';
import '../spacing.dart';
import '../theme.dart';
import 'menus.dart';
import 'sheet.dart';
import 'text_fields.dart';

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
/// ExpressivePhoneField(
///   labelText: 'Phone',
///   value: phone,
///   onChanged: (value) => setState(() => phone = value),
/// )
/// ```
///
/// The names of the countries are English until your app has
/// `RawCountryNamesDelegate` of `package:ui_core/names.dart` among its
/// `localizationsDelegates`.
class ExpressivePhoneField extends StatelessWidget {
  /// A field with the number [value].
  const ExpressivePhoneField({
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
    this.readOnly = false,
    this.semanticLabel,
    this.kind = ExpressiveTextFieldKind.filled,
    this.rounded = false,
    this.tonal = false,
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

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Whether it is filled or has a border.
  final ExpressiveTextFieldKind kind;

  /// Whether it has round ends.
  final bool rounded;

  /// Whether it has the tonal colours.
  final bool tonal;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [ExpressiveThemeData.textFieldTheme], as
  /// [ExpressiveTextField.style].
  final ExpressiveComponentThemeData? style;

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
      fieldBuilder: (context, field) => ExpressiveValueField(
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
        kind: kind,
        style: style,
        rounded: rounded,
        tonal: tonal,
        labelText: labelText,
        semanticLabel: semanticLabel,
        hintText: hintText,
        helperText: helperText,
        noticeText: field.noticeText,
        errorText: errorText ?? field.errorText,
        sign: '${field.country}',
        signLabel: field.countryLabel,
        buttonBuilder: readOnly
            ? null
            : (context, fieldWidth) => _CountryButton(
                field: field,
                rounded: rounded,
                direction: direction,
                fieldWidth: fieldWidth,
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The country, which opens the list.
class _CountryButton extends StatefulWidget {
  const _CountryButton({
    required this.field,
    required this.rounded,
    required this.direction,
    required this.fieldWidth,
  });

  final RawPhoneFieldDetails field;
  final bool rounded;

  // That of the language, for the list.
  final TextDirection direction;

  final double Function() fieldWidth;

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
    final chosen = await showExpressiveBottomSheet<RawPhoneCountry>(
      context,
      skipPartiallyExpanded: true,
      builder: (context) => Semantics(
        container: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ExpressiveSpacing.s16,
                0,
                ExpressiveSpacing.s16,
                ExpressiveSpacing.s16,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  label,
                  style: context.expressiveTheme.type.titleLarge,
                ),
              ),
            ),
            Flexible(
              child: _list(
                onSelected: Navigator.of(context).pop,
                // The page is seen above it.
                maxHeight: math.min(560, MediaQuery.heightOf(context) * 0.7),
                keepsHeight: true,
                isSheet: true,
              ),
            ),
          ],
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
    bool isSheet = false,
  }) => ExpressiveCountryList(
    countries: _field.countries,
    topCount: _field.topCount,
    value: _field.country,
    onSelected: onSelected,
    maxHeight: maxHeight,
    keepsHeight: keepsHeight,
    isSheet: isSheet,
  );

  Widget _button({required bool isOpen, required VoidCallback open}) =>
      ExpressiveFieldOpener(
        '${_field.country}',
        semanticLabel: _field.countryLabel,
        rounded: widget.rounded,
        isOpen: isOpen,
        onPressed: _field.onCountryChanged == null ? null : open,
      );

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.widthOf(context) < 600) {
      return _button(isOpen: _sheet, open: _showSheet);
    }
    return RawPopover(
      // As a menu of an ExpressiveMenuBar.
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      placement: const RawPopoverPlacement(
        align: RawPopoverAlign.start,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      anchorBuilder: (context, anchor) =>
          _button(isOpen: anchor.isOpen, open: anchor.toggle),
      overlayBuilder: (context, info) => Directionality(
        textDirection: widget.direction,
        child: SizedBox(
          // As wide as the field, as the list of a select.
          width: math.min(
            math.max(280, widget.fieldWidth()),
            info.maxSize.width,
          ),
          child: expressiveEntering(
            info.animation,
            ExpressivePopoverSurface(
              padding: EdgeInsets.zero,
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
            above: info.side == RawPopoverSide.above,
          ),
        ),
      ),
    );
  }
}

/// A [ExpressivePhoneField] that belongs to a Flutter [Form]: [validator] returns the
/// error, and [onSaved] gets the number.
///
/// A number that is too short, too long or from none of the [countries] is wrong
/// without a [validator], too. One that its country isn't known to have is not, as
/// countries give out new ones: the field only says so. To refuse it, ask for its
/// `problem`.
///
/// ```dart
/// ExpressivePhoneFormField(
///   labelText: 'Phone',
///   validator: (number) => number == null ? 'Enter a phone number' : null,
///   onSaved: (number) => phone = number,
/// )
/// ```
class ExpressivePhoneFormField extends StatelessWidget {
  /// A field that belongs to the form above it.
  const ExpressivePhoneFormField({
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
    this.readOnly = false,
    this.enabled = true,
    this.semanticLabel,
    this.kind = ExpressiveTextFieldKind.filled,
    this.rounded = false,
    this.tonal = false,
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

  /// As [ExpressivePhoneField.initialCountry].
  final String? initialCountry;

  /// As [ExpressivePhoneField.countries].
  final List<String>? countries;

  /// As [ExpressivePhoneField.topCountries].
  final List<String> topCountries;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it can be used.
  final bool enabled;

  /// As [ExpressivePhoneField.semanticLabel].
  final String? semanticLabel;

  /// As [ExpressivePhoneField.kind].
  final ExpressiveTextFieldKind kind;

  /// As [ExpressivePhoneField.rounded].
  final bool rounded;

  /// As [ExpressivePhoneField.tonal].
  final bool tonal;

  /// The focus node of the number; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says.
  final TextInputAction? textInputAction;

  /// Its style, over [ExpressiveThemeData.textFieldTheme], as
  /// [ExpressiveTextField.style].
  final ExpressiveComponentThemeData? style;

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
    builder: (context, form) => ExpressivePhoneField(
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
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      kind: kind,
      rounded: rounded,
      tonal: tonal,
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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveTextFieldKind>(
          'kind',
          kind,
          defaultValue: ExpressiveTextFieldKind.filled,
        ),
      )
      ..add(FlagProperty('rounded', value: rounded, ifTrue: 'rounded'))
      ..add(FlagProperty('tonal', value: tonal, ifTrue: 'tonal'))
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
