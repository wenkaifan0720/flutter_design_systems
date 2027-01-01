/// The list of countries of a phone field. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../components/search.dart';
import '../glyphs.dart';
import '../localizations.dart';
import '../theme.dart';
import 'controls.dart';
import 'kit_paint.dart';
import 'searching.dart';
import 'sheet_foot.dart';

/// A search field over the [countries], each with its code, its name and what
/// its numbers begin with. The field has the keyboard as the list appears.
class MinimalCountryList extends StatelessWidget {
  /// The list, with the country [value] chosen.
  const MinimalCountryList({
    super.key,
    required this.countries,
    required this.value,
    required this.onSelected,
    required this.maxHeight,
  });

  /// The countries, in their order.
  final List<RawPhoneCountry> countries;

  /// The chosen one.
  final RawPhoneCountry value;

  /// Called with the country that is chosen.
  final ValueChanged<RawPhoneCountry> onSelected;

  /// The tallest it gets.
  ///
  /// In a sheet it is as tall with few results, as the search field would move
  /// down with the sheet's top.
  final double maxHeight;

  // Letters that stand in the name one after the other, and digits that the
  // code begins with.
  static int? _score(String text, String query) {
    final score = rawMatchScore(text, query);
    if (score == null || query.trim().isEmpty) return score;
    final digits = RegExp(r'^\+?[0-9]').hasMatch(query.trim());
    return score > (digits ? 300 : 100) ? score : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    final quiet = t.mono.c(t.mutedForeground);
    // The names begin on one line, and the codes end on one.
    double wide(double em) =>
        MediaQuery.textScalerOf(context)
            .scale((quiet.fontSize ?? t.body.fontSize!) * em)
            .ceilToDouble();
    final foot = MinimalSheetFoot.maybeOf(context);
    final search =
        minimalGrownHeight(
          context,
          t.density.height(MinimalChromeMetrics.control),
        ) +
        MinimalSpacing.s4;
    final palette = RawCommandPalette(
      mouseCursor: SystemMouseCursors.basic,
      focusedByKeysOnly: true,
      maxHeight: math.max(1, maxHeight - search),
      listPadding: EdgeInsets.only(bottom: foot ?? 0),
      score: _score,
      semanticLabel: words.countryLabel,
      resultsMessage: MinimalLocalizations.of(context).results,
      commands: [
        for (final country in countries)
          RawCommand(
            label: country.name,
            keywords: [
              RawCountryNames.english.names[country.code] ?? '',
              country.code,
              country.callingCode,
              country.callingCode.substring(1),
            ],
            data: country,
          ),
      ],
      onSelected: (command) => onSelected(command.data! as RawPhoneCountry),
      fieldBuilder: (context, field) => Padding(
        padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
        child: MinimalSearchField(
          controller: field.controller,
          focusNode: field.focusNode,
          // Enter in onEditingComplete, with no onSubmitted: see MinimalCommand.
          onEditingComplete: field.submit,
          clearable: true,
        ),
      ),
      emptyBuilder: (context) => minimalPanelLine(
        context,
        const SizedBox.shrink(),
        MinimalLocalizations.of(context).results(0),
      ),
      itemBuilder: (context, command, states) {
        final country = command.data! as RawPhoneCountry;
        return Semantics(
          label: '${country.name}, ${country.callingCode}',
          selected: country == value,
          child: ExcludeSemantics(
            child: MinimalKitRow(
              states: states,
              ring: true,
              leading: SizedBox(
                width: wide(1.5),
                child: Text(country.code, style: quiet, maxLines: 1),
              ),
              label: Text(country.name),
              // The check has its place in every row, so that the codes end on
              // one line.
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: MinimalSpacing.s8,
                children: [
                  Text(
                    country.callingCode,
                    style: quiet,
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                  ),
                  SizedBox.square(
                    dimension: MinimalIconSize.i16,
                    child: country == value
                        ? MinimalGlyph(
                            RawGlyph.check,
                            size: MinimalIconSize.i16,
                            color: t.foreground,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (foot == null) return palette;
    return MinimalToSheetFoot(
      by: foot,
      child: SizedBox(
        height: math.max(maxHeight, search),
        child: Align(alignment: Alignment.topCenter, child: palette),
      ),
    );
  }
}
