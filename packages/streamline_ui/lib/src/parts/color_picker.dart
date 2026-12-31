import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pickers.dart';

/// A colour that a [StreamlineColorPicker] offers.
///
/// {@category Inputs}
@immutable
class StreamlineSwatch {
  /// [color] with the name [label].
  const StreamlineSwatch({required this.color, required this.label});

  /// The colour.
  final Color color;

  /// The name, which a screen reader reads.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is StreamlineSwatch && other.color == color && other.label == label;

  @override
  int get hashCode => Object.hash(color, label);
}

/// A colour picker: an area for saturation and brightness, a slider for the hue
/// and, with [showAlpha], one for the opacity. Below them it shows the colour
/// and its code, and [swatches] to choose from.
///
/// Drag a knob or press where it should go; the arrow keys move the one with
/// the focus. The sliders are mirrored where text runs from right to left, the
/// area isn't.
///
/// ```dart
/// StreamlineColorPicker(
///   value: livery,
///   onChanged: (c) => setState(() => livery = c),
///   swatches: const [
///     StreamlineSwatch(color: Color(0xFFB3261E), label: 'Signal red'),
///     StreamlineSwatch(color: Color(0xFF2F6B5E), label: 'Coach green'),
///   ],
/// )
/// ```
///
/// {@category Inputs}
class StreamlineColorPicker extends StatefulWidget {
  /// A colour picker with [value].
  const StreamlineColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.swatches = const [],
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with each new colour.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be changed.
  final bool showAlpha;

  /// Colours to choose from, below the sliders.
  final List<StreamlineSwatch> swatches;

  /// Its style, over [StreamlineThemeData.colorPickerStyle]. Uses only its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  State<StreamlineColorPicker> createState() => _ColorPickerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('value', value))
      ..add(
        FlagProperty(
          'showAlpha',
          value: showAlpha,
          ifTrue: 'showAlpha',
          defaultValue: false,
        ),
      )
      ..add(IterableProperty<StreamlineSwatch>('swatches', swatches));
  }
}

