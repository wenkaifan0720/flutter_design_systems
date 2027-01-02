import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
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

// Between how many marks there is room: more than 20 would be one grey line.
int _marksFor(int? divisions) =>
    divisions == null || divisions > 20 ? 1 : divisions;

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

  /// The number of steps; null allows every value. Up to 20 have a mark each,
  /// more only at the two ends.
  final int? divisions;

  /// Called with the value as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as a drag ends.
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

// The height, the width of the thumb and the room at each end of the track, all
// with the room for the line of the focus.
const int _height = 26, _thumbWidth = 11, _room = 8;

/// How large the thumb of a slider is, in pixels.
const (int, int) win95ThumbSize = (_thumbWidth, 21);

/// Draws the thumb of a slider with its corner at [x] and [y].
void win95SliderThumb(
  Win95Canvas canvas,
  Win95Colors c,
  int x,
  int y, {
  required bool held,
  Color? face,
}) {
  for (final MapEntry(key: letter, value: part)
      in (held ? _heldThumb : _thumb).entries) {
    canvas.bitmap(part, x, y, switch (letter) {
      'w' => c.light,
      'l' => c.innerLight,
      's' => c.shadow,
      'k' => c.darkShadow,
      _ => face ?? c.face,
    });
  }
}

class _Win95SliderState extends State<Win95Slider> {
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
        onChangeStart: widget.onChangeStart,
        onChangeEnd: widget.onChangeEnd,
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
          final steps = _marksFor(divisions);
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
              win95SliderThumb(
                canvas,
                c,
                x,
                y + 2,
                held: _held || !details.enabled,
                face: look.backgroundColor,
              );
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

/// Two values, the first no larger than the second.
///
/// {@category Forms}
typedef Win95RangeValues = RawRangeValues;

/// A slider with two thumbs, for a range between [min] and [max]. What is
/// between them is filled.
///
/// ```dart
/// Win95RangeSlider(
///   values: price,
///   max: 500,
///   onChanged: (next) => setState(() => price = next),
///   startLabel: 'Lowest price',
///   endLabel: 'Highest price',
/// )
/// ```
///
/// {@category Forms}
class Win95RangeSlider extends StatelessWidget {
  /// A slider at [values].
  const Win95RangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The range.
  final Win95RangeValues values;

  /// Called with the new range; null disables it.
  final ValueChanged<Win95RangeValues>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null allows every value. Up to 20 have a mark each,
  /// more only at the two ends.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// Called with the range as a drag begins.
  final ValueChanged<Win95RangeValues>? onChangeStart;

  /// Called with the range as a drag ends.
  final ValueChanged<Win95RangeValues>? onChangeEnd;

  /// The name of the first thumb for a screen reader.
  final String? startLabel;

  /// The name of the second thumb for a screen reader.
  final String? endLabel;

  /// How a screen reader says a value; null says the percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [Win95ThemeData.sliderStyle].
  ///
  /// Uses only `backgroundColor` for the thumbs, `foregroundColor` for the
  /// marks and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.sliderStyle];
    // Half of it is a whole number of pixels.
    const wide = _thumbWidth + 2 * _room + 1, left = wide ~/ 2 - 5;
    final high = math.max(
      _height,
      grid.ceil(RawTapTargets.of(context).sizeOn().height),
    );
    return RawRangeSlider(
      values: values,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      onChanged: onChanged,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      startLabel: startLabel,
      endLabel: endLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      mouseCursor: win95Cursor(layers),
      thumbSize: Size(grid.size(wide), grid.size(high)),
      trackBuilder: (context, track) {
        final look = Win95StyleOf(layers, {
          if (!track.enabled) WidgetState.disabled,
        });
        return Win95Paint(
          painter: (canvas) {
            final w = canvas.width, y = (canvas.height - _height) ~/ 2;
            canvas
              ..rect(-5, y + 7, w + 11, 8, track.enabled ? c.field : c.face)
              ..edge(
                Win95Edge.field,
                c,
                area: (x: -5, y: y + 7, w: w + 11, h: 8),
              );
            final from = (w * track.start).round();
            if (track.enabled) {
              canvas.rect(
                from,
                y + 9,
                (w * track.end).round() - from,
                4,
                c.selection,
              );
            }
            final ink = track.enabled
                ? look.foregroundColor ?? c.text
                : c.disabledText;
            final steps = _marksFor(divisions);
            for (var i = 0; i <= steps; i++) {
              canvas.rect((w * i / steps).round(), y + 24, 1, 2, ink);
            }
          },
          child: const SizedBox(width: double.infinity),
        );
      },
      thumbBuilder: (context, index, states) => Win95Paint(
        size: (wide, high),
        painter: (canvas) {
          final y = (high - _height) ~/ 2;
          win95SliderThumb(
            canvas,
            c,
            left,
            y + 2,
            held:
                states.contains(WidgetState.disabled) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged),
            face: Win95StyleOf(layers, states).backgroundColor,
          );
          if (states.contains(WidgetState.focused)) {
            canvas.dots(left - 3, y, _thumbWidth + 6, _height, c.text);
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Win95RangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
