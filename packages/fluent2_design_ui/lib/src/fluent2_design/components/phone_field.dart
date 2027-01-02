/// A field for a phone number.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../internal/value_field.dart';
import '../parts/menu_rows.dart';
import '../parts/rise.dart';
import '../parts/search_states.dart';
import '../parts/sizes.dart';
import '../theme.dart';
import 'button/button.dart';
import 'field/field.dart';
import 'form/form.dart';
import 'host.dart';
import 'icon/icon.dart';
import 'input/field_core.dart';
import 'input/input.dart';
import 'sheet.dart';

export 'package:ui_core/phone.dart' show RawPhoneNumber, RawPhoneProblem;

/// A field for a phone number, with a button for the country before it. For a label, put it in a [Fluent2FormField].
///
/// It writes the number as its country does while the user types. A number that begins with +49, typed or pasted, changes
/// the country. The value always has the calling code. Once the user leaves the field it says whether the number is too
/// short or too long.
///
/// The names in the list of countries are English unless your app has `RawCountryNamesDelegate` from
/// `package:ui_core/names.dart` in its `localizationsDelegates`.
///
/// ```dart
/// Fluent2FormField(labelText: 'Phone', child: Fluent2PhoneField(value: phone, onChanged: (v) => setState(() => phone = v)))
/// ```
class Fluent2PhoneField extends StatelessWidget {
  /// A field with the number [value].
  const Fluent2PhoneField({
    super.key,
    required this.value,
    required this.onChanged,
    this.initialCountry,
    this.countries,
    this.topCountries = const [],
    this.semanticLabel,
    this.hintText,
    this.validationMessage,
    this.invalid = false,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.style,
  });

  /// The number; null for an empty field.
  final RawPhoneNumber? value;

  /// Called with the number as it changes, or null when it is emptied; null disables the field.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// The ISO 3166 code of the country of an empty field, such as `GB`; the user's own when null.
  final String? initialCountry;

  /// The codes of the countries one can choose, such as `AT` and `DE`; null for all.
  ///
  /// A number from elsewhere, typed with its calling code or filled in by the system, stays as it is and is an error.
  final List<String>? countries;

  /// The codes of the countries that stand first in the list, in this order and above a line, after the chosen one.
  final List<String> topCountries;

  /// The name for a screen reader, where no form field names it.
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// What is wrong with the number, under the field in place of its own text. A [Fluent2FormField] round it shows its own
  /// message instead.
  final String? validationMessage;