class _ColorPickerState extends State<StreamlineColorPicker> {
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
  void didUpdateWidget(StreamlineColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _syncing = true;
      _controller.color = widget.value;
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

  static const double _knob = 13.5;

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    StreamlineTheme.of(context).colorPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineColorPicker);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final color = _controller.color;
    final opaque = color.withValues(alpha: 1);
    Widget knob(Set<WidgetState> states, {bool onPlate = false}) => Center(
      child: SizedBox.square(
        dimension: 2 * _knob,
        child: MetalPart(
          states: {
            ...states,
            if (states.contains(WidgetState.dragged)) WidgetState.pressed,
          },
          paint: (c, s, v) =>
              _capped(c, m, s.center(Offset.zero), opaque, v, onPlate: onPlate),
        ),
      ),
    );
    // Its parts are one after the other for the keyboard, whatever stands
    // beside it.
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: RawColorPicker(
        controller: _controller,
        showAlpha: widget.showAlpha,
        areaHeight: 168,
        areaBuilder: (context, area) =>
            StreamlinePaint(painter: _Plate(m, seated, area.color.hue)),
        areaThumbBuilder: (context, area) => knob(area.states, onPlate: true),
        trackBuilder: (context, channel, hsv) => SizedBox(
          height: 14,
          child: StreamlinePaint(
            painter: _Slot(m, seated, channel, hsv, rtl: rtl),
          ),
        ),
        thumbBuilder: (context, states) => knob(states),
        layoutBuilder: (context, parts) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The plate's frame stands round the colours, which run to its
            // edge.
            // A mouse over the plate or a track lights its knob.
            Padding(
              padding: const EdgeInsets.all(_Plate.frame),
              child: PartHover(child: parts.first),
            ),
            const Gap(12),
            for (final part in parts.skip(1)) PartHover(child: part),
            const Gap(10),
            Row(
              children: [
                SizedBox(
                  width: 52,
                  height: 30,
                  child: StreamlinePaint(painter: _Shown(m, seated, color)),
                ),
                const Gap(10),
                Flexible(
                  child: ReadingWindow(
                    kind: StreamlineColorPicker,
                    // As wide as any code, so that it keeps still under a
                    // drag.
                    widest: [widget.showAlpha ? '#DDDDDDDD' : '#DDDDDD'],
                    // A colour's code reads left to right everywhere.
                    child: Text(
                      _controller.hex,
                      maxLines: 1,
                      softWrap: false,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.swatches.isNotEmpty) ...[
              const Gap(14),
              RadioGroup<StreamlineSwatch>(
                groupValue: widget.swatches
                    .where((s) => s.color == widget.value)
                    .firstOrNull,
                onChanged: (s) {
                  if (s != null) _controller.color = s.color;
                },
                child: RawRadioGroupTraversal<StreamlineSwatch>(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final s in widget.swatches) _SwatchKey(s)],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Draws a knob at [o] with [color] on it.
///
/// On the area it can stand on any colour, so the focus light round it has a
/// dark rim there.
void _capped(
  Canvas c,
  Metal m,
  Offset o,
  Color color,
  PV v, {
  bool onPlate = false,
}) {
  const r = _ColorPickerState._knob;
  const cap = r * 0.66;
  if (onPlate && v.focus > 0) {
    const out = r + 15;
    const shade = Color(0xFF1A0F04);
    const pale = Color(0xFFFFE2A6);
    c.disc(
      o,
      out,
      radial(
        o,
        out,
        [
          withA(pale, v.focus),
          withA(pale, v.focus),
          withA(m.focusLamp, 0.9 * v.focus),
          withA(shade, 0.62 * v.focus),
          withA(shade, 0),
        ],
        const [0, (r + 2.5) / out, (r + 5) / out, (r + 8) / out, 1],
      ),
    );
  }
  m.knurled(
    c,
    o,
    r,
    onPlate ? PV(press: v.press, enabled: v.enabled, touch: v.touch) : v,
  );
  final face = stadium(Rect.fromCircle(center: o, radius: cap));
  c
    ..rrect(face, Ink(color))
    ..rrect(face, Ink(const Color(0x80101418)), stroke: 1);
}

/// The area for one hue: more saturated to the right, darker toward the bottom.
class _Plate extends CustomPainter {
  _Plate(this.m, this.seated, this.hue);

  final Metal m;
  final bool seated;
  final double hue;

  static const double frame = 3.4;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    final outer = rr(r.inflate(frame), m.corner(10));
    m.frame(c, outer, frame, seated);
    final face = outer.deflate(frame);
    final pure = HSVColor.fromAHSV(1, hue, 1, 1).toColor();
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    c
      ..rrect(face, hgrad(r, [white, pure]))
      ..rrect(face, vgrad(r, [black.withValues(alpha: 0), black]));
    innerShadowTop(c, face, 1.6, const Color(0x4D000000));
  }

  @override
  bool shouldRepaint(_Plate old) =>
      old.m != m || old.seated != seated || old.hue != hue;
}

/// The slot of a slider, with its colours.
class _Slot extends CustomPainter {
  _Slot(this.m, this.seated, this.channel, this.color, {required this.rtl});

  final Metal m;
  final bool seated;
  final RawColorChannel channel;
  final HSVColor color;
  final bool rtl;

  // Half the room a knob's press takes: the slot is as wide as the plate.
  static const double _beyond = 20;

  @override
  void paint(Canvas c, Size s) {
    // The knob's middle runs from end to end of [s]; the slot goes on under
    // it.
    final r = stadium(Rect.fromLTRB(-_beyond, 0, s.width + _beyond, s.height));
    final glass = seated ? m.seat(c, r) : m.bezel(c, r, 2.4, shadow: 0.5);
    final List<Color> colors;
    if (channel == RawColorChannel.hue) {
      colors = [
        for (var i = 0; i <= 6; i++)
          HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
      ];
    } else {
      _checks(c, glass);
      colors = [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    }
    c.rrect(
      glass,
      hgrad(Offset.zero & s, rtl ? colors.reversed.toList() : colors),
    );
    innerShadowAll(c, glass, 1.8, const Color(0x73000000), dy: 1.2);
  }

  @override
  bool shouldRepaint(_Slot old) =>
      old.m != m ||
      old.seated != seated ||
      old.channel != channel ||
      old.color != color ||
      old.rtl != rtl;
}

/// Draws grey and white squares in [r], behind a colour that can be seen
/// through.
void _checks(Canvas c, RRect r) {
  const cell = 5.0;
  c
    ..save()
    ..clipRRect(r)
    ..drawRect(r.outerRect, fill(const Color(0xFFF2F2F2)));
  final grey = fill(const Color(0xFFB4B4B4));
  for (var y = 0; y * cell < r.height; y++) {
    for (var x = y % 2; x * cell < r.width; x += 2) {
      c.drawRect(
        Rect.fromLTWH(r.left + x * cell, r.top + y * cell, cell, cell),
        grey,
      );
    }
  }
  c.restore();
}

/// The chosen colour.
class _Shown extends CustomPainter {
  _Shown(this.m, this.seated, this.color);

  final Metal m;
  final bool seated;
  final Color color;

  @override
  void paint(Canvas c, Size s) {
    final face = m.frame(c, rr(Offset.zero & s, m.corner(9)), 3.4, seated);
    if (color.a < 1) _checks(c, face);
    c.rrect(face, Ink(color));
    innerShadowTop(c, face, 1.4, const Color(0x40000000));
  }

  @override
  bool shouldRepaint(_Shown old) =>
      old.m != m || old.seated != seated || old.color != color;
}

/// The button of a swatch. It stays down when chosen, with a light on it.
class _SwatchKey extends StatelessWidget {
  const _SwatchKey(this.swatch);

  final StreamlineSwatch swatch;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineColorPicker);
    final color = swatch.color;
    return MergeSemantics(
      child: RawRadioButton<StreamlineSwatch>(
        value: swatch,
        groupRegistry: RadioGroup.maybeOf<StreamlineSwatch>(context),
        enabled: true,
        builder: (context, radio, radioStates) => Semantics(
          label: swatch.label,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: SizedBox.square(
              dimension: 40,
              child: MetalPart(
                states: {
                  ...radioStates,
                  if (radio.downPosition != null) WidgetState.pressed,
                },
                on: (radio.value ?? false) ? 1 : 0,
                onDuration: const Duration(milliseconds: 220),
                onCurve: Curves.easeInOutCubic,
                paint: (c, s, v) => _paint(c, s, v, m, color, seated),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _paint(
    Canvas c,
    Size s,
    PV v,
    Metal m,
    Color color,
    bool seated,
  ) {
    final t = v.on.clamp(0.0, 1.0);
    final seat = m.frame(
      c,
      rr(Offset.zero & s, m.corner(9)),
      3,
      seated,
      focus: v.focus,
    );
    final down = math.max(1.8 * v.press, 2.6 * t);
    final key = seat.shift(Offset(0, down));
    if (color.a < 1) _checks(c, seat);
    c.rrect(
      key,
      vgrad(key.outerRect, [lighten(color, 0.07), color, darken(color, 0.06)]),
      within: seat,
    );
    m.streak(c, key, v, gloss: true, within: seat);
    innerShadowTop(
      c,
      seat,
      1.4 + 1.5 * down,
      Color.fromRGBO(0, 0, 0, 0.26 + 0.1 * down),
    );
    if (t > 0) m.jewel(c, key.center, 4.6 * t, t);
  }
}
