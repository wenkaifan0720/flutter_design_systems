/// The list of countries of a phone field. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../theme.dart';
import 'field_box.dart';
import 'menu.dart';
import 'styled.dart';

/// A search field over the [countries], each with its code, its name and what its numbers begin with.
class CarbonCountryList extends StatelessWidget {
  /// The list, with the country [value] chosen.
  const CarbonCountryList({
    super.key,
    required this.countries,
    required this.topCount,
    required this.value,
    required this.onSelected,
    required this.maxHeight,
    required this.keepsHeight,
    this.isSheet = false,
  });

  /// The countries, in order.
  final List<RawPhoneCountry> countries;

  /// How many of them come first, above a line; 0 for no line.
  final int topCount;

  /// The chosen one.
  final RawPhoneCountry value;

  /// Called with the country that is chosen.
  final ValueChanged<RawPhoneCountry> onSelected;

  /// The greatest height, with the search field.
  final double maxHeight;

  /// Whether it stays as high as it was with fewer results.
  final bool keepsHeight;

  /// Whether it is in a sheet, with higher rows that begin below its title.
  final bool isSheet;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context), c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final styles = [theme.menuStyle];
    final edge = isSheet ? CarbonSpacing.spacing06 : CarbonSpacing.spacing05;
    final quiet = theme.textTheme.bodyCompact01.copyWith(
      color: c.textSecondary,
    );
    final search = RawStyleOf([theme.textFieldStyle], const {});
    // With large text the name needs the room of the code.
    final hasCodes = MediaQuery.textScalerOf(context).scale(16) < 24;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: RawCountryList(
        countries: countries,
        topCount: topCount,
        value: value,
        onSelected: onSelected,
        focusedByKeysOnly: true,
        mouseCursor: carbonCursor(styles),
        maxHeight: maxHeight,
        keepsHeight: keepsHeight,
        layoutBuilder: (context, field, rows) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field,
            Flexible(child: rows),
          ],
        ),
        // Its own name: an error is the phone number's.
        fieldBuilder: (context, field) => RawInputDecorator(
          labelText: words.searchFieldLabel,
          focusNode: field.focusNode,
          builder: (context, parts) => parts.control,
          child: CarbonFocusShown(
            node: field.focusNode,
            builder: (context, focused, shown) => CarbonFieldBox(
              style: RawStyleOf(
                [theme.textFieldStyle],
                {if (focused) WidgetState.focused},
              ),
              focused: focused,
              focusShown: shown,
              padding: EdgeInsets.symmetric(horizontal: edge),
              child: Row(
                spacing: CarbonSpacing.spacing03,
                children: [
                  carbonGlyph(
                    context,
                    RawGlyph.search,
                    size: search.iconSize ?? 16,
                    color: search.iconColor ?? c.iconSecondary,
                  ),
                  Expanded(
                    child: CarbonEditable(
                      controller: field.controller,
                      focusNode: field.focusNode,
                      hintText: words.searchFieldLabel,
                      onEditingComplete: field.submit,
                      textStyle: search.textStyle,
                      color: search.foregroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        dividerBuilder: (context) => ColoredBox(
          color: c.borderSubtle01,
          child: const SizedBox(height: 1),
        ),
        emptyBuilder: (context) => Padding(
          padding: EdgeInsets.symmetric(
            horizontal: edge,
            vertical: CarbonSpacing.spacing04,
          ),
          child: Text(
            words.noResultsLabel,
            style: theme.textTheme.helperText01.copyWith(
              color: c.textSecondary,
            ),
          ),
        ),
        rowBuilder: (context, country, states) {
          final isChosen = states.contains(WidgetState.selected);
          return CarbonMenuRow(
            styles: [
              ...styles,
              if (isSheet)
                CarbonStyle.from(
                  minimumSize: const Size(0, 48),
                  padding: EdgeInsets.symmetric(horizontal: edge),
                ),
            ],
            label: country.name,
            isOption: true,
            selected: isChosen,
            focused: states.contains(WidgetState.focused),
            highlighted:
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed),
            content: Row(
              spacing: CarbonSpacing.spacing04,
              children: [
                if (hasCodes) RawCountryCode(country, style: quiet),
                Expanded(child: Text(country.name)),
                RawCallingCode(country, style: quiet),
              ],
            ),
            // The codes stand in one column, with the checkmark or without.
            trailing: SizedBox.square(
              dimension: 16,
              child: isChosen
                  ? CarbonIcon(
                      CarbonIcons.checkmark,
                      size: 16,
                      color: c.iconPrimary,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
