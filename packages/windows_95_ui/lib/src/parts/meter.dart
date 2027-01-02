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
import 'tone.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// How full something is, such as a disk, or how much of it each of several
/// things takes.
///
/// ```dart
/// const Win95Meter(value: 31, max: 40, label: 'Hours', valueLabel: '31 of 40')
/// ```
///
/// {@category Status}
class Win95Meter extends StatelessWidget {
  /// Creates a bar from [min] to [max].
  const Win95Meter({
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
  const Win95Meter.parts(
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

  /// Writes the value of an item.
  final String Function(double value)? formatValue;

  /// Whether the names of [parts] stand below.
  final bool legend;

  /// Called with the index of the item under the pointer, or null.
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

  /// How it differs from the theme's [Win95ThemeData.meterStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _one(context) : _parts(context);

  Widget _one(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.meterStyle], const {});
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
                win95Label(
                  context,
                  Text(name),
                  style: theme.textTheme.body,
                  color: c.text,
                  maxLines: null,
                ),
                win95Label(
                  context,
                  Text(words),
                  style: theme.textTheme.caption,
                  color: c.secondaryText,
                ),
              ],
            ),
          _bar(context, look, [
            (
              details.fraction,
              look.foregroundColor ?? win95ZoneColor(c, details.zone),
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
    Win95StyleOf look,
    List<(double, Color?, int?)> parts, {
    int? active,
  }) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      minSize: (0, Win95Theme.isTouched(context) ? 16 : 12),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height, room = w - 4;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.field)
          ..edge(Win95Edge.field, c);
        var from = 0, sum = 0.0;
        for (final (i, (share, color, index)) in parts.indexed) {
          sum += share;
          final to = math.min(room, (room * sum).round());
          if (to <= from) continue;
          final tint = color ?? win95SeriesColor(c, index ?? i);
          for (var y = 2; y < h - 2; y++) {
            if (color == null && win95IsHatched(index ?? i)) {
              win95SeriesRow(canvas, c, index ?? i, 2 + from, y, to - from);
            } else {
              canvas.rect(2 + from, y, to - from, 1, tint);
            }
          }
          // A line of the ground between two parts.
          if (to < room) canvas.rect(2 + to - 1, 2, 1, h - 4, c.field);
          if (active != null && active != i) {
            for (var y = 2; y < h - 2; y += 2) {
              canvas.rect(2 + from, y, to - from - 1, 1, c.field);
            }
          }
          from = to;
        }
      },
      child: const SizedBox(width: double.infinity),
    );
  }

  Widget _parts(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.meterStyle], const {});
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
              child: win95Label(
                context,
                Text(name),
                style: theme.textTheme.body,
                color: c.text,
                maxLines: null,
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
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final words = theme.textTheme.caption;
    final all = [...details.parts, ?details.free];
    final least = math.max(17, win95LineOf(context, words) + 2);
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
                  child: Win95Paint(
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
                        canvas.dots(
                          0,
                          0,
                          canvas.width,
                          canvas.height,
                          c.darkShadow,
                          c.focusOnSelection,
                        );
                      }
                    },
                    child: win95Padding(
                      context,
                      Row(
                        spacing: grid.size(6),
                        children: [
                          Win95Swatch(
                            i,
                            color: i < details.parts.length
                                ? part.color
                                : c.field,
                          ),
                          Expanded(
                            child: win95Label(
                              context,
                              Text(part.label),
                              style: words,
                              color: details.active == i
                                  ? c.onSelection
                                  : c.text,
                              maxLines: null,
                            ),
                          ),
                          win95Label(
                            context,
                            Text(part.valueText),
                            style: words,
                            color: details.active == i
                                ? c.onSelection
                                : c.secondaryText,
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
