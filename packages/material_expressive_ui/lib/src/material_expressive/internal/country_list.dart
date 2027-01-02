/// The list of countries of a phone field.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../components/app_bar.dart';
import '../components/menus.dart';
import '../spacing.dart';
import '../theme.dart';

/// A search field over the [countries], each with its code, its name and what its
/// numbers begin with.
class ExpressiveCountryList extends StatelessWidget {
  /// The list, with the country [value] chosen.
  const ExpressiveCountryList({
    required this.countries,
    required this.topCount,
    required this.value,
    required this.onSelected,
    required this.maxHeight,
    required this.keepsHeight,
    this.isSheet = false,
    super.key,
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

  /// Whether it is in a sheet, with the space that a sheet has at its sides.
  final bool isSheet;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final words = RawWidgetsLocalizations.of(context);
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
        mouseCursor: WidgetStateMouseCursor.adaptiveClickable,
        maxHeight: maxHeight,
        keepsHeight: keepsHeight,
        listPadding: const EdgeInsets.only(bottom: ExpressiveSpacing.s4),
        fieldBuilder: (context, field) => ExpressiveSearchField(
          controller: field.controller,
          focusNode: field.focusNode,
          hintText: words.searchFieldLabel,
          onEditingComplete: field.submit,
        ),
        layoutBuilder: (context, field, rows) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: isSheet
                  ? const EdgeInsets.fromLTRB(
                      ExpressiveSpacing.s16,
                      0,
                      ExpressiveSpacing.s16,
                      ExpressiveSpacing.s8,
                    )
                  : const EdgeInsets.all(ExpressiveSpacing.s8),
              child: field,
            ),
            Flexible(child: rows),
          ],
        ),
        dividerBuilder: expressiveMenuLine,
        emptyBuilder: (context) => Padding(
          padding: const EdgeInsets.all(ExpressiveSpacing.s16),
          child: Text(
            words.noResultsLabel,
            style: t.type.bodyMedium.copyWith(color: t.colors.onSurfaceVariant),
          ),
        ),
        rowBuilder: (context, country, states) {
          final isChosen = states.contains(WidgetState.selected);
          return expressiveChoiceRow(
            context,
            states,
            label: country.name,
            isChosen: isChosen,
            leading: hasCodes
                ? RawCountryCode(
                    country,
                    style: t.type.labelLarge.copyWith(
                      color: isChosen
                          ? t.colors.onTertiaryContainer
                          : t.colors.onSurfaceVariant,
                    ),
                  )
                : null,
            trailing: RawCallingCode(country),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawPhoneCountry>('countries', countries))
      ..add(DiagnosticsProperty<RawPhoneCountry>('value', value))
      ..add(DoubleProperty('maxHeight', maxHeight))
      ..add(FlagProperty('isSheet', value: isSheet, ifTrue: 'in a sheet'));
  }
}
