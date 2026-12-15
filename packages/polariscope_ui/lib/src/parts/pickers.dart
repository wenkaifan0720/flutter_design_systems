import 'dart:math' as math;

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// A strip of plastic marked like a ruler that slides under a fixed
/// pointer: dragged, flung, or stepped with the arrow keys. It reads its
/// value above the strip.
///
/// {@category Inputs}
class PolariscopeRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] standing at [value].
  const PolariscopeRulerPicker({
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
  });

  /// The value under the pointer.
  final double value;

  /// Called with each new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The value between two marks.
  final double step;

  /// Every how many marks a long, numbered one stands.
  final int majorEvery;

  /// How a value reads, above the strip and to a screen reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final scaler = MediaQuery.textScalerOf(context);
    final caption = theme.textTheme.caption.copyWith(
      color: enabled ? c.inkSoft : c.annealedInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final strip = 30 + scaler.scale(12) * 1.4 + 8;
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: 10,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      tickBuilder: (context, tick) => SizedBox(
        height: strip,
        child: Column(
          children: [
            const Gap(8),
            Container(
              width: tick.isMajor ? 1.5 : 1,
              height: tick.isMajor ? 18 : 9,
              color: enabled
                  ? (tick.isMajor ? c.inkSoft : c.rule)
                  : c.annealedInk,
            ),
            if (tick.isMajor) ...[
              const Gap(4),
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(tick.label, style: caption, maxLines: 1),
              ),
            ],
          ],
        ),
      ),
      builder: (context, details, scale) {
        final pressed =
            details.states.contains(WidgetState.pressed) ||
            details.states.contains(WidgetState.dragged);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              details.label,
              style: theme.textTheme.title.copyWith(
                color: enabled ? c.ink : c.annealedInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const Gap(8),
            SizedBox(
              height: strip,
              child: Moulding(
                mould: Mould(
                  ground: enabled ? groundOf(context) : c.annealed,
                  radius: 14,
                  annealed: !enabled,
                ),
                // Wherever the finger holds the strip, the plastic takes
                // the load: a drag pulls the stress along with it.
                pressed: pressed ? null : false,
                focused: focusedIn(details.states),
                enabled: enabled,
                child: Padding(
                  // The marks keep to the strip's straight run, clear of
                  // its rounded ends.
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Stack(
                    children: [
                      Positioned.fill(child: scale),
                      // The marks fade into the plastic towards the ends
                      // instead of stopping at a hard edge.
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _FadePainter(
                              color: enabled ? groundOf(context) : c.annealed,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _PointerPainter(
                              color: enabled ? c.key : c.annealedInk,
                            ),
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
}

/// The marks fade into the face towards the window's ends: drawn over them
/// in the face's own ground, inside the rim (never over it), and dense
/// enough at the very end that a figure half out of the window does not read
/// as a whole one.
class _FadePainter extends CustomPainter {
  _FadePainter({required this.color});

  final Color color;

  /// How far in from the strip's edge the rim reaches.
  static const _rim = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    const w = 48.0;
    const stops = [0.0, 0.3, 1.0];
    final clear = color.withValues(alpha: 0);
    final h = size.height - 2 * _rim;
    final start = Rect.fromLTWH(0, _rim, w, h);
    final end = Rect.fromLTWH(size.width - w, _rim, w, h);
    canvas
      ..drawRect(
        start,
        Paint()
          ..shader = LinearGradient(
            colors: [color, color, clear],
            stops: stops,
          ).createShader(start),
      )
      ..drawRect(
        end,
        Paint()
          ..shader = LinearGradient(
            colors: [clear, color, color],
            stops: const [0.0, 0.7, 1.0],
          ).createShader(end),
      );
  }

  @override
  bool shouldRepaint(_FadePainter old) => old.color != color;
}

class _PointerPainter extends CustomPainter {
  _PointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final p = Paint()..color = color;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 1.5, 4, 3, 26),
          const Radius.circular(1.5),
        ),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(x - 6, 2)
          ..lineTo(x + 6, 2)
          ..lineTo(x, 9)
          ..close(),
        p,
      );
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

/// A knob turned round an arc of marks: dragged round, or stepped with the
/// arrow keys. Its value reads in its middle.
///
/// {@category Inputs}
class PolariscopeDialPicker extends StatelessWidget {
  static const _tickScale = 1.3;

  /// A dial from [min] to [max] standing at [value].
  const PolariscopeDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 180,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
  });

  /// The value the knob points to.
  final double value;

  /// Called with each new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How far a key steps it.
  final double step;

  /// How many numbered marks the arc carries.
  final int tickCount;

  /// The dial's width and height.
  final double size;

  /// How a value reads, in the middle and to a screen reader.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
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
      builder: (context, details) {
        final pressed =
            details.states.contains(WidgetState.pressed) ||
            details.states.contains(WidgetState.dragged);
        final r = size / 2;
        final band = size * 0.15;
        final span = details.max - details.min;
        double angleOf(double v) =>
            details.startAngle +
            details.sweepAngle * (span == 0 ? 0 : (v - details.min) / span);
        // The bezel: a ring of plastic the marks are printed round. Its
        // moulding holds the whole dial, the figures and the value too: a
        // press or a drag anywhere on it loads the bezel, and the load
        // follows the pointer.
        return SizedBox.square(
          dimension: size,
          child: Moulding(
            mould: Mould(
              ground: enabled ? groundOf(context) : c.annealed,
              shape: MouldShape.ring,
              ringInner: r - band,
              annealed: !enabled,
            ),
            pressed: pressed ? null : false,
            focused: focusedIn(details.states),
            enabled: enabled,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialPainter(
                      start: details.startAngle,
                      sweep: details.sweepAngle,
                      at: details.valueAngle,
                      radius: r - band / 2,
                      width: 4,
                      groove: enabled
                          ? (c.isDay
                                ? c.inkSoft.withValues(alpha: 0.7)
                                : c.rule)
                          : c.annealed,
                      fill: enabled ? c.key : c.annealedInk,
                    ),
                  ),
                ),
                // A small dial keeps its middle for the value alone.
                if (size >= 150)
                  for (final t in details.ticks)
                    _tickLabel(
                      context,
                      t.label,
                      angleOf(t.value),
                      r - band,
                      r,
                      enabled,
                    ),
                Center(
                  child: Text(
                    details.label,
                    style: theme.textTheme.title.copyWith(
                      color: enabled ? c.ink : c.annealedInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// A mark's figure printed inside the bezel at [angle], [inner] from the
  /// middle. The figures grow with the text, up to what the dial's face
  /// holds: the value in the middle and the semantics carry the full size.
  Widget _tickLabel(
    BuildContext context,
    String label,
    double angle,
    double inner,
    double r,
    bool enabled,
  ) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _tickScale);
    final style = theme.textTheme.caption.copyWith(
      color: enabled ? c.inkSoft : c.annealedInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Clear of the bezel by a gap, wherever it sits: the figure's box is
    // placed so its farthest corner stays 4 px inside the bezel. For a box
    // of w by h centred `at` out along the angle, that corner's squared
    // distance from the middle is at² + 2·at·reach + (w² + h²)/4, reach
    // being how far the box reaches out along the radius.
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    final reach =
        (math.cos(angle) * size.width / 2).abs() +
        (math.sin(angle) * size.height / 2).abs();
    final edge = inner - scaler.scale(4);
    final at =
        -reach +
        math.sqrt(
          math.max(
            0.0,
            reach * reach -
                (size.width * size.width + size.height * size.height) / 4 +
                edge * edge,
          ),
        );
    final p = Offset(r + at * math.cos(angle), r + at * math.sin(angle));
    return Positioned(
      left: p.dx,
      top: p.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          textScaler: scaler,
          style: style,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.radius,
    required this.width,
    required this.groove,
    required this.fill,
  });

  final double start;
  final double sweep;
  final double at;
  final double radius;
  final double width;
  final Color groove;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: o, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawArc(rect, start, sweep, false, line..color = groove)
      ..drawArc(rect, start, at - start, false, line..color = fill)
      ..drawCircle(
        o + Offset(math.cos(at), math.sin(at)) * radius,
        8,
        Paint()..color = fill,
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.radius != radius ||
      old.groove != groove ||
      old.fill != fill;
}

/// A colour chosen on a field of shades for the current hue, a hue strip,
/// and, with [showAlpha], an opacity strip. Each handle takes the arrow
/// keys; the colour reads as a hex code under them.
///
/// {@category Inputs}
class PolariscopeColorPicker extends StatefulWidget {
  /// A picker holding [value].
  const PolariscopeColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
  });

  /// The colour.
  final Color value;

  /// Called with each new colour.
  final ValueChanged<Color> onChanged;

  /// Whether it offers an opacity strip.
  final bool showAlpha;

  @override
  State<PolariscopeColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<PolariscopeColorPicker> {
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
  void didUpdateWidget(PolariscopeColorPicker old) {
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
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const strip = 18.0;
    return RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      areaHeight: 160,
      areaBuilder: (context, area) => _ColorArea(hue: area.color.hue),
      areaThumbBuilder: (context, area) =>
          _Handle(states: area.states, color: area.color.toColor()),
      trackBuilder: (context, channel, color) => SizedBox(
        height: strip,
        child: CustomPaint(
          painter: _StripPainter(
            channel: channel,
            color: color,
            rtl: rtl,
            checker: c.rule,
            ground: c.stage,
          ),
        ),
      ),
      thumbBuilder: (context, states) =>
          _Handle(states: states, color: _controller.color),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p) in parts.indexed) ...[
            if (i > 0) Gap(i == 1 ? 14 : 10),
            p,
          ],
          const Gap(12),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _controller.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.rule),
                ),
              ),
              const Gap(10),
              Text(
                _controller.hex,
                style: theme.textTheme.body.copyWith(
                  color: c.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Saturation grows rightward in either direction: ui_core's area is not
/// mirrored right to left, and places its thumb so.
class _ColorArea extends StatelessWidget {
  const _ColorArea({required this.hue});

  final double hue;

  @override
  Widget build(BuildContext context) {
    final pure = HSVColor.fromAHSV(1, hue, 1, 1).toColor();
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(colors: [white, pure]),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [black.withValues(alpha: 0), black],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter({
    required this.channel,
    required this.color,
    required this.rtl,
    required this.checker,
    required this.ground,
  });

  final RawColorChannel channel;
  final HSVColor color;
  final bool rtl;
  final Color checker;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    final List<Color> colors;
    if (channel == RawColorChannel.hue) {
      colors = [
        for (var i = 0; i <= 6; i++)
          HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
      ];
    } else {
      // Opacity shows over a checker, so a clear end reads as clear.
      canvas
        ..save()
        ..clipRRect(rr)
        ..drawRect(rect, Paint()..color = ground);
      final cell = size.height / 2;
      final p = Paint()..color = checker;
      for (var x = 0.0; x < size.width; x += cell) {
        for (var y = 0.0; y < size.height; y += cell) {
          if (((x / cell).round() + (y / cell).round()).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), p);
          }
        }
      }
      canvas.restore();
      colors = [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          colors: rtl ? colors.reversed.toList() : colors,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.channel != channel ||
      old.color != color ||
      old.rtl != rtl ||
      old.checker != checker ||
      old.ground != ground;
}

/// A colour picker's handle: a clear disc with the colour printed inside.
class _Handle extends StatelessWidget {
  const _Handle({required this.states, required this.color});

  final Set<WidgetState> states;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    const d = 26.0;
    return Center(
      child: SizedBox.square(
        dimension: d,
        child: Moulding(
          mould: Mould(
            ground: c.raised,
            radius: d / 2,
            // The swatch is the colour picked: a press or the focus tint
            // shows through it as lighter and deeper bands, never another hue.
            print: MouldPrint(
              color: color.withValues(alpha: 1),
              inset: 6,
              keepsHue: true,
            ),
          ),
          pressed: pressedIn(states) || states.contains(WidgetState.dragged),
          focused: focusedIn(states),
          core: 8,
        ),
      ),
    );
  }
}

/// A wheel picker's column, as [PolariscopeWheelPicker] takes it.
typedef PolariscopeWheelColumn = RawPickerColumn;

/// Drums of choices turned under a lens: flung, dragged, or stepped with the
/// arrow keys in the column that has focus. Each column is heard on its own.
///
/// {@category Inputs}
class PolariscopeWheelPicker extends StatelessWidget {
  /// Drums of [columns] standing at [selection].
  const PolariscopeWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
  });

  /// The drums.
  final List<PolariscopeWheelColumn> columns;

  /// Each drum's chosen index.
  final List<int> selection;

  /// Called with each new choice; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How many items each drum shows.
  final int visibleItemCount;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final extent = math.max(
      40.0,
      MediaQuery.textScalerOf(context).scale(16) * 1.4 + 14,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: extent,
      visibleItemCount: visibleItemCount,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: theme.textTheme.body.copyWith(
            color: !enabled || !item.enabled
                ? c.annealedInk
                : item.selected
                ? c.ink
                : c.inkSoft,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontVariations: [FontVariation.weight(item.selected ? 600 : 460)],
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => PointerHeld(
        enabled: enabled,
        // The lens: a clear key across the drum's middle row that takes the
        // column's focus and the finger's load. It hears the pointer over
        // the whole drum: a mouse or a finger on the drum loads the lens
        // where it is, kept to the lens.
        builder: (context, held) => Moulding(
          mould: Mould(
            ground: enabled ? groundOf(context) : c.annealed,
            radius: 10,
            residual: 0.6,
            annealed: !enabled,
          ),
          insets: EdgeInsets.symmetric(
            vertical: extent * (visibleItemCount - 1) / 2,
          ),
          pressed:
              held ||
              details.states.contains(WidgetState.dragged) ||
              pressedIn(details.states),
          focused: focusedIn(details.states),
          enabled: enabled,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: wheel,
              ),
              // The drum turns away into the ground: rows fade out as
              // they fold over its top and bottom, never sliced at its
              // edge.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DrumFadePainter(
                      color: enabled ? groundOf(context) : c.annealed,
                      lens: extent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      layoutBuilder: (context, list) => Row(
        children: [
          for (final (i, col) in list.indexed) ...[
            if (i > 0) const Gap(6),
            Expanded(child: col),
          ],
        ],
      ),
    );
  }
}

class _DrumFadePainter extends CustomPainter {
  _DrumFadePainter({required this.color, required this.lens});

  final Color color;

  /// The lens's height, which stays clear with a row either side of it.
  final double lens;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = (size.height - lens) / 2 - lens * 0.3;
    if (reach <= 0) return;
    final clear = color.withValues(alpha: 0);
    final top = Rect.fromLTWH(0, 0, size.width, reach);
    final bottom = Rect.fromLTWH(0, size.height - reach, size.width, reach);
    canvas
      ..drawRect(
        top,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color, clear],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(top),
      )
      ..drawRect(
        bottom,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [clear, color, color],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(bottom),
      );
  }

  @override
  bool shouldRepaint(_DrumFadePainter old) =>
      old.color != color || old.lens != lens;
}
