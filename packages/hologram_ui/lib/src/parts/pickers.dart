import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';

/// A column of a [HologramWheelPicker].
///
/// {@category Parts}
typedef HologramWheelColumn = RawPickerColumn;

// How far text has grown, 1 to 2: a picker drawn round a figure grows with
// it.
double _grown(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 2.0);

// The height of a line of [style].
double _lineOf(BuildContext context, TextStyle style) {
  final line = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final h = line.height;
  line.dispose();
  return h;
}

/// A wheel: columns of words that turn in a field of light, the chosen row
/// under a lit band. A drag or a fling turns a column; Up and Down step the
/// one the keys hold, its band's emitter beam lit. Rows past the band dim
/// in their ink, never in a layer's opacity.
///
/// ```dart
/// HologramWheelPicker(columns: [HologramWheelColumn(itemCount: 24, itemLabel: (i) => '$i', semanticLabel: 'Hour')], selection: const [9], onChanged: (s) => setState(() => at = s))
/// ```
///
/// {@category Parts}
class HologramWheelPicker extends StatelessWidget {
  /// A wheel at [selection].
  const HologramWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// Its columns, for the current [selection].
  final List<HologramWheelColumn> columns;

  /// The chosen row of each column.
  final List<int> selection;

  /// Called with the new rows; null turns it off.
  final ValueChanged<List<int>>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How many rows show.
  final int visibleItemCount;

