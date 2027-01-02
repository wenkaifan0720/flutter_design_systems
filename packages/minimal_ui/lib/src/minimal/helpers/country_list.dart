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
    required this.topCount,
    required this.value,
    required this.onSelected,
    required this.maxHeight,
  });

  /// The countries, in their order.
  final List<RawPhoneCountry> countries;

  /// How many of them stand above a line; 0 for no line.
  final int topCount;

  /// The chosen one.
  final RawPhoneCountry value;

  /// Called with the country that is chosen.
  final ValueChanged<RawPhoneCountry> onSelected;

  /// The tallest it gets.
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final quiet = t.mono.c(t.mutedForeground);
    final foot = MinimalSheetFoot.maybeOf(context);
    final search =
        minimalGrownHeight(
          context,
          t.density.height(MinimalChromeMetrics.control),
        ) +
        MinimalSpacing.s4;
    final palette = RawCountryList(
      countries: countries,
      topCount: topCount,
      value: value,
      onSelected: onSelected,
      mouseCursor: SystemMouseCursors.basic,
      focusedByKeysOnly: true,
      maxHeight: math.max(1, maxHeight - search),
      // The top of a sheet would move down with fewer rows. A card keeps its own.
      keepsHeight: foot != null,
      listPadding: EdgeInsets.only(bottom: foot ?? 0),
      resultsMessage: MinimalLocalizations.of(context).results,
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
      dividerBuilder: minimalMenuLine,
      emptyBuilder: (context) => minimalPanelLine(
        context,
        const SizedBox.shrink(),
        MinimalLocalizations.of(context).results(0),
      ),
      rowBuilder: (context, country, states) => MinimalKitRow(
        states: states,
        ring: true,
        leading: RawCountryCode(country, style: quiet),
        label: Text(country.name),
        // The check has its place in every row, so that the codes end on one
        // line.
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: MinimalSpacing.s8,
          children: [
            RawCallingCode(country, style: quiet),
            SizedBox.square(
              dimension: MinimalIconSize.i16,
              child: states.contains(WidgetState.selected)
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
    );
    if (foot == null) return palette;
    return MinimalToSheetFoot(by: foot, child: palette);
  }
}
