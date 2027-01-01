/// A count as segments, and a week as squares.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'tag.dart';

/// A count out of a few, such as 3 of 5, with a segment for each. For more than
/// 24 use a [MinimalLinearProgressIndicator].
///
/// ```dart
/// MinimalSegmentBar(value: 3, total: 5, label: 'done', showPercent: true)
/// ```
class MinimalSegmentBar extends StatelessWidget {
  /// The segments for [value] of [total].
  const MinimalSegmentBar({
    super.key,
    required this.value,
    required this.total,
    this.tone = MinimalTone.success,
    this.label,
    this.labelWidth,
    this.showPercent = false,
    this.semanticLabel,
    this.style,
  }) : assert(total >= 0 && total <= 24, 'a segment bar holds 0–24 units'),
       assert(value >= 0, 'a segment bar counts up from zero');

  /// How many segments are filled.
  final int value;

  /// How many segments there are, at most 24. With 0 there is one empty
  /// segment.
  final int total;

  /// What it means, which gives the filled segments their colour.
  final MinimalTone tone;

  /// A word after the numbers, such as "done"; null shows no numbers.
  final String? label;

  /// The width of the numbers with [label], so that several bars below each
  /// other line up. It grows with the reader's text size; null uses the width
  /// they need.
  final double? labelWidth;

  /// Whether the percentage stands at the end.
  final bool showPercent;

  /// What a screen reader reads; [MinimalLocalizations.countOf] when null.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.segmentBar];
  /// [WidgetState.selected] is a filled segment. `foregroundColor` and
  /// `textStyle` are the number's.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final MinimalStyle? style;

  /// The height of a segment.
  static const double thickness = 6;

  /// The gap between two segments.
  static const double gap = 3;

  /// The gap between the numbers, the segments and the percentage.
  static const double spacing = 10;

  /// The radius of the corners of a segment.
  static double cornerOf(MinimalThemeData t) => t.smallRadius / 2;

