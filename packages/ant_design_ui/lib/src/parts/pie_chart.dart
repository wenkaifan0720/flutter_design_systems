import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// A slice of an [AntPieChart], with a name and a value.
///
/// {@category Charts}
typedef AntPieSlice = RawPieSlice;

/// A chart that shows the shares of a whole as slices, or as a ring with an
/// [innerRadius].
///
/// ```dart
/// AntPieChart(
///   semanticLabel: 'Spending',
///   valueFormat: const AntChartValueFormat(prefix: r'\$'),
///   slices: const [
///     AntPieSlice(label: 'Rent', value: 1200),
///     AntPieSlice(label: 'Food', value: 430),
///     AntPieSlice(label: 'Travel', value: 210),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntPieChart extends StatelessWidget {
  /// A chart with [slices].
  const AntPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 180,
    this.innerRadius = 0,
    this.center,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = AntChartInteraction.tapAndDrag,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices, in order. Start with the largest unless another order says
  /// more.
  final List<AntPieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width and the height.
  final double size;

  /// The radius of the hole in the middle, as a fraction of the whole radius
  /// from 0 to 1.
  final double innerRadius;

  /// What is in the hole, such as the total.
  final Widget? center;

  /// Whether the names of the slices are listed above it.
  final bool legend;

  /// How a value is written; as a plain number when null.
  final AntChartValueFormat? valueFormat;

  /// The index of the slice that stands out while none is picked.
  final int? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a slice. In a card that can be pressed, use
  /// [AntChartInteraction.dragOnly].
  final AntChartInteraction interaction;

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

  /// Its style, over [AntThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the first slice,
  /// `foregroundColor`, `textStyle`, and `borderRadius`, for the focus ring.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).chartStyle];
    final rest = AntPart(context, layers, const {});
    final l = RawWidgetsLocalizations.of(context);
    final pie = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        holeRadius: innerRadius,
        valueFormat: valueFormat,
        interaction: interaction,
        onActiveSliceChanged: onActiveSliceChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, d) => _pie(AntPart(context, layers, d.states), d, l),
      ),
    );
    if (!legend) return pie;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        AntChartLegend(
          part: rest,
          entries: [
            for (final (i, s) in slices.indexed)
              (AntChartMark(antSeriesColor(rest, i)), s.label),
          ],
        ),
        pie,
      ],
    );
  }

  Widget _pie(AntPart part, RawPieChartDetails d, RawWidgetsLocalizations l) {
    final h = highlighted, picked = d.active;
    final held = picked == null && h != null && h >= 0 && h < d.slices.length
        ? h
        : null;
    final middle = center;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        part.surface(
          AntFace(
            fill: part.colors.container.withValues(alpha: 0),
            radius: double.infinity,
          ),
          child: AntDrawIn(
            builder: (context, drawn) => CustomPaint(
              size: d.size,
              painter: _SlicesPainter(
                details: d,
                drawn: drawn,
                shades: [
                  for (var i = 0; i < d.slices.length; i++)
                    antSeriesColor(part, i).withValues(
                      alpha: 0.95 * (held == null || i == held ? 1 : antFaded),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (middle != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox.square(
                  // The square that fits in the hole.
                  dimension: d.holeRadius * 1.36,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: DefaultTextStyle(
                        style: part.text(
                          part.type.heading4,
                          part.ink(part.colors.text),
                        ),
                        textAlign: TextAlign.center,
                        child: middle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (picked != null)
          AntReadout(
            part: part,
            anchor: Rect.fromCircle(
              center:
                  d.centre +
                  Offset.fromDirection(
                    d.slices[picked].midAngle,
                    (d.radius + d.holeRadius) / 2,
                  ),
              radius: 4,
            ),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: '',
            rows: [
              AntReadoutRow(
                mark: AntChartMark(antSeriesColor(part, picked), isDot: true),
                label: slices[picked].label,
                value:
                    valueFormat?.format(slices[picked].value, l) ??
                    l.formatFigure(slices[picked].value),
              ),
            ],
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length))
      ..add(DoubleProperty('innerRadius', innerRadius))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _SlicesPainter extends CustomPainter {
  const _SlicesPainter({
    required this.details,
    required this.shades,
    required this.drawn,
  });

  final RawPieChartDetails details;
  final List<Color> shades;
  // How much of it is drawn yet.
  final double drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final whole = Rect.fromCircle(center: d.centre, radius: d.radius);
    final hole = Rect.fromCircle(center: d.centre, radius: d.holeRadius);
    for (final (i, s) in d.slices.indexed) {
      final sweep = s.sweepAngle * drawn;
      if (sweep == 0) continue;
      final from = -math.pi / 2 + (s.startAngle + math.pi / 2) * drawn;
      final path = Path();
      if (sweep.abs() > 2 * math.pi - 0.001) {
        path
          ..fillType = PathFillType.evenOdd
          ..addOval(whole)
          ..addOval(hole);
      } else {
        path
          ..arcTo(whole, from, sweep, true)
          ..arcTo(hole, from + sweep, -sweep, false)
          ..close();
      }
      canvas.drawPath(path, Paint()..color = shades[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_SlicesPainter old) =>
      old.details != details ||
      !listEquals(old.shades, shades) ||
      old.drawn != drawn;
}
