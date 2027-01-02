/// The list of countries for a phone field.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'combobox.dart' show RawComboboxFieldBuilder;
import 'command_palette.dart';
import 'internal/country_codes.dart';
import 'internal/keeps_height.dart';
import 'localizations.dart';
import 'names.dart';
import 'phone_field.dart';

/// The countries of a [RawPhoneField] with a search field, for what its button
/// opens.
///
/// A country is found by its name, also the English one, by its code and by its
/// calling code, with or without the plus sign. Your builders draw the search
/// field and the rows, such as with a [RawCountryCode] and a [RawCallingCode].
///
/// It is as high as its rows need, up to [maxHeight], and keeps the height it
/// opened with while the user searches.
///
/// ```dart
/// RawCountryList(
///   countries: field.countries,
///   topCount: field.topCount,
///   value: field.country,
///   onSelected: (country) => field.onCountryChanged?.call(country.code),
///   fieldBuilder: (context, search) => EditableText(
///     controller: search.controller,
///     focusNode: search.focusNode,
///     onEditingComplete: search.submit,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///   ),
///   rowBuilder: (context, country, states) => Row(
///     spacing: 8,
///     children: [
///       RawCountryCode(country),
///       Expanded(child: Text(country.name)),
///       RawCallingCode(country),
///     ],
///   ),
/// )
/// ```
///
/// {@category Forms & fields}
class RawCountryList extends StatelessWidget {
  /// The list of [countries], of which [value] is chosen.
  const RawCountryList({
    super.key,
    required this.countries,
    this.topCount = 0,
    required this.value,
    required this.onSelected,
    required this.fieldBuilder,
    required this.rowBuilder,
    this.dividerBuilder,
    this.emptyBuilder,
    this.layoutBuilder,
    this.maxHeight = 360,
    this.keepsHeight = true,
    this.listPadding = EdgeInsets.zero,
    this.resultsMessage,
    this.autofocus = true,
    this.mouseCursor,
    this.focusedByKeysOnly = false,
  });

  /// The countries: [RawPhoneFieldDetails.countries].
  final List<RawPhoneCountry> countries;

  /// How many of them stand first, above a line:
  /// [RawPhoneFieldDetails.topCount]. The line shows while nothing is searched.
  final int topCount;

  /// The chosen one: [RawPhoneFieldDetails.country].
  final RawPhoneCountry value;

  /// Called with the country that the user chooses. Close the list, then give
  /// its code to [RawPhoneFieldDetails.onCountryChanged].
  final ValueChanged<RawPhoneCountry> onSelected;

  /// Builds the search field, as [RawCommandPalette.fieldBuilder].
  final RawComboboxFieldBuilder fieldBuilder;

  /// Builds a row. The chosen country is [WidgetState.selected], and the one
  /// that Enter takes is [WidgetState.focused]. A screen reader hears the name
  /// and the calling code, whatever the row shows.
  final Widget Function(
    BuildContext context,
    RawPhoneCountry country,
    Set<WidgetState> states,
  )
  rowBuilder;

  /// Builds the line below the first [topCount] countries; null draws none.
  final WidgetBuilder? dividerBuilder;

  /// Builds the message for no results; null shows nothing.
  final WidgetBuilder? emptyBuilder;

  /// Lays out the search field and the rows; null puts the rows below the field.
  final RawPaletteLayoutBuilder? layoutBuilder;

  /// The greatest height of the rows; more scroll.
  final double maxHeight;

  /// Whether it stays as high as it was while fewer countries are found.
  ///
  /// In a sheet, and in a popover above its field, the search field would move
  /// down with every letter otherwise. A popover below its field can get shorter.
  final bool keepsHeight;

  /// The space around the rows, which scrolls with them.
  final EdgeInsetsGeometry listPadding;

  /// What a screen reader hears when the number of results changes, as
  /// [RawCommandPalette.resultsMessage].
  final String Function(int count)? resultsMessage;

  /// Whether the search field takes the focus when the list appears.
  final bool autofocus;

  /// The mouse cursor over a row; null uses the click cursor.
  final MouseCursor? mouseCursor;

  /// As [RawCommandPalette.focusedByKeysOnly].
  final bool focusedByKeysOnly;

