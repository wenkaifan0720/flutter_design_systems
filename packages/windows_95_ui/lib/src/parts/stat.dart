import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'sparkline.dart';
import 'tone.dart';

/// Which way a number went.
///
/// {@category Status}
typedef Win95StatTrend = RawStatTrend;

/// A number that matters, with its name, how it changed and how it went before.
///
/// ```dart
/// const Win95Stat(
///   label: 'Hours this week',
///   value: '31',
///   change: '4',
///   trend: Win95StatTrend.up,
///   comparison: 'than last week',
/// )
/// ```
///
/// {@category Status}
class Win95Stat extends StatelessWidget {
  /// Creates a number with its name.
  const Win95Stat({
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
  final Win95StatTrend? trend;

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

  /// How it differs from the theme's [Win95ThemeData.statStyle].
  final Win95Style? style;

  static final Win95Bitmap _up = Win95Bitmap(const [
    '....#....',
    '...###...',
    '..#####..',
    '.#######.',
    '#########',
  ]);
  static final Win95Bitmap _down = Win95Bitmap(const [
    '#########',
    '.#######.',
    '..#####..',
    '...###...',
    '....#....',
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.statStyle], const {});
    final small = theme.textTheme.caption;
    final times = win95TimesOf(context, small);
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
          RawStatSentiment.positive => win95ToneColors(
            c,
            Win95Tone.positive,
          ).$2,
          RawStatSentiment.negative => c.error,
          RawStatSentiment.neutral => c.secondaryText,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            win95Label(
              context,
              Text(stat.label),
              style: theme.textTheme.caption.copyWith(
                fontWeight: FontWeight.w700,
              ),
              color: c.secondaryText,
              maxLines: null,
            ),
            SizedBox(height: grid.size(2)),
            RawStatValue(
              fit: true,
              child: win95Label(
                context,
                Text(stat.value),
                style: look.text(
                  win95Largest(context, theme.textTheme.heading),
                ),
                color: look.foregroundColor ?? c.text,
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
                          Win95Paint(
                            size: (9 * times, 5 * times),
                            painter: (canvas) => canvas.bitmap(
                              stat.trend == RawStatTrend.up ? _up : _down,
                              0,
                              0,
                              tone,
                              times: times,
                            ),
                          ),
                        win95Label(
                          context,
                          Text(stat.signedChange!),
                          style: small.copyWith(fontWeight: FontWeight.w700),
                          color: tone,
                        ),
                      ],
                    ),
                  if (stat.comparison case final than?)
                    win95Label(
                      context,
                      Text(than),
                      style: small,
                      color: c.secondaryText,
                      maxLines: null,
                    ),
                ],
              ),
            ],
            if (stat.history.length > 1) ...[
              SizedBox(height: grid.size(8)),
              Win95Sparkline(data: stat.history, width: null, area: true),
            ],
            if (stat.footnote case final note?) ...[
              SizedBox(height: grid.size(6)),
              win95Label(
                context,
                Text(note),
                style: small,
                color: c.secondaryText,
                maxLines: null,
              ),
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
      ..add(EnumProperty<Win95StatTrend>('trend', trend, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
