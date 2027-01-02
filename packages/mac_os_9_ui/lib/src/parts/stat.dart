import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';
import 'tone.dart';

/// Which way a number went.
///
/// {@category Status}
typedef MacOs9StatTrend = RawStatTrend;

/// A number that matters, with its name, how it changed and how it went before.
///
/// ```dart
/// const MacOs9Stat(
///   label: 'Hours this week',
///   value: '31',
///   change: '4',
///   trend: MacOs9StatTrend.up,
///   comparison: 'than last week',
/// )
/// ```
///
/// {@category Status}
class MacOs9Stat extends StatelessWidget {
  /// Creates a number with its name.
  const MacOs9Stat({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.trend,
    this.increaseIsPositive = true,
    this.comparison,
    this.footnote,
    this.history,
    this.historySummary,
    this.style,
  }) : assert(change == null || trend != null, 'A change needs its trend');

  /// What the number is.
  final String label;

  /// The number, written out.
  final String value;

  /// By how much it changed, without a sign.
  final String? change;

  /// Which way it went.
  final MacOs9StatTrend? trend;

  /// Whether more is good. It decides between green and red.
  final bool increaseIsPositive;

  /// What it is compared with, such as "than last week".
  final String? comparison;

  /// A line below it.
  final String? footnote;

  /// The numbers before, oldest first, for a small line.
  final List<double>? history;

  /// What a screen reader says about [history].
  final String? historySummary;

  /// How it differs from the theme's [MacOs9ThemeData.statStyle].
  final MacOs9Style? style;

  static final MacOs9Picture _up = MacOs9Picture(const [
    '....I....',
    '...III...',
    '..IIIII..',
    '.IIIIIII.',
    'IIIIIIIII',
  ]);
  static final MacOs9Picture _down = MacOs9Picture(const [
    'IIIIIIIII',
    '.IIIIIII.',
    '..IIIII..',
    '...III...',
    '....I....',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.statStyle], const {});
    final small = theme.textTheme.caption;
    final times = macOs9TimesOf(context, small);
    return RawStat(
      label: label,
      value: value,
      change: change,
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: comparison,
      footnote: footnote,
      history: history,
      historySummary: historySummary,
      builder: (context, stat) {
        final tone = switch (stat.sentiment) {
          RawStatSentiment.positive => macOs9ToneColors(
            c,
            MacOs9Tone.positive,
          ).$2,
          RawStatSentiment.negative => c.error,
          RawStatSentiment.neutral => c.secondaryText,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            macOs9Label(
              Text(stat.label),
              style: macOs9SmallTitle(context),
              color: c.secondaryText,
              maxLines: null,
            ),
            SizedBox(height: grid.size(2)),
            RawStatValue(
              fit: true,
              child: Text(
                stat.value,
                maxLines: 1,
                style: look
                    .text(
                      MacOs9Theme.isTouched(context)
                          ? theme.textTheme.display
                          : macOs9LettersAt(
                              context,
                              macOs9FontFamily,
                              18,
                              times,
                            ),
                    )
                    .copyWith(color: look.foregroundColor ?? c.text),
              ),
            ),
            if (stat.change != null || stat.comparison != null) ...[
              SizedBox(height: grid.size(3)),
              RawWrap(
                spacing: grid.size(5),
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (stat.change != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: grid.size(4),
                      children: [
                        if (stat.trend != RawStatTrend.flat)
                          MacOs9Paint(
                            size: (9 * times, 5 * times),
                            painter: (canvas) => canvas.picture(
                              stat.trend == RawStatTrend.up ? _up : _down,
                              0,
                              0,
                              c,
                              color: tone,
                              times: times,
                            ),
                          ),
                        Text(
                          stat.signedChange!,
                          style: macOs9SmallTitle(context)
                              .copyWith(color: tone),
                        ),
                      ],
                    ),
                  if (stat.comparison case final than?)
                    Text(than, style: small.copyWith(color: c.secondaryText)),
                ],
              ),
            ],
            if (stat.history.length > 1) ...[
              SizedBox(height: grid.size(8)),
              MacOs9Sparkline(data: stat.history, width: null, area: true),
            ],
            if (stat.footnote case final note?) ...[
              SizedBox(height: grid.size(6)),
              Text(note, style: small.copyWith(color: c.secondaryText)),
            ],
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value))
      ..add(StringProperty('change', change, defaultValue: null))
      ..add(EnumProperty<MacOs9StatTrend>('trend', trend, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
