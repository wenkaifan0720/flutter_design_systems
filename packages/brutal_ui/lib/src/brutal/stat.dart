/// Brutal's stat tile: [BrutalStat], one figure on a block.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'block.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend, RawStatValuePart;

/// One figure and what it counts, on a block: the [label] in caption type
/// over the [value] in headline type with figures of one width (units in
/// [valueParts] smaller and quieter on its baseline), the [change] on a
/// square tag with its arrow and sign (signal for good news, danger for
/// bad, plain when it held), the [comparison] quiet beside it, a
/// [history] of square blocks with now in signal, and a [footnote] under
/// all.
///
/// A screen reader hears one node: the label, then the figure, the change
/// in words, the comparison, [historySummary] and the footnote ("Revenue:
/// \$12,400, up 12%, vs last month"). With [onPressed] the block stands on
/// the hard shadow and presses into it like a button, read as the same
/// sentence.
///
/// Stats in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up on their figures, whatever their labels wrap to.
///
/// ```dart
/// BrutalStat(label: 'Revenue', value: r'$12,400', change: '12%', trend: RawStatTrend.up, comparison: 'vs last month')
/// ```
class BrutalStat extends StatelessWidget {
  /// A stat called [label] showing [value].
  const BrutalStat({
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
  /// drawn smaller and quieter; null draws [value] as one figure.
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

  /// Recent values for the micro chart, oldest first, the last one now;
  /// null draws none.
  final List<double>? history;

  /// The micro chart in one phrase ("rising for 6 weeks"), heard in its
  /// place.
  final String? historySummary;

  /// A line under it all ("Updated 5 min ago").
  final String? footnote;

  /// A glyph before the label.
  final Widget? icon;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  /// Its block's style, over [BrutalThemeData.blockStyle] (see
  /// [BrutalBlock.style]).
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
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
        final quiet = type.caption.copyWith(color: c.textMuted);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: BrutalSpacing.small,
          children: [
            Row(
              spacing: BrutalSpacing.small,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(size: 16, color: c.foreground),
                    child: icon,
                  ),
                Expanded(
                  child: Text(
                    theme.letters(d.label),
                    style: type.caption.copyWith(color: c.foreground),
                  ),
                ),
              ],
            ),
            RawStatValue(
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
                              ? type.title.copyWith(color: c.textMuted)
                              : null,
                        ),
                    ],
                  ),
                  maxLines: 1,
                  softWrap: false,
                  style: type.headline.copyWith(
                    color: c.foreground,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            if (d.signedChange != null || d.comparison != null)
              Wrap(
                spacing: BrutalSpacing.small,
                runSpacing: BrutalSpacing.tight,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (d.signedChange case final moved?)
                    _ChangeTag(
                      words: moved,
                      trend: d.trend!,
                      sentiment: d.sentiment,
                    ),
                  if (d.comparison case final words?) Text(words, style: quiet),
                ],
              ),
            if (d.history.isNotEmpty)
              SizedBox(
                height: 28,
                width: double.infinity,
                child: CustomPaint(
                  painter: _HistoryPainter(
                    values: d.history,
                    direction: Directionality.of(context),
                    ink: c.foreground,
                    now: c.signal,
                    edge: theme.ruleColor,
                  ),
                ),
              ),
            if (d.footnote case final note?) Text(note, style: quiet),
          ],
        );
      },
    );
    final block = BrutalBlock(onTap: onPressed, style: style, child: stat);
    // A button round the stat says the stat's sentence as its own.
    return onPressed == null ? block : MergeSemantics(child: block);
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// The change on a square tag: the arrow and the signed figure, in signal for
// good news, danger for bad, plain when it held.
class _ChangeTag extends StatelessWidget {
  const _ChangeTag({
    required this.words,
    required this.trend,
    required this.sentiment,
  });

  final String words;
  final RawStatTrend trend;
  final RawStatSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final (fill, ink) = switch (sentiment) {
      RawStatSentiment.positive => (c.signal, c.onSignal),
      RawStatSentiment.negative => (c.danger, c.onDanger),
      RawStatSentiment.neutral => (c.surface, c.foreground),
    };
    return BrutalSurface(
      decoration: BrutalSurfaceDecoration(
        fill: fill,
        border: theme.ruleColor,
        foreground: ink,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.small,
          vertical: BrutalSpacing.tight,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: BrutalSpacing.tight,
          children: [
            Icon(
              switch (trend) {
                RawStatTrend.up => LucideIcons.arrowUp,
                RawStatTrend.down => LucideIcons.arrowDown,
                RawStatTrend.flat => LucideIcons.minus,
              },
              size: MediaQuery.textScalerOf(context).scale(14),
              color: ink,
            ),
            Flexible(
              child: Text(
                words,
                style: theme.textTheme.caption.copyWith(
                  color: ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The micro chart: a square block per value in the text colour, now in
// signal edged in the rule; a zero is a 2 px stub. Oldest at the reading
// start.
class _HistoryPainter extends CustomPainter {
  const _HistoryPainter({
    required this.values,
    required this.direction,
    required this.ink,
    required this.now,
    required this.edge,
  });

  final List<double> values;
  final TextDirection direction;
  final Color ink;
  final Color now;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final peak = values.fold<double>(0, math.max);
    final n = values.length;
    final band = size.width / n;
    final bar = math.max(2.0, band * .6);
    for (var i = 0; i < n; i++) {
      final v = values[i];
      final h = peak <= 0 || v <= 0
          ? 2.0
          : math.max(2.0, size.height * v / peak);
      final slot = direction == TextDirection.rtl ? n - 1 - i : i;
      final rect = Rect.fromLTWH(
        slot * band + (band - bar) / 2,
        size.height - h,
        bar,
        h,
      );
      final last = i == n - 1;
      canvas.drawRect(rect, Paint()..color = last ? now : ink);
      if (last) {
        canvas.drawRect(
          rect.deflate(.75),
          Paint()
            ..color = edge
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_HistoryPainter old) =>
      !listEquals(old.values, values) ||
      old.direction != direction ||
      old.ink != ink ||
      old.now != now ||
      old.edge != edge;
}
