/// Frosted's stat tile: [FrostedStat], one figure on a glass tile.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../theme.dart';
import '../../parts/words.dart';
import '../charts/plots.dart' show FrostedSparkline;
import '../marks/marks.dart' show FrostedTag;
import '../structure/structure.dart' show FrostedCard;

export 'package:ui_core/ui_core.dart' show RawStatTrend, RawStatValuePart;

/// One figure on a [FrostedCard], the frosted glass tile: its [label] over
/// it as the tile's eyebrow, the [value] in the display style at 40 in
/// figures of one width, and, with a [change] and its [trend], a tag of the
/// arrow and the signed change, money in's green for good news and the
/// danger red for bad (whichever way a rise counts: [increaseIsPositive];
/// the quiet tint when it held), beside the [comparison]. A [history] draws
/// a [FrostedSparkline] in the look's spectrum under them and a [footnote]
/// closes it.
///
/// A screen reader hears one node: the label as its name, then the figure,
/// the change in words, the comparison, [historySummary] and the footnote
/// ("Revenue": "\$12,400, up 12%, vs last month"). With [onPressed] the tile
/// is a link that says the same.
///
/// A figure too long for its tile shrinks to fit (its baseline with it):
/// stats in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up. Units smaller than the figure go in [valueParts].
///
/// For a figure among others in a spending tile's lines or a card's cells,
/// [FrostedFigure] in a [FrostedStats].
///
/// ```dart
/// FrostedStat(label: 'Revenue', value: '\$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class FrostedStat extends StatelessWidget {
  /// A stat reading [value] under [label].
  const FrostedStat({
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

  /// Opens what it counts; null: the tile is not a link.
  final VoidCallback? onPressed;

  /// Its tile's style (see [FrostedCard.style]).
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final type = t.textTheme;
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
        final figure = type.displaySmall.tracked(-0.02).tabular;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            Row(
              spacing: FrostedSpacing.s6,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: MediaQuery.textScalerOf(context).scale(14),
                      color: t.colorScheme.textSecondary,
                    ),
                    child: icon,
                  ),
                Expanded(
                  child: frostedText(context, Text(d.label), type.labelMedium),
                ),
              ],
            ),
            RawStatValue(
              fit: true,
              child: frostedText(
                context,
                Text.rich(
                  TextSpan(
                    children: [
                      for (final part in d.valueParts)
                        TextSpan(
                          text: part.text,
                          style: part.isUnit
                              ? type.stat.copyWith(color: figure.color)
                              : null,
                        ),
                    ],
                  ),
                ),
                figure,
                maxLines: 1,
                softWrap: false,
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: FrostedSpacing.s8,
                runSpacing: FrostedSpacing.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    // A column too narrow for the tag at large text sets
                    // it smaller rather than cutting it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: FrostedTag(
                        Text(moved),
                        icon: Icon(switch (d.trend!) {
                          RawStatTrend.up => FrostedGlyphs.arrowUp,
                          RawStatTrend.down => FrostedGlyphs.arrowDown,
                          RawStatTrend.flat => LucideIcons.minus,
                        }),
                        tone: switch (d.sentiment) {
                          RawStatSentiment.positive => FrostedTone.success,
                          RawStatSentiment.negative => FrostedTone.danger,
                          RawStatSentiment.neutral => FrostedTone.quiet,
                        },
                      ),
                    ),
                  if (d.comparison case final words?)
                    frostedText(context, Text(words), type.bodyMedium),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => FrostedSparkline(
                  d.history,
                  label: historySummary ?? label,
                  width: room.maxWidth.isFinite ? room.maxWidth : 160,
                  height: 32,
                ),
              ),
            if (d.footnote case final note?)
              frostedText(context, Text(note), type.bodySmall),
          ],
        );
      },
    );
    // A tile that is a link says the stat's sentence as its own
    // (FrostedCard merges what stands on it).
    return FrostedCard(onPressed: onPressed, style: style, child: stat);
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
