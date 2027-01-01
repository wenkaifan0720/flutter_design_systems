import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';
import 'scroll_area.dart';

/// A slice of a [WeDonutChart], with a name and a value.
///
/// {@category Charts}
typedef WePieSlice = RawPieSlice;

/// A chart that shows the shares of a whole as a ring.
///
/// A pointer, a finger or the arrow keys show the name and value of a slice in
/// the middle.
///
/// ```dart
/// WeDonutChart(
///   semanticLabel: 'Spending',
///   valueFormat: const WeChartValueFormat(prefix: r'\$'),
///   slices: const [
///     WePieSlice(label: 'Rent', value: 1200),
///     WePieSlice(label: 'Food', value: 430),
///     WePieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class WeDonutChart extends StatelessWidget {
  /// A chart with [slices].
  const WeDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = WeChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices, in order. Start with the largest unless another order says
  /// more.
  final List<WePieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width of the ring.
  final double size;

  /// Shown in the middle while no slice is picked, such as the total.
  final Widget? center;

  /// Whether the names and percentages of the slices are beside the ring, or
  /// below it when there is no space.
  final bool legend;

  /// How a value is written; as a plain number when null.
  final WeChartValueFormat? valueFormat;

  /// The index of the slice that stands out while none is picked.
  final int? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a slice. In a card that can be pressed, use
  /// [WeChartInteraction.dragOnly].
  final WeChartInteraction interaction;

  /// Called with the index of the picked slice, and with null when none is
  /// picked.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WeThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle`, and `borderRadius`, for the
  /// focus ring.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).chartStyle];
    final rest = WePart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final band = math.max(16.0, size * 0.13);
    final ring = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        holeRadius: 1 - band / (size / 2 - 2),
        padding: const EdgeInsets.all(2),
        valueFormat: valueFormat,
        interaction: interaction,
        onActiveSliceChanged: onActiveSliceChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, d) => _ring(WePart(context, layers, d.states), d, l),
      ),
    );
    if (!legend) return ring;
    return Wrap(
      spacing: 28,
      runSpacing: 18,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ring,
        ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: _names(rest, l),
          ),
        ),
      ],
    );
  }

  Widget _names(WePart part, RawWidgetsLocalizations l) {
    final c = part.colors;
    final text = part.type.secondary;
    final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, s) in slices.indexed)
          Row(
            children: [
              WeSwatch(weSeriesColor(c, i, slices.length)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.label,
                  style: part.text(text, part.ink(c.inkMuted)),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                l.formatPercent(total == 0 ? 0 : math.max(0, s.value) / total),
                style: part.text(
                  text.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  part.ink(c.ink),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _ring(WePart part, RawPieChartDetails d, RawWidgetsLocalizations l) {
    final c = part.colors;
    final h = highlighted;
    final shown =
        d.active ?? (h != null && h >= 0 && h < d.slices.length ? h : null);
    return WeFocusFrame(
      part: part,
      radius: size / 2,
      gap: 2,
      child: Stack(
        children: [
          CustomPaint(
            size: d.size,
            painter: _RingPainter(
              details: d,
              shades: [
                for (var i = 0; i < d.slices.length; i++)
                  weSeriesColor(c, i, d.slices.length).withValues(
                    alpha: shown == null || i == shown ? 1 : weOffShare,
                  ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox.square(
                  // The square that fits in the hole.
                  dimension: d.holeRadius * 1.36,
                  child: Center(child: _middle(part, d, l)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _middle(WePart part, RawPieChartDetails d, RawWidgetsLocalizations l) {
    final c = part.colors;
    final text = part.type;
    final at = d.active;
    if (at == null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: DefaultTextStyle(
          style: part.text(text.title, part.ink(c.ink)),
          textAlign: TextAlign.center,
          child: center ?? const SizedBox.shrink(),
        ),
      );
    }
    final slice = slices[at];
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valueFormat?.format(slice.value, l) ??
                  l.formatFigure(slice.value),
              style: part.text(
                text.title.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                part.ink(c.ink),
              ),
            ),
            Text(
              slice.label,
              style: part.text(text.secondary, part.ink(c.inkMuted)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('slices', slices.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(IntProperty('highlighted', highlighted, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A slice of the ring with a gap at both ends.
Path _slice(RawPieChartDetails d, RawPieSliceDetails s) {
  final outer = d.radius, inner = d.holeRadius;
  final sweep = s.sweepAngle.abs();
  if (sweep <= 0 || outer <= inner) return Path();
  final whole = Rect.fromCircle(center: d.centre, radius: outer);
  final hole = Rect.fromCircle(center: d.centre, radius: inner);
  if (sweep > 2 * math.pi - 0.001) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(whole)
      ..addOval(hole);
  }
  final middle = (outer + inner) / 2;
  final trim = math.min(1 / middle, sweep * 0.2);
  final from = math.min(s.startAngle, s.startAngle + s.sweepAngle) + trim;
  final wide = sweep - 2 * trim;
  final corner = [
    2.0,
    (outer - inner) / 2,
    inner * math.sin(math.min(wide, 2) / 2) * 0.8,
  ].reduce(math.min);
  final turnOut = math.asin(corner / (outer - corner));
  final turnIn = math.asin(corner / (inner + corner));
  final sideOut = (outer - corner) * math.cos(turnOut);
  final sideIn = (inner + corner) * math.cos(turnIn);
  final to = from + wide;
  Offset at(double angle, double radius) =>
      d.centre + Offset(math.cos(angle), math.sin(angle)) * radius;
  final round = Radius.circular(corner);
  Offset start(double r) => at(from, r);
  Offset end(double r) => at(to, r);
  return Path()
    ..moveTo(start(sideIn).dx, start(sideIn).dy)
    ..lineTo(start(sideOut).dx, start(sideOut).dy)
    ..arcToPoint(at(from + turnOut, outer), radius: round)
    ..arcTo(whole, from + turnOut, wide - 2 * turnOut, false)
    ..arcToPoint(end(sideOut), radius: round)
    ..lineTo(end(sideIn).dx, end(sideIn).dy)
    ..arcToPoint(at(to - turnIn, inner), radius: round)
    ..arcTo(hole, to - turnIn, -(wide - 2 * turnIn), false)
    ..arcToPoint(start(sideIn), radius: round)
    ..close();
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.details, required this.shades});

  final RawPieChartDetails details;
  final List<Color> shades;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, s) in details.slices.indexed) {
      canvas.drawPath(_slice(details, s), Paint()..color = shades[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.details != details || !listEquals(old.shades, shades);
}
