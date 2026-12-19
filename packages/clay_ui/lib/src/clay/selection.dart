/// Clay's sliding and rating choices: a ball rolled along a groove (a
/// slider, or two for a range), stars pressed into the clay or raised out of
/// it, and the tray files are chosen into.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart' show ClayProgressBar;
import 'shared/glyph_slot.dart';
import 'shared/corners.dart';
import 'localizations.dart';
import 'surface.dart';
import 'theme.dart';
import 'entry.dart' show ClayFormField;
import 'shared/error_rims.dart';
import 'shared/message_under.dart';
import 'shared/own_size_field.dart';

/// The ball a slider rolls: 28 across, in a slot a finger's height.
const double _ball = 28;

/// How tall a slider stands: a finger's height (the minimum touch target, on every
/// input, so a slider keeps one height beside the fields round it).
double _slot(BuildContext context) => RawTapTargets.of(context).touch.height;

/// The groove's depth across.
const double _groove = 12;

/// A slider's groove, the run up to [end] (from [start]) raised in [fill].
class _Groove extends StatelessWidget {
  const _Groove({
    required this.start,
    required this.end,
    required this.fill,
    required this.enabled,
    required this.height,
    required this.layered,
  });

  final double start;
  final double end;
  final Color fill;
  final bool enabled;
  final double height;

