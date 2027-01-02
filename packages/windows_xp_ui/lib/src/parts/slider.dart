import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';

/// A slider for a value between [min] and [max], with a mark for each step.
///
/// It is as wide as the space it gets.
///
/// ```dart
/// WinXpSlider(
///   value: speed,
///   onChanged: (value) => setState(() => speed = value),
///   semanticLabel: 'Speed',
/// )
/// ```
///
/// {@category Forms}
class WinXpSlider extends StatefulWidget {
  /// A slider at [value].
  const WinXpSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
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

  /// The number of steps, each with a mark; null allows every value and marks
  /// the two ends.
  final int? divisions;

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

  /// Its style, over [WinXpThemeData.sliderStyle].
  ///
  /// Uses only `backgroundColor` for the thumb and `foregroundColor` for the
  /// marks.
  final WinXpStyle? style;

  @override
  State<WinXpSlider> createState() => _WinXpSliderState();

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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

class _WinXpSliderState extends State<WinXpSlider> {
  // The height, the width of the thumb and the room at each end of the track,
  // all with the room for the line of the focus.
  static const int _height = 28, _thumbWidth = 11, _room = 8;

  FocusNode? _own;
  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'WinXpSlider'));

  late final RawFocusShown _shown = RawFocusShown((_) => setState(() {}));

  // Whether a pointer is down on it.
  bool _held = false;

  void _hold(bool held) {
    if (held != _held) setState(() => _held = held);
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(WinXpSlider old) {
    super.didUpdateWidget(old);
    if (old.focusNode == widget.focusNode) return;
    (old.focusNode ?? _own)?.removeListener(_focusChanged);
    _node.addListener(_focusChanged);
  }

  @override
  void dispose() {
    _node.removeListener(_focusChanged);
    _own?.dispose();
    _shown.dispose();
    super.dispose();
  }

  void _focusChanged() => _shown.onFocusChange(_node.hasFocus);

  @override
  Widget build(BuildContext context) {
    final WinXpSlider(:divisions, :style) = widget;
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touch = grid.ceil(RawTapTargets.of(context).sizeOn().height);
    return Listener(
      onPointerDown: (_) => _hold(true),
      onPointerUp: (_) => _hold(false),
      onPointerCancel: (_) => _hold(false),
      child: RawSlider(
        value: widget.value,
        min: widget.min,
        max: widget.max,
        divisions: divisions,
        onChanged: widget.onChanged,
        semanticLabel: widget.semanticLabel,
        semanticFormatterCallback: widget.semanticFormatterCallback,
        focusNode: _node,
        autofocus: widget.autofocus,
        statesController: widget.statesController,
        mouseCursor: SystemMouseCursors.basic,
        thumbSize: Size(
          grid.size(_thumbWidth + 2 * _room),
          grid.size(math.max(_height, touch)),
        ),
        trackBuilder: (context, details) {
          final look = WinXpStyleOf([style, theme.sliderStyle], details.states);
          final steps = divisions ?? 1;
          return WinXpPaint(
            painter: (canvas) {
              final y = (canvas.height - _height) ~/ 2;
              final travel = canvas.width - 2 * _room - _thumbWidth;
              canvas.surface(
                winXpGrooveLook(c),
                area: (x: _room, y: y + 10, w: canvas.width - 2 * _room, h: 4),
              );
              final ink = look.foregroundColor ?? winXpSliderMark(c);
              for (var i = 0; i <= steps; i++) {
                final at = _room + 5 + (travel * i / steps).round();
                canvas.rect(at, y + 25, 1, 1, ink);
              }
              canvas.surface(
                winXpThumbLook(
                  c,
                  hovered: details.states.contains(WidgetState.hovered),
                  pressed: _held,
                  disabled: !details.enabled,
                  surface: look.backgroundColor,
                ),
                area: (
                  x: _room + (travel * details.fraction).round(),
                  y: y + 2,
                  w: _thumbWidth,
                  h: 21,
                ),
              );
              if (_shown.value) {
                final dot = winXpDotOn(c.face);
                canvas.dots(0, y, canvas.width, _height, (_, _) => dot);
              }
            },
          );
        },
      ),
    );
  }
}
