/// The list of countries of a phone field. Not exported.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/scale.dart';
import 'common.dart';
import 'menu.dart';
import 'option_views.dart';
import 'text_field.dart';

/// A search field over the [countries], each with its code, its name and what its numbers begin with.
class SpectrumCountryList extends StatelessWidget {
  /// The list, with the country [value] chosen.
  const SpectrumCountryList({
    super.key,
    required this.countries,
    required this.topCount,
    required this.value,
    required this.onSelected,
    required this.size,
    required this.maxHeight,
    required this.keepsHeight,
  });

  /// The countries, in order.
  final List<RawPhoneCountry> countries;

  /// How many of them come first, above a line; 0 for no line.
  final int topCount;

  /// The chosen one.
  final RawPhoneCountry value;

  /// Called with the country that is chosen.
  final ValueChanged<RawPhoneCountry> onSelected;

  /// The size of the search field and the rows.
  final SpectrumSize size;

  /// The greatest height, with the search field.
  final double maxHeight;

  /// Whether it stays as high as it was with fewer results.
  final bool keepsHeight;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {}, size: size);
    final c = part.colors;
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
        mouseCursor: SystemMouseCursors.basic,
        maxHeight: maxHeight,
        keepsHeight: keepsHeight,
        listPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        fieldBuilder: (context, field) => SpectrumTextField(
          size: size,
          controller: field.controller,
          focusNode: field.focusNode,
          semanticLabel: RawWidgetsLocalizations.of(context).searchFieldLabel,
          hintText: RawWidgetsLocalizations.of(context).searchFieldLabel,
          prefix: const SpectrumIcon(SpectrumIcons.search),
          onEditingComplete: field.submit,
        ),
        layoutBuilder: (context, field, rows) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: const EdgeInsets.all(8), child: field),
            Flexible(child: rows),
          ],
        ),
        dividerBuilder: (context) => SpectrumMenuLine(size: size),
        emptyBuilder: spectrumOptionsNone,
        rowBuilder: (context, country, states) => SpectrumMenuRow(
          chosen: states.contains(WidgetState.selected),
          // The focus stays in the field: the keys mark the row.
          states: {
            if (states.contains(WidgetState.pressed)) WidgetState.pressed,
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused))
              WidgetState.hovered,
          },
          columns: const SpectrumMenuColumns(ticks: true),
          size: size,
          label: Row(
            spacing: part.boxGap,
            children: [
              if (hasCodes)
                RawCountryCode(country, style: TextStyle(color: c.detail)),
              Expanded(child: Text(country.name)),
            ],
          ),
          trailing: RawCallingCode(country),
        ),
      ),
    );
  }
}
