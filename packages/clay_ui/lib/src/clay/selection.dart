/// Claymorphism's sliders, rating and area for files.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'entry.dart' show ClayFormField;
import 'feedback.dart' show ClayProgressBar;
import 'localizations.dart';
import 'shared/corners.dart';
import 'shared/error_rims.dart';
import 'shared/glyph_slot.dart';
import 'shared/message_under.dart';
import 'shared/own_size_field.dart';
import 'shared/soft_shapes.dart';
import 'surface.dart';
import 'theme.dart';

/// The width of a slider's knob.
const double _ball = 28;

/// The height of a slider, which is large enough for a finger.
double _slot(BuildContext context) => RawTapTargets.of(context).touch.height;

/// The height of a slider's track.
const double _groove = 12;

/// The track of a slider, filled from [start] to [end].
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
    // reads in light and dark mode.
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, enabled ? 0.45 : 0.2),
        radius: height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
      alwaysRound: true,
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

/// The surface of a slider's knob.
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

/// A slider to choose a value from [min] to [max]. The arrow keys and a press
/// on the track move it too. It doesn't show the value; write it beside the
/// slider if the user needs it.
///
/// ```dart
/// ClaySlider(value: 0.6, onChanged: (value) {}, semanticLabel: 'Volume')
/// ```
class ClaySlider extends StatefulWidget {
  /// A slider at [value].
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

  /// The value.
  final double value;

  /// Called as the value changes; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps; null moves freely.
  final int? divisions;

  /// Called when a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the value for a screen reader, such as "20 books"; null reads a
  /// percentage of the range.
  final String Function(double value)? semanticFormatterCallback;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [ClayThemeData.sliderStyle]. `backgroundColor` is
  /// for the track up to the knob, and `foregroundColor` for the knob.
  ///
  /// Doesn't use `padding`, `textStyle` and `iconSize`.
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
  // The last value of the drag, which can end before the app has shown it.
  late double _last = widget.value;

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
          final v = _last = _valueAt(at, width);
          if (v != widget.value) widget.onChanged?.call(v);
        }

        void end() {
          setState(() => _dragging = false);
          widget.onChangeEnd?.call(_last);
        }

        return SizedBox(
          width: width,
          height: _slot(context),
          child: RawDragEscape<double>(
            value: widget.value,
            onEscape: enabled
                ? (before) => widget.onChanged!(_last = before)
                : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onHorizontalDragStart: enabled
                  ? (d) => start(d.localPosition)
                  : null,
              onHorizontalDragUpdate: enabled
                  ? (d) {
                      final v = _last = _valueAt(d.localPosition, width);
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
          ),
        );
      },
    );
  }
}

/// The two values of a [ClayRangeSlider].
typedef ClayRangeValues = RawRangeValues;

/// A slider with two knobs, for a range. A press on the track moves the nearer
/// knob.
///
/// ```dart
/// ClayRangeSlider(values: const ClayRangeValues(6, 9), min: 5, max: 12, divisions: 7, onChanged: (values) {})
/// ```
class ClayRangeSlider extends StatelessWidget {
  /// A range slider at [values].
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

  /// The two values.
  final ClayRangeValues values;

  /// Called when a knob moves; null disables the slider.
  final ValueChanged<ClayRangeValues>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// How many steps it has; null moves freely.
  final int? divisions;

  /// The smallest distance between the two values.
  final double minGap;

  /// Called when a drag begins.
  final ValueChanged<ClayRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<ClayRangeValues>? onChangeEnd;

  /// Writes a value for a screen reader, such as "20 books"; null reads a
  /// percentage of the range.
  final String Function(double value)? semanticFormatterCallback;

  /// The name of the lower knob for a screen reader; null uses a text in the
  /// user's language.
  final String? startLabel;

  /// The name of the upper knob for a screen reader; null uses a text in the
  /// user's language.
  final String? endLabel;

  /// The style; it overrides [ClayThemeData.sliderStyle].
  ///
  /// Doesn't use `padding`, `textStyle` and `iconSize`.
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

/// A rating with stars. With [allowHalf] it can have half stars.
///
/// ```dart
/// ClayRating(value: 4, onChanged: (value) {}, semanticLabel: 'How the week felt')
/// ```
class ClayRating extends StatefulWidget {
  /// A rating of [value].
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

  /// The number of filled stars.
  final double value;

  /// Called with the new rating; null disables it.
  final ValueChanged<double>? onChanged;

  /// How many stars there are.
  final int itemCount;

  /// Whether half stars can be set.
  final bool allowHalf;

  /// Whether it only shows [value].
  final bool readOnly;

  /// The width and height of a star.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The style; it overrides [ClayThemeData.ratingStyle]. `backgroundColor` is
  /// for the filled stars.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`.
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

/// Draws a star, filled up to [fill], from 0 to 1, in [color].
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

  @override
  void paint(Canvas canvas, Size size) {
    const shape = _Star();
    final box = RRect.fromRectXY(Offset.zero & size, 0, 0);
    final star = shape.getOuterPath(box.outerRect);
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
      paintSoftShadow(
        canvas,
        box,
        color: shade.withValues(alpha: math.min(1.0, 0.35 * relief)),
        sigma: 1.5,
        offset: const Offset(0, 1.5),
        shape: shape,
      );
    } else {
      for (final s in drops) {
        paintBoxShadow(canvas, box, s, shape: shape);
      }
    }
    final bounds = star.getBounds();
    canvas.drawPath(
      star,
      Paint()
        ..shader = RawLinearGradient(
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

/// A file of a [ClayFileDrop].
@immutable
class ClayFile {
  /// A file called [name], with a size of [bytes].
  const ClayFile({required this.name, required this.bytes, this.progress});

  /// Its name.
  final String name;

  /// Its size in bytes.
  final int bytes;

  /// How much of it is uploaded, 0 to 1; null when it isn't uploading.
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

/// An area for adding files, with the chosen ones listed below. Your app opens
/// the file picker in [onChoose]; if it also accepts dropped files, set
/// [dragging] while one is over the area.
///
/// ```dart
/// ClayFileDrop(labelText: 'Photo', hintText: 'A picture for this habit, up to 5 MB', onChoose: () {})
/// ```
class ClayFileDrop extends StatelessWidget {
  /// An area for files.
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

  /// Opens your app's file picker; null disables it.
  final VoidCallback? onChoose;

  /// The files chosen.
  final List<ClayFile> files;

  /// Removes a file; null leaves out the button.
  final ValueChanged<ClayFile>? onRemove;

  /// The label above it.
  final String? labelText;

  /// The text in the area, such as which files it takes.
  final String? hintText;

  /// The error text under it. An empty text shows only the red area, for an
  /// error text of your own elsewhere. In a [ClayFormField], set the error
  /// there.
  final String? errorText;

  /// The label of the button; null uses [ClayLocalizations.chooseFilesLabel].
  final String? chooseLabel;

  /// Whether a file is being dragged over it. It then looks as with the focus.
  final bool dragging;

  /// The style; it overrides [ClayThemeData.fileDropStyle].
  ///
  /// Doesn't use `foregroundColor`.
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

// A star with rounded points, in the middle of its box.
class _Star extends ClaySoftShape {
  const _Star();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = rect.shortestSide / 2;
    final centre = rect.center + Offset(0, r * 0.06);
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
}
