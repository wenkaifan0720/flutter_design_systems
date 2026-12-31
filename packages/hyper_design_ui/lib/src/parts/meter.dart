import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'gauge.dart';
import 'slider.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is, such as a disk or a battery. For work that is going
/// on, use a progress bar. With [low], [high] and [optimum], the colour says
/// whether the value is good.
///
/// ```dart
/// HyperMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class HyperMeter extends StatelessWidget {
  /// A meter with [value] between [min] and [max].
  const HyperMeter({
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
  /// HyperMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const HyperMeter.parts(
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

  /// The shares, in their order; null for one value ([HyperMeter.parts]).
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

  /// Its style, over [HyperThemeData.meterStyle]: the bar
  /// ([HyperStyle.backgroundColor]), the text, and the height of the bar as the
  /// smallest size.
  final HyperStyle? style;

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
      final layers = [style, HyperTheme.of(context).meterStyle];
      final own = HyperPart(context, layers, const {});
      final part = d.zone == RawMeterZone.optimum
          ? own
          : HyperPart(context, [
              HyperStyle(
                backgroundColor: WidgetStatePropertyAll(
                  hyperZoneInk(own, d.zone),
                ),
              ),
              ...layers,
            ], const {});
      final height = own.look.minimumSize?.height ?? 6;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: own.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: HyperSprung(
          value: d.fraction,
          motion: HyperMotion.fold,
          builder: (context, fraction, _) => HyperValueTrack(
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The colours of the parts, in order.
const _colours = [
  Color(0xFFFFC21F),
  Color(0xFFFF8A1F),
  Color(0xFFFA4B44),
  Color(0xFFC63FE4),
  Color(0xFF2F86F0),
  Color(0xFF2CCB84),
  Color(0xFF14BFC4),
  Color(0xFF8187A2),
];

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final HyperMeter meter;

  static const double _height = 18;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      meter.style,
      HyperTheme.of(context).meterStyle,
    ], const {});
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: HyperMotion.fold,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: SizedBox(
                height: part.look.minimumSize?.height ?? _height,
                child: _bar(part, details),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 8),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _colour(RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? _colours[i % _colours.length];

  // The parts lie against each other, and the bar's ends are round.
  Widget _bar(HyperPart part, RawPartsMeterDetails details) {
    final active = details.active;
    return ClipRRect(
      borderRadius: BorderRadius.circular(part.feel.corners == 0 ? 0 : 100),
      child: ColoredBox(
        color: part.ground.trackColor(part.colors),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final cells = <Widget>[];
            var from = 0.0;
            for (final (i, piece) in details.parts.indexed) {
              if (piece.share <= 0) continue;
              // The least still shows its colour.
              final end = math.min(
                width,
                math.max(from + 3, (piece.start + piece.share) * width),
              );
              cells.add(
                PositionedDirectional(
                  key: ValueKey(i),
                  start: from,
                  width: math.max(0, end - from),
                  top: 0,
                  bottom: 0,
                  child: HyperSprung(
                    value: active == null || active == i ? 1 : 0.28,
                    motion: HyperMotion.colour,
                    effects: true,
                    builder: (context, share, _) => ColoredBox(
                      color: _colour(
                        details,
                        i,
                      ).withValues(alpha: share.clamp(0, 1)),
                    ),
                  ),
                ),
              );
              from = end;
            }
            return Stack(children: cells);
          },
        ),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    HyperPart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final all = [...details.parts, ?details.free];
    Widget item(int i) {
      final picked = details.active == i;
      final focused = picked && details.states.contains(WidgetState.focused);
      return RawPartsMeterItem(
        index: i,
        child: HyperSurface(
          feel: part.feel,
          face: HyperFace(
            fill: c.wash.withValues(alpha: picked ? 0.06 : 0),
            radius: 12 * part.feel.corners!,
            smooth: HyperFace.soft,
            line: focused ? 1 : 0,
            lineGap: -2,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(18),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < details.parts.length
                              ? _colour(details, i)
                              : c.off,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        all[i].label,
                        style: part.text(type.secondary, part.ink(c.inkMuted)),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        all[i].valueText,
                        style: type.bodyStrong.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // They reach past the bar at both sides, so that the first dot stands
        // where the bar begins.
        const past = 10.0;
        final wide = box.maxWidth + 2 * past;
        final least = MediaQuery.textScalerOf(context).scale(132);
        final across = _columns(all.length, wide ~/ math.max(1, least));
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            runSpacing: 2,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: wide / across, child: item(i)),
            ],
          ),
        );
      },
    );
  }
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
