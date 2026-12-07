/// A count out of a small whole as segments, and a week as seven squares.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';
import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'tag.dart';

/// A count out of a small whole as a row of segments — `3/5 kept` as three
/// filled of five: one 6 px segment per unit with 3 px between, filled in
/// the tone from the start, the rest in the hairline colour. Past 24 units
/// the segments would be slivers, so use [MinimalLinearProgressIndicator]
/// instead.
///
/// With [label] the bar leads with its figure (`3` in the text colour, `/5 kept`
/// quiet); [showPercent] ends it with the mono percentage. The percentage stands in a slot as wide as `100%`, so the
/// bar's end holds still as the figure changes. Bars stacked in a column
/// give each the same [labelWidth], so their segments start on one line
/// too.
///
/// ```dart
/// MinimalSegmentBar(value: 3, total: 5, label: 'done', showPercent: true)
/// ```
class MinimalSegmentBar extends StatelessWidget {
  /// A count out of a whole, as segments.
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

  /// How many units are filled; clamped to [total].
  final int value;

  /// How many units the whole has. Zero draws one empty track (`0/0`).
  final int total;

  /// The filled segments' colour.
  final MinimalTone tone;

  /// The noun after the figure (`kept`, `done`); null draws the bar alone.
  final String? label;

  /// The width of the figure and its noun, grown with the text scale as
  /// the text grows: the text stands at its start, and longer ones keep
  /// their own width. Null gives them their own width.
  final double? labelWidth;

  /// End with the mono percentage.
  final bool showPercent;

  /// What a screen reader announces; null composes `3 of 5 kept`.
  final String? semanticLabel;

  /// The bar's style, over `components.segmentBar` (`selected` for a
  /// filled segment): `fill` a segment's colour (the tone filled, the hairline
  /// colour else, unless given), `shape`, `borderRadius` and `corners` its
  /// outline, `minimumSize`, `maximumSize` and `fixedSize` its thickness,
  /// and `foreground` and `textStyle` the figure's colour and text style. The
  /// segments stand on nothing: `edge`, `side`, `padding`, `iconColor`,
  /// `iconSize`, `shadows` and `depth` do not apply.
  final MinimalStyle? style;

  /// A segment's height, and the gap between two.
  static const double thickness = 6;

  /// The gap between two segments.
  static const double gap = 3;

  /// The space between the figure, the bar and the percentage.
  static const double spacing = 10;

  /// A segment's corner: half the small radius, a square with its edges
  /// softened, shared with [MinimalWeekDots].
  static double cornerOf(MinimalThemeData t) => t.smallRadius / 2;

  /// The slot every percentage stands in: the widest one, `100%`, at the
  /// text scale.
  static double _percentSlot(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: '100%', style: style),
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
    final filled = value.clamp(0, total);
    final percent = total == 0 ? '—' : '${(filled * 100 / total).round()}%';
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
      return Semantics(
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
                  text: '$filled',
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
                  text: '/$total $noun',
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
    return Semantics(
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

  /// One segment, filled or not, in its state's colour and outline.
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

/// A week at a glance — seven 7 px squares, oldest first: the days marked
/// done in the text colour, the rest in the hairline colour, and today ringed in the
/// colour with its own day inside (done or not, as the heatmap marks today), so
/// the week never loses its place and a done today shows. In a list row it
/// sits [MinimalSegmentBar.spacing] before the row's trailing part.
///
/// ```dart
/// MinimalWeekDots(completedDays: [false, true, true, true, true, false, false], currentDay: 4)
/// ```
class MinimalWeekDots extends StatelessWidget {
  /// A week as seven squares.
  const MinimalWeekDots({
    super.key,
    required this.completedDays,
    this.currentDay,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// Whether each day of the week was done, oldest first.
  final List<bool> completedDays;

  /// The index of today, ringed; null when the week is past.
  final int? currentDay;

  /// The kept days' colour; null takes the style's `fill`, else the text colour.
  final Color? color;

  /// The squares' style, over `components.weekDots` (`selected` for a kept
  /// day): `fill` a square's colour (under [color] for a kept day), `side`
  /// today's ring (colour and width), `shape`, `borderRadius` and `corners`
  /// a square's outline, and `minimumSize`, `maximumSize` and `fixedSize`
  /// its size. The squares stand on nothing and say no words: `edge`,
  /// `padding`, `foreground`, `textStyle`, `iconColor`, `iconSize`,
  /// `shadows` and `depth` do not apply.
  final MinimalStyle? style;

  /// What a screen reader announces; null composes `4 of 7 days kept`.
  final String? semanticLabel;

  /// A square's side, and the gap between two.
  static const double square = 7;

  /// The gap between two squares.
  static const double gap = 2;

  /// Today's ring, drawn inside the square.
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

  /// A day's square: kept or not, and ringed when it is today.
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
