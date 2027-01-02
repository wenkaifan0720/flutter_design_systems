import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// A slider for a value between [min] and [max], with a mark for each step.
///
/// It is as wide as the space it gets.
///
/// ```dart
/// MacOs9Slider(
///   value: speed,
///   divisions: 4,
///   onChanged: (value) => setState(() => speed = value),
///   semanticLabel: 'Speed',
/// )
/// ```
///
/// {@category Forms}
class MacOs9Slider extends StatelessWidget {
  /// A slider at [value].
  const MacOs9Slider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// The value.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps, each with a mark; null allows every value and has no
  /// marks.
  final int? divisions;

  /// Called with the value when the user begins to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user lets go.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says a value; null says the percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Holds its states, for you to listen to; null creates one.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, for the marks.
  final MacOs9Style? style;

  static final MacOs9Picture _rest = MacOs9Picture(const [
    '.0000000000000.',
    '0eLLLLLLLLLLLB0',
    '0LBBBBBBBBBBBD0',
    '0LBBeBeBeBBBBD0',
    '0LBBLELELEBBBD0',
    '0LBBLELELEBBBD0',
    '0LBBLELELEBBBD0',
    '0LBBLELELEBBBD0',
    '0LBBLELELEBBBD0',
    '0LBBBEBEBEBBBD0',
    '.0DBBBBBBBBBD0.',
    '..0DBBBBBBBD0..',
    '...0DBBBBBD0...',
    '....0DBBBD0....',
    '.....0DDD0.....',
    '......000......',
  ]);

  static final MacOs9Picture _pressed = MacOs9Picture(const [
    '.0000000000000.',
    '0LBBBBBBBBBBBD0',
    '0BDDDDDDDDDDDE0',
    '0BDDLDLDLDDDDE0',
    '0BDDBGBGBGDDDE0',
    '0BDDBGBGBGDDDE0',
    '0BDDBGBGBGDDDE0',
    '0BDDBGBGBGDDDE0',
    '0BDDBGBGBGDDDE0',
    '0BDDDGDGDGDDDE0',
    '.0EDDDDDDDDDE0.',
    '..0EDDDDDDDE0..',
    '...0EDDDDDE0...',
    '....0EDDDE0....',
    '.....0EEE0.....',
    '......000......',
  ]);

  static final MacOs9Picture _off = MacOs9Picture(const [
    '.8888888888888.',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '8ddddddddddddd8',
    '.8ddddddddddd8.',
    '..8ddddddddd8..',
    '...8ddddddd8...',
    '....8ddddd8....',
    '.....8ddd8.....',
    '......888......',
  ]);

  static final MacOs9Picture _track = MacOs9Picture(const [
    '.aaaaaa..',
    'aa22222a.',
    'a2aaaaa2f',
    'a2aaaaa2f',
    'a2aaaaa2f',
    '.f22222ff',
    '..ffffff.',
  ]);

  static final MacOs9Picture _mark = MacOs9Picture(const [
    'ff.',
    'f08',
    'f08',
    'f08',
    'f08',
    'f08',
    'f08',
    '.88',
  ]);

  // The thumb and the room on each side of it at the ends of the track.
  static const int _thumb = 15, _room = 3;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final divisions = this.divisions;
    final height = divisions == null ? 16 : 24;
    final touch = grid.ceil(RawTapTargets.of(context).sizeOn().height);
    return RawSlider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      onChanged: onChanged,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      mouseCursor: SystemMouseCursors.basic,
      thumbSize: Size(
        grid.size(_thumb + 2 * _room),
        grid.size(math.max(height, touch)),
      ),
      trackBuilder: (context, details) {
        final states = macOs9Shown(context, details.states);
        final look = MacOs9StyleOf([style, theme.sliderStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        return MacOs9Paint(
          painter: (canvas) {
            final w = canvas.width;
            final y = (canvas.height - height) ~/ 2;
            final travel = w - 2 * _room - _thumb;
            if (divisions != null) {
              for (var i = 0; i <= divisions; i++) {
                final x = _room + 6 + travel * i ~/ divisions;
                disabled
                    ? canvas.rect(x + 1, y + 17, 1, 6, s[8])
                    : canvas.picture(_mark, x, y + 16, c);
                if (look.foregroundColor case final color?) {
                  canvas.rect(x + 1, y + 17, 1, 6, color);
                }
              }
            }
            if (disabled) {
              canvas
                ..rect(1, y + 3, w - 2, 7, s[8])
                ..rect(0, y + 4, w, 5, s[8])
                ..rect(1, y + 4, w - 2, 5, s[13]);
            } else {
              canvas.stretch(_track, 0, y + 3, w, 7, c, column: 4, row: 3);
            }
            final x = _room + (travel * details.fraction).round();
            if (states.contains(WidgetState.focused)) {
              macOs9FocusLines(canvas, x, y, _thumb, 11, c.focus);
            }
            canvas.picture(
              disabled
                  ? _off
                  : states.contains(WidgetState.pressed) ||
                        states.contains(WidgetState.dragged)
                  ? _pressed
                  : _rest,
              x,
              y,
              c,
            );
          },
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
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
