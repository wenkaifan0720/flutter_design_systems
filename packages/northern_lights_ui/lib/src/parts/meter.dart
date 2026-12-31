import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lights.dart';
import '../light/surface.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'gauge.dart';
import 'slider.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is, such as a disk or a battery. For work that is going
/// on, use a progress bar.
///
/// With [low], [high] and [optimum], the colour says whether the value is good.
///
/// ```dart
/// AuroraMeter(
///   value: 46,
///   max: 64,
///   high: 56,
///   semanticLabel: 'Storage',
///   semanticValue: '46 of 64 GB',
/// )
/// ```
///
/// {@category Feedback}
class AuroraMeter extends StatelessWidget {
  /// A meter with [value] between [min] and [max].
  const AuroraMeter({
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
  /// AuroraMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const AuroraMeter.parts(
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

  /// The shares, in their order; null for one value ([AuroraMeter.parts]).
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

  /// Its style, over [AuroraThemeData.meterStyle]: the light, the bar
  /// ([AuroraStyle.backgroundColor]), and the height of the bar as the smallest
  /// size.
  final AuroraStyle? style;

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
      final layers = [style, AuroraTheme.of(context).meterStyle];
      final own = AuroraPart(context, layers, const {});
      // A colour that says something stands alone, without the light.
      final part = d.zone == RawMeterZone.optimum
          ? own
          : AuroraPart(context, [
              AuroraEffects.plain.asStyle().copyWith(
                backgroundColor: WidgetStatePropertyAll(
                  auroraZoneInk(own, d.zone),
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
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: d.fraction),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, fraction, _) => AuroraValueTrack(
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final AuroraMeter meter;

  // The bar's height, the rim round the parts in it, and the space between two.
  static const double _height = 20, _rim = 3, _gap = 2;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      meter.style,
      AuroraTheme.of(context).meterStyle,
    ], const {});
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      ),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the bar itself.
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: part.look.minimumSize?.height ?? _height,
                child: _bar(part, details),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: 6),
            _legend(context, part, details),
          ],
        ],
      ),
    );
  }

  Color _colour(AuroraPart part, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ??
      auroraSeriesShade(part.colors, i, details.parts.length);

  Widget _bar(AuroraPart part, RawPartsMeterDetails details) {
    final c = part.colors;
    return AuroraSurface(
      effects: part.effects,
      face: AuroraFace(fill: c.tray, hairline: 0.07, radius: 9, reach: 0),
      child: LayoutBuilder(
        builder: (context, box) {
          final height = box.maxHeight - 2 * _rim;
          final width = box.maxWidth - 2 * _rim;
          final cells = <Widget>[];
          var from = 0.0;
          for (final (i, piece) in details.parts.indexed) {
            if (piece.share <= 0) continue;
            // The least still shows its grey.
            final end = math.min(
              width,
              math.max(
                from + height * 0.6,
                (piece.start + piece.share) * width,
              ),
            );
            final last = end >= width - 1;
            final picked = details.active == i;
            final own = piece.color;
            cells.add(
              PositionedDirectional(
                key: ValueKey(i),
                start: _rim + from,
                width: math.max(0, (last ? width : end - _gap) - from),
                top: _rim,
                bottom: _rim,
                child: AuroraSurface(
                  effects: part.effects,
                  face: AuroraFace(
                    fill: !picked
                        ? _colour(part, details, i)
                        : part.isPlain
                        ? c.ink
                        : c.lit,
                    hairline: picked && !part.isPlain ? 0.16 : 0,
                    radius: 6,
                    reach: 0,
                    lights: own == null ? null : AuroraLights.from([own]),
                    flare: picked && !part.isPlain
                        ? const AuroraFlare(width: 1, height: 32)
                        : null,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            );
            from = end;
          }
          return Stack(children: cells);
        },
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    AuroraPart part,
    RawPartsMeterDetails details,
  ) {
    final c = part.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = part.text(part.theme.textTheme.body, part.ink(c.ink));
    final all = [...details.parts, ?details.free];
    Widget row(int i) {
      final picked = details.active == i;
      final focused = picked && details.states.contains(WidgetState.focused);
      return RawPartsMeterItem(
        index: i,
        child: AuroraSurface(
          effects: part.effects,
          face: AuroraFace(
            fill: part.raisedOver,
            hairline: 0.05,
            radius: 10,
            reach: 0,
            opacity: picked ? 1 : 0,
            line: focused ? 1 : 0,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                34,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                children: [
                  // What is free is the empty track, as on the bar.
                  if (i < details.parts.length)
                    AuroraSwatch(_colour(part, details, i))
                  else
                    SizedBox.square(
                      dimension: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.tray,
                          border: Border.all(
                            color: c.ink.withValues(alpha: 0.3),
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  const SizedBox(width: 10),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(all[i].label, style: words),
                        Text(
                          all[i].valueText,
                          style: words.copyWith(
                            color: c.inkMuted,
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
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // The rows reach past the bar at both sides, so that their marks and
        // values stand in line with the parts in it.
        const gap = 4.0, past = 10.0 - _rim;
        final wide = box.maxWidth + 2 * past;
        final two = wide >= scaler.scale(204) * 2 + gap;
        final across = two ? (wide - gap) / 2 : wide;
        return OverflowBox(
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: gap,
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: across, child: row(i)),
            ],
          ),
        );
      },
    );
  }
}
