import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is, such as a disk, or how much of it each of several
/// things takes.
///
/// ```dart
/// const MacOs9Meter(value: 31, max: 40, label: 'Hours', valueLabel: '31 of 40')
/// ```
///
/// {@category Status}
class MacOs9Meter extends StatelessWidget {
  /// Creates a bar from [min] to [max].
  const MacOs9Meter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.valueLabel,
    this.semanticLabel,
    this.style,
  }) : assert(min < max, 'min is not under max'),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// Creates a bar of several [parts].
  const MacOs9Meter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.label,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       valueLabel = null;

  /// The parts of the bar, or null if it has a single [value].
  final List<RawMeterPart>? parts;

  /// What a whole bar of [parts] stands for. Without it, they fill it.
  final double? total;

  /// The name of what is left of [total].
  final String? freeLabel;

  /// Writes the value of a segment.
  final String Function(double value)? formatValue;

  /// Whether the names of [parts] stand below.
  final bool legend;

  /// Called with the index of the segment under the pointer, or null.
  final ValueChanged<int?>? onActivePartChanged;

  /// How full it is.
  final double value;

  /// The start of the bar.
  final double min;

  /// The end of the bar.
  final double max;

  /// Below it the value is low.
  final double? low;

  /// Above it the value is high.
  final double? high;

  /// The best value. Far from it the bar is yellow or red.
  final double? optimum;

  /// What is measured, above the bar.
  final String? label;

  /// The value in words. Without it, it is a percentage.
  final String? valueLabel;

  /// What a screen reader calls it, if there is no [label].
  final String? semanticLabel;

  /// How it differs from the theme's [MacOs9ThemeData.meterStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _one(context) : _parts(context);

  Widget _one(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.meterStyle], const {});
    final share = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final words =
        valueLabel ?? RawWidgetsLocalizations.of(context).formatPercent(share);
    final name = label;
    return RawMeter(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      semanticLabel: name ?? semanticLabel,
      semanticValue: words,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: grid.size(4),
        children: [
          if (name != null)
            RawWrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: grid.size(8),
              children: [
                Text(name, style: theme.textTheme.body.copyWith(color: c.text)),
                Text(
                  words,
                  style: theme.textTheme.caption.copyWith(
                    color: c.secondaryText,
                  ),
                ),
              ],
            ),
          _bar(context, look, [
            (
              details.fraction,
              look.foregroundColor ??
                  switch (details.zone) {
                    RawMeterZone.optimum => c.accent.base,
                    RawMeterZone.suboptimal =>
                      c.isDark
                          ? const Color(0xFFCC9933)
                          : const Color(0xFFFFCC33),
                    RawMeterZone.critical => const Color(0xFFCC3333),
                  },
              null,
            ),
          ]),
        ],
      ),
    );
  }

  // The shares of the bar from its start, each with its colour or its series.
  Widget _bar(
    BuildContext context,
    MacOs9StyleOf look,
    List<(double, Color?, int?)> parts, {
    int? active,
  }) {
    final c = MacOs9Theme.of(context).colors, s = c.shades;
    return MacOs9Paint(
      minSize: (0, MacOs9Theme.isTouched(context) ? 16 : 12),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height, room = w - 4;
        canvas
          ..rect(1, 1, w - 1, h - 1, s[15])
          ..rect(0, 0, w - 1, h - 1, s[c.isDark ? 2 : 10])
          ..rect(1, 1, w - 2, h - 2, s[0])
          ..rect(2, 2, room, h - 4, look.backgroundColor ?? s[13]);
        var from = 0, sum = 0.0;
        for (final (i, (share, color, index)) in parts.indexed) {
          sum += share;
          final to = math.min(room, (room * sum).round());
          if (to <= from) continue;
          final tint = color ?? macOs9SeriesColor(c, index ?? i);
          for (var y = 2; y < h - 2; y++) {
            if (color == null && macOs9IsHatched(index ?? i)) {
              macOs9SeriesRow(canvas, c, index ?? i, 2 + from, y, to - from);
            } else {
              canvas.rect(2 + from, y, to - from, 1, tint);
            }
          }
          canvas
            ..rect(2 + from, 2, to - from, 1, Color.lerp(tint, s[15], .5)!)
            ..rect(2 + from, h - 3, to - from, 1, Color.lerp(tint, s[0], .3)!);
          if (to < room) canvas.rect(2 + to - 1, 2, 1, h - 4, s[0]);
          if (active != null && active != i) {
            for (var y = 2; y < h - 2; y += 2) {
              canvas.rect(2 + from, y, to - from - 1, 1, s[13]);
            }
          }
          from = to;
        }
      },
      child: const SizedBox(width: double.infinity),
    );
  }

  Widget _parts(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.meterStyle], const {});
    final name = label;
    return RawPartsMeter(
      parts: parts!,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: name ?? semanticLabel ?? '',
      motion: RawMotion.none,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: grid.size(4),
        children: [
          if (name != null)
            ExcludeSemantics(
              child: Text(
                name,
                style: theme.textTheme.body.copyWith(color: c.text),
              ),
            ),
          RawPartsMeterBar(
            child: _bar(context, look, [
              for (final (i, part) in details.parts.indexed)
                (part.share, part.color, i),
            ], active: details.active),
          ),
          if (legend) _legend(context, details),
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final words = theme.textTheme.caption.copyWith(color: c.text);
    final all = [...details.parts, ?details.free];
    final least = macOs9RowHeight(context, 17);
    return LayoutBuilder(
      builder: (context, room) {
        final two = room.maxWidth >= grid.size(360);
        return Wrap(
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(
                width: two
                    ? grid.size(grid.round(room.maxWidth) ~/ 2)
                    : room.maxWidth,
                child: RawPartsMeterItem(
                  index: i,
                  child: MacOs9Paint(
                    minSize: (0, least),
                    painter: (canvas) {
                      if (details.active != i) return;
                      canvas.rect(
                        0,
                        0,
                        canvas.width,
                        canvas.height,
                        c.selection,
                      );
                      if (details.states.contains(WidgetState.focused)) {
                        canvas
                          ..outline(0, 0, canvas.width, canvas.height, c.focus)
                          ..outline(
                            1,
                            1,
                            canvas.width - 2,
                            canvas.height - 2,
                            c.focus,
                          );
                      }
                    },
                    child: macOs9Padding(
                      context,
                      Row(
                        spacing: grid.size(6),
                        children: [
                          MacOs9Swatch(
                            i,
                            color: i < details.parts.length
                                ? part.color
                                : c.shades[13],
                          ),
                          Expanded(
                            child: RawBesideOrUnder(
                              spacing: grid.size(6),
                              end: Text(
                                part.valueText,
                                style: words.copyWith(color: c.secondaryText),
                              ),
                              child: Text(part.label, style: words),
                            ),
                          ),
                        ],
                      ),
                      start: 4,
                      top: 2,
                      end: two && i.isEven ? 16 : 4,
                      bottom: 2,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'parts',
          parts?.map((part) => part.label),
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
