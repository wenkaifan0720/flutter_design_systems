import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart' show nothingSeriesShade;
import 'common.dart';
import 'gauge.dart';
import 'slider.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is, such as a disk or a battery. For work that is going
/// on, use a progress bar. With [low], [high] and [optimum], the colour says
/// whether the value is good.
///
/// ```dart
/// NothingMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class NothingMeter extends StatelessWidget {
  /// A meter with [value] between [min] and [max].
  const NothingMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max, 'min is not under max'),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter of several [parts] of a whole, such as what fills a disk, with a
  /// line for each below it.
  ///
  /// ```dart
  /// NothingMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const NothingMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The shares, in their order; null for one value ([NothingMeter.parts]).
  final List<RawMeterPart>? parts;

  /// The whole; null, or less than the sum of the [parts], takes that sum.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be
  /// chosen too; null leaves it empty.
  final String? freeLabel;

  /// Writes a value, such as "84.2 GB"; null writes only the number.
  final String Function(double value)? formatValue;

  /// Whether there is a line for each share, with its name and its value.
  final bool legend;

  /// Called with the index of the chosen share, or null for none. What is free
  /// has the number after the last one.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// The lowest value of the scale.
  final double min;

  /// The highest value of the scale.
  final double max;

  /// A value below this is low.
  final double? low;

  /// A value above this is high.
  final double? high;

  /// The best value. It decides whether low or high values are good.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; null reads it in percent.
  final String? semanticValue;

  /// Its style, over [NothingThemeData.meterStyle]: the bar
  /// ([NothingStyle.backgroundColor]), the text, and the height of the bar as
  /// the smallest size.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _one(context) : _PartsMeter(this);

  Widget _one(BuildContext context) => RawMeter(
    value: value,
    min: min,
    max: max,
    low: low,
    high: high,
    optimum: optimum,
    semanticLabel: semanticLabel,
    semanticValue: semanticValue,
    builder: (context, d) {
      final layers = [style, NothingTheme.of(context).meterStyle];
      final own = NothingPart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : NothingPart(context, [
              NothingStyle(
                backgroundColor: WidgetStatePropertyAll(
                  nothingZoneInk(own, d.zone),
                ),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 8;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: d.fraction),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: nothingEase,
          builder: (context, fraction, _) => NothingValueTrack(
            part: part,
            fraction: fraction,
            thickness: height,
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final NothingMeter meter;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      meter.style,
      NothingTheme.of(context).meterStyle,
    ], const {});
    final height =
        part.look.minimumSize?.height ?? (part.isCompact ? 32.0 : 40.0);
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 260),
        curve: nothingEase,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: SizedBox(
              height: height,
              child: _bar(context, part, details),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 10),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _shade(NothingPart part, RawPartsMeterDetails details, int i) =>
      details.active == i
      ? part.colors.accent
      : details.parts[i].color ??
            nothingSeriesShade(part.colors, i, details.parts.length);

  static Color _emptyOf(NothingPart part) =>
      part.colors.ink.withValues(alpha: part.colors.isDark ? 0.12 : 0.18);

  // The parts stand a little apart, as the used and the free part of a disk do,
  // and a dot marks where the whole ends.
  Widget _bar(
    BuildContext context,
    NothingPart part,
    RawPartsMeterDetails details,
  ) => LayoutBuilder(
    builder: (context, box) {
      const gap = 2.0;
      final width = box.maxWidth;
      final outer = Radius.circular(
        math.min(
          part.look.borderRadius?.resolve(part.direction).topLeft.x ??
              part.corners.group,
          box.maxHeight / 2,
        ),
      );
      final inner = Radius.circular(math.min(2, outer.x));
      BorderRadius corners({required bool first, required bool last}) =>
          BorderRadiusDirectional.horizontal(
            start: first ? outer : inner,
            end: last ? outer : inner,
          ).resolve(part.direction);
      final pieces = <Widget>[];
      var from = 0.0;
      for (final (i, piece) in details.parts.indexed) {
        if (piece.share <= 0) continue;
        // The least still shows its grey.
        final end = math.min(
          width,
          math.max(from + 3, (piece.start + piece.share) * width),
        );
        final last = end >= width - gap - 0.5;
        pieces.add(
          PositionedDirectional(
            key: ValueKey(i),
            start: from,
            width: math.max(0, (last ? width : end - gap) - from),
            top: 0,
            bottom: 0,
            child: NothingSurface(
              face: NothingFace(
                fill: _shade(part, details, i),
                corners: corners(first: from == 0, last: last),
              ),
            ),
          ),
        );
        from = end;
      }
      final free = width - from;
      return Stack(
        children: [
          ...pieces,
          if (free > gap)
            PositionedDirectional(
              start: from,
              end: 0,
              top: 0,
              bottom: 0,
              child: NothingSurface(
                face: NothingFace(
                  fill: details.active == details.parts.length
                      ? part.colors.accent
                      : _emptyOf(part),
                  corners: corners(first: from == 0, last: true),
                ),
                child: free < 16
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: _Dot(part.colors.ink),
                        ),
                      ),
              ),
            ),
        ],
      );
    },
  );

  Widget _legend(
    BuildContext context,
    NothingPart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final all = [...details.parts, ?details.free];
    Widget item(int i) {
      final picked = details.active == i;
      final focused = picked && details.states.contains(WidgetState.focused);
      return RawPartsMeterItem(
        index: i,
        child: NothingSurface(
          face: NothingFace(
            fill: c.ink.withValues(alpha: 0),
            radius: math.min(10, part.corners.group),
            focus: focused ? 1 : 0,
            focusGap: -1,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _past, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        all[i].label,
                        style: part.text(
                          part.type.reading.copyWith(height: 1.3),
                          part.ink(c.ink),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      all[i].valueText,
                      style: part.type.secondary.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                _Share(
                  share: i < details.parts.length ? all[i].share : 0,
                  color: i < details.parts.length
                      ? _shade(part, details, i)
                      : _emptyOf(part),
                  empty: _emptyOf(part),
                  dot: c.ink,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        const between = 20.0;
        final least = MediaQuery.textScalerOf(context).scale(190);
        final across = _columns(
          all.length,
          math.min(3, (box.maxWidth + between) ~/ (least + between)),
        );
        final width = (box.maxWidth - between * (across - 1)) / across;
        // They reach past the bar at both sides, so that the first name stands
        // where the bar begins.
        return OverflowBox(
          maxWidth: box.maxWidth + 2 * _past,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: between - 2 * _past,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: width + 2 * _past, child: item(i)),
            ],
          ),
        );
      },
    );
  }

  static const double _past = 6;
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 4,
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    ),
  );
}

