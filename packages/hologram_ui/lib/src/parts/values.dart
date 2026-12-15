import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'localizations.dart';

/// A range's two ends.
///
/// {@category Parts}
typedef HologramRangeValues = RawRangeValues;

/// A slider with two knobs on one thin track of light, the run between them
/// lit. The knobs cannot cross; each is a tab stop the arrow keys step, its
/// emitter beam lit under it while the keys hold it; a press on the track
/// moves the nearer one.
///
/// ```dart
/// HologramRangeSlider(values: hours, max: 24, divisions: 24, startLabel: 'From', endLabel: 'To', onChanged: (v) => setState(() => hours = v))
/// ```
///
/// {@category Parts}
class HologramRangeSlider extends StatefulWidget {
  /// A range slider at [values].
  const HologramRangeSlider({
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
  }) : assert(min < max);

  /// Where the knobs are.
  final HologramRangeValues values;

  /// Called as a knob moves; null turns it off.
  final ValueChanged<HologramRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most value.
  final double max;

  /// How many steps; null for any value.
  final int? divisions;

  /// The least distance between the knobs.
  final double minGap;

  /// Called when a drag starts.
  final ValueChanged<HologramRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<HologramRangeValues>? onChangeEnd;

  /// What a screen reader calls the lower knob.
  final String? startLabel;

  /// What a screen reader calls the upper knob.
  final String? endLabel;

  /// A value's words for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Overrides, over [HologramThemeData.rangeSliderStyle], for each state:
  /// the light (`sideColor`).
  final RawStyle? style;

  @override
  State<HologramRangeSlider> createState() => _HologramRangeSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HologramRangeValues>('values', values))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}

class _HologramRangeSliderState extends State<HologramRangeSlider> {
  static const _knob = 20.0;

  // The knob a pointer is down nearest: it lights at the touch, before a
  // drag or the tap's end moves it.
  int? _held;

  void _down(PointerDownEvent event, double width) {
    if (widget.onChanged == null) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final span = math.max(1.0, width - _knob);
    double x(double v) {
      final f = (v - widget.min) / (widget.max - widget.min);
      return _knob / 2 + span * (rtl ? 1 - f : f);
    }

    final dx = event.localPosition.dx;
    final a = (dx - x(widget.values.start)).abs();
    final b = (dx - x(widget.values.end)).abs();
    setState(() => _held = a <= b ? 0 : 1);
  }

