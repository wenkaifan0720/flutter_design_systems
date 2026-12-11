/// Appliance's stat tile: [ApplianceStat], one figure in a readout window.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart';
import 'display.dart';
import 'lists.dart';
import 'material.dart';
import 'shared/window.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend, RawStatValuePart;

/// One figure and what it counts, on a faceplate: the [label] printed over
/// it as a caps legend, the [value] in the panel's readout window (the
/// display's figures, tabular; units in [valueParts] smaller and fainter on
/// its baseline), the [change] on a printed tag with its arrow and sign
/// and a lamp (the ready lamp for good news, the danger lamp for bad, none
/// when it held), the [comparison] muted beside it, the [history] traced
/// on the plate with now as a lit lamp, and a [footnote] under all.
///
/// A screen reader hears one node: the label, then the figure, the change
/// in words, the comparison, [historySummary] and the footnote ("Revenue:
/// \$12,400, up 12%, vs last month"). With [onPressed] the plate presses
/// like [AppliancePanel]'s, read as a button saying the same.
///
/// Stats in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up on their figures, whatever their labels wrap to.
///
/// ```dart
/// ApplianceStat(label: 'Revenue', value: r'$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class ApplianceStat extends StatelessWidget {
  /// A stat called [label] showing [value].
  const ApplianceStat({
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

  /// What the figure is ("Revenue").
  final String label;

  /// The figure, written as the reader reads it ("\$12,400").
  final String value;

  /// [value] as runs of figures and units ("15", "h", "45", "m"), units
  /// drawn smaller and fainter; null draws [value] as one figure.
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

  /// Recent values for the trace, oldest first, the last one now; null
  /// draws none.
  final List<double>? history;

  /// The trace in one phrase ("rising for 6 weeks"), heard in its place.
  final String? historySummary;

  /// A line under it all ("Updated 5 min ago").
  final String? footnote;

  /// A glyph before the label.
  final Widget? icon;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  /// Its plate's style (see [AppliancePanel.style]).
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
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
        final figure = type.display.copyWith(
          color: c.onDisplay,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: ApplianceSpacing.small,
          children: [
            Row(
              spacing: ApplianceSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(size: 16, color: c.textMuted),
                    child: icon,
                  ),
                Expanded(
                  child: Text(d.label.toUpperCase(), style: type.legend),
                ),
              ],
            ),
            // The readout window, as wide as the plate.
            SizedBox(
              width: double.infinity,
              child: ApplianceSurface(
                decoration: applianceWindowDecoration(
                  theme,
                  ApplianceSurfaceDecoration.well(
                    c,
                    fill: c.display,
                    radius: theme.radiusWell,
                  ),
                ),
                child: applianceWindowFigures(
                  theme,
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ApplianceSpacing.medium,
                      vertical: ApplianceSpacing.small,
                    ),
                    child: RawStatValue(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              for (final part in d.valueParts)
                                TextSpan(
                                  text: part.text,
                                  style: part.isUnit
                                      ? type.heading.copyWith(
                                          color: c.onDisplay.withValues(
                                            alpha: .76,
                                          ),
                                        )
                                      : null,
                                ),
                            ],
                          ),
                          maxLines: 1,
                          softWrap: false,
                          style: figure,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: ApplianceSpacing.small,
                runSpacing: ApplianceSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    ApplianceTag(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ApplianceSpacing.nudge,
                        children: [
                          Icon(switch (d.trend!) {
                            RawStatTrend.up => LucideIcons.arrowUp,
                            RawStatTrend.down => LucideIcons.arrowDown,
                            RawStatTrend.flat => LucideIcons.minus,
                          }, size: MediaQuery.textScalerOf(context).scale(12)),
                          Flexible(
                            child: Text(
                              moved,
                              style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                      tone: switch (d.sentiment) {
                        RawStatSentiment.positive => ApplianceTagTone.ready,
                        RawStatSentiment.negative => ApplianceTagTone.danger,
                        RawStatSentiment.neutral => ApplianceTagTone.neutral,
                      },
                    ),
                  if (d.comparison case final words?)
                    Text(words, style: type.secondary),
                ],
              ),
            if (d.history.isNotEmpty)
              LayoutBuilder(
                builder: (context, room) => ApplianceSparkline(
                  values: d.history,
                  semanticLabel: historySummary ?? '',
                  width: room.maxWidth.isFinite ? room.maxWidth : 160,
                  height: 28,
                ),
              ),
            if (d.footnote case final note?) Text(note, style: type.secondary),
          ],
        );
      },
    );
    final plate = AppliancePanel(onTap: onPressed, style: style, child: stat);
    // A button round the stat says the stat's sentence as its own.
    return onPressed == null ? plate : MergeSemantics(child: plate);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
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
      ..add(StringProperty('footnote', footnote, defaultValue: null))
      ..add(
        FlagProperty(
          'pressable',
          value: onPressed != null,
          ifTrue: 'pressable',
        ),
      )
      ..add(
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