// A part's share of the whole, as a thin line.
class _Share extends StatelessWidget {
  const _Share({
    required this.share,
    required this.color,
    required this.empty,
    required this.dot,
  });

  final double share;
  final Color color, empty, dot;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 4,
    child: LayoutBuilder(
      builder: (context, box) {
        final full = share <= 0 ? 0.0 : math.max(4.0, box.maxWidth * share);
        final from = full == 0 ? 0.0 : full + 4;
        return Stack(
          children: [
            if (full > 0)
              PositionedDirectional(
                start: 0,
                width: math.min(full, box.maxWidth),
                top: 0,
                bottom: 0,
                child: NothingSurface(
                  face: NothingFace(fill: color, radius: 2),
                ),
              ),
            if (from < box.maxWidth - 4)
              PositionedDirectional(
                start: from,
                end: 0,
                top: 0,
                bottom: 0,
                child: NothingSurface(
                  face: NothingFace(fill: empty, radius: 2),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _Dot(dot),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

// As many columns as there is room for, but fewer where that leaves less of the
// last row empty: six go in three and three, not in four and two.
int _columns(int count, int room) {
  var best = 1, empty = count;
  for (var n = 2; n <= math.min(count, room); n++) {
    final left = -count % n;
    if (left <= empty) (best, empty) = (n, left);
  }
  return best;
}