  /// The width of "100%", so that the segments keep their place when the
  /// percentage changes.
  static double _percentSlot(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: RawWidgetsLocalizations.of(context).formatPercent(1),
        style: style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final digits = RawWidgetsLocalizations.of(context);
    final filled = value.clamp(0, total);
    final percent = total == 0 ? '—' : digits.formatPercent(filled / total);
    final noun = label;
    final duration = MinimalMotion.of(context).fast;
    final so = RawStyleOf([style, t.components.segmentBar], const {});
    final height = so.boxSize(const Size(0, thickness)).height;
    final segments = Row(
      children: [
        for (var i = 0; i < (total == 0 ? 1 : total); i++) ...[
          if (i > 0) const SizedBox.square(dimension: gap),
          Expanded(child: _segment(t, i < filled, height, duration)),
        ],
      ],
    );
    final announced =
        semanticLabel ??
        MinimalLocalizations.of(context).countOf(filled, total, noun: noun);
    if (noun == null && !showPercent) {
      return RawValueSemantics(
        label: announced,
        value: percent,
        excludeSemantics: true,
        child: segments,
      );
    }
    final Widget? figure = noun == null
        ? null
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: digits.formatDecimal(filled),
                  style: so.textStyle == null && so.foregroundColor == null
                      ? t.bodySmall.semibold.copyWith(
                          fontFeatures: t.mono.fontFeatures,
                        )
                      : so.text(
                          t.bodySmall.semibold.copyWith(
                            fontFeatures: t.mono.fontFeatures,
                          ),
                          so.foregroundColor ??
                              t.bodySmall.color ??
                              t.foreground,
                        ),
                ),
                TextSpan(
                  text: '/${digits.formatDecimal(total)} $noun',
                  style: t.bodySmall.c(t.mutedForeground),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    final percentStyle = t.mono.c(t.mutedForeground);
    final percentWidth = showPercent
        ? _percentSlot(context, percentStyle)
        : 0.0;
    final count = total == 0 ? 1 : total;
    // The bar never shrinks past its gaps and a short run of track: on a
    // narrow line at large text the figure's words give way (ellipsized)
    // rather than push the row past its edge.
    final least = (count - 1) * gap + count * 2 + 24;
    return RawValueSemantics(
      label: announced,
      value: percent,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          Widget? lead = figure;
          if (lead != null) {
            final room = box.maxWidth.isFinite
                ? (box.maxWidth -
                          spacing -
                          least -
                          (showPercent ? spacing + percentWidth : 0))
                      .clamp(0.0, double.infinity)
                : double.infinity;
            final width = labelWidth;
            final slot = width == null
                ? 0.0
                : MediaQuery.textScalerOf(context).scale(width);
            lead = ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: slot < room ? slot : room,
                maxWidth: room,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: lead,
              ),
            );
          }
          return Row(
            children: [
              if (lead != null) ...[
                lead,
                const SizedBox.square(dimension: spacing),
              ],
              Expanded(child: segments),
              if (showPercent) ...[
                const SizedBox.square(dimension: spacing),
                SizedBox(
                  width: percentWidth,
                  child: Text(
                    percent,
                    style: percentStyle,
                    maxLines: 1,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('value', value))
      ..add(IntProperty('total', total))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.success,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DoubleProperty('labelWidth', labelWidth, defaultValue: null))
      ..add(
        FlagProperty('showPercent', value: showPercent, ifTrue: 'showPercent'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }

  /// A segment; [on] is whether it is filled.
  Widget _segment(
    MinimalThemeData t,
    bool on,
    double height,
    Duration duration,
  ) {
    final so = RawStyleOf(
      [style, t.components.segmentBar],
      {if (on) WidgetState.selected},
    );
    final ink = so.backgroundColor ?? (on ? t.tone(tone).indicator : t.border);
    return AnimatedContainer(
      duration: duration,
      height: height,
      decoration: so.shaped
          ? minimalFrame(so.outline(t, RawCorner.none), fill: ink)
          : BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(cornerOf(t)),
            ),
    );
  }
}

/// A week as seven small squares: the days that are done, and today.
///
/// ```dart
/// MinimalWeekDots(completedDays: [false, true, true, true, true, false, false], currentDay: 4)
/// ```
class MinimalWeekDots extends StatelessWidget {
  /// The squares for [completedDays].
  const MinimalWeekDots({
    super.key,
    required this.completedDays,
    this.currentDay,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// Whether each of the seven days is done, from the first to the last.
  final List<bool> completedDays;

  /// The index of today; null when today isn't in this week.
  final int? currentDay;

  /// The colour of a day that is done; null uses the style's, or the text
  /// colour.
  final Color? color;

  /// Its style, over [MinimalComponentThemes.weekDots]; [WidgetState.selected]
  /// is a day that is done. `side` is the ring around today.
  ///
  /// Uses only `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  /// What a screen reader reads; [MinimalLocalizations.daysKept] when null.
  final String? semanticLabel;

  /// The width and height of a square.
  static const double square = 7;

  /// The gap between two squares.
  static const double gap = 2;

  /// The width of the ring around today.
  static const double ring = 1.5;

  @override
  Widget build(BuildContext context) {
    // A const list's length is not a constant, so the week is checked here.
    assert(completedDays.length == 7, 'a week has seven days');
    final t = context.minimalTheme;
    final count = completedDays.where((k) => k).length;
    final corner = MinimalSegmentBar.cornerOf(t);
    final so = RawStyleOf([style, t.components.weekDots], const {});
    final side = so.boxSize(const Size.square(square));
    return Semantics(
      label: semanticLabel ?? MinimalLocalizations.of(context).daysKept(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox.square(dimension: gap),
            Container(
              width: side.width,
              height: side.height,
              decoration: _day(t, completedDays[i], i == currentDay, corner),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<bool>('completedDays', completedDays))
      ..add(IntProperty('currentDay', currentDay, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }

  /// How a day is drawn; [kept] is whether it is done.
  Decoration _day(MinimalThemeData t, bool kept, bool today, double corner) {
    final so = RawStyleOf(
      [style, t.components.weekDots],
      {if (kept) WidgetState.selected},
    );
    final ink = kept
        ? color ?? so.backgroundColor ?? t.foreground.withValues(alpha: 0.78)
        : so.backgroundColor ?? t.border;
    final rim = today
        ? so.side ?? BorderSide(color: t.foreground, width: ring)
        : BorderSide.none;
    if (so.shaped) {
      return minimalFrame(so.outline(t, RawCorner.none), fill: ink, side: rim);
    }
    return BoxDecoration(
      color: ink,
      borderRadius: BorderRadius.circular(corner),
      border: today ? Border.fromBorderSide(rim) : null,
    );
  }
}
