import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/ink.dart';
import '../material/metal.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_marks.dart';
import 'common.dart';

/// A slice of a [StreamlineDonutChart]: its label and its value.
///
/// {@category Charts}
typedef StreamlinePieSlice = RawPieSlice;

/// A donut chart, for the shares of a whole. Each slice has its own colour and
/// pattern, and a list beside the chart gives its label and value, or below it
/// where there isn't enough width. Picking a slice lights it up and shows its
/// share in the middle, in place of [center].
///
/// ```dart
/// StreamlineDonutChart(
///   semanticLabel: 'Cost of the trip',
///   slices: const [
///     StreamlinePieSlice(label: 'Fare', value: 148),
///     StreamlinePieSlice(label: 'Sleeper', value: 62),
///     StreamlinePieSlice(label: 'Meals', value: 45),
///   ],
///   formatValue: (v) => '€${v.round()}',
///   center: const Text('€255'),
/// )
/// ```
///
/// {@category Charts}
class StreamlineDonutChart extends StatelessWidget {
  /// A donut chart of [slices].
  const StreamlineDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.center,
    this.size = 200,
    this.formatValue,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.style,
  });

  /// The slices, the first from twelve o'clock.
  final List<StreamlinePieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What stands in the middle while no slice is picked, as a total.
  final Widget? center;

  /// The width and height of the chart.
  final double size;

  /// Writes a value.
  final String Function(double value)? formatValue;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the index of the picked slice, or with null when none is
  /// picked any more.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Its style, over [StreamlineThemeData.donutChartStyle]. Uses
  /// `foregroundColor`, `textStyle` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).donutChartStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineDonutChart);
    final l = RawWidgetsLocalizations.of(context);
    String written(double value) =>
        formatValue?.call(value) ?? l.formatFigure(value);
    final slot = (size * 0.15).clamp(14.0, 40.0);
    final bezel = math.min(4.2, size * 0.03);
    final margin =
        (seated ? bezel : m.rim(bezel)) + math.max(5.0, size * 0.045);
    final radius = size / 2 - margin;
    final dial = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        padding: EdgeInsets.all(margin),
        holeRadius: 1 - slot / radius,
        formatValue: formatValue,
        onActiveSliceChanged: onActiveSliceChanged,
        builder: (context, d) {
          final a = d.active;
          return Stack(
            children: [
              Positioned.fill(
                child: MetalPart(
                  states: d.states,
                  paint: (c, s, v) =>
                      chartDial(c, m, Offset.zero & s, bezel, v, seated),
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: StreamlinePaint(painter: _Ring(m, d)),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: _Middle(
                    radius: d.holeRadius,
                    child: a == null
                        ? center
                        : _Reading(
                            label: slices[a].label,
                            value: written(slices[a].value),
                            share: l.formatPercent(d.slices[a].share),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    return Wrap(
      spacing: 26,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        dial,
        if (slices.isNotEmpty)
          _Key([for (final s in slices) (s.label, written(s.value))]),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('slices', slices.length))
      ..add(DoubleProperty('size', size, defaultValue: 200.0));
  }
}

/// The ring with the slices, the picked one lit.
class _Ring extends CustomPainter {
  _Ring(this.m, this.d);

  final Metal m;
  final RawPieChartDetails d;

  @override
  void paint(Canvas c, Size s) {
    final slot = d.radius - d.holeRadius;
    final middle = d.radius - slot / 2;
    final ring = Rect.fromCircle(center: d.centre, radius: middle);
    arcSlot(c, m, ring, slot);
    final shown = d.slices.where((s) => s.share > 0).length;
    // The slot's floor shows between two lengths of glass.
    final gap = shown > 1 ? 3 / middle : 0.0;
    void glass(int i, {bool lit = false}) {
      final slice = d.slices[i];
      if (slice.share <= 0) return;
      final turn = slice.sweepAngle.sign;
      // The least share still leaves a sliver of glass.
      final length = math.max(slice.sweepAngle.abs() - gap, 1.5 / middle);
      glassArc(
        c,
        m,
        ring,
        slot - 3.6,
        seriesGlass(m, i),
        start: slice.midAngle - turn * length / 2,
        sweep: turn * length,
        series: i,
        lit: lit ? 1 : 0,
        glow: lit ? 0.8 : 0,
      );
    }

    for (var i = 0; i < d.slices.length; i++) {
      if (i != d.active) glass(i);
    }
    // Its light falls over the glass either side.
    if (d.active case final a?) glass(a, lit: true);
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Ring old) => old.m != m || old.d != d;
}

/// The text in the middle, smaller where it is too long for the ring.
class _Middle extends StatelessWidget {
  const _Middle({required this.radius, required this.child});

  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return SizedBox(
      width: radius * 1.6,
      height: radius * 1.1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.max(
              radius * 1.6,
              MediaQuery.textScalerOf(context).scale(14) * 7,
            ),
          ),
          child: DefaultTextStyle.merge(
            style: m.theme.textTheme.title.copyWith(
              color: m.colors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            textAlign: TextAlign.center,
            child: switch (child) {
              null => const SizedBox.shrink(),
              final _Reading reading => reading,
              final own => AppContent.orWords(own),
            },
          ),
        ),
      ),
    );
  }
}

/// The picked slice's label, value and share.
class _Reading extends StatelessWidget {
  const _Reading({
    required this.label,
    required this.value,
    required this.share,
  });

  final String label;
  final String value;
  final String share;

  // "22 %" and "22%" are one figure.
  static String _bare(String figure) => figure.replaceAll(RegExp(r'\s'), '');

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final small = m.theme.textTheme.small.copyWith(color: m.colors.inkSoft);
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: small,
          ),
          Text(value),
          // A value that is a share already says it once.
          if (_bare(share) != _bare(value)) Text(share, style: small),
        ],
      ),
    );
  }
}

/// The list of the labels and values.
class _Key extends StatelessWidget {
  const _Key(this.entries);

  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final small = m.theme.textTheme.small;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 150),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final (i, (label, value)) in entries.indexed)
                Row(
                  children: [
                    SeriesSample(ChartMark.bar, i),
                    const Gap(9),
                    Expanded(child: Text(label, style: small)),
                    const Gap(18),
                    Text(
                      value,
                      style: small.copyWith(
                        color: m.colors.ink,
                        fontWeight: FontWeight.w500,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
