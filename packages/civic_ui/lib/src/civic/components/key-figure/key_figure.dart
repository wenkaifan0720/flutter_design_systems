import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/content.dart';
import '../../theme.dart';
import '../card/card.dart';

export 'package:ui_core/ui_core.dart' show RawStatTrend;

/// One figure a page leads with ("1,240 permits issued this year"): its
/// [label] over it, the [value] large in tabular figures, a line of
/// [detail] under it. With a [change] and its [trend], a line between: an
/// arrow and the signed change in the success colour for good news or the
/// danger colour for bad (whichever way a rise counts: [increaseIsPositive];
/// plain when it held), and the [comparison] in the secondary text colour.
/// A [history] draws a [CivicSparkline] under them. With [onPressed] the
/// figure stands on a [CivicCard] that is a button.
///
/// A screen reader hears one node: the label as its name, then the figure,
/// the change in words, the comparison, [historySummary] and the detail
/// ("Permits issued this year": "1,240, up 8%, vs last year, To 31 October
/// 2026"); the value as [semanticValue] when the figures alone would be
/// read wrong. The words come from [label], [value] and [detail] when they
/// are [Text]s; give [semanticLabel] and [semanticValue] when the first two
/// are not.
///
/// A figure too long for its column shrinks to fit (its baseline with it):
/// figures in a [Row] with `crossAxisAlignment: CrossAxisAlignment.baseline`
/// line up. Units smaller than the figure go in a [Text.rich] of [value].
///
/// Put the figure's source and date in [detail]: a number with no date
/// is a number no one can check.
///
/// Reads [CivicStyle]'s foreground (the value) and textStyle (the value):
/// its `style:`, then [CivicThemeData.keyFigureStyle].
///
/// ```dart
/// CivicKeyFigure(
///   label: Text('Permits issued this year'),
///   value: Text('1,240'),
///   change: '8%',
///   trend: RawStatTrend.up,
///   comparison: 'vs last year',
///   detail: Text('To 31 October 2026'),
/// )
/// ```
class CivicKeyFigure extends StatelessWidget {
  /// [value] under [label].
  const CivicKeyFigure({
    super.key,
    required this.label,
    required this.value,
    this.detail,
    this.semanticValue,
    this.style,
    this.semanticLabel,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.onPressed,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What it counts: "Permits issued this year".
  final Widget label;

  /// The figure: "1,240", "€62.50".
  final Widget value;

  /// A line under it: its date, its source.
  final Widget? detail;

  /// How a screen reader should hear [value]; null: [value].
  final String? semanticValue;

  /// Overrides for this figure's look.
  ///
  /// Reads only `foreground` and `textStyle`.
  final CivicStyle? style;

  /// What a screen reader calls it; null: [label]'s words.
  final String? semanticLabel;

  /// How much it moved, without a sign ("8%"); null shows no change.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news; false for a figure where less is better
  /// (complaints, days waited).
  final bool increaseIsPositive;

  /// What it is measured against ("vs last year").
  final String? comparison;

  /// Recent values for a sparkline, oldest first, the last one now; null
  /// draws none.
  final List<double>? history;

  /// The sparkline in one phrase ("rising for 6 months"), heard in its
  /// place.
  final String? historySummary;

  /// Opens what it counts; null: it is not a button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.keyFigureStyle], const {});
    final more = detail;
    final figure = text.headingXL
        .copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          color: so.foregroundColor ?? t.textPrimary,
        )
        .merge(so.textStyle);
    final name = semanticLabel ?? civicTextOf(label);
    final said = semanticValue ?? civicTextOf(value);
    if (name == null || said == null) {
      // As before 5.2.0: one line of the words it has.
      return Semantics(
        container: true,
        label: [
          ?civicTextOf(label),
          semanticValue ?? civicTextOf(value),
          ?civicTextOf(more),
        ].nonNulls.join(', '),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: CivicSpacing.s4,
          children: [
            civicText(label, text.body.copyWith(color: t.textSecondary)),
            civicText(value, figure),
            if (more != null)
              civicText(more, text.bodySmall.copyWith(color: t.textSecondary)),
          ],
        ),
      );
    }
    final stat = RawStat(
      label: name,
      value: said,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: more == null ? null : civicTextOf(more),
      builder: (context, d) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: CivicSpacing.s4,
        children: [
          civicText(label, text.body.copyWith(color: t.textSecondary)),
          RawStatValue(fit: true, child: civicText(value, figure)),
          if (d.signedChange != null || d.comparison != null)
            Wrap(
              spacing: CivicSpacing.s8,
              runSpacing: CivicSpacing.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (d.signedChange case final moved?)
                  _Change(
                    words: moved,
                    trend: d.trend!,
                    sentiment: d.sentiment,
                  ),
                if (d.comparison case final words?)
                  Text(
                    words,
                    style: text.bodySmall.copyWith(color: t.textSecondary),
                  ),
              ],
            ),
          if (d.history.isNotEmpty)
            SizedBox(
              height: 32,
              width: double.infinity,
              child: CustomPaint(
                painter: _Trace(
                  values: d.history,
                  color: t.action,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          if (more != null)
            civicText(more, text.bodySmall.copyWith(color: t.textSecondary)),
        ],
      ),
    );
    if (onPressed == null) return stat;
    // A card round the figure says the figure's sentence as its own.
    // The card's words are the figure's: it is merged with the stat, which
    // names it, so the card adds none of its own.
    return MergeSemantics(
      child: CivicCard(onPressed: onPressed, semanticLabel: '', child: stat),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(DiagnosticsProperty<Widget>('detail', detail, defaultValue: null))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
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
        FlagProperty(
          'pressable',
          value: onPressed != null,
          ifTrue: 'pressable',
        ),
      );
  }
}

// The change: its arrow and the signed figure, bold, in the success colour
// for good news, the danger colour for bad, the text colour when it held.
class _Change extends StatelessWidget {
  const _Change({
    required this.words,
    required this.trend,
    required this.sentiment,
  });

  final String words;
  final RawStatTrend trend;
  final RawStatSentiment sentiment;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final ink = switch (sentiment) {
      RawStatSentiment.positive => t.success,
      RawStatSentiment.negative => t.danger,
      RawStatSentiment.neutral => t.textPrimary,
    };
    final style = context.civicText.body.copyWith(
      color: ink,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s4,
      children: [
        Icon(
          switch (trend) {
            RawStatTrend.up => LucideIcons.arrowUp,
            RawStatTrend.down => LucideIcons.arrowDown,
            RawStatTrend.flat => LucideIcons.minus,
          },
          size: MediaQuery.textScalerOf(context).scale(18),
          color: ink,
        ),
        Flexible(child: Text(words, style: style)),
      ],
    );
  }
}

// The history as a line in the action colour across the width, oldest at
// the reading start, now marked with a dot.
class _Trace extends CustomPainter {
  const _Trace({required this.values, required this.color, required this.rtl});

  final List<double> values;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const inset = 4.0;
    Offset at(int i) {
      final f = values.length == 1 ? 1.0 : i / (values.length - 1);
      final x = inset + (size.width - inset * 2) * (rtl ? 1 - f : f);
      final y =
          inset + (size.height - inset * 2) * (1 - (values[i] - lo) / span);
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(values.length - 1), 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Trace old) =>
      !listEquals(old.values, values) || old.color != color || old.rtl != rtl;
}