  /// Whether it has a red border for an error. A form field with an error sets it too.
  final bool invalid;

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawPhoneField(
    value: value,
    initialCountry: initialCountry,
    countries: countries,
    topCountries: topCountries,
    onChanged: onChanged,
    readOnly: readOnly,
    focusNode: focusNode,
    fieldBuilder: (context, field) {
      final country = field.country;
      final label =
          '${RawWidgetsLocalizations.of(context).countryLabel}, '
          '${country.name}, ${country.callingCode}';
      Widget box({bool isOpen = false, VoidCallback? onOpen}) =>
          Fluent2ValueField(
            controller: field.controller,
            focusNode: field.focusNode,
            enabled: !field.states.contains(WidgetState.disabled),
            readOnly: readOnly,
            invalid: invalid,
            message: validationMessage ?? field.errorText,
            notice: field.noticeText,
            semanticLabel: semanticLabel,
            hintText: hintText,
            autofocus: autofocus,
            keyboardType: field.keyboardType,
            textInputAction: textInputAction,
            inputFormatters: field.inputFormatters,
            autofillHints: field.autofillHints,
            // "GB +44" and the number are read as one, in every language.
            textDirection: TextDirection.ltr,
            appearance: appearance,
            size: size,
            style: style,
            isButton: !readOnly,
            before: readOnly
                ? Fluent2FieldSign(
                    '$country',
                    semanticsLabel: label,
                    size: size,
                    enabled: !field.states.contains(WidgetState.disabled),
                    style: style,
                  )
                : Fluent2FieldOpener(
                    '$country',
                    semanticLabel: label,
                    isOpen: isOpen,
                    onPressed: onChanged == null ? null : onOpen,
                    size: size,
                    appearance: appearance,
                    style: style,
                  ),
          );
      return _Countries(field: field, builder: box);
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawPhoneNumber>('value', value, defaultValue: null),
      )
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        StringProperty(
          'validationMessage',
          validationMessage,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

// The list of countries: a popover under the field, or a sheet on a phone.
class _Countries extends StatelessWidget {
  const _Countries({required this.field, required this.builder});

  final RawPhoneFieldDetails field;
  final Widget Function({bool isOpen, VoidCallback? onOpen}) builder;

  // The width of the popover, and the most it and the sheet's list are high.
  static const double _width = 320;
  static const double _height = 400;

  // With less than this under the field the list opens over it, if there is
  // more: the search field and some five countries.
  static const double _least = 200;
  static const double _sheetHeight = 560;

  @override
  Widget build(BuildContext context) {
    final label = RawWidgetsLocalizations.of(context).countryLabel;
    if (!Fluent2Layout.popsOver(context)) {
      return builder(onOpen: () => _openSheet(context, label));
    }
    return RawPopover(
      semanticLabel: label,
      placement: const RawPopoverPlacement(
        gap: Fluent2Spacing.xs,
        matchAnchorWidth: false,
        preferredExtent: _least,
      ),
      anchorBuilder: (context, anchor) =>
          builder(isOpen: anchor.isOpen, onOpen: anchor.toggle),
      overlayBuilder: (context, info) {
        final height = math.min(_height, info.maxSize.height);
        return fluent2Rise(
          info.animation,
          info.side,
          Fluent2PopoverSurface(
            padding: EdgeInsets.zero,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.min(_width, info.maxSize.width),
              ),
              child: _list(
                context,
                height: height,
                keepsHeight: info.side == RawPopoverSide.above,
                side: Fluent2Spacing.xs,
                onSelected: (country) {
                  info.close();
                  field.onCountryChanged?.call(country.code);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSheet(BuildContext context, String label) async {
    final chosen = await Fluent2Host.navigatorOf(context).push(
      fluent2SheetRoute<RawPhoneCountry>(
        context,
        title: label,
        shell: (context) {
          final pad = Fluent2SheetShell.padding(context);
          final media = MediaQuery.of(context);
          final height = math.min(
            _sheetHeight,
            (media.size.height - media.viewInsets.bottom) * .7,
          );
          return Fluent2SheetCard.bottom(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: pad.copyWith(bottom: 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Fluent2SheetHandle(),
                      Fluent2SheetHead(
                        title: Text(label),
                        close: Fluent2IconButton(
                          const Fluent2Icon(Fluent2Icons.dismiss),
                          semanticLabel: RawWidgetsLocalizations.of(context)
                              .closeButtonLabel,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: _list(
                    context,
                    height: height,
                    keepsHeight: true,
                    side: pad.left,
                    foot: pad.bottom + media.padding.bottom,
                    onSelected: Navigator.of(context).pop,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (chosen != null && context.mounted) {
      field.onCountryChanged?.call(chosen.code);
    }
  }

  // The search field over the countries, no taller than [height]. Below its field
  // it may get shorter with fewer results, as its top stays.
  Widget _list(
    BuildContext context, {
    required double height,
    required bool keepsHeight,
    required double side,
    double foot = Fluent2Spacing.xs,
    required ValueChanged<RawPhoneCountry> onSelected,
  }) {
    final t = context.fluent2Theme;
    const gap = Fluent2Spacing.xs;
    // A row's own room at its sides, which lies outside the search field's in a
    // sheet.
    final rows = math.max(Fluent2Spacing.xs, side - t.spacing.sNudge);
    final search =
        Fluent2Layout.controlExtent(
          context,
          fluent2GrownHeight(
            context,
            Fluent2FieldMetrics.of(
              Fluent2InputSize.medium,
              t,
              fluent2BoxAppearance(t, Fluent2InputAppearance.outline),
            ).height,
          ),
        ) +
        2 * gap;
    return RawCountryList(
      countries: field.countries,
      topCount: field.topCount,
      value: field.country,
      onSelected: onSelected,
      focusedByKeysOnly: true,
      maxHeight: math.max(1, height - search),
      keepsHeight: keepsHeight,
      listPadding: EdgeInsets.fromLTRB(rows, 0, rows, foot),
      fieldBuilder: (context, search) => Padding(
        padding: EdgeInsets.symmetric(horizontal: side, vertical: gap),
        child: Fluent2SearchBox(
          controller: search.controller,
          focusNode: search.focusNode,
          onEditingComplete: search.submit,
        ),
      ),
      dividerBuilder: (context) => const Fluent2MenuLine(),
      emptyBuilder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(rows, 0, rows, foot),
        child: fluent2NoMatches(context),
      ),
      rowBuilder: (context, country, states) => Fluent2OptionSurface(
        label: country.name,
        secondary: '$country',
        selected: states.contains(WidgetState.selected),
        states: states,
        highlighted: states.contains(WidgetState.focused),
      ),
    );
  }
}

/// A [Fluent2PhoneField] with a label and error text for a [Fluent2Form].
///
/// A number that is too short, too long or from none of the [countries] is wrong without a [validator]. One that no
/// number of its country is like passes, with a word of advice under the field, as countries give out new ones; to refuse
/// it, ask for its `problem`.
///
/// ```dart
/// Fluent2PhoneFormField(labelText: 'Phone', required: true, validator: (number) => number == null ? 'Enter a phone number' : null, onSaved: (number) => phone = number)
/// ```
class Fluent2PhoneFormField extends StatelessWidget {
  /// A field that belongs to its form.
  const Fluent2PhoneFormField({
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
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.appearance = Fluent2InputAppearance.outline,
    this.size = Fluent2InputSize.medium,
    this.style,
  });

  /// The first number; null for an empty field.
  final RawPhoneNumber? initialValue;

  /// As [Fluent2PhoneField.initialCountry].
  final String? initialCountry;

  /// As [Fluent2PhoneField.countries].
  final List<String>? countries;

  /// As [Fluent2PhoneField.topCountries].
  final List<String> topCountries;

  /// Returns what is wrong, or null when the number is fine.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is submitted and every field is fine.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  /// Called as the number changes.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// When the field checks itself before the form is submitted. After a failed submit it is checked on every change.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether a red asterisk shows that the field is required. The check itself is up to [validator].
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the number can be selected and copied but not changed.
  final bool readOnly;

  /// {@macro fluent2.fieldFocusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// {@macro fluent2.appearance}
  final Fluent2InputAppearance appearance;

  /// The size.
  final Fluent2InputSize size;

  /// Its style, over [Fluent2ThemeData.textFieldTheme].
  ///
  /// Doesn't use `foreground`, `iconSize` and `tapTargetSize`. Also uses `depth` and `shadows`.
  final Fluent2Style? style;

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
    builder: (context, form) => Fluent2FormField(
      labelText: labelText,
      helperText: helperText,
      required: required,
      validationMessage: form.errorText,
      size: size,
      child: Fluent2PhoneField(
        value: form.value,
        initialCountry: initialCountry,
        countries: countries,
        topCountries: topCountries,
        onChanged: form.onChanged,
        hintText: hintText,
        readOnly: readOnly,
        focusNode: form.focusNode,
        autofocus: autofocus,
        textInputAction: textInputAction,
        appearance: appearance,
        size: size,
        style: style,
      ),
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
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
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
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