  /// Overrides, over [HologramThemeData.wheelPickerStyle], for each state:
  /// the field's and the band's light (`sideColor`), the chosen row's
  /// words (`foregroundColor`, `textStyle`) and the corners
  /// (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.wheelPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final words = theme.textTheme.body.merge(rest.textStyle);
    final extent = math.max(theme.controlHeight, _lineOf(context, words) + 16);
    final enabled = onChanged != null;
    final off = {if (!enabled) WidgetState.disabled};
    final radius = hologramRadiusOf(rest, theme.controlRadius);
    return HologramSurface(
      kind: HologramSurfaceKind.box,
      states: off,
      color: rest.sideColor,
      radius: radius,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: RawPicker(
          motion: theme.motion.travel,
          columns: (_) => columns,
          selection: selection,
          onChanged: onChanged,
          itemExtent: extent,
          visibleItemCount: visibleItemCount,
          // A gentle drum: the rows lean away as they turn.
          diameterRatio: 2.4,
          squeeze: 1,
          semanticLabel: semanticLabel,
          itemBuilder: (context, item) => Center(
            child: Text(
              item.label,
              maxLines: 1,
              style: words.copyWith(
                color: !enabled || !item.enabled
                    ? hologramWords(theme, off, c.inkFaint)
                    : item.selected
                    ? rest.foregroundColor ?? c.ink
                    : c.inkMuted,
              ),
            ),
          ),
          columnBuilder: (context, details, wheel) => _Held(
            builder: (context, held) {
              final look = RawStyleOf(layers, details.states);
              return Stack(
                children: [
                  Positioned.fill(
                    child: Center(
                      child: HologramSurface(
                        kind: HologramSurfaceKind.segment,
                        states: {
                          ...details.states,
                          if (enabled) WidgetState.selected,
                          // A touch on the column lights its band before a
                          // drag past the slop turns it.
                          if (enabled && held) WidgetState.pressed,
                        },
                        color: look.sideColor,
                        radius: math.max(0, radius - 4),
                        child: SizedBox(
                          width: double.infinity,
                          height: details.itemExtent,
                        ),
                      ),
                    ),
                  ),
                  wheel,
                ],
              );
            },
          ),
          layoutBuilder: (context, wheels) => Row(
            children: [
              for (final (i, w) in wheels.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(child: w),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<int>('selection', selection));
  }
}

/// A colour picker: a field of the hue's shades (across its saturation, up
/// its brightness), a hue strip under it (and an alpha strip over a checker
/// with [showAlpha]), the colour's swatch and its hex code. The colours are
/// true colours, not light; the thumbs are rings of light, each a slider to
/// the keys and a screen reader, the emitter beam lit under the one the
/// keys hold.
///
/// ```dart
/// HologramColorPicker(value: ink, onChanged: (c) => setState(() => ink = c))
/// ```
///
/// {@category Parts}
class HologramColorPicker extends StatefulWidget {
  /// A picker at [value].
  const HologramColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with the new colour.
  final ValueChanged<Color> onChanged;

  /// Whether it offers the colour's alpha.
  final bool showAlpha;

  /// Overrides, over [HologramThemeData.colorPickerStyle]: the rings' light
  /// (`sideColor`), the hex code (`foregroundColor`, `textStyle`) and the
  /// corners (`borderRadius`).
  final RawStyle? style;

  @override
  State<HologramColorPicker> createState() => _HologramColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('value', value));
  }
}

class _HologramColorPickerState extends State<HologramColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_moved);
  bool _syncing = false;

  void _moved() {
    if (_syncing) return;
    final next = _controller.color;
    if (next != widget.value) widget.onChanged(next);
    setState(() {});
  }

  @override
  void didUpdateWidget(HologramColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _syncing = true;
      _controller.value = HSVColor.fromColor(widget.value);
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.colorPickerStyle];
    final rest = RawStyleOf(layers, const {});
    final radius = hologramRadiusOf(rest, theme.controlRadius);
    final ring = rest.sideColor ?? c.light;

    final rim = c.light.withValues(alpha: 0.55);
    final checker = c.isNight
        ? (const Color(0xFF3A3F46), const Color(0xFF24282E))
        : (const Color(0xFFD9DCE1), const Color(0xFFF4F5F7));
    final rtl = Directionality.of(context) == TextDirection.rtl;

    // A strip of [colors] along it, over the checker where it is clear.
    Widget strip(List<Color> colors, {bool clear = false}) => SizedBox(
      height: 14,
      child: _TrueColorBox(
        _TrueColor(
          radius: 7,
          rim: rim,
          checker: clear ? checker : null,
          across: rtl ? colors.reversed.toList() : colors,
        ),
      ),
    );

    // A ring of light round [fill]; its emitter beam lit under it while the
    // keys hold it.
    Widget thumb(Set<WidgetState> states, Color fill) => SizedBox.square(
      dimension: 22,
      child: HologramLightPaint(
        painter: (canvas, rect, pen) {
          final o = rect.center;
          final held =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          final hovered = states.contains(WidgetState.hovered);
          canvas.drawCircle(o, 7, Paint()..color = fill.withValues(alpha: 1));
          pen.line(
            canvas,
            Path()..addOval(Rect.fromCircle(center: o, radius: 8.5)),
            ring,
            width: held ? 3 : 2.25,
            hot: held || hovered,
          );
          if (states.contains(WidgetState.focused)) {
            pen.emitter(
              canvas,
              Offset(o.dx - 8, rect.bottom - 0.5),
              Offset(o.dx + 8, rect.bottom - 0.5),
              c.light,
              lit: true,
            );
          }
        },
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: 180,
        areaBuilder: (context, area) {
          final pure = HSVColor.fromAHSV(1, area.color.hue, 1, 1).toColor();
          final ltr = Directionality.of(context) == TextDirection.ltr;
          return _TrueColorBox(
            _TrueColor(
              radius: radius,
              rim: rim,
              across: ltr
                  ? [const Color(0xFFFFFFFF), pure]
                  : [pure, const Color(0xFFFFFFFF)],
              down: const [Color(0x00000000), Color(0xFF000000)],
            ),
          );
        },
        areaThumbBuilder: (context, area) =>
            thumb(area.states, area.color.toColor()),
        trackBuilder: (context, channel, color) =>
            channel == RawColorChannel.hue
            ? strip(_hues)
            : strip([
                color.withAlpha(0).toColor(),
                color.withAlpha(1).toColor(),
              ], clear: true),
        thumbBuilder: (context, states) => thumb(states, _controller.color),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              part,
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: _TrueColorBox(
                    _TrueColor(
                      radius: math.min(radius, 8),
                      rim: rim,
                      checker: checker,
                      fill: _controller.color,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _controller.hex,
                  style: theme.textTheme.body
                      .merge(rest.textStyle)
                      .copyWith(color: rest.foregroundColor ?? c.ink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// The hue strip's run, red round to red.
final _hues = [
  for (var i = 0; i < 6; i++) HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
  const Color(0xFFFF0000),
];

// True colours, not light, in a box with rounded corners: a run [across] it
// and one [down] over that, or a [fill], over a [checker] where they are
// clear, under a thin rim of the look's light. Its own layer, painted again
// only when what it shows changes: a thumb moving over it does not repaint
// it.
class _TrueColorBox extends StatelessWidget {
  const _TrueColorBox(this.painter);

  final _TrueColor painter;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: painter, size: Size.infinite),
  );
}

class _TrueColor extends CustomPainter {
  const _TrueColor({
    required this.radius,
    required this.rim,
    this.checker,
    this.across = const [],
    this.down = const [],
    this.fill,
  });

  final double radius;
  final Color rim;
  final (Color, Color)? checker;
  final List<Color> across;
  final List<Color> down;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (checker case (final dark, final light)) {
      canvas
        ..save()
        ..clipRRect(shape)
        ..drawRect(rect, Paint()..color = light);
      const s = 6.0;
      final squares = Path();
      for (var y = 0; y * s < size.height; y++) {
        for (var x = 0; x * s < size.width; x++) {
          if ((x + y).isEven) {
            squares.addRect(Rect.fromLTWH(x * s, y * s, s, s));
          }
        }
      }
      canvas
        ..drawPath(squares, Paint()..color = dark)
        ..restore();
    }
    if (across.isNotEmpty) {
      canvas.drawRRect(
        shape,
        Paint()..shader = LinearGradient(colors: across).createShader(rect),
      );
    }
    if (down.isNotEmpty) {
      canvas.drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: down,
          ).createShader(rect),
      );
    }
    if (fill case final fill?) {
      canvas.drawRRect(shape, Paint()..color = fill);
    }
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = rim,
    );
  }

  @override
  bool shouldRepaint(_TrueColor old) =>
      radius != old.radius ||
      rim != old.rim ||
      checker != old.checker ||
      fill != old.fill ||
      !listEquals(across, old.across) ||
      !listEquals(down, old.down);
}

