import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';
import 'scroll_area.dart';

/// A slice of a donut chart: a name and a value.
///
/// {@category Charts}
typedef AuroraPieSlice = RawPieSlice;

/// How a whole is divided, as a ring. The name and the share of the chosen
/// slice are in the middle.
///
/// ```dart
/// AuroraDonutChart(
///   semanticLabel: 'Spending',
///   valueFormat: const AuroraChartValueFormat(prefix: r'\$'),
///   slices: const [
///     AuroraPieSlice(label: 'Rent', value: 1200),
///     AuroraPieSlice(label: 'Food', value: 430),
///     AuroraPieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AuroraDonutChart extends StatelessWidget {
  /// A ring of [slices].
  const AuroraDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = AuroraChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices. Put the largest first if they have no order of their own.
  final List<AuroraPieSlice> slices;

  /// The name for a screen reader, which reads a summary of the values after
  /// it.
  final String semanticLabel;

  /// The width of the ring.
  final double size;

  /// What is in the middle while no slice is chosen, such as the total.
  final Widget? center;

  /// Whether the names of the slices are shown, beside the ring or below it.
  final bool legend;

  /// How the values are written.
  final AuroraChartValueFormat? valueFormat;

  /// The slice that is lit while no other is chosen.
  final int? highlighted;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Which touches and clicks choose a slice. The mouse over it and the arrow
  /// keys always do.
  final AuroraChartInteraction interaction;

  /// Called with the index of the chosen slice, or null when none is chosen
  /// any more.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.chartStyle]: the light of the chosen
  /// slice and the text.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).chartStyle];
    final rest = AuroraPart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final band = math.max(16.0, size * 0.115);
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
            _ring(AuroraPart(context, layers, d.states), d, l),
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

  Widget _names(AuroraPart part, RawWidgetsLocalizations l) {
    final c = part.colors;
    final text = part.theme.textTheme.secondary;
    final total = slices.fold(0.0, (sum, s) => sum + math.max(0, s.value));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, s) in slices.indexed)
          Row(
            children: [
              AuroraSwatch(auroraSeriesShade(c, i, math.max(2, slices.length))),
              const SizedBox(width: 9),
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

  Widget _ring(
    AuroraPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final h = highlighted;
    final shown =
        d.active ?? (h != null && h >= 0 && h < d.slices.length ? h : null);
    final paths = [for (final s in d.slices) _slice(d, s)];
    final lit = shown == null ? null : paths[shown];
    final box = lit?.getBounds();
    return AuroraFocusFrame(
      part: part,
      radius: size / 2,
      child: Stack(
        children: [
          CustomPaint(
            size: d.size,
            painter: _RingPainter(
              details: d,
              shades: [
                for (var i = 0; i < d.slices.length; i++)
                  i == shown && part.isPlain
                      ? c.ink
                      : i == shown
                      ? c.bar
                      : auroraSeriesShade(c, i, math.max(2, d.slices.length)),
              ],
            ),
          ),
          if (lit != null && box != null && !box.isEmpty && !part.isPlain)
            AuroraLitPiece(
              key: ValueKey(shown),
              rect: box,
              part: part,
              clip: lit,
              face: AuroraFace(
                fill: part.look.backgroundColor ?? c.bar,
                hairline: 0,
                radius: 0,
                reach: 0,
                flare: AuroraFlare(
                  width: 1,
                  height: math.min(72, math.max(26, box.height * 0.8)),
                ),
              ),
            ),
          if (lit != null && !part.isPlain)
            CustomPaint(
              size: d.size,
              painter: _OutlinePainter(lit, c.ink.withValues(alpha: 0.34)),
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

  Widget _middle(
    AuroraPart part,
    RawPieChartDetails d,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final text = part.theme.textTheme;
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
                  l.formatDecimal(slice.value),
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// A slice of the ring with a gap at both ends and round corners.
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
  final trim = math.min(1.25 / middle, sweep * 0.2);
  final from = math.min(s.startAngle, s.startAngle + s.sweepAngle) + trim;
  final wide = sweep - 2 * trim;
  final corner = [
    4.5,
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

// A hairline round the lit slice, inside its edge.
class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.slice, this.color);

  final Path slice;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..clipPath(slice)
    ..drawPath(
      slice,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.slice != slice || old.color != color;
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