  // The slider's style: the groove's outline, line, depth and shadows.
  final RawStyleOf layered;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // Halfway to an off control's groove, as the progress bar's: its length
    // reads by day and by night.
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, enabled ? 0.45 : 0.2),
        radius: height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
    );
    return SizedBox(
      height: height,
      child: ClaySurface(
        decoration: groove,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final a = (start.clamp(0.0, 1.0) * w);
            final b = (end.clamp(0.0, 1.0) * w);
            if (b - a < 1) return const SizedBox.shrink();
            return Stack(
              children: [
                PositionedDirectional(
                  start: a,
                  width: b - a,
                  top: 0,
                  bottom: 0,
                  // The fill keeps to the groove's corners (family rule 8).
                  child: ClaySurface(
                    decoration: clayNestedIn(
                      ClaySurfaceDecoration.raised(
                        c,
                        color: enabled ? fill : c.textDisabled,
                      ).copyWith(shadowOpacity: 0),
                      groove,
                      EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A slider's ball: [ClayColors.knob] raised over the groove, pressed while
/// held, glowing under focus.
ClaySurfaceDecoration _ballFace(
  ClayColors c,
  Set<WidgetState> states, {
  required bool dragging,
  required Color fill,
  Color? ball,
}) {
  if (states.contains(WidgetState.disabled)) {
    return ClaySurfaceDecoration.flat(
      c,
      color: c.knobDisabled,
      radius: _ball / 2,
    );
  }
  final colour = ball ?? c.knob;
  return ClaySurfaceDecoration.raised(
    c,
    color: colour,
    radius: _ball / 2,
  ).copyWith(
    press: dragging || states.contains(WidgetState.pressed) ? 1 : 0,
    lift: states.contains(WidgetState.hovered) && !dragging ? 1 : 0,
    focus: states.contains(WidgetState.focused) ? 1 : 0,
    focusColor: c.focus,
    // Its shadow takes the groove's hue, as the switch's ball does.
    shade: Color.lerp(c.shadeOf(colour), c.shadeOf(fill), 0.5),
  );
}

/// A slider: a white clay ball rolled along a groove, the run behind it
/// raised in coral. Arrows step it; a tap on the groove sets it there.
///
/// ```dart
/// ClaySlider(value: 0.6, onChanged: (value) {}, semanticLabel: 'Volume')
/// ```
class ClaySlider extends StatefulWidget {
  /// A slider at [value], between [min] and [max].
  const ClaySlider({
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
    this.style,
  }) : assert(min < max);

  /// Where the ball sits.
  final double value;

  /// The new value as the ball moves; null turns the slider off.
  final ValueChanged<double>? onChanged;

  /// The groove's start.
  final double min;

  /// The groove's end.
  final double max;

  /// How many steps it snaps to; null: any value.
  final int? divisions;

  /// A drag begun.
  final ValueChanged<double>? onChangeStart;

  /// A drag ended.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How a screen reader says the value (and the values a step up and down
  /// reach): `(goal) => '${goal.round()} books'`. By default a whole
  /// percentage of the range, as Material's `Slider` says it.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  /// This slider's own style, over [ClayThemeData.sliderStyle]: `fill` the
  /// run, `foreground` the ball.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  State<ClaySlider> createState() => _ClaySliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

class _ClaySliderState extends State<ClaySlider> {
  bool _dragging = false;

  double _snap(double v) {
    final clamped = v.clamp(widget.min, widget.max);
    final d = widget.divisions;
    if (d == null || d <= 0) return clamped;
    final unit = (widget.max - widget.min) / d;
    return widget.min + ((clamped - widget.min) / unit).round() * unit;
  }

  double _valueAt(Offset local, double width) {
    final usable = width - _ball;
    var x = ((local.dx - _ball / 2) / usable).clamp(0.0, 1.0);
    if (Directionality.of(context) == TextDirection.rtl) x = 1 - x;
    return _snap(widget.min + x * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    final layered = RawStyleOf(
      [widget.style, theme.sliderStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final fill = layered.backgroundColor ?? c.accent;
    final fraction = ((widget.value - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, box) {
        // A slider spans what holds it, as a bar does; the style's sizes
        // give its length and its groove's height.
        final size = layered.sizeOf(
          Size(box.hasBoundedWidth ? box.maxWidth : 240.0, _groove),
        );
        final width = size.width;
        final g = size.height;
        final usable = width - _ball;
        void start(Offset at) {
          setState(() => _dragging = true);
          widget.onChangeStart?.call(widget.value);
          final v = _valueAt(at, width);
          if (v != widget.value) widget.onChanged?.call(v);
        }

        void end() {
          setState(() => _dragging = false);
          widget.onChangeEnd?.call(widget.value);
        }

        return SizedBox(
          width: width,
          height: _slot(context),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onHorizontalDragStart: enabled
                ? (d) => start(d.localPosition)
                : null,
            onHorizontalDragUpdate: enabled
                ? (d) {
                    final v = _valueAt(d.localPosition, width);
                    if (v != widget.value) widget.onChanged?.call(v);
                  }
                : null,
            onHorizontalDragEnd: enabled ? (_) => end() : null,
            onTapDown: enabled ? (d) => start(d.localPosition) : null,
            onTapUp: enabled ? (_) => end() : null,
            onTapCancel: enabled ? end : null,
            child: MouseRegion(
              cursor: enabled
                  ? (_dragging
                        ? SystemMouseCursors.grabbing
                        : SystemMouseCursors.click)
                  : SystemMouseCursors.basic,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  PositionedDirectional(
                    start: _ball / 2 - g / 2,
                    end: _ball / 2 - g / 2,
                    top: (_slot(context) - g) / 2,
                    child: _Groove(
                      start: 0,
                      end: (fraction * usable + g) / (usable + g),
                      fill: fill,
                      enabled: enabled,
                      height: g,
                      layered: layered,
                    ),
                  ),
                  PositionedDirectional(
                    start: fraction * usable,
                    top: (_slot(context) - _ball) / 2,
                    child: RawValueHandle(
                      value: widget.value,
                      min: widget.min,
                      max: widget.max,
                      divisions: widget.divisions,
                      onChanged: enabled
                          ? (v) => widget.onChanged!(_snap(v))
                          : null,
                      onChangeStart: widget.onChangeStart,
                      onChangeEnd: widget.onChangeEnd,
                      dragging: _dragging,
                      semanticLabel: widget.semanticLabel,
                      semanticFormatterCallback:
                          widget.semanticFormatterCallback,
                      focusNode: widget.focusNode,
                      autofocus: widget.autofocus,
                      minimumSize: const Size(_ball, _ball),
                      builder: (context, states) => SizedBox.square(
                        dimension: _ball,
                        child: AnimatedClaySurface(
                          decoration: _ballFace(
                            c,
                            states,
                            dragging: _dragging,
                            fill: fill,
                            ball: layered.foregroundColor,
                          ),
                        ),
                      ),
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
}

/// A range's two ends.
typedef ClayRangeValues = RawRangeValues;

/// A range slider: two clay balls on one groove, the run between them
/// raised in coral. They never cross; a press on the groove moves the
/// nearer.
///
/// ```dart
/// ClayRangeSlider(values: const ClayRangeValues(6, 9), min: 5, max: 12, divisions: 7, onChanged: (values) {})
/// ```
class ClayRangeSlider extends StatelessWidget {
  /// A range slider over [values].
  const ClayRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticFormatterCallback,
    this.startLabel,
    this.endLabel,
    this.style,
  });

  /// The range's two ends.
  final ClayRangeValues values;

  /// The new range as a ball moves; null turns the slider off.
  final ValueChanged<ClayRangeValues>? onChanged;

  /// The groove's start.
  final double min;

  /// The groove's end.
  final double max;

  /// How many steps it snaps to; null: any value.
  final int? divisions;

  /// How near the two ends may come.
  final double minGap;

  /// A drag begun.
  final ValueChanged<ClayRangeValues>? onChangeStart;

  /// A drag ended.
  final ValueChanged<ClayRangeValues>? onChangeEnd;

  /// How a screen reader says each end: `(price) => '\$${price.round()}'`.
  /// By default a whole percentage of the range, as Material's
  /// `RangeSlider` says it.
  final String Function(double value)? semanticFormatterCallback;

  /// What a screen reader calls the lower ball; null: the text's own.
  final String? startLabel;

  /// What a screen reader calls the upper ball.
  final String? endLabel;

  /// This slider's own style, over [ClayThemeData.sliderStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final layered = RawStyleOf(
      [style, theme.sliderStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final fill = layered.backgroundColor ?? c.accent;
    final g = layered.sizeOf(const Size(double.infinity, _groove)).height;
    return RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      semanticFormatterCallback: semanticFormatterCallback,
      startLabel: startLabel,
      endLabel: endLabel,
      // A ball's width across, as the single slider's: the balls stop with
      // their edges on the column's, so a range lines up with the fields
      // and sliders above and below it. The track takes every press.
      thumbSize: Size(_ball, _slot(context)),
      // The track runs between the balls' centres at the ends; the groove
      // reaches half its own height past each, so a ball at an end rests
      // on its rounded end, as the single slider's does.
      trackBuilder: (context, track) => SizedBox(
        height: g,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -g / 2,
              right: -g / 2,
              top: 0,
              bottom: 0,
              child: _Groove(
                start: track.start,
                end: track.end,
                fill: fill,
                enabled: track.enabled,
                height: g,
                layered: layered,
              ),
            ),
          ],
        ),
      ),
      thumbBuilder: (context, index, states) {
        return Center(
          child: SizedBox.square(
            dimension: _ball,
            child: AnimatedClaySurface(
              decoration: _ballFace(
                c,
                states,
                dragging: false,
                fill: fill,
                ball: layered.foregroundColor,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A rating: five stars pressed into the clay, those given raised out of
/// it in warm coral. Half stars when [allowHalf]; a pointer over them shows
/// what a tap would give.
///
/// ```dart
/// ClayRating(value: 4, onChanged: (value) {}, semanticLabel: 'How the week felt')
/// ```
class ClayRating extends StatefulWidget {
  /// A rating at [value] of [itemCount].
  const ClayRating({
    super.key,
    required this.value,
    this.onChanged,
    this.itemCount = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.size = 28,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// How many stars are given.
  final double value;

  /// A new rating; null turns it off.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int itemCount;

  /// Whether half a star can be given.
  final bool allowHalf;

  /// Whether it only shows a rating.
  final bool readOnly;

  /// A star's size; each stands in a finger's square.
  final double size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// This rating's own style, over [ClayThemeData.ratingStyle]: `fill` the
  /// stars given.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  State<ClayRating> createState() => _ClayRatingState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('itemCount', itemCount));
  }
}

class _ClayRatingState extends State<ClayRating> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  // Whether the row's rim shows: the keyboard holds the rating. A focus that
  // comes with no key (a click's, on the web) shows none, as on a button.
  bool _keyed = false;
  late final RawFocusShown _shown;
  late FocusNode _heard;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown((on) {
      if (mounted && on != _keyed) setState(() => _keyed = on);
    });
    _heard = _focus..addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(ClayRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(_heard, _focus)) {
      _heard.removeListener(_focusChanged);
      _heard = _focus..addListener(_focusChanged);
      _focusChanged();
    }
  }

  void _focusChanged() => _shown.onFocusChange(_heard.hasFocus);

  @override
  void dispose() {
    _heard.removeListener(_focusChanged);
    _shown.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null || widget.readOnly;
    final row = RawStyleOf(
      [widget.style, theme.ratingStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final size = row.squareOf(widget.size);
    // Each star stands in a finger's tap at least (the touch floor).
    final floor = RawTapTargets.of(context).touch.height;
    final slot = size < floor ? floor : size;
    return RawRating(
      value: widget.value,
      onChanged: widget.onChanged,
      itemCount: widget.itemCount,
      allowHalf: widget.allowHalf,
      readOnly: widget.readOnly,
      focusNode: _focus,
      semanticLabel:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).ratingLabel,
      // The keyboard's focus rims the whole row, as one control.
      // The rim in the style's outline and line.
      layoutBuilder: (context, items) => AnimatedClaySurface(
        decoration:
            clayStyledDecoration(
              ClaySurfaceDecoration.flat(c, radius: slot / 2),
              theme,
              row,
              RawCorner.full,
            ).copyWith(
              color: c.background.withValues(alpha: 0),
              shadowOpacity: 0,
              lightOpacity: 0,
              shadeOpacity: 0,
              focus: _keyed && !widget.readOnly ? 1 : 0,
              focusColor: c.focus,
            ),
        child: Row(mainAxisSize: MainAxisSize.min, children: items),
      ),
      itemBuilder: (context, item) {
        final layered = RawStyleOf([
          widget.style,
          theme.ratingStyle,
        ], item.states);
        final fill = enabled
            ? (layered.backgroundColor ?? c.accent)
            : c.textDisabled;
        return SizedBox(
          width: widget.readOnly ? size + 4 : slot,
          height: widget.readOnly ? size + 4 : slot,
          child: Center(
            child: CustomPaint(
              size: Size.square(size),
              painter: _StarPainter(
                relief: layered.depth ?? 1,
                shadows: layered.shadows,
                fill: item.fill,
                color: item.isPreview ? Color.lerp(fill, c.clay, 0.35)! : fill,
                shade: c.shadeOf(fill),
                cup: Color.lerp(c.well, c.track, enabled ? 0.55 : 0.25)!,
                light: c.light,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A five-pointed star with soft points: a cup in [cup] where it is not
/// given; [color] raised over it up to [fill], lit from above, its shadow
/// under it.
class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.fill,
    required this.color,
    required this.shade,
    required this.cup,
    required this.light,
    required this.rtl,
    this.relief = 1,
    this.shadows,
  });

  final double fill;
  final Color color;
  final Color shade;
  final Color cup;
  final Color light;
  final bool rtl;

  // The style's depth (how strongly the star is lit and shaded) and its
  // shadows in place of the star's own.
  final double relief;
  final List<BoxShadow>? shadows;

  Path _star(Size size) {
    final r = size.shortestSide / 2;
    final centre = Offset(size.width / 2, size.height / 2 + r * 0.06);
    const inner = 0.48;
    final points = <Offset>[];
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final d = i.isEven ? r : r * inner;
      points.add(centre + Offset(d * math.cos(angle), d * math.sin(angle)));
    }
    // Round each point by cutting it with a short curve.
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final prev = points[(i + points.length - 1) % points.length];
      final next = points[(i + 1) % points.length];
      final t = i.isEven ? 0.16 : 0.08;
      final a = Offset.lerp(p, prev, t)!;
      final b = Offset.lerp(p, next, t)!;
      if (i == 0) {
        path.moveTo(a.dx, a.dy);
      } else {
        path.lineTo(a.dx, a.dy);
      }
      path.quadraticBezierTo(p.dx, p.dy, b.dx, b.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final star = _star(size);
    // The cup: pressed in, darker at its top lip.
    canvas.drawPath(star, Paint()..color = cup);
    canvas.save();
    canvas.clipPath(star);
    canvas.drawPath(
      star.shift(const Offset(0, 1.5)),
      Paint()
        ..color = shade.withValues(alpha: math.min(1.0, 0.18 * relief))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();
    final f = fill.clamp(0.0, 1.0);
    if (f <= 0) return;
    canvas.save();
    final w = size.width * f;
    canvas.clipRect(
      rtl
          ? Rect.fromLTWH(size.width - w, 0, w, size.height)
          : Rect.fromLTWH(0, 0, w, size.height),
    );
    // The raised star: its shadow under it, then its clay lit from above.
    final drops = shadows;
    if (drops == null) {
      canvas.drawPath(
        star.shift(const Offset(0, 1.5)),
        Paint()
          ..color = shade.withValues(alpha: math.min(1.0, 0.35 * relief))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    } else {
      for (final s in drops) {
        canvas.drawPath(
          star.shift(s.offset),
          Paint()
            ..color = s.color
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.blurSigma),
        );
      }
    }
    final bounds = star.getBounds();
    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, light, math.min(1.0, 0.22 * relief))!,
            color,
          ],
        ).createShader(bounds),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.color != color ||
      old.cup != cup ||
      old.shade != shade ||
      old.rtl != rtl ||
      old.relief != relief ||
      !listEquals(old.shadows, shadows);
}

/// One file in a [ClayFileDrop]: its name, its size and, while it goes up,
/// how far it has gone.
@immutable
class ClayFile {
  /// A file named [name] of [bytes].
  const ClayFile({required this.name, required this.bytes, this.progress});

  /// Its name.
  final String name;

  /// Its size in bytes.
  final int bytes;

  /// How far its upload has gone, 0 to 1; null once it is up.
  final double? progress;
}

// A file's size: 512 B, 48 KB, 1.4 MB; in another language in its units,
// digits and decimal sign (1,4 MB, 1,4 Mo).
String _size(BuildContext context, int bytes) {
  if ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') != 'en') {
    return RawWidgetsLocalizations.of(context)
        .formatFileSize(bytes, binary: true);
  }
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// The tray files are chosen into: a broad well with a key that opens the
/// picker, and the files chosen listed under it, each with its progress
/// while it goes up and a key that takes it out. The package takes no drops
/// itself: an app that does sets [dragging] while a file is over the tray,
/// and the well takes its focused face.
///
/// ```dart
/// ClayFileDrop(labelText: 'Photo', hintText: 'A picture for this habit, up to 5 MB', onChoose: () {})
/// ```
class ClayFileDrop extends StatelessWidget {
  /// A file tray.
  const ClayFileDrop({
    super.key,
    required this.onChoose,
    this.files = const [],
    this.onRemove,
    this.labelText,
    this.hintText,
    this.chooseLabel,
    this.errorText,
    this.dragging = false,
    this.style,
  });

  /// Opens the platform's picker; null turns the tray off.
  final VoidCallback? onChoose;

  /// The files chosen.
  final List<ClayFile> files;

  /// Takes a file out; null: files stay.
  final ValueChanged<ClayFile>? onRemove;

  /// The text above the tray.
  final String? labelText;

  /// What the tray says: what it takes.
  final String? hintText;

  /// What is wrong, under the tray, as a text field shows it: the tray
  /// takes the danger tint and its key says it is invalid. Empty, the tint
  /// alone (the words stand elsewhere). A [ClayFormField] round it does the
  /// same with its own error.
  final String? errorText;

  /// The key's words.
  ///
  /// Null says [ClayLocalizations.chooseFilesLabel] ("Choose files").
  final String? chooseLabel;

  /// Whether a dragged file is over the tray: the well takes the face a
  /// focused field's well has, until the file leaves or is let go. A tray
  /// that is off stays as it is.
  final bool dragging;

  /// This tray's own style, over [ClayThemeData.fileDropStyle].
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final enabled = onChoose != null;
    final layered = RawStyleOf(
      [style, theme.fileDropStyle],
      {if (!enabled) WidgetState.disabled},
    );
    final words = RawWidgetsLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: ClaySpacing.small),
            child: Text(
              labelText!,
              style: theme.textTheme.label.copyWith(
                fontSize: 14,
                height: 20 / 14,
                color: enabled ? c.text : c.textDisabled,
              ),
            ),
          ),
        // The tray, its error under it. The button says the error, so the
        // words in the tray are read as they are without one.
        MessageUnder(
          control: Builder(
            builder: (context) => layered.constrain(
              ClaySurface(
                decoration: clayErrorFace(
                  clayStyledDecoration(
                    ClaySurfaceDecoration.well(
                      c,
                      color: layered.backgroundColor,
                      radius: clayCornerRadius(theme, layered, RawCorner.large),
                    ),
                    theme,
                    layered,
                    RawCorner.large,
                  ),
                  c,
                  error:
                      errorText != null || RawInputDecorator.isErrorOf(context),
                  focused: dragging && enabled,
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.all(ClaySpacing.large),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      clayGlyph(
                        context,
                        RawGlyph.upload,
                        size: layered.iconSize ?? 28,
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                      if (hintText != null) ...[
                        const SizedBox(height: ClaySpacing.small),
                        Text(
                          hintText!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.secondary.merge(
                            layered.textStyle,
                          ),
                        ),
                      ],
                      const SizedBox(height: ClaySpacing.regular),
                      clayButtonWords(
                        errorText: errorText,
                        enabled: enabled,
                        child: ClayButton(
                          onPressed: onChoose,
                          icon: clayGlyph(context, ClayGlyph.attach),
                          child: Text(
                            chooseLabel ??
                                ClayLocalizations.of(context).chooseFilesLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          message: switch (errorText) {
            final error? => clayErrorLine(
              context,
              clayErrorWords(context, error),
            ),
            null => null,
          },
        ),
        for (final file in files)
          Padding(
            padding: const EdgeInsets.only(top: ClaySpacing.small),
            child: Semantics(
              container: true,
              child: Row(
                children: [
                  clayGlyph(
                    context,
                    ClayGlyph.file,
                    size: 20,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: ClaySpacing.medium),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: RawCapCenter(
                                capHeightFactor: ClayTheme.of(context)
                                    .capHeightFactor,
                                child: Text(
                                  file.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.body,
                                ),
                              ),
                            ),
                            const SizedBox(width: ClaySpacing.small),
                            Text(
                              _size(context, file.bytes),
                              style: theme.textTheme.secondary,
                            ),
                          ],
                        ),
                        if (file.progress != null) ...[
                          const SizedBox(height: ClaySpacing.tight + 2),
                          ClayProgressBar(
                            value: file.progress!,
                            height: 6,
                            semanticLabel: file.name,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onRemove != null)
                    ClayIconButton.plain(
                      onPressed: () => onRemove!(file),
                      tooltip: '${words.deleteButtonTooltip} ${file.name}',
                      icon: clayGlyph(context, RawGlyph.clear),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