// [builder] told whether a pointer is down on it.
class _Held extends StatefulWidget {
  const _Held({required this.builder});

  final Widget Function(BuildContext context, bool held) builder;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  bool _held = false;

  void _set(bool held) {
    if (held != _held) setState(() => _held = held);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: widget.builder(context, _held),
  );
}

/// A ruler: a value picked on a scale of ticks of light that scrolls under
/// a fixed beam, the value written over it. A tick a step, a longer one
/// every [majorEvery] steps, numbered where there is room. A drag or a
/// fling moves it; the keys work it as a slider, the field's emitter beam
/// lit while they hold it.
///
/// ```dart
/// HologramRulerPicker(value: kg, min: 30, max: 200, semanticLabel: 'Weight', onChanged: (v) => setState(() => kg = v))
/// ```
///
/// {@category Parts}
class HologramRulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const HologramRulerPicker({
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
    this.style,
  });

  /// The picked value.
  final double value;

  /// Called with the value as it moves; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The step between ticks.
  final double step;

  /// How many steps between long ticks.
  final int majorEvery;

  /// How a value is written; null: the locale's decimal.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Overrides, over [HologramThemeData.rulerPickerStyle], for each state:
  /// the field's and the beam's light (`sideColor`), the ticks
  /// (`iconColor`), the value (`foregroundColor`, `textStyle`) and the
  /// corners (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.rulerPickerStyle];
    final enabled = onChanged != null;
    final caption = theme.textTheme.caption;
    final figures = _lineOf(context, caption);
    final scaleHeight = 6 + 18 + 4 + figures + 6;
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    const spacing = 10.0;
    double wide(String number) {
      final line = TextPainter(
        text: TextSpan(text: number, style: caption),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = line.width + 10;
      line.dispose();
      return w;
    }

    // A number at every so many long ticks, so the widest keeps clear of
    // the next.
    final widest = [
      for (var i = 0; i < 4; i++)
        wide(written(math.min(max, min + i * majorEvery * step))),
      wide(written(max)),
    ].reduce(math.max);
    final every = math.max(1, (widest / (spacing * majorEvery)).ceil());
    bool numbered(RawRulerTickDetails tick) =>
        tick.isMajor &&
        ((tick.value - min) / (step * majorEvery)).round() % every == 0;
    var room = double.infinity;
    bool whole(RawRulerTickDetails tick) =>
        tick.distance.abs() + wide(tick.label) / 2 <= room;
    final rest = RawStyleOf(layers, const {});
    final radius = hologramRadiusOf(rest, theme.controlRadius);
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: spacing,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      tickBuilder: (context, tick) {
        final ink = !enabled ? c.inkFaint : (rest.iconColor ?? c.inkMuted);
        // Ticks dim toward the field's ends.
        final near = room.isFinite
            ? (1 - (tick.distance.abs() / room)).clamp(0.0, 1.0)
            : 1.0;
        final strength = 0.35 + 0.6 * math.sqrt(near);
        return SizedBox(
          height: scaleHeight,
          child: Column(
            children: [
              const SizedBox(height: 6),
              SizedBox(
                width: 2,
                height: tick.isMajor ? 18 : 9,
                child: HologramLightPaint(
                  painter: (canvas, rect, pen) => pen.line(
                    canvas,
                    Path()
                      ..moveTo(rect.center.dx, rect.top)
                      ..lineTo(rect.center.dx, rect.bottom),
                    ink,
                    width: tick.isMajor ? 1.5 : 1,
                    strength: strength,
                    cap: StrokeCap.butt,
                  ),
                ),
              ),
              if (numbered(tick) && whole(tick)) ...[
                const SizedBox(height: 4),
                // A number wider than its tick's slot stands past it whole.
                OverflowBox(
                  maxWidth: double.infinity,
                  fit: OverflowBoxFit.deferToChild,
                  child: Text(
                    tick.label,
                    maxLines: 1,
                    style: caption.copyWith(
                      color: enabled
                          ? Color.lerp(c.inkFaint, c.inkMuted, near)
                          : c.inkFaint,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
      builder: (context, details, scale) {
        final look = RawStyleOf(layers, details.states);
        final beam = look.sideColor ?? c.light;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              details.label,
              style: theme.textTheme.title
                  .merge(look.textStyle)
                  .copyWith(
                    color: hologramWords(
                      theme,
                      details.states,
                      look.foregroundColor ?? c.ink,
                    ),
                  ),
            ),
            const SizedBox(height: 6),
            HologramSurface(
              kind: HologramSurfaceKind.box,
              states: details.states,
              color: look.sideColor,
              radius: radius,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.max(6, radius * 0.6),
                ),
                child: SizedBox(
                  height: scaleHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, box) {
                            room = box.maxWidth / 2;
                            return scale;
                          },
                        ),
                      ),
                      if (enabled)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: HologramLightPaint(
                              painter: (canvas, rect, pen) {
                                // The beam: a hot line over the value, down
                                // from under the field's rim to past the
                                // long ticks.
                                final x = rect.center.dx;
                                pen.line(
                                  canvas,
                                  Path()
                                    ..moveTo(x, rect.top + 4)
                                    ..lineTo(x, rect.top + 6 + 22),
                                  beam,
                                  width: 2.5,
                                  hot: true,
                                  cap: StrokeCap.round,
                                );
                              },
                            ),
                          ),
                        ),
                    ],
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
      ..add(DoubleProperty('max', max, defaultValue: 100));
  }
}

/// A dial: a value picked round an arc, as a thermostat or a volume knob. A
/// round knob of light in the middle, a notch on it pointing at the value
/// and the value written in it; an arc of light round it lit up to the
/// value. A press or a drag points it; the keys work it as a slider, the
/// knob's emitter beam lit while they hold it.
///
/// ```dart
/// HologramDialPicker(value: heat, min: 10, max: 30, step: 0.5, semanticLabel: 'Temperature', onChanged: (v) => setState(() => heat = v))
/// ```
///
/// {@category Parts}
class HologramDialPicker extends StatelessWidget {
  /// A dial at [value].
  const HologramDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 160,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  });

  /// The picked value.
  final double value;

  /// Called with the value as it moves; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The step it settles on.
  final double step;

  /// How many ticks the arc carries.
  final int tickCount;

  /// Its width and height at 100% text; it grows with the text.
  final double size;

  /// How a value is written; null: the locale's decimal.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Overrides, over [HologramThemeData.dialPickerStyle], for each state:
  /// the arc's and the knob's light (`sideColor`) and the value
  /// (`foregroundColor`, `textStyle`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.dialPickerStyle];
    final enabled = onChanged != null;
    final d = size * _grown(context);
    // The dial's box is the dial alone: a press is read round its middle.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: d,
        child: RawDialPicker(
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
          builder: (context, dial) {
            final look = RawStyleOf(layers, dial.states);
            final lit = look.sideColor ?? c.light;
            final held =
                dial.states.contains(WidgetState.dragged) ||
                dial.states.contains(WidgetState.pressed);
            final knob = (d * 0.6).roundToDouble();
            // The whole square, arc and all, takes the press: the handle
            // round it gives loose room.
            return SizedBox.square(
              dimension: d,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: HologramLightPaint(
                      painter: (canvas, rect, pen) {
                        final o = rect.center;
                        final r = d / 2 - 8;
                        final ring = Rect.fromCircle(center: o, radius: r);
                        pen.line(
                          canvas,
                          Path()
                            ..addArc(ring, dial.startAngle, dial.sweepAngle),
                          enabled ? c.light : c.inkFaint,
                          width: 3,
                          strength: 0.3,
                          cap: StrokeCap.round,
                        );
                        final run = dial.valueAngle - dial.startAngle;
                        if (enabled && run.abs() > 1e-3) {
                          pen.line(
                            canvas,
                            Path()..addArc(ring, dial.startAngle, run),
                            lit,
                            width: 3,
                            hot: held,
                            cap: StrokeCap.round,
                          );
                        }
                        for (final tick in dial.ticks) {
                          final a = dial.angleOf(tick.value);
                          final u = Offset(math.cos(a), math.sin(a));
                          pen.line(
                            canvas,
                            Path()
                              ..moveTo(
                                o.dx + u.dx * (r + 4),
                                o.dy + u.dy * (r + 4),
                              )
                              ..lineTo(
                                o.dx + u.dx * (r + 7),
                                o.dy + u.dy * (r + 7),
                              ),
                            c.inkMuted,
                            width: 1.25,
                            strength: 0.8,
                            cap: StrokeCap.butt,
                          );
                        }
                      },
                    ),
                  ),
                  HologramSurface(
                    kind: HologramSurfaceKind.knob,
                    states: {...dial.states, if (held) WidgetState.pressed},
                    color: look.sideColor,
                    radius: knob / 2,
                    child: SizedBox.square(
                      dimension: knob,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: HologramLightPaint(
                              painter: (canvas, rect, pen) {
                                // The notch: a short line from near the
                                // knob's rim toward its middle.
                                final o = rect.center;
                                final a = dial.valueAngle;
                                final u = Offset(math.cos(a), math.sin(a));
                                final outer = knob / 2 - 6;
                                final inner = knob / 2 - 16;
                                pen.line(
                                  canvas,
                                  Path()
                                    ..moveTo(
                                      o.dx + u.dx * inner,
                                      o.dy + u.dy * inner,
                                    )
                                    ..lineTo(
                                      o.dx + u.dx * outer,
                                      o.dy + u.dy * outer,
                                    ),
                                  enabled ? lit : c.inkFaint,
                                  width: 2.5,
                                  hot: enabled,
                                  cap: StrokeCap.round,
                                );
                              },
                            ),
                          ),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(knob * 0.2),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  dial.label,
                                  maxLines: 1,
                                  style: theme.textTheme.title
                                      .merge(look.textStyle)
                                      .copyWith(
                                        color: enabled
                                            ? look.foregroundColor ?? c.ink
                                            : c.inkFaint,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100));
  }
}
