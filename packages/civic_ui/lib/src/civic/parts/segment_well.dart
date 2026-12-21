import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material.dart';
import '../theme.dart';
import 'corners.dart';
import 'spring.dart';
import 'style_slots.dart';

/// One segment of a typed date or time (the day, the hour): its figures,
/// or its placeholder in the hint's grey, and, while it takes the typing,
/// the yellow plate behind it, as a selection. Every segment stands the
/// same gap from the text either side of it, the gap that brings one
/// figure to a finger's target, so a one-figure day spaces as a two-figure
/// month does ("11 / 9 / 2026" evenly). Plumbing of the date and time
/// inputs.
class CivicDateSegment extends StatelessWidget {
  /// A segment.
  const CivicDateSegment({super.key, required this.details});

  /// What the field gives the segment.
  final RawDateSegmentDetails details;

  /// The space either side of a segment's figures in [style]: what brings one
  /// figure up to the minimum tap target's width, and never less than 4.
  static double gapFor(BuildContext context, TextStyle style) {
    final floor = RawTapTargets.of(context).sizeOn().width;
    final zero = RawWidgetsLocalizations.of(context).formatDecimal(0);
    final painter = TextPainter(
      text: TextSpan(text: zero, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final one = painter.width;
    painter.dispose();
    return math.max(4, (floor - one) / 2).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final focused = details.states.contains(WidgetState.focused);
    final disabled = details.states.contains(WidgetState.disabled);
    final ink = disabled
        ? t.textDisabled
        : details.isPlaceholder
        ? t.textSecondary
        : t.textPrimary;
    final style = text.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final gap = gapFor(context, style);
    return RawTapTargetPadding(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gap - 2),
        child: CivicSpringValue(
          value: focused ? 1 : 0,
          role: CivicMotionRole.focus,
          effects: true,
          builder: (context, f, _) => DecoratedBox(
            decoration: BoxDecoration(
              color: t.focus.withValues(alpha: t.focus.a * f),
              borderRadius: BorderRadius.circular(
                t.shapeScheme.corners.extraSmall,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CivicSpacing.s2),
              child: Text(
                details.text,
                style: style.copyWith(color: Color.lerp(ink, t.onFocus, f)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The most a typed date's or time's figures grow with the reader's text:
/// twice, as Material's typed date. Larger, a date's figures outgrow a
/// phone's well; the field's question and hint keep growing above it.
const double civicSegmentScaleMost = 2;

/// The text between a date's or a time's segments, in the hint's grey.
Widget civicSegmentLiteral(BuildContext context, String literal) => Text(
  literal,
  style: context.civicText.body.copyWith(
    color: context.civicTheme.textSecondary,
  ),
);

/// The well a typed date or time stands in: the field's square well, its
/// edge doubled and ringed in yellow while a segment takes the typing, in
/// the error colour on an error. Its figures grow at most
/// [civicSegmentScaleMost] times with the reader's text. [endRoom] keeps the
/// figures clear of a control joined over the well's end.
Widget civicSegmentWell(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments, {
  List<RawStyle?> styles = const [],
  bool isError = false,
  double endRoom = 0,
}) {
  final t = context.civicTheme;
  final so = RawStyleOf(styles, {...states, if (isError) WidgetState.error});
  final disabled = states.contains(WidgetState.disabled);
  final error = isError || states.contains(WidgetState.error);
  // A text field's height and edge: Civic's, or an app's.
  final height = civicGrownControlHeightOf(context, so);
  return civicWidthOf(
    so,
    ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: CivicWell(
        fill: so.backgroundColor ?? (disabled ? t.disabledFill : t.background),
        stateSide: civicSignalSide(t, so),
        edgeColor:
            so.sideColor ??
            (error
                ? t.danger
                : disabled
                ? t.textDisabled
                : so.side?.color ?? t.border),
        edge: so.side?.width,
        shape: civicGivesOutline(so) ? civicShape(t, so, RawCorner.none) : null,
        focused: states.contains(WidgetState.focused),
        // A text field's measures: 48 high with its edge, the figures 12 in.
        child: Padding(
          // The first and last segments bring their own gap.
          padding: _clearOf(
            so.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(
                  horizontal: CivicMetrics.edge + CivicSpacing.s4,
                  vertical: CivicMetrics.edge,
                ),
            endRoom,
            Directionality.of(context),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height - 2 * CivicMetrics.edge,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: civicSegmentScaleMost,
                child: segments,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// [padding] with its end at least [room], for a control joined there.
EdgeInsets _clearOf(EdgeInsets padding, double room, TextDirection direction) {
  if (room == 0) return padding;
  return direction == TextDirection.rtl
      ? padding.copyWith(left: math.max(padding.left, room))
      : padding.copyWith(right: math.max(padding.right, room));
}
