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

/// A slice of a [SpectrumDonutChart], with a name and a value.
///
/// {@category Charts}
typedef SpectrumPieSlice = RawPieSlice;

/// A chart that shows the shares of a whole as a ring.
///
/// A pointer, a finger or the arrow keys show the name and value of a slice in
/// the middle.
///
/// ```dart
/// SpectrumDonutChart(
///   semanticLabel: 'Spending',
///   valueFormat: const SpectrumChartValueFormat(prefix: r'\$'),
///   slices: const [
///     SpectrumPieSlice(label: 'Rent', value: 1200),
///     SpectrumPieSlice(label: 'Food', value: 430),
///     SpectrumPieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SpectrumDonutChart extends StatelessWidget {
  /// A chart with [slices].
  const SpectrumDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = SpectrumChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices, in order. Start with the largest unless another order says
  /// more.
  final List<SpectrumPieSlice> slices;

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
  final SpectrumChartValueFormat? valueFormat;

  /// The index of the slice that stands out while none is picked.
  final int? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a slice. In a card that can be pressed, use
  /// [SpectrumChartInteraction.dragOnly].
  final SpectrumChartInteraction interaction;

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

  /// Its style, over [SpectrumThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the first slice,
  /// `foregroundColor`, `textStyle`, and `borderRadius`, for the focus ring.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).chartStyle];
    final rest = SpectrumPart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final (band, _, _, _) = _measure(size);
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
        builder: (context, d) =>
            _ring(SpectrumPart(context, layers, d.states), d, l),
      ),
    );
    if (!legend) return ring;
    return RawWrap(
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

  Widget _names(SpectrumPart part, RawWidgetsLocalizations l) {
    final c = part.colors;
    final text = spectrumChartLabels(part);
    final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, s) in slices.indexed)
          Row(
            children: [
              SpectrumSwatch(spectrumSeriesColor(part, i)),
              const SizedBox(width: 8),
              Expanded(child: Text(s.label, style: text)),
              const SizedBox(width: 16),
              Text(
                l.formatPercent(total == 0 ? 0 : math.max(0, s.value) / total),
                style: spectrumWeight(
                  text,
                  700,
                ).copyWith(color: part.ink(c.body)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _ring(
    SpectrumPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final h = highlighted;
    final shown =
        d.active ?? (h != null && h >= 0 && h < d.slices.length ? h : null);
    return SpectrumFocusFrame(
      part: part,
      radius: size / 2,
      child: Stack(
        children: [
          SpectrumDrawIn(
            duration: const Duration(milliseconds: 750),
            builder: (context, drawn) => CustomPaint(
              size: d.size,
              painter: _RingPainter(
                details: d,
                gap: _measure(size).$2,
                drawn: drawn,
                shades: [
                  for (var i = 0; i < d.slices.length; i++)
                    spectrumSeriesColor(part, i).withValues(
                      alpha: shown == null || i == shown ? 1 : spectrumFaded,
                    ),
                ],
              ),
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

  // The figure in the middle.
  TextStyle _figure(SpectrumPart part) => part.text(
    part.type.title.l.copyWith(
      fontSize: _measure(size).$3,
      height: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    part.ink(part.colors.body),
  );

  Widget _middle(
    SpectrumPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final at = d.active;
    if (at == null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: DefaultTextStyle(
          style: _figure(part),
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
              style: _figure(part),
            ),
            Text(
              slice.label,
              style: spectrumChartLabels(part)
                  .copyWith(fontSize: _measure(size).$4),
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The width of the ring, the gap between two slices, the size of the figure in
// the middle and that of the words under it, for a ring this wide.
(double, double, double, double) _measure(double size) => size < 120
    ? (16, 1, 18, 12)
    : size < 160
    ? (18, 2, 20, 14)
    : size < 200
    ? (20, 2, 22, 16)
    : size < 400
    ? (22, 2, 36, 20)
    : (24, 2, 50, 24);

// A slice of the ring, half of [gap] short at both ends.
Path _slice(RawPieChartDetails d, RawPieSliceDetails s, double gap) {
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
  final from = math.min(s.startAngle, s.startAngle + s.sweepAngle);
  // The gap is as wide inside as outside.
  double short(double radius) =>
      math.min(math.asin(math.min(1, gap / 2 / radius)), sweep * 0.2);
  final o = short(outer), i = short(inner);
  return Path()
    ..arcTo(whole, from + o, sweep - 2 * o, true)
    ..arcTo(hole, from + sweep - i, -(sweep - 2 * i), false)
    ..close();
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.details,
    required this.shades,
    required this.gap,
    required this.drawn,
  });

  final RawPieChartDetails details;
  final List<Color> shades;
  final double gap;
  // How much of the ring is drawn yet.
  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final slices = details.slices;
    if (drawn < 1 && slices.isNotEmpty) {
      final way = slices.first.sweepAngle < 0 ? -1 : 1;
      canvas.clipPath(
        Path()
          ..moveTo(details.centre.dx, details.centre.dy)
          ..arcTo(
            Rect.fromCircle(center: details.centre, radius: details.radius + 1),
            slices.first.startAngle,
            math.min(drawn, 0.999) * 2 * math.pi * way,
            false,
          )
          ..close(),
      );
    }
    for (final (i, s) in slices.indexed) {
      canvas.drawPath(_slice(details, s, gap), Paint()..color = shades[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.details != details ||
      !listEquals(old.shades, shades) ||
      old.gap != gap ||
      old.drawn != drawn;
}
