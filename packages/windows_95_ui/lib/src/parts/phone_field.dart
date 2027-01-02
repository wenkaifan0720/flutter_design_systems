import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'field.dart';
import 'field_button.dart';
import 'held_mouse.dart';
import 'pane.dart';
import 'search_list.dart';
import 'sheet.dart';
import 'text_field.dart';

/// A field for a phone number, with a button for its country.
///
/// It writes the number as its country does while the user types. A pasted number
/// that begins with a plus sign brings its country with it.
///
/// The names in the list of countries are English unless your app has
/// `RawCountryNamesDelegate` from `package:ui_core/names.dart` in its
/// `localizationsDelegates`.
///
/// ```dart
/// Win95PhoneField(
///   labelText: 'Phone:',
///   value: phone,
///   onChanged: (number) => setState(() => phone = number),
/// )
/// ```
///
/// {@category Forms}
class Win95PhoneField extends StatelessWidget {
  /// A field with the number [value].
  const Win95PhoneField({
    super.key,
    required this.value,
    required this.onChanged,
    this.initialCountry,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.semanticLabel,
    this.style,
  });

  /// The number; null for none.
  final RawPhoneNumber? value;

  /// Called with the number as it changes, and with null when the field is cleared;
  /// null disables it.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// The ISO 3166 code of the country of an empty field, such as `GB`; the user's
  /// own when null.
  final String? initialCountry;

  /// The focus node of the text; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// Grey text in it while it is empty.
  final String? hintText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText]. Null says so by itself of a number that is too short or too
  /// long.
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) => RawPhoneField(
    value: value,
    initialCountry: initialCountry,
    onChanged: onChanged,
    focusNode: focusNode,
    fieldBuilder: (context, field) => Win95Field(
      labelText: labelText,
      helperText: field.noticeText ?? helperText,
      errorText: errorText ?? field.errorText,
      enabled: onChanged != null,
      focusNode: field.focusNode,
      // "GB +44" and the number are read as one, in every language.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Win95TextField(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          autofillHints: field.autofillHints,
          textInputAction: textInputAction,
          autofocus: autofocus,
          enabled: onChanged != null,
          hintText: hintText,
          semanticLabel: labelText == null ? semanticLabel : null,
          leading: Win95AtFieldEdge(
            child: _CountryButton(
              field: field,
              direction: Directionality.of(context),
            ),
          ),
          style: style,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPhoneNumber>('value', value))
      ..add(
        StringProperty('initialCountry', initialCountry, defaultValue: null),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// The country, which opens the list of them: a pane below it, or a sheet with a
// finger.
class _CountryButton extends StatelessWidget {
  const _CountryButton({required this.field, required this.direction});

  final RawPhoneFieldDetails field;

  // That of the app, for what opens.
  final TextDirection direction;

  Widget _button(
    BuildContext context,
    VoidCallback? onPressed, {
    required bool isOpen,
  }) {
    final RawPhoneCountry(:name, :callingCode) = field.country;
    final label = RawWidgetsLocalizations.of(context).countryLabel;
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: field.onCountryChanged == null ? null : onPressed,
        expanded: isOpen,
        semanticLabel: label,
        semanticValue: '$name, $callingCode',
        excludeSemantics: true,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) => Win95FieldListFace(
          label: '${field.country}',
          states: states,
          isOpen: isOpen,
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    double most,
    ValueChanged<RawPhoneCountry> onChosen,
  ) => Directionality(
    textDirection: direction,
    child: Win95SearchList(
      hintText: RawWidgetsLocalizations.of(context).searchFieldLabel,
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      maxHeight: most,
      score: _score,
      hasDetails: true,
      isChosen: (command) => command.data == field.country,
      commands: [
        for (final country in field.countries)
          RawCommand(
            label: country.name,
            keywords: [
              RawCountryNames.english.names[country.code] ?? '',
              country.code,
              country.callingCode,
              country.callingCode.substring(1),
            ],
            shortcut: country.callingCode,
            data: country,
          ),
      ],
      onSelected: (command) => onChosen(command.data! as RawPhoneCountry),
    ),
  );

  // Letters that stand in the name one after the other, and digits that the code
  // begins with.
  static int? _score(String text, String query) {
    final score = rawMatchScore(text, query);
    if (score == null || query.trim().isEmpty) return score;
    final digits = RegExp(r'^\+?[0-9]').hasMatch(query.trim());
    return score > (digits ? 300 : 100) ? score : null;
  }

  Future<void> _sheet(BuildContext context) async {
    final chosen = await showWin95BottomSheet<RawPhoneCountry>(
      context: context,
      title: Text(RawWidgetsLocalizations.of(context).countryLabel),
      builder: (context) {
        final media = MediaQuery.of(context);
        return _list(
          context,
          math.max(120, (media.size.height - media.viewInsets.bottom) * .55),
          Navigator.of(context).pop,
        );
      },
    );
    if (chosen != null) field.onCountryChanged?.call(chosen.code);
  }

  @override
  Widget build(BuildContext context) {
    if (Win95Theme.isTouched(context)) {
      return _button(context, () => unawaited(_sheet(context)), isOpen: false);
    }
    return Win95Pane(
      scrolls: false,
      semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
      builder: (context, anchor) => Win95HeldMouse(
        isOpen: anchor.isOpen,
        isList: true,
        toggle: field.onCountryChanged == null
            ? null
            : ([_]) => anchor.toggle(),
        builder: (context, toggle) =>
            _button(context, toggle, isOpen: anchor.isOpen),
      ),
      content: (context, close) =>
          _list(context, Win95Grid.of(context).size(200), (country) {
            close();
            field.onCountryChanged?.call(country.code);
          }),
    );
  }
}
