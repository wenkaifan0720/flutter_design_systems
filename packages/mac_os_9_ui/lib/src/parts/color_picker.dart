import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';
import 'slider.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// A picker for any colour: a field for how full and how bright it is, a strip
/// for the hue and its number.
///
/// ```dart
/// MacOs9ColorPicker(
///   value: ink,
///   onChanged: (next) => setState(() => ink = next),
/// )
/// ```
///
/// {@category Forms}
class MacOs9ColorPicker extends StatefulWidget {
  /// A picker at [value].
  const MacOs9ColorPicker({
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

  /// Its style, over [MacOs9ThemeData.colorPickerStyle].
  final MacOs9Style? style;

  @override
  State<MacOs9ColorPicker> createState() => _MacOs9ColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(FlagProperty('showAlpha', value: showAlpha, ifTrue: 'with alpha'));
  }
}

class _MacOs9ColorPickerState extends State<MacOs9ColorPicker> {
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
  void didUpdateWidget(MacOs9ColorPicker old) {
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

  void _area(MacOs9Canvas canvas, double hue) {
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

  void _strip(MacOs9Canvas canvas, RawColorChannel channel, HSVColor color) {
    // The knob stays inside the strip.
    final w = canvas.width + 2 * _room - 4;
    final travel = math.max(1, canvas.width - _dot);
    canvas.rect(-_room, 0, w + 4, 12, const Color(0xFF000000));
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
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final layers = [widget.style, theme.colorPickerStyle];
    final look = MacOs9StyleOf(layers, const {});
    final side = touched ? 240 : 164;
    return SizedBox(
      width: look.minimumSize?.width ?? grid.size(side),
      child: RawColorPicker(
        controller: _color,
        showAlpha: widget.showAlpha,
        areaHeight: grid.size(touched ? 180 : 124),
        areaBuilder: (context, area) => MacOs9Paint(
          painter: (canvas) {
            macOs9ListFrame(canvas, c);
            _area(canvas, area.color.hue);
          },
          child: const SizedBox.expand(),
        ),
        areaThumbBuilder: (context, area) {
          final focused = macOs9Shown(
            context,
            area.states,
          ).contains(WidgetState.focused);
          return Center(
            child: MacOs9Paint(
              size: const (17, 17),
              painter: (canvas) {
                if (focused) macOs9Ring(canvas, 0, 0, 17, c.focus, 2);
                macOs9Ring(canvas, 2, 2, 13, const Color(0xFF000000), 1);
                macOs9Ring(canvas, 3, 3, 11, const Color(0xFFFFFFFF), 2);
              },
            ),
          );
        },
        trackBuilder: (context, channel, color) => MacOs9Paint(
          minSize: const (0, 12),
          painter: (canvas) => _strip(canvas, channel, color),
          child: const SizedBox(width: double.infinity),
        ),
        thumbBuilder: (context, states) => Center(
          child: MacOs9Paint(
            size: const (15, 16),
            painter: (canvas) => macOs9SliderThumb(
              canvas,
              c,
              0,
              0,
              macOs9Shown(context, states),
            ),
          ),
        ),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...parts,
            SizedBox(height: grid.size(touched ? 6 : 2)),
            MacOs9Row(
              children: [
                MacOs9Paint(
                  size: touched ? (40, 40) : (24, 24),
                  painter: (canvas) {
                    macOs9ListFrame(canvas, c);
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
                  child: MacOs9TextField(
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
