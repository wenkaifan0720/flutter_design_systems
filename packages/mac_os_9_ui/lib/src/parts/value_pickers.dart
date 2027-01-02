import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'slider.dart';
import 'window_scope.dart';

/// The text for a value, such as "68 kg".
typedef MacOs9ValueFormat = String Function(
  double value,
  RawWidgetsLocalizations localizations,
);

/// One of the columns of a [MacOs9WheelPicker].
typedef MacOs9WheelColumn = RawPickerColumn;

/// Columns that the user turns until the right row stands in the middle.
///
/// ```dart
/// MacOs9WheelPicker(
///   columns: [
///     MacOs9WheelColumn(itemCount: 31, itemLabel: (i) => '${i + 1}'),
///   ],
///   selection: [day - 1],
///   onChanged: (next) => setState(() => day = next.first + 1),
/// )
/// ```
///
/// {@category Forms}
class MacOs9WheelPicker extends StatelessWidget {
  /// A wheel for each of [columns].
  const MacOs9WheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
    this.style,
  });

  /// What can be chosen.
  final List<MacOs9WheelColumn> columns;

  /// The index of the chosen row in each column.
  final List<int> selection;

  /// Called with the new [selection]. Null switches the wheels off.
  final ValueChanged<List<int>>? onChanged;

  /// What is chosen, for screen readers.
  final String? semanticLabel;

  /// How many rows are seen, an odd number.
  final int visibleItemCount;

  /// Whether the first wheel takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOs9ThemeData.valuePickerStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final enabled = onChanged != null;
    final look = MacOs9StyleOf(
      [style, theme.valuePickerStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final words = look.text(
      touched ? theme.textTheme.body : theme.textTheme.list,
    );
    final line = macOs9LineOf(context, words);
    final row = line + (touched ? 16 : 6);
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: grid.size(row),
      visibleItemCount: visibleItemCount,
      // A flat list, as the letters stand on whole pixels.
      diameterRatio: 1000,
      perspective: 0.000001,
      squeeze: 1,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      mouseCursor: SystemMouseCursors.basic,
      itemBuilder: (context, item) => macOs9Padding(
        context,
        macOs9Label(
          Text(item.label),
          style: words,
          color: !enabled || !item.enabled
              ? c.disabledText
              : look.foregroundColor ??
                    (item.selected ? c.fieldText : c.secondaryText),
          alignment: Alignment.center,
        ),
        start: 4,
        top: (row - line) ~/ 2,
        end: 4,
        bottom: row - line - (row - line) ~/ 2,
      ),
      columnBuilder: (context, details, wheel) {
        final states = macOs9Shown(context, details.states);
        return MacOs9Paint(
          painter: (canvas) {
            final w = canvas.width, h = canvas.height;
            final top = (h - row) ~/ 2;
            if (states.contains(WidgetState.focused)) {
              macOs9FocusLines(canvas, 0, 0, w, h, c.focus);
            }
            macOs9ListFrame(canvas, c);
            if (!enabled) return;
            canvas
              ..rect(2, top, w - 4, row, look.backgroundColor ?? c.selection)
              ..rect(2, top, w - 4, 1, c.shades[8])
              ..rect(2, top + row - 1, w - 4, 1, c.shades[8]);
          },
          child: Padding(padding: EdgeInsets.all(grid.size(2)), child: wheel),
        );
      },
      layoutBuilder: (context, wheels) => Row(
        spacing: grid.size(6),
        children: [for (final wheel in wheels) Expanded(child: wheel)],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('selection', selection))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A ruler that the user drags until the right value stands under the pointer.
///
/// ```dart
/// MacOs9RulerPicker(
///   value: weight,
///   min: 30,
///   max: 150,
///   semanticLabel: 'Weight',
///   format: (kg, words) => '${words.formatFigure(kg)} kg',
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
///
/// {@category Forms}
class MacOs9RulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const MacOs9RulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value under the pointer.
  final double value;

  /// Called with the new value. Null switches the ruler off.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// From one mark to the next.
  final double step;

  /// Every so many marks there is a long one with its figure.
  final int majorEvery;

  /// The text for a value; null for its figure.
  final MacOs9ValueFormat? format;

  /// What is chosen, for screen readers.
  final String? semanticLabel;

  /// Called when the user starts to drag.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user lets go.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node of the ruler.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOs9ThemeData.valuePickerStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final enabled = onChanged != null;
    final look = MacOs9StyleOf(
      [style, theme.valuePickerStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final ink = enabled ? c.fieldText : c.disabledText;
    final figures = theme.textTheme.caption;
    final line = macOs9LineOf(context, figures);
    const top = 15;
    final height = math.max(top + 14 + line + 2, touched ? 48 : 0);
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: grid.size(touched ? 9 : 7),
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      tickBuilder: (context, tick) => SizedBox(
        height: grid.size(height),
        child: Column(
          children: [
            MacOs9Paint(
              size: (1, top + 13),
              painter: (canvas) =>
                  canvas.rect(0, top, 1, tick.isMajor ? 11 : 6, ink),
            ),
            if (tick.isMajor)
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: macOs9Label(
                  Text(tick.label),
                  style: figures,
                  color: ink,
                ),
              ),
          ],
        ),
      ),
      builder: (context, details, scale) {
        final states = macOs9Shown(context, {
          ...details.states,
          if (!enabled) WidgetState.disabled,
        });
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            macOs9Label(
              Text(details.label),
              style: look.text(theme.textTheme.heading),
              color: enabled ? look.foregroundColor ?? c.text : c.disabledText,
            ),
            SizedBox(height: grid.size(6)),
            MacOs9Paint(
              painter: (canvas) {
                if (states.contains(WidgetState.focused)) {
                  macOs9FocusLines(
                    canvas,
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    c.focus,
                  );
                }
                macOs9ListFrame(canvas, c);
                if (look.backgroundColor case final color?) {
                  canvas.rect(2, 2, canvas.width - 4, canvas.height - 4, color);
                }
              },
              foregroundPainter: (canvas) => macOs9SliderThumb(
                canvas,
                c,
                (canvas.width - 15) ~/ 2,
                2,
                states.difference(const {WidgetState.focused}),
              ),
              child: Padding(
                padding: EdgeInsets.all(grid.size(2)),
                child: ClipRect(
                  child: SizedBox(height: grid.size(height), child: scale),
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
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

/// A knob that the user turns to a value.
///
/// ```dart
/// MacOs9DialPicker(
///   value: degrees,
///   min: 10,
///   max: 30,
///   step: .5,
///   semanticLabel: 'Thermostat',
///   format: (value, words) => '${words.formatFigure(value)}°',
///   onChanged: (next) => setState(() => degrees = next),
/// )
/// ```
///
/// {@category Forms}
class MacOs9DialPicker extends StatelessWidget {
  /// A knob at [value].
  const MacOs9DialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 168,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The value that the mark points at.
  final double value;

  /// Called with the new value. Null switches the knob off.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The smallest change.
  final double step;

  /// How many long marks there are.
  final int tickCount;

  /// How wide and high it is, in pixels of the design.
  final int size;

  /// The text for a value; null for its figure.
  final MacOs9ValueFormat? format;

  /// What is chosen, for screen readers.
  final String? semanticLabel;

  /// Called when the user starts to turn.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user lets go.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node of the knob.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOs9ThemeData.valuePickerStyle].
  final MacOs9Style? style;

  // From the edge to the knob: the marks and some air.
  static const int _edge = 20;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final text = theme.textTheme;
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      tickCount: tickCount,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, details) {
        final states = macOs9Shown(context, {
          ...details.states,
          if (!enabled) WidgetState.disabled,
        });
        final look = MacOs9StyleOf([style, theme.valuePickerStyle], states);
        return MacOs9Paint(
          size: (size, size),
          painter: (canvas) => _paint(canvas, c, look, states, details),
          child: Center(
            child: macOs9Label(
              Text(details.label),
              style: macOs9Fitting(context, details.label, [
                look.text(text.display),
                text.heading,
                text.body,
                text.list,
              ], size - 2 * _edge - 52),
              color: enabled ? look.foregroundColor ?? c.text : c.disabledText,
            ),
          ),
        );
      },
    );
  }

  void _paint(
    MacOs9Canvas canvas,
    MacOs9Colors c,
    MacOs9StyleOf look,
    Set<WidgetState> states,
    RawDialDetails details,
  ) {
    final s = c.shades;
    final off = states.contains(WidgetState.disabled);
    final held =
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.dragged);
    final wide = size - 2 * _edge, middle = (size - 1) / 2;
    (int, int) at(double angle, double far) => (
      (middle + math.cos(angle) * far).round(),
      (middle + math.sin(angle) * far).round(),
    );

    final parts = math.max(1, details.ticks.length - 1);
    final each = math.max(1, (40 / parts).round());
    final count = each * parts;
    for (var i = 0; i <= count; i++) {
      final angle = details.startAngle + details.sweepAngle * i / count;
      final reached =
          details.sweepAngle != 0 &&
          (details.valueAngle - details.startAngle) / details.sweepAngle >=
              i / count - 1e-6;
      final ink = off
          ? s[8]
          : reached
          ? look.iconColor ?? c.accent.dark
          : c.secondaryText;
      final long = i % each == 0;
      // A line of whole pixels, two wide.
      final (x0, y0) = at(angle, middle - (long ? 11 : 6));
      final (x1, y1) = at(angle, middle - 1);
      final steps = math.max((x1 - x0).abs(), (y1 - y0).abs());
      for (var j = 0; j <= steps; j++) {
        final x = x0 + ((x1 - x0) * j / steps).round();
        final y = y0 + ((y1 - y0) * j / steps).round();
        canvas.rect(x, y, long ? 2 : 1, long ? 2 : 1, ink);
      }
    }

    if (states.contains(WidgetState.focused)) {
      macOs9Ring(canvas, _edge - 3, _edge - 3, wide + 6, c.focus, 2);
    }
    final face = off ? s[13] : look.backgroundColor ?? (held ? s[11] : c.face);
    macOs9Disc(canvas, _edge, _edge, wide, off ? s[8] : s[0]);
    if (!off) {
      macOs9Disc(canvas, _edge + 1, _edge + 1, wide - 2, s[8]);
      macOs9Disc(canvas, _edge + 1, _edge + 1, wide - 4, s[15]);
    }
    macOs9Disc(canvas, _edge + 2, _edge + 2, wide - 4, face);

    final (x, y) = at(details.valueAngle, wide / 2 - 11);
    macOs9Disc(canvas, x - 5, y - 5, 11, off ? s[8] : s[0]);
    macOs9Disc(
      canvas,
      x - 4,
      y - 4,
      9,
      off ? s[11] : look.iconColor ?? c.accent.base,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}
