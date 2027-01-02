import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

// The thumb, which points down at the marks: w light, l the light inside, f the
// face, s the shadow, k the dark shadow.
const List<String> _rows = [
  'wwwwwwwwwwk',
  'wllllllllsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  'wlfffffffsk',
  '.wlfffffsk.',
  '..wlfffsk..',
  '...wlfsk...',
  '....wsk....',
  '.....k.....',
];
final Map<String, Win95Bitmap> _thumb = Win95Bitmap.layers(_rows),
    // While it is held, and disabled: a chequer inside.
    _heldThumb = Win95Bitmap.layers([
      for (final (y, row) in _rows.indexed)
        [
          for (var x = 0; x < row.length; x++)
            row[x] == 'f' && (x + y).isOdd ? 'w' : row[x],
        ].join(),
    ]);

/// A slider for a value between [min] and [max], with a mark for each step.
///
/// It is as wide as the space it gets.
///
/// ```dart
/// Win95Slider(
///   value: speed,
///   onChanged: (value) => setState(() => speed = value),
///   semanticLabel: 'Speed',
/// )
/// ```
///
/// {@category Forms}
class Win95Slider extends StatefulWidget {
  /// A slider at [value].
  const Win95Slider({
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

  /// Its style, over [Win95ThemeData.sliderStyle].
  ///
  /// Uses only `backgroundColor` for the thumb and `foregroundColor` for the
  /// marks.
  final Win95Style? style;

  @override
  State<Win95Slider> createState() => _Win95SliderState();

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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95SliderState extends State<Win95Slider> {
  // The height, the width of the thumb and the room at each end of the track,
  // all with the room for the line of the focus.
  static const int _height = 26, _thumbWidth = 11, _room = 8;

  FocusNode? _own;
  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'Win95Slider'));

  // The line of the focus shows after a click, too.
  late final RawFocusShown _shown = RawFocusShown(
    (_) => setState(() {}),
    afterClick: true,
  );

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
  void didUpdateWidget(Win95Slider old) {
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
    final Win95Slider(:divisions, :style) = widget;
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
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
          final look = Win95StyleOf([style, theme.sliderStyle], details.states);
          final steps = divisions ?? 1;
          return Win95Paint(
            painter: (canvas) {
              final y = (canvas.height - _height) ~/ 2;
              final travel = canvas.width - 2 * _room - _thumbWidth;
              canvas.edge(
                Win95Edge.field,
                c,
                area: (x: _room, y: y + 9, w: canvas.width - 2 * _room, h: 4),
              );
              final ink = details.enabled
                  ? look.foregroundColor ?? c.text
                  : c.disabledText;
              for (var i = 0; i <= steps; i++) {
                final at = _room + 5 + (travel * i / steps).round();
                canvas.rect(at, y + 24, 1, 2, ink);
              }
              final x = _room + (travel * details.fraction).round();
              for (final MapEntry(key: letter, value: part)
                  in (_held || !details.enabled ? _heldThumb : _thumb)
                      .entries) {
                canvas.bitmap(part, x, y + 2, switch (letter) {
                  'w' => c.light,
                  'l' => c.innerLight,
                  's' => c.shadow,
                  'k' => c.darkShadow,
                  _ => look.backgroundColor ?? c.face,
                });
              }
              if (_shown.value) {
                canvas.dots(0, y, canvas.width, _height, win95Opposite(c.face));
              }
            },
          );
        },
      ),
    );
  }
}