  // Letters that stand together in the name, and digits that the calling code
  // begins with: "de" is not "Sweden", nor 4 Poland's 48 before 44.
  static int? _score(String text, String query) {
    final score = rawMatchScore(text, query);
    if (score == null || query.trim().isEmpty) return score;
    final isCode = RegExp(r'^\+?[0-9]').hasMatch(query.trim());
    return score > (isCode ? 300 : 100) ? score : null;
  }

  @override
  Widget build(BuildContext context) {
    final list = CountryCodes(
      codes: [for (final country in countries) country.code].join('\n'),
      child: _palette(context),
    );
    return keepsHeight ? KeepsHeight(child: list) : list;
  }

  Widget _palette(BuildContext context) => RawCommandPalette(
    commands: [
      for (final (i, country) in countries.indexed)
        RawCommand(
          label: country.name,
          hasDivider: i > 0 && i == topCount,
          keywords: [
            RawCountryNames.english.names[country.code] ?? '',
            country.code,
            country.callingCode,
            country.callingCode.substring(1),
          ],
          data: country,
        ),
    ],
    score: _score,
    onSelected: (command) => onSelected(command.data! as RawPhoneCountry),
    semanticLabel: RawWidgetsLocalizations.of(context).countryLabel,
    resultsMessage: resultsMessage,
    fieldBuilder: fieldBuilder,
    dividerBuilder: dividerBuilder,
    emptyBuilder: emptyBuilder,
    layoutBuilder: layoutBuilder,
    maxHeight: maxHeight,
    listPadding: listPadding,
    autofocus: autofocus,
    mouseCursor: mouseCursor,
    focusedByKeysOnly: focusedByKeysOnly,
    itemBuilder: (context, command, states) {
      final country = command.data! as RawPhoneCountry;
      final isChosen = country.code == value.code;
      return Semantics(
        label: '${country.name}, ${country.callingCode}',
        selected: isChosen,
        child: ExcludeSemantics(
          child: rowBuilder(context, country, {
            ...states,
            if (isChosen) WidgetState.selected,
          }),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawPhoneCountry>('countries', countries))
      ..add(IntProperty('topCount', topCount, defaultValue: 0))
      ..add(DiagnosticsProperty<RawPhoneCountry>('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<RawPhoneCountry>>.has(
          'onSelected',
          onSelected,
        ),
      )
      ..add(
        ObjectFlagProperty<RawComboboxFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawPhoneCountry country,
            Set<WidgetState> states,
          )
        >.has('rowBuilder', rowBuilder),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('dividerBuilder', dividerBuilder),
      )
      ..add(ObjectFlagProperty<WidgetBuilder>.has('emptyBuilder', emptyBuilder))
      ..add(
        ObjectFlagProperty<RawPaletteLayoutBuilder>.has(
          'layoutBuilder',
          layoutBuilder,
        ),
      )
      ..add(DoubleProperty('maxHeight', maxHeight, defaultValue: 360))
      ..add(
        FlagProperty(
          'keepsHeight',
          value: keepsHeight,
          ifFalse: 'keepsHeight: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'listPadding',
          listPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(int count)>.has(
          'resultsMessage',
          resultsMessage,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifFalse: 'autofocus: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'focusedByKeysOnly',
          value: focusedByKeysOnly,
          ifTrue: 'focusedByKeysOnly',
          defaultValue: false,
        ),
      );
  }
}

/// The code of a country, such as "GB", in a row of a [RawCountryList].
///
/// It is as wide as the widest code of the list, so that what stands after it
/// begins on one line.
///
/// {@category Forms & fields}
class RawCountryCode extends StatelessWidget {
  /// Shows the code of [country].
  const RawCountryCode(this.country, {super.key, this.style});

  /// The country.
  final RawPhoneCountry country;

  /// Its style, over the [DefaultTextStyle].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: CountryCodes.widthOf(context, style),
    child: Text(country.code, style: style, maxLines: 1, softWrap: false),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPhoneCountry>('country', country))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null));
  }
}

/// What the numbers of a country begin with, such as "+44", in a row of a
/// [RawCountryList]. It is read from left to right in every language.
///
/// {@category Forms & fields}
class RawCallingCode extends StatelessWidget {
  /// Shows the calling code of [country].
  const RawCallingCode(this.country, {super.key, this.style});

  /// The country.
  final RawPhoneCountry country;

  /// Its style, over the [DefaultTextStyle].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    country.callingCode,
    style: style,
    maxLines: 1,
    softWrap: false,
    textDirection: TextDirection.ltr,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPhoneCountry>('country', country))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null));
  }
}