  void _up([PointerEvent? _]) {
    if (_held != null) setState(() => _held = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [widget.style, theme.rangeSliderStyle];
    const knob = _knob;
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (context, box) => Listener(
          onPointerDown: (e) => _down(e, box.maxWidth),
          onPointerUp: _up,
          onPointerCancel: _up,
          child: RawRangeSlider(
            values: widget.values,
            onChanged: widget.onChanged,
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            minGap: widget.minGap,
            onChangeStart: widget.onChangeStart,
            onChangeEnd: widget.onChangeEnd,
            startLabel: widget.startLabel,
            endLabel: widget.endLabel,
            semanticFormatterCallback: widget.semanticFormatterCallback,
            // Off, it defers to what is under it: RawRangeSlider's thumbs
            // would show a state cursor unresolved, the click cursor.
            mouseCursor: widget.onChanged == null
                ? MouseCursor.defer
                : hologramCursor(layers),
            // As tall as the row, the knob centred in it: RawRangeSlider
            // lays its row as tall as a thumb, so a thumb shorter than the
            // row would stand at its top, above the track.
            thumbSize: const Size(knob, 40),
            trackBuilder: (context, track) {
              final look = RawStyleOf(layers, const {});
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final quiet = {if (!track.enabled) WidgetState.disabled};
              return LayoutBuilder(
                // RawRangeSlider already sets the track in by half a
                // thumb: its ends are the knobs' ends of travel.
                builder: (context, box) => hologramTrack(
                  width: box.maxWidth,
                  inset: 0,
                  knobs: [track.start, track.end],
                  litFrom: track.start,
                  litTo: track.end,
                  states: quiet,
                  rtl: rtl,
                  color: look.sideColor,
                  knob: knob,
                ),
              );
            },
            thumbBuilder: (context, index, states) {
              final look = RawStyleOf(layers, states);
              return Center(
                child: HologramSurface(
                  kind: HologramSurfaceKind.knob,
                  states: {
                    ...states,
                    if (states.contains(WidgetState.dragged) || index == _held)
                      WidgetState.pressed,
                    if (!states.contains(WidgetState.disabled))
                      WidgetState.selected,
                  },
                  color: look.sideColor,
                  radius: knob / 2,
                  child: const SizedBox.square(dimension: knob),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// A five-pointed star in [box], its top point up.
Path _star(Rect box) {
  final c = box.center;
  final outer = box.shortestSide / 2;
  final inner = outer * 0.48;
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 5;
    final p = c + Offset(math.cos(a), math.sin(a)) * r;
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// A rating: a row of stars drawn in light, lit in the warning tone's gold
/// up to [value], set by a press, a drag or the arrow keys (halves with
/// [allowHalf]). An unlit star is its outline alone. Under a pointer the
/// stars up to it light paler, to show what a press would set; held by the
/// keys, the emitter beam lights under the last lit star. Read-only, it
/// shows any fraction (an average of 3.7).
///
/// ```dart
/// HologramRating(value: stars, onChanged: (v) => setState(() => stars = v), semanticLabel: 'Your rating')
/// ```
///
/// {@category Parts}
class HologramRating extends StatelessWidget {
  /// A rating at [value] of [count].
  const HologramRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// How many stars are lit: 0 to [count].
  final double value;

  /// Called with the new value; null turns it off.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int count;

  /// Whether a star's first half sets a half.
  final bool allowHalf;

  /// Whether it only shows a value.
  final bool readOnly;

  /// A star's box; a target is never smaller than 40 square.
  final double size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [HologramThemeData.ratingStyle], for each state: the
  /// lit stars' light (`sideColor`) and the unlit stars' outline
  /// (`iconColor`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.ratingStyle];
    final interactive = !readOnly && onChanged != null;
    // The star the beam stands under: the last one lit.
    final marked = value <= 0 ? 0 : (value.ceil() - 1).clamp(0, count - 1);
    final box = interactive ? math.max(40.0, size + 8) : size + 4;
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: interactive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final look = RawStyleOf(layers, item.states);
        final off = item.states.contains(WidgetState.disabled);
        final held = item.states.contains(WidgetState.pressed);
        final keys =
            item.states.contains(WidgetState.focused) && item.index == marked;
        final gold = off
            ? c.inkFaint
            : (look.sideColor ?? c.toneLight(HologramTone.warning));
        final rim = off ? c.inkFaint : (look.iconColor ?? c.inkMuted);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return SizedBox(
          width: box,
          height: box,
          child: HologramLightPaint(
            painter: (canvas, rect, pen) {
              final at = Rect.fromCenter(
                center: rect.center - Offset(0, keys ? 2 : 0),
                width: size,
                height: size,
              );
              final star = _star(at.deflate(1));
              final farY = at.top;
              final emitterY = at.bottom;
              // The unlit star: its outline, faint; under a finger the
              // light gathers on it at the touch, before the value moves.
              pen.line(
                canvas,
                star,
                held ? gold : rim,
                width: held ? 1.5 : 1.25,
                strength: held ? 1 : 0.7,
                hot: held,
              );
              final f = item.fill.clamp(0.0, 1.0);
              // The star under a press burns at once, out of the pointer's
              // paler preview: held is the value about to be set.
              final preview = item.isPreview && !held;
              if (f > 0) {
                canvas.save();
                // The lit part of a star, from the reading start.
                final w = at.width * f;
                canvas.clipRect(
                  rtl
                      ? Rect.fromLTRB(
                          at.right - w,
                          rect.top,
                          at.right,
                          rect.bottom,
                        )
                      : Rect.fromLTRB(
                          at.left,
                          rect.top,
                          at.left + w,
                          rect.bottom,
                        ),
                );
                pen.plane(
                  canvas,
                  star,
                  gold,
                  emitterY: emitterY,
                  farY: farY,
                  fill: theme.isNight
                      ? (preview ? 0.2 : 0.4)
                      : (preview ? 0.4 : 0.6),
                  body: preview ? 0.35 : (held ? 1 : 0.85),
                  bloom: preview ? 0.4 : (held ? 1.3 : 0.9),
                );
                pen.line(
                  canvas,
                  star,
                  gold,
                  width: 1.5,
                  strength: preview ? 0.7 : 1,
                  hot: held,
                );
                canvas.restore();
              }
              if (keys) {
                // The keys hold it: its emitter beam lights under it.
                final y = at.bottom + 4;
                pen.emitter(
                  canvas,
                  Offset(at.left + 3, y),
                  Offset(at.right - 3, y),
                  c.light,
                  lit: true,
                );
              }
            },
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count));
  }
}

/// A measure in a known range (disk used, a battery, a week's hours): a
/// row of cells of light lit up to [value]. With [low] and [high] the lit
/// cells speak in the tone of how good the value is: success in the band
/// [optimum] sits in, a warning one band away, danger two away. It is a
/// reading, not progress: nothing moves by itself.
///
/// ```dart
/// HologramMeter(value: 0.82, high: 0.8, optimum: 0.2, semanticLabel: 'Disk used')
/// ```
///
/// {@category Parts}
class HologramMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const HologramMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.height = 12,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max);

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// Where the reading is best; the middle of the range when null.
  final double? optimum;

  /// Its height.
  final double height;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The reading's words for a screen reader; its percentage when null.
  final String? semanticValue;

  /// Overrides, over [HologramThemeData.meterStyle]: the lit cells' light
  /// (`sideColor`, over the tone of how good the value is).
  final RawStyle? style;

  int _band(double v) {
    final lo = low, hi = high;
    if (lo != null && v < lo) return 0;
    if (hi != null && v > hi) return 2;
    return 1;
  }

  /// The tone of the reading: none with no [low] or [high].
  HologramTone? get tone {
    if (low == null && high == null) return null;
    final best = optimum ?? (min + max) / 2;
    return switch ((_band(best) - _band(value)).abs()) {
      0 => HologramTone.success,
      1 => HologramTone.warning,
      _ => HologramTone.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.meterStyle], const {});
    final ink = look.sideColor ?? c.toneLight(tone);
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      container: true,
      label: semanticLabel,
      value:
          semanticValue ??
          RawWidgetsLocalizations.of(context).formatPercent(fraction),
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: HologramLightPaint(
            painter: (canvas, rect, pen) {
              // A cell for each place of a count of a few (8 seats: 8
              // cells), else tenths; fewer where cells would be narrower
              // than the meter is tall. 3 px apart.
              const gap = 3.0;
              final places = max - min;
              final whole =
                  places == places.roundToDouble() &&
                  places >= 2 &&
                  places <= 20;
              int fits(int n) =>
                  (rect.width - gap * (n - 1)) / n >= rect.height ? n : 0;
              final n = [
                if (whole) places.round(),
                10,
                5,
              ].map(fits).firstWhere((n) => n > 0, orElse: () => 4);
              final each = (rect.width - gap * (n - 1)) / n;
              final lit = (n * fraction).round();
              for (var i = 0; i < n; i++) {
                final x = rtl
                    ? rect.right - (i + 1) * each - i * gap
                    : rect.left + i * (each + gap);
                final cell = Path()
                  ..addRRect(
                    RRect.fromRectAndRadius(
                      Rect.fromLTWH(x, rect.top, each, rect.height),
                      const Radius.circular(2),
                    ),
                  );
                final on = i < lit;
                pen.plane(
                  canvas,
                  cell,
                  on ? ink : c.light,
                  emitterY: rect.bottom,
                  farY: rect.top,
                  fill: on
                      ? (theme.isNight ? 0.45 : 0.6)
                      : (theme.isNight ? 0.06 : 0.35),
                  body: on ? 0.9 : 0,
                  edge: on ? 1 : 0.4,
                  bloom: on ? 0.8 : 0,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null));
  }
}

/// Turns a [HologramCarousel] from outside.
///
/// {@category Parts}
typedef HologramCarouselController = RawCarouselController;

/// A carousel: slides in a plane of light that a swipe, the arrow keys or
/// the keys under it turn, one at a time. Under it the previous and next
/// keys and a pip for each slide, the shown one lit; with
/// [autoplayInterval] a key to pause it. Held by the keys, the frame's
/// emitter beam lights.
///
/// ```dart
/// HologramCarousel(itemCount: shots.length, itemBuilder: (context, i) => Image(image: shots[i]))
/// ```
///
/// {@category Parts}
class HologramCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const HologramCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.aspectRatio = 16 / 9,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.playLabel = 'Play',
    this.pauseLabel = 'Pause',
    this.style,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns it from outside.
  final HologramCarouselController? controller;

  /// The slide it starts on.
  final int initialPage;

  /// The frame's width over its height.
  final double aspectRatio;

  /// Whether the last slide turns on to the first.
  final bool loop;

  /// How long each slide stays when it plays by itself; null: it does not.
  final Duration? autoplayInterval;

  /// Called with the slide shown.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the keys and pips show under the frame.
  final bool showControls;

  /// What a screen reader calls the key that plays it. Left at Play, it is
  /// [HologramLocalizations.playLabel], which an app words in its language.
  final String playLabel;

  /// What a screen reader calls the key that pauses it. Left at Pause, it is
  /// [HologramLocalizations.pauseLabel].
  final String pauseLabel;

  /// Overrides, over [HologramThemeData.carouselStyle]: the frame's light
  /// (`sideColor`) and corners (`borderRadius`).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.carouselStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    final radius = hologramRadiusOf(look, theme.panelRadius);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      motion: theme.motion.travel,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HologramSurface(
            kind: HologramSurfaceKind.plane,
            states: {if (controls.focused) WidgetState.focused},
            color: look.sideColor,
            radius: radius,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                // Inset past the frame's corners, the viewport's own square
                // cut keeps the slides inside the frame's shape.
                child: viewport,
              ),
            ),
          ),
          if (showControls) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HologramIconButton(
                  icon: HologramTheme.glyph(context, RawGlyph.chevronStart),
                  semanticLabel: words.previousPageTooltip,
                  onPressed: controls.previous,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < controls.count; i++)
                        _Pip(
                          on: i == controls.page,
                          // The words count from 0: "Slide 1 of 3" first.
                          label: words.carouselSlideLabel(i, controls.count),
                          onPressed: () => controls.goToPage(i),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                HologramIconButton(
                  icon: HologramTheme.glyph(context, RawGlyph.chevronEnd),
                  semanticLabel: words.nextPageTooltip,
                  onPressed: controls.next,
                ),
                if (controls.togglePlay case final toggle?) ...[
                  const SizedBox(width: 4),
                  HologramIconButton(
                    icon: _PlayGlyph(playing: controls.playing, color: c.ink),
                    semanticLabel: controls.playing
                        ? (pauseLabel == 'Pause'
                              ? HologramLocalizations.of(context).pauseLabel
                              : pauseLabel)
                        : (playLabel == 'Play'
                              ? HologramLocalizations.of(context).playLabel
                              : playLabel),
                    onPressed: toggle,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('itemCount', itemCount));
  }
}

// A slide's pip: a small mark of light, lit while its slide shows, in a
// finger's room (40 square).
class _Pip extends StatelessWidget {
  const _Pip({required this.on, required this.label, required this.onPressed});

  final bool on;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    selected: on,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      // Too small to show a state by its light alone, a pip under a
      // pointer or the keyboard's focus draws out longer.
      final held = states.contains(WidgetState.pressed);
      final hot =
          held ||
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused);
      return SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: HologramSurface(
            kind: HologramSurfaceKind.indicator,
            // Held, a pip lights as the current one does, a little
            // short of its length: the slide moves on the release.
            states: {...states, if (on || held) WidgetState.selected},
            radius: 3,
            child: SizedBox(
              // Hot, a pip draws longer, but short of the current
              // slide's: only one ever reads as current.
              width: on ? 16 : (held ? 13 : (hot ? 11 : 8)),
              height: 6,
            ),
          ),
        ),
      );
    },
  );
}

// Play or pause, drawn in light.
class _PlayGlyph extends StatelessWidget {
  const _PlayGlyph({required this.playing, required this.color});

  final bool playing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = IconTheme.of(context).size ?? 20;
    return SizedBox.square(
      dimension: size,
      child: HologramLightPaint(
        painter: (canvas, rect, pen) {
          final r = rect.deflate(size * 0.22);
          if (playing) {
            for (final x in [
              r.left + r.width * 0.25,
              r.right - r.width * 0.25,
            ]) {
              pen.line(
                canvas,
                Path()
                  ..moveTo(x, r.top)
                  ..lineTo(x, r.bottom),
                color,
                width: 2,
                cap: StrokeCap.round,
              );
            }
          } else {
            pen.line(
              canvas,
              Path()
                ..moveTo(r.left + r.width * 0.15, r.top)
                ..lineTo(r.right, r.center.dy)
                ..lineTo(r.left + r.width * 0.15, r.bottom)
                ..close(),
              color,
              width: 1.75,
            );
          }
        },
      ),
    );
  }
}
