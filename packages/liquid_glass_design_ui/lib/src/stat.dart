import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawStat, RawStatDetails, RawStatSentiment, RawStatTrend, RawStatValue;

import 'card.dart';
import 'charts.dart';
import 'glass.dart';
import 'sizes.dart';
import 'tones.dart';

const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
// Good news and bad, as Apple's green and red.
const _green = Tones(
  Color(0xFF34C759),
  Color(0xFF30D158),
  Color(0xFF008932),
  Color(0xFF4AD968),
);
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);

// A letter of a script written right to left.
final _rtlLetter = RegExp(
  r'(?=\p{L})[\p{Script=Arabic}\p{Script=Hebrew}\p{Script=Syriac}\p{Script=Thaana}\p{Script=Nko}]',
  unicode: true,
);

// The change kept whole in a line of the other direction ("12 %", not "% 12"): set left to right, or right to left where it is worded so.
String _whole(String change) =>
    '${_rtlLetter.hasMatch(change) ? '\u2067' : '\u2066'}$change\u2069';

/// A key figure on a plain card: its name in small grey, the figure large, under it a thin line of how it went lately across the card,
/// and under that an arrow and how much it moved.
///
/// The arrow is green for good news and red for bad: a rise is good news unless [increaseIsPositive] is false, for a figure where less is
/// better (costs, errors, time taken). The words beside it are [change] and [comparison], in grey; the colour never says it alone. A figure
/// too wide for the card shrinks to fit. A screen reader hears it as
/// one: "Steps today, 8,412, up 12 %, more than last week". With [onPressed] it is a [GlassCard] that opens something.
///
/// Stats beside each other go in a [RawStatGroup]: their figures are drawn in one size, where each alone shrinks to its
/// own tile.
///
/// ```dart
/// GlassStat(
///   label: 'Steps today',
///   value: '8,412',
///   change: '12 %',
///   trend: RawStatTrend.up,
///   comparison: 'more than last week',
///   history: const [5200, 6100, 5800, 7300, 6900, 8100, 8412],
///   historySummary: 'rising all week',
/// )
/// ```
class GlassStat extends StatelessWidget {
  /// Creates a stat showing [value], called [label].
  const GlassStat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.history,
    this.historySummary,
    this.footnote,
    this.shadow = true,
    this.padding,
    this.onPressed,
    this.enabled = true,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the figure is ("Steps today").
  final String label;

  /// The figure, written as it is read ("8,412").
  final String value;

  /// How much it moved, without a sign ("12 %"); null: no move shown.
  final String? change;

  /// Which way it moved; given with [change].
  final RawStatTrend? trend;

  /// Whether a rise is good news, a green arrow; false for a figure where less is better.
  final bool increaseIsPositive;

  /// What it is measured against, after [change] ("more than last week").
  final String? comparison;

  /// Its recent values, oldest first and now last, drawn as a thin line at the end; null: none.
  final List<double>? history;

  /// The line of [history] in a few words, for a screen reader ("rising all week"); null: the line is not read.
  final String? historySummary;

  /// A line under the rest ("Updated 5 min ago"); null: none.
  final String? footnote;

  /// Whether the soft shadow lies under its card. Without it the card looks as a [GlassListSection]'s does, to stand among them.
  final bool shadow;

  /// The room between the card's edge and what it says; 18 all round when null, and 12 with a Mac's sizes ([GlassSizes]).
  final EdgeInsetsGeometry? padding;

  /// Called after a tap, Enter or Space; the stat is a button when it is set.
  final VoidCallback? onPressed;

  /// Whether it can be used: at half its strength when not, and it takes no press.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  Widget _drawn(
    BuildContext context,
    RawStatDetails details,
    double dark,
    double strong,
  ) {
    final second = _second.at(dark, strong);
    final mark = switch (details.sentiment) {
      RawStatSentiment.positive => _green.at(dark, strong),
      RawStatSentiment.negative => _red.at(dark, strong),
      RawStatSentiment.neutral => second,
    };
    // Set apart from the page's direction, the line goes the way its own first words do: "12 % more than last week" reads as one English
    // phrase on a right-to-left page, and as Arabic where its words are.
    final moved = [
          if (details.change case final change?) _whole(change),
          ?details.comparison,
        ].join(' '),
        desk = GlassSizes.isDesktopOf(context),
        note = Sizes.of(context).note,
        arrow = MediaQuery.textScalerOf(context).scale(note) * .7;
    final small = TextStyle(fontSize: note, color: second);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(details.label, style: small.copyWith(fontWeight: FontWeight.w600)),
        RawStatValue(
          fit: true,
          child: Text(
            details.value,
            softWrap: false,
            style: TextStyle(
              fontSize: desk ? 26 : 34,
              fontWeight: FontWeight.w600,
              height: 1.15,
              leadingDistribution: TextLeadingDistribution.even,
              color: pageInk(context).at(dark, strong),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        // The line of how it went under the figure, across the tile.
        if (details.history.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: SizedBox(
              height: desk ? 24 : 30,
              child: GlassSparkline(
                semanticLabel: details.label,
                values: details.history,
                brightness: brightness,
              ),
            ),
          ),
        if (moved.isNotEmpty)
          Text.rich(
            TextSpan(
              children: [
                if (details.trend case final trend?)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: CustomPaint(
                        size: Size.square(arrow),
                        painter: _Arrow(trend, mark),
                      ),
                    ),
                  ),
                TextSpan(text: '\u{2068}$moved\u{2069}'),
              ],
            ),
            style: small,
          ),
        if (details.footnote case final footnote?)
          Padding(
            padding: EdgeInsets.only(top: moved.isEmpty ? 0 : 2),
            child: Text(footnote, style: small),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => GlassCard(
    shape: GlassSizes.isDesktopOf(context)
        ? null
        : const GlassShape.rounded(24),
    padding:
        padding ??
        (GlassSizes.isDesktopOf(context) ? null : const EdgeInsets.all(18)),
    shadow: shadow,
    onPressed: onPressed,
    enabled: enabled,
    brightness: brightness,
    focusNode: focusNode,
    autofocus: autofocus,
    child: RawStat(
      label: label,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      history: history,
      historySummary: historySummary,
      footnote: footnote,
      builder: (context, details) => TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) =>
            _drawn(context, details, dark, strong),
      ),
    ),
  );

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
        ),
      )
      ..add(FlagProperty('shadow', value: shadow, ifFalse: 'no shadow'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

// A small arrow up or down, or a short bar where it held.
class _Arrow extends CustomPainter {
  const _Arrow(this.trend, this.color);
  final RawStatTrend trend;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, paint = Paint()..color = color;
    switch (trend) {
      case RawStatTrend.up:
        canvas.drawPath(
          Path()
            ..moveTo(w / 2, h * .15)
            ..lineTo(w * .95, h * .85)
            ..lineTo(w * .05, h * .85)
            ..close(),
          paint,
        );
      case RawStatTrend.down:
        canvas.drawPath(
          Path()
            ..moveTo(w / 2, h * .85)
            ..lineTo(w * .95, h * .15)
            ..lineTo(w * .05, h * .15)
            ..close(),
          paint,
        );
      case RawStatTrend.flat:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(w * .05, h * .4, w * .95, h * .6),
            Radius.circular(h * .1),
          ),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_Arrow old) => old.trend != trend || old.color != color;
}
