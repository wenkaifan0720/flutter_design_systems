/// Gloss's stat tile: [GlossStat], one figure on a porcelain card.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show GlossSparkline;
import 'display.dart' show GlossTag, GlossTagTone;
import 'lists.dart' show GlossCard;
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend, RawStatValuePart;

/// One figure on a [GlossCard], porcelain glazed onto the page: its [label]
/// over it, the [value] large in tabular figures, and, with a [change] and
/// its [trend], an enamel tag of the arrow and the signed change, success
/// for good news and danger for bad (whichever way a rise counts:
/// [increaseIsPositive]; plain when it held), beside the [comparison]. A
/// [history] draws a [GlossSparkline] of jade gel under them and a
/// [footnote] closes it.
///
/// A screen reader hears one node: the label as its name, then the figure,
/// the change in words, the comparison, [historySummary] and the footnote
/// ("Revenue": "\$12,400, up 12%, vs last month"). With [onPressed] the card
/// is a button that says the same, and a press settles it into the page.
///
/// A figure too long for its card shrinks to fit (its baseline with it):
/// stats in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up. Units smaller than the figure go in [valueParts].
///
/// ```dart
/// GlossStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class GlossStat extends StatelessWidget {
  /// A stat reading [value] under [label].
  const GlossStat({
    super.key,
    required this.label,
    required this.value,
    this.valueParts,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.footnote,
    this.icon,
    this.onPressed,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What it counts: "Revenue".
  final String label;

  /// The figure, as read: "\$12,400".
  final String value;

  /// The figure drawn in parts, units smaller ("15" "h" " 45" "m"); null:
  /// [value] whole.
  final List<RawStatValuePart>? valueParts;

  /// How much it moved, without a sign ("12%"); null shows no change.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news; false for a figure where less is better
  /// (refunds, minutes late).
  final bool increaseIsPositive;

  /// What it is measured against ("vs last month").
  final String? comparison;

  /// Recent values for a sparkline, oldest first, the last one now; null
  /// draws none.
  final List<double>? history;

  /// The sparkline in one phrase ("rising for 6 months"), heard in its
  /// place.
  final String? historySummary;

  /// A line under it all ("Updated 5 min ago").
  final String? footnote;

  /// A glyph before the label.
  final Widget? icon;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  /// Its card's style (see [GlossCard.style]).
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final stat = RawStat(
      label: label,
      value: value,
      valueParts: valueParts,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: footnote,
      builder: (context, d) {
        final ink = DefaultTextStyle.of(context).style.color;
        final figure = type.display.copyWith(
          color: ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final quiet = type.secondary.copyWith(color: c.textSecondary);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: GlossSpacing.small,
          children: [
            Row(
              spacing: GlossSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: MediaQuery.textScalerOf(context).scale(18),
                      color: quiet.color,
                    ),
                    child: icon,
                  ),
                Expanded(child: Text(d.label, style: quiet)),
              ],
            ),
            RawStatValue(
              fit: true,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (final part in d.valueParts)
                      TextSpan(
                        text: part.text,
                        style: part.isUnit
                            ? type.title.copyWith(color: ink)
                            : null,
                      ),
                  ],
                ),
                maxLines: 1,
                softWrap: false,
                style: figure,
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: GlossSpacing.small,
                runSpacing: GlossSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: GlossTag(
                        Text(
                          moved,
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        icon: Icon(switch (d.trend!) {
                          RawStatTrend.up => LucideIcons.arrowUp,
                          RawStatTrend.down => LucideIcons.arrowDown,
                          RawStatTrend.flat => LucideIcons.minus,
                        }),
                        tone: switch (d.sentiment) {
                          RawStatSentiment.positive => GlossTagTone.success,
                          RawStatSentiment.negative => GlossTagTone.danger,
                          RawStatSentiment.neutral => GlossTagTone.neutral,
                        },
                      ),
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => GlossSparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? label,
                  width: room.maxWidth.isFinite ? room.maxWidth : 160,
                  height: 32,
                ),
              ),
            if (d.footnote case final note?) Text(note, style: quiet),
          ],
        );
      },
    );
    final card = GlossCard(onTap: onPressed, style: style, child: stat);
    // A card that is a button says the stat's sentence as its own.
    return onPressed == null ? card : MergeSemantics(child: card);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(
        IterableProperty<RawStatValuePart>(
          'valueParts',
          valueParts,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<RawStatTrend>('trend', trend, defaultValue: null))
      ..add(
        FlagProperty(
          'increaseIsPositive',
          value: increaseIsPositive,
          ifFalse: 'a fall is good news',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('comparison', comparison, defaultValue: null))
      ..add(IterableProperty<double>('history', history, defaultValue: null))
      ..add(
        StringProperty('historySummary', historySummary, defaultValue: null),
      )
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
