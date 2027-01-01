/// A field for a phone number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/country_list.dart';
import '../helpers/field_group.dart';
import '../theme.dart';
import 'form_field.dart';
import 'menu.dart';
import 'sheet.dart';

export 'package:ui_core/phone.dart' show RawPhoneNumber, RawPhoneProblem;

/// A field for a phone number, with a button for the country before it.
///
/// It writes the number as its country does while you type. A number that begins
/// with +49, typed or pasted, changes the country. The value always has the
/// calling code. Once you leave the field it says whether the number is too short
/// or too long.
///
/// The names in the list of countries are English unless your app has
/// `RawCountryNamesDelegate` from `package:ui_core/names.dart` in its
/// `localizationsDelegates`.
///
/// ```dart
/// MinimalPhoneField(labelText: 'Phone', value: phone, onChanged: setPhone)
/// ```
class MinimalPhoneField extends StatelessWidget {
  /// A field with the number [value].
  const MinimalPhoneField({
    super.key,
    required this.value,
    this.initialCountry,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.style,
  });

  /// The number; null for an empty field.
  final RawPhoneNumber? value;

  /// The ISO 3166 code of the country of an empty field, such as `GB`; the
  /// user's own when null.
  final String? initialCountry;

  /// Called with the number as it changes, or null when it is emptied; null
  /// disables the field.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of its own.
  final String? errorText;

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
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawPhoneField(
      value: value,
      initialCountry: initialCountry,
      onChanged: onChanged,
      focusNode: focusNode,
      fieldBuilder: (context, field) => MinimalFieldGroup(
        labelText: labelText,
        hintText: hintText,
        helperText: field.noticeText ?? helperText,
        errorText: errorText ?? field.errorText,
        required: required,
        controller: field.controller,
        focusNode: field.focusNode,
        autofocus: autofocus,
        enabled: onChanged != null,
        keyboardType: field.keyboardType,
        textInputAction: textInputAction,
        inputFormatters: field.inputFormatters,
        autofillHints: field.autofillHints,
        // "GB +44" and the number are read as one, in every language.
        textDirection: TextDirection.ltr,
        style: style,
        prefix: _CountryButton(field: field, label: words.countryLabel),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawPhoneNumber>('value', value, defaultValue: null),
      )
      ..add(
        StringProperty('initialCountry', initialCountry, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawPhoneNumber?>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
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

/// The country, which opens the list: a card beside it, or a sheet on a phone.
class _CountryButton extends StatelessWidget {
  const _CountryButton({required this.field, required this.label});

  final RawPhoneFieldDetails field;
  final String label;

  Future<void> _choose(BuildContext button) async {
    Widget list(BuildContext context, double most) {
      final media = MediaQuery.of(context);
      return MinimalCountryList(
        countries: field.countries,
        value: field.country,
        maxHeight: math.min(
          most,
          (media.size.height - media.viewInsets.bottom) * 0.7,
        ),
        onSelected: Navigator.of(context).pop,
      );
    }

    final box = button.findRenderObject()! as RenderBox;
    final chosen = MinimalLayout.isCompact(button)
        ? await minimalFocusBack(
            button,
            () => showMinimalBottomSheet<RawPhoneCountry>(
              button,
              title: Text(label),
              builder: (context) => list(context, 560),
            ),
          )
        : await minimalPopover<RawPhoneCountry>(
            button,
            opener: button,
            isWhole: true,
            anchor: box.localToGlobal(Offset.zero) & box.size,
            semanticLabel: label,
            width: 320,
            tallest: 370,
            builder: (context) => Padding(
              padding: const EdgeInsets.all(MinimalSpacing.s4),
              child: list(context, 360),
            ),
          );
    if (chosen != null && button.mounted) {
      field.onCountryChanged?.call(chosen.code);
    }
  }

  @override
  Widget build(BuildContext context) => MinimalFieldButton(
    '${field.country}',
    semanticLabel:
        '$label, ${field.country.name}, ${field.country.callingCode}',
    open: field.onCountryChanged == null ? null : _choose,
  );
}

/// A [MinimalPhoneField] for a [MinimalForm]: [validator] returns the error text
/// and [onSaved] receives the number.
///
/// A number that is too short or too long is wrong without a [validator]. One that
/// no number of its country is like passes, with a word of advice under the
/// field, as countries give out new ones; to refuse it, ask for its
/// `problem`.
///
/// ```dart
/// MinimalPhoneFormField(labelText: 'Phone', required: true, validator: (number) => number == null ? 'Enter a phone number' : null, onSaved: (number) => phone = number)
/// ```
class MinimalPhoneFormField extends StatefulWidget {
  /// A field that belongs to its form.
  const MinimalPhoneFormField({
    super.key,
    this.initialValue,
    this.initialCountry,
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

  /// The first number; null for an empty field.
  final RawPhoneNumber? initialValue;

  /// As [MinimalPhoneField.initialCountry].
  final String? initialCountry;

  /// Returns the error text, or null when the number is right.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is submitted and every field is right.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  /// Called as the number changes.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// When the field checks its number by itself. After a failed submit it always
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
  State<MinimalPhoneFormField> createState() => _MinimalPhoneFormFieldState();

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
        StringProperty('initialCountry', initialCountry, defaultValue: null),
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

class _MinimalPhoneFormFieldState extends State<MinimalPhoneFormField> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ??
      (_own ??= FocusNode(debugLabel: 'MinimalPhoneFormField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawFormField<RawPhoneNumber>(
    initialValue: widget.initialValue,
    focusNode: _focus,
    validator: (value) =>
        widget.validator?.call(value) ??
        RawPhoneField.errorOf(value, RawWidgetsLocalizations.of(context)),
    onSaved: widget.onSaved,
    autovalidateMode: widget.autovalidateMode,
    enabled: widget.enabled,
    builder: (field) => MinimalPhoneField(
      value: field.value,
      initialCountry: widget.initialCountry,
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
      required: widget.required,
      focusNode: _focus,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      style: widget.style,
    ),
  );
}
