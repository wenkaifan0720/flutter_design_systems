import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'input.dart';
import 'opening.dart';
import 'popover.dart';

const Color _white = Color(0xFFFFFFFF);

/// A button that shows a colour and opens an [AntColorPanel] to choose another.
///
/// ```dart
/// AntColorPicker(
///   value: colour,
///   showText: true,
///   semanticLabel: 'Colour of the project',
///   onChanged: (next) => setState(() => colour = next),
/// )
/// ```
///
/// {@category Inputs}
class AntColorPicker extends StatelessWidget {
  /// A colour picker.
  const AntColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = true,
    this.showText = false,
    this.presets,
    this.size = AntSize.middle,
    required this.semanticLabel,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the colour while it changes; null disables it.
  final ValueChanged<Color>? onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Whether its number, such as #1677FF, is shown beside it.
  final bool showText;

  /// Colours to choose from, shown below the panel, with their names.
  final Map<String, Color>? presets;

  /// The size.
  final AntSize size;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Its style, over [AntThemeData.colorPickerStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => AntPopover(
    placement: AntPlacement.bottomStart,
    width: MediaQuery.textScalerOf(context).scale(_width) + 24,
    semanticLabel: semanticLabel,
    builder: (context, anchor) => _box(context, anchor),
    content: (context, close) => _Following(
      value: value,
      onChanged: onChanged,
      builder: (color, change) => AntColorPanel(
        value: color,
        onChanged: change,
        showAlpha: showAlpha,
        presets: presets,
      ),
    ),
  );

  Widget _box(BuildContext context, RawOverlayAnchor anchor) {
    final layers = [style, AntTheme.of(context).colorPickerStyle];
    final hex = _hexOf(value);
    return RawButton(
      onPressed: onChanged == null ? null : anchor.toggle,
      expanded: anchor.isOpen,
      semanticLabel: '$semanticLabel, $hex',
      excludeSemantics: true,
      mouseCursor: AntPart.cursor(layers, enabled: onChanged != null),
      builder: (context, states, _) {
        final part = AntPart(context, layers, states, size: size);
        final c = part.colors;
        final off = part.isDisabled;
        // A step smaller than a control of that size.
        final side = switch (part.size) {
          AntSize.large => part.still.controlHeight,
          AntSize.middle => part.still.controlHeightSmall,
          AntSize.small => part.still.controlHeight / 2,
        };
        final corner = switch (part.size) {
          AntSize.large => part.corners.base,
          AntSize.middle => part.corners.sm,
          AntSize.small => part.corners.xs,
        };
        return AntPressable(
          child: part.surface(
            AntFace(
              fill: off
                  ? Color.alphaBlend(c.fillTertiary, c.container)
                  : c.elevated,
              line: off
                  ? c.border
                  : anchor.isOpen
                  ? c.primary.base
                  : part.isHovered || part.isPressed
                  ? c.primary.hover
                  : c.border,
              radius: part.radius,
              glow: anchor.isOpen ? c.primary.outline : null,
            ),
            child: Padding(
              padding: part.padding(const EdgeInsets.all(4)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Block(color: value, size: side, radius: corner),
                  if (showText)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: part.metrics.xs,
                        end: part.metrics.xs - 3,
                      ),
                      child: Text(
                        hex,
                        style: part.text(part.words, part.ink(part.inkOwn)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty('showAlpha', value: showAlpha, ifFalse: 'without alpha'),
      )
      ..add(EnumProperty<AntSize>('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

const double _width = 234;

String _hexOf(Color color) {
  final part = RawColorController(color);
  final hex = part.hex;
  part.dispose();
  return hex;
}

// The panel stands in an overlay, which is not built again with the page: it
// keeps the colour itself meanwhile.
class _Following extends StatefulWidget {
  const _Following({
    required this.value,
    required this.onChanged,
    required this.builder,
  });

  final Color value;
  final ValueChanged<Color>? onChanged;
  final Widget Function(Color color, ValueChanged<Color> change) builder;

  @override
  State<_Following> createState() => _FollowingState();
}

class _FollowingState extends State<_Following> {
  late Color _color = widget.value;

  @override
  void didUpdateWidget(_Following old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _color = widget.value;
  }

  @override
  Widget build(BuildContext context) => widget.builder(_color, (next) {
    setState(() => _color = next);
    widget.onChanged?.call(next);
  });
}

/// A panel to choose any colour or type its number.
///
/// An [AntColorPicker] opens one from a button.
///
/// ```dart
/// AntColorPanel(
///   value: colour,
///   onChanged: (next) => setState(() => colour = next),
/// )
/// ```
///
/// {@category Inputs}
class AntColorPanel extends StatefulWidget {
  /// A panel that shows [value].
  const AntColorPanel({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = true,
    this.presets,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour while it changes.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Colours to choose from, with their names for a screen reader.
  final Map<String, Color>? presets;

  @override
  State<AntColorPanel> createState() => _AntColorPanelState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty('showAlpha', value: showAlpha, ifFalse: 'without alpha'),
      );
  }
}

class _AntColorPanelState extends State<AntColorPanel> {
  late final RawColorController _color = RawColorController(widget.value)
    ..addListener(_moved);
  late final TextEditingController _number = TextEditingController(text: _hex);
  late final TextEditingController _clear = TextEditingController(text: _share);
  bool _taking = false, _typing = false;

  String get _hex => _color.hex.substring(1, 7);
  String get _share => '${(_color.value.alpha * 100).round()}%';

  @override
  void didUpdateWidget(AntColorPanel old) {
    super.didUpdateWidget(old);
    if (widget.value == _color.color) return;
    _taking = true;
    _color.value = HSVColor.fromColor(widget.value);
    _taking = false;
    if (!_typing) {
      _number.text = _hex;
      _clear.text = _share;
    }
  }

  @override
  void dispose() {
    _color
      ..removeListener(_moved)
      ..dispose();
    _number.dispose();
    _clear.dispose();
    super.dispose();
  }

  void _moved() {
    if (_taking) return;
    if (_color.color != widget.value) widget.onChanged(_color.color);
    if (!_typing) {
      _number.text = _hex;
      _clear.text = _share;
    }
    setState(() {});
  }

  void _typed(String words) {
    final digits = words.replaceAll(RegExp('[^0-9a-fA-F]'), '');
    if (digits.length != 6) return;
    _typing = true;
    _color.value = HSVColor.fromColor(
      Color(int.parse(digits, radix: 16)).withValues(alpha: _color.color.a),
    );
    _typing = false;
  }

  void _typedClear(String words) {
    final share = int.tryParse(words.replaceAll('%', '').trim());
    if (share == null || share < 0 || share > 100) return;
    _typing = true;
    _color.value = _color.value.withAlpha(share / 100);
    _typing = false;
  }

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    final presets = widget.presets;
    return ConstrainedBox(
      constraints: BoxConstraints(
        // Its two fields need room as the reader's text grows.
        maxWidth: MediaQuery.textScalerOf(context).scale(_width),
      ),
      child: RawColorPicker(
        controller: _color,
        showAlpha: widget.showAlpha,
        areaHeight: 160,
        areaBuilder: (context, area) => _edged(
          part,
          part.corners.sm,
          _Shades(
            hue: area.color.hue,
            corners: BorderRadius.circular(part.corners.sm),
          ),
        ),
        areaThumbBuilder: (context, area) =>
            _handle(part, area.states, area.color.toColor(), 16),
        trackBuilder: (context, channel, color) => SizedBox(
          height: 8,
          child: _edged(
            part,
            4,
            CustomPaint(
              painter: _Strip(
                channel: channel,
                color: color,
                check: part.colors.fillSecondary,
                mirrored: part.direction == TextDirection.rtl,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        thumbBuilder: (context, states) => _handle(
          part,
          states,
          _OfHue.of(context)
              ? HSVColor.fromAHSV(1, _color.value.hue, 1, 1).toColor()
              : _color.value.toColor(),
          12,
        ),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            parts.first,
            SizedBox(height: part.metrics.sm),
            Row(
              spacing: part.metrics.sm,
              children: [
                Expanded(
                  child: Column(
                    spacing: 12,
                    children: [
                      for (final (i, piece) in parts.skip(1).indexed)
                        _OfHue(isHue: i == 0, child: _slider(piece)),
                    ],
                  ),
                ),
                _Block(color: _color.color, size: 28, radius: part.corners.sm),
              ],
            ),
            SizedBox(height: part.metrics.sm),
            _fields(part),
            if (presets != null) ...[
              SizedBox(height: part.metrics.sm),
              AntHairline(color: part.colors.split),
              SizedBox(height: part.metrics.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final MapEntry(key: name, value: color)
                      in presets.entries)
                    _Preset(
                      name: name,
                      color: color,
                      isOn: color == _color.color,
                      onPressed: () => _color.value = HSVColor.fromColor(color),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Its number, and how clear it is.
  Widget _fields(AntPart part) => Row(
    spacing: 4,
    children: [
      Text('HEX', style: part.type.small.copyWith(color: part.colors.text)),
      const SizedBox(width: 4),
      Expanded(
        child: AntInput(
          size: AntSize.small,
          semanticLabel: 'HEX',
          controller: _number,
          style: _small(part),
          prefix: Text(
            '#',
            style: TextStyle(color: part.colors.textQuaternary),
          ),
          onChanged: _typed,
          onSubmitted: (_) => _number.text = _hex,
        ),
      ),
      if (widget.showAlpha)
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(44),
          child: AntInput(
            size: AntSize.small,
            semanticLabel: '%',
            controller: _clear,
            style: _small(part),
            onChanged: _typedClear,
            onSubmitted: (_) => _clear.text = _share,
          ),
        ),
    ],
  );

  AntStyle _small(AntPart part) => AntStyle(
    textStyle: WidgetStatePropertyAll(part.type.small),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 7)),
  );

  // The middle of the handle goes to both ends of the strip.
  Widget _slider(Widget slider) => SizedBox(
    height: 8,
    child: LayoutBuilder(
      builder: (context, room) => OverflowBox(
        minWidth: 0,
        maxWidth: room.maxWidth + 40,
        maxHeight: double.infinity,
        child: slider,
      ),
    ),
  );
}

// Whether a slider is the one for the hue: its handle shows the hue alone.
class _OfHue extends InheritedWidget {
  const _OfHue({required this.isHue, required super.child});

  final bool isHue;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OfHue>()?.isHue ?? false;

  @override
  bool updateShouldNotify(_OfHue old) => old.isHue != isHue;
}

// [child] with a thin edge over its own.
Widget _edged(AntPart part, double radius, Widget child) => DecoratedBox(
  position: DecorationPosition.foreground,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: part.colors.fillSecondary),
  ),
  child: child,
);

// A white ring round the colour itself, with a thin line about it that is blue
// while the keyboard is on it.
Widget _handle(
  AntPart part,
  Set<WidgetState> states,
  Color color,
  double size,
) {
  final c = part.colors;
  return Center(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: _white, width: 2),
          boxShadow: [
            BoxShadow(
              color: states.contains(WidgetState.focused)
                  ? c.primary.active
                  : c.fillSecondary,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    ),
  );
}

// All shades of one hue: paler to the left, darker to the foot.
class _Shades extends StatelessWidget {
  const _Shades({required this.hue, required this.corners});

  final double hue;
  final BorderRadius corners;

  @override
  Widget build(BuildContext context) {
    // One clip round both, so that no colour shows at the edge of the dark.
    return RawClipRRect(
      borderRadius: corners,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RawLinearGradient(
            colors: [_white, HSVColor.fromAHSV(1, hue, 1, 1).toColor()],
          ),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xFF000000)],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

// Pale squares behind a colour that can be clear.
void _paintSquares(Canvas canvas, RRect box, Color pale) {
  const cell = 4.0;
  canvas
    ..save()
    ..clipRRect(RawClipRRect.outlineOf(box));
  final paint = Paint()..color = pale;
  for (var x = 0; x * cell < box.width; x++) {
    for (var y = x.isEven ? 0 : 1; y * cell < box.height; y += 2) {
      canvas.drawRect(
        Rect.fromLTWH(box.left + x * cell, box.top + y * cell, cell, cell),
        paint,
      );
    }
  }
  canvas.restore();
}

class _Strip extends CustomPainter {
  const _Strip({
    required this.channel,
    required this.color,
    required this.check,
    required this.mirrored,
  });

  final RawColorChannel channel;
  final HSVColor color;
  final Color check;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final strip = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    var along = channel == RawColorChannel.hue
        ? [
            for (var i = 0; i <= 6; i++)
              HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
          ]
        : [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    if (channel != RawColorChannel.hue) _paintSquares(canvas, strip, check);
    if (mirrored) along = along.reversed.toList();
    canvas.drawRRect(
      strip,
      Paint()
        ..shader = RawLinearGradient(colors: along)
            .createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Strip old) =>
      old.channel != channel ||
      old.color != color ||
      old.check != check ||
      old.mirrored != mirrored;
}

// A square of a colour, over pale squares where it is clear.
class _Block extends StatelessWidget {
  const _Block({required this.color, required this.size, required this.radius});

  final Color color;
  final double size, radius;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _BlockPainter(
        color,
        check: theme.colors.fillSecondary,
        radius: radius,
      ),
    );
  }
}

class _BlockPainter extends CustomPainter {
  const _BlockPainter(this.color, {required this.check, required this.radius});

  final Color color, check;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    if (color.a < 1) _paintSquares(canvas, box, check);
    canvas
      ..drawRRect(box, Paint()..color = color)
      ..drawRRect(
        box.deflate(0.5),
        Paint()
          ..color = check
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.color != color || old.check != check || old.radius != radius;
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.name,
    required this.color,
    required this.isOn,
    required this.onPressed,
  });

  final String name;
  final Color color;
  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: name,
    semanticSelected: isOn,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      return AntPressable(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            _Block(color: color, size: 24, radius: part.corners.sm),
            Positioned(
              left: -2,
              right: -2,
              top: -2,
              bottom: -2,
              child: part.surface(
                AntFace(
                  fill: c.container.withValues(alpha: 0),
                  line: part.isHovered ? c.fill : null,
                  radius: part.corners.base,
                ),
                child: const SizedBox.expand(),
              ),
            ),
            if (isOn)
              CustomPaint(
                size: const Size.square(24),
                painter: _Tick(
                  color.computeLuminance() > 0.6
                      ? const Color(0x73000000)
                      : _white,
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _Tick extends CustomPainter {
  const _Tick(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(size.width * 0.17, size.height * 0.46)
      ..lineTo(size.width * 0.42, size.height * 0.71)
      ..lineTo(size.width * 0.79, size.height * 0.23),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}
