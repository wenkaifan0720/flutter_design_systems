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
import 'slider.dart';
import 'text_field.dart';

/// A picker for any colour: a field for how full and how bright it is, a strip
/// for the hue and its number.
///
/// ```dart
/// Win95ColorPicker(
///   value: ink,
///   onChanged: (next) => setState(() => ink = next),
/// )
/// ```
///
/// {@category Forms}
class Win95ColorPicker extends StatefulWidget {
  /// A picker at [value].
  const Win95ColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with each new colour.
  final ValueChanged<Color> onChanged;

  /// Whether there is a strip for how much shines through.
  final bool showAlpha;

  /// Its style, over [Win95ThemeData.colorPickerStyle].
  final Win95Style? style;

  @override
  State<Win95ColorPicker> createState() => _Win95ColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'with alpha'));
  }
}

class _Win95ColorPickerState extends State<Win95ColorPicker> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  late final TextEditingController _number = TextEditingController(
    text: _color.hex,
  );

  bool _isTaking = false, _isTyping = false;

  // The sides of the squares that the field and the strips are made of.
  static const int _dot = 4;

  // How far a strip goes beyond the way of its knob.
  static const int _room = 17;

  @override
  void didUpdateWidget(Win95ColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value == _color.color) return;
    _isTaking = true;
    _color.color = widget.value;
    _isTaking = false;
    if (!_isTyping) _number.text = _color.hex;
  }

  @override
  void dispose() {
    _color.dispose();
    _number.dispose();
    super.dispose();
  }

  void _moved() {
    if (_isTaking) return;
    if (_color.color != widget.value) widget.onChanged(_color.color);
    if (!_isTyping) _number.text = _color.hex;
    setState(() {});
  }

  void _typed(String words) {
    if (words.replaceAll('#', '').trim().length < 6) return;
    _isTyping = true;
    _color.setHex(words);
    _isTyping = false;
  }

  void _area(Win95Canvas canvas, double hue) {
    final w = canvas.width - 4, h = canvas.height - 4;
    for (var y = 0; y < h; y += _dot) {
      for (var x = 0; x < w; x += _dot) {
        canvas.rect(
          2 + x,
          2 + y,
          math.min(_dot, w - x),
          math.min(_dot, h - y),
          HSVColor.fromAHSV(
            1,
            hue,
            x / math.max(1, w - _dot),
            1 - math.min(1, y / math.max(1, h - _dot)),
          ).toColor(),
        );
      }
    }
  }

  void _strip(
    Win95Canvas canvas,
    Win95Colors c,
    RawColorChannel channel,
    HSVColor color,
  ) {
    // The knob stays inside the strip.
    final w = canvas.width + 2 * _room - 4;
    final travel = math.max(1, canvas.width - _dot);
    canvas.edge(Win95Edge.field, c, area: (x: -_room, y: 0, w: w + 4, h: 12));
    for (var x = 0; x < w; x += _dot) {
      final part = ((x + 2 - _room) / travel).clamp(0.0, 1.0);
      final wide = math.min(_dot, w - x);
      if (channel == RawColorChannel.hue) {
        canvas.rect(
          2 + x - _room,
          2,
          wide,
          8,
          HSVColor.fromAHSV(1, math.min(359.9, 360 * part), 1, 1).toColor(),
        );
        continue;
      }
      for (var y = 0; y < 2; y++) {
        canvas.rect(
          2 + x - _room,
          2 + 4 * y,
          wide,
          4,
          Color.lerp(
            (x ~/ _dot + y).isEven
                ? const Color(0xFFFFFFFF)
                : const Color(0xFFBBBBBB),
            color.withAlpha(1).toColor(),
            part,
          )!,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final layers = [widget.style, theme.colorPickerStyle];
    final look = Win95StyleOf(layers, const {});
    final side = touched ? 240 : 164;
    return SizedBox(
      width: look.minimumSize?.width ?? grid.size(side),
      child: RawColorPicker(
        controller: _color,
        showAlpha: widget.showAlpha,
        areaHeight: grid.size(touched ? 180 : 124),
        areaBuilder: (context, area) => Win95Paint(
          painter: (canvas) {
            win95ListFrame(canvas, c);
            _area(canvas, area.color.hue);
          },
          child: const SizedBox.expand(),
        ),
        areaThumbBuilder: (context, area) {
          final focused = area.states.contains(WidgetState.focused);
          return Center(
            child: Win95Paint(
              size: const (19, 19),
              // A cross with a free middle, to be seen on every colour.
              painter: (canvas) {
                const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
                for (final at in const [1, 12]) {
                  canvas
                    ..rect(at - 1, 7, 8, 5, white)
                    ..rect(7, at - 1, 5, 8, white);
                }
                for (final at in const [1, 12]) {
                  canvas
                    ..rect(at, 8, 6, 3, black)
                    ..rect(8, at, 3, 6, black);
                }
                if (focused) canvas.outline(3, 3, 13, 13, c.selection);
              },
            ),
          );
        },
        trackBuilder: (context, channel, color) => Win95Paint(
          minSize: const (0, 12),
          painter: (canvas) => _strip(canvas, c, channel, color),
          child: const SizedBox(width: double.infinity),
        ),
        thumbBuilder: (context, states) => Center(
          child: Win95Paint(
            size: (win95ThumbSize.$1 + 6, win95ThumbSize.$2 + 6),
            painter: (canvas) {
              win95SliderThumb(
                canvas,
                c,
                3,
                3,
                held: states.contains(WidgetState.pressed),
              );
              if (states.contains(WidgetState.focused)) {
                canvas
                  ..outline(0, 0, canvas.width, canvas.height, c.light)
                  ..dots(0, 0, canvas.width, canvas.height, c.text);
              }
            },
          ),
        ),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...parts,
            SizedBox(height: grid.size(touched ? 6 : 2)),
            Row(
              children: [
                Win95Paint(
                  size: touched ? (40, 40) : (24, 24),
                  painter: (canvas) {
                    win95ListFrame(canvas, c);
                    canvas.rect(
                      2,
                      2,
                      canvas.width - 4,
                      canvas.height - 4,
                      _color.color,
                    );
                  },
                ),
                SizedBox(width: grid.size(6)),
                Expanded(
                  child: Win95TextField(
                    semanticLabel: _color.hex,
                    controller: _number,
                    onChanged: _typed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
