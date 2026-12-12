import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../theme.dart';
import '../inputs/inputs.dart';
import '../pressable/pressable.dart';
import '../../localizations.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// The way into a search: the search field drawn as a link, its glyph and
/// [hintText] in a round of the raised paper that opens the search page when
/// pressed ([onTap]), and with [onFilterPressed] a square beside it that opens
/// the filters, carrying the green count of those in force ([filterCount]). It
/// takes no text itself; the page it opens does. One a page, over its first
/// section. Says its [semanticLabel] (the placeholder by default) as a link,
/// and the filter by [filterLabel] and how many are in force.
///
/// ```dart
/// LedgerSearchEntry(hintText: 'Search entries', onTap: () => open('/search'), onFilterPressed: openFilters, filterCount: 2)
/// ```
class LedgerSearchEntry extends StatelessWidget {
  /// The way into a search, worded [hintText].
  const LedgerSearchEntry({
    required this.onTap,
    this.hintText,
    this.semanticLabel,
    this.onFilterPressed,
    this.filterLabel,
    this.filterCount = 0,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(filterCount >= 0);

  /// Opens the search.
  final VoidCallback onTap;

  /// The text on the link (Search transactions); null is the shared text's
  /// Search, as on a [LedgerSearchField].
  final String? hintText;

  /// What a screen reader says the link is; null says the [hintText].
  final String? semanticLabel;

  /// Opens the filters; the square is left out without it.
  final VoidCallback? onFilterPressed;

  /// What a screen reader says the filter is.
  /// Null says `LedgerLocalizations.filters` ("Filters" in English).
  final String? filterLabel;

  /// How many filters are in force; a green mark shows when above zero.
  final int filterCount;

  /// The entry's focus; null keeps one of its own. The caller disposes the
  /// node it gives.
  final FocusNode? focusNode;

  /// Whether the entry takes focus when it first appears.
  final bool autofocus;

  /// Its look, over `components.textField`: the field's, handed to its
  /// [LedgerSearchField], and the filter square's paper, rule, corners, height
  /// and glyph.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onFilterPressed',
          onFilterPressed,
        ),
      )
      ..add(StringProperty('filterLabel', filterLabel, defaultValue: null))
      ..add(IntProperty('filterCount', filterCount))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.textField], const {});
    // The filter square stands the field's height each way.
    final square = so
        .sized(
          BoxConstraints.tight(
            const Size.square(LedgerChromeMetrics.searchHeight),
          ),
        )
        .maxHeight;
    final round = ledgerRadius(t, so, RawCorner.full);
    return Row(
      spacing: _gap,
      children: [
        Expanded(
          child: LedgerSearchField(
            hintText: hintText,
            semanticLabel: semanticLabel,
            onTap: onTap,
            focusNode: focusNode,
            autofocus: autofocus,
            style: style,
          ),
        ),
        if (onFilterPressed != null)
          LedgerPressable(
            onTap: onFilterPressed,
            semanticLabel:
                (filterLabel ?? LedgerLocalizations.of(context).filters),
            value: filterCount > 0
                ? '${RawWidgetsLocalizations.of(context).formatDecimal(filterCount)} in force'
                : null,
            borderRadius: round.resolve(Directionality.of(context)),
            child: SizedBox.square(
              dimension: square,
              child: DecoratedBox(
                decoration: so.paper(
                  BoxDecoration(
                    color: t.surface,
                    borderRadius: ledgerStep(t, RawCorner.full),
                    border: Border.all(color: t.border),
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      LucideIcons.slidersHorizontal,
                      size: so.iconSize ?? LedgerChromeMetrics.searchGlyph,
                      color: so.foregroundColor ?? t.textPrimary,
                    ),
                    if (filterCount > 0)
                      PositionedDirectional(
                        top: _markOnGlyph - _knock,
                        end: _markOnGlyph - _knock,
                        // Knocked out of the glyph by a ring of the paper:
                        // ink never lies over ink.
                        child: Container(
                          padding: const EdgeInsets.all(_knock),
                          decoration: BoxDecoration(
                            color: t.surface,
                            borderRadius: BorderRadius.circular(_mark),
                          ),
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: _mark,
                              minHeight: _mark,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: LedgerSpacing.s4,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(_mark),
                            ),
                            child: ledgerCapCenter(
                              t.tag,
                              Text(
                                RawWidgetsLocalizations.of(context)
                                    .formatDecimal(filterCount),
                                textScaler: TextScaler.noScaling,
                                style: t.tag.line(_mark).colored(t.onAccent),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // The filter square is the field's 46, 8 from it; its mark 16.
  static const double _gap = 8;
  static const double _mark = 16;
  // The count's mark seated on the sliders glyph's upper corner, measured
  // from the glyph's box to its drawn ink.
  static const double _markOnGlyph = 5;
  static const double _knock = 2;
}
