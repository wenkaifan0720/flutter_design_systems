/// Carbon's sliders: a 2 px `border-subtle` track, the stretch chosen in
/// `layer-selected-inverse` over it, a round thumb riding it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/field_box.dart' show CarbonEditable;
import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'theme.dart';

String _plain(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// Carbon's slider (`Slider`): an optional [labelText] in `label-01` 8 over
/// a row of the least value's label, the track, the most value's label and
/// a 64 x 40 text input, 16 apart. The track is a 2 px `border-subtle` line
/// (a 2 x 4 mark over its middle), the stretch up to the value in
/// `layer-selected-inverse` over it; a 14 round `layer-selected-inverse`
/// thumb rides it and grows to 20 under a pointer, a press or the
/// keyboard's focus (an `interactive` thumb with a `layer` ring then).
/// The arrows step it; with [divisions] it snaps. The pointer is the click
/// cursor over the track, a grab over the thumb, grabbing for a whole drag
/// and the arrow when it is off.
///
/// ```dart
/// CarbonSlider(labelText: 'Daily goal', value: goal, min: 5, max: 60, divisions: 11, onChanged: (v) => setState(() => goal = v))
/// ```
///
/// {@category Forms}
class CarbonSlider extends StatefulWidget {
  /// A slider at [value].
  const CarbonSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.labelText,
    this.showRange = true,
    this.showInput = true,
    this.semanticLabel,
    this.valueText,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(min < max, 'min is less than max');

  /// Where the thumb is.
  final double value;

  /// Called as it moves; null turns the slider off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps the line has; smooth when null.
  final int? divisions;

  /// What it sets, over it (Carbon's `labelText`).
  final String? labelText;

  /// Whether the least and the most values stand at the track's ends, in
  /// [valueText]'s words (Carbon's range labels).
  final bool showRange;

  /// Whether a text input after the track shows the value and takes one
  /// typed (Carbon's, unless `hideTextInput`).
  final bool showInput;

  /// Its name, for a screen reader; null: [labelText].
  final String? semanticLabel;

  /// The value in words ("20 minutes"), for a screen reader and the range
  /// labels.
  final String Function(double value)? valueText;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// The thumb's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [CarbonThemeData.sliderStyle]: [RawStyle.backgroundColor] the
  /// text colour of the stretch chosen and the thumb, [RawStyle.sideColor] the line; for
  /// each thumb's state, its outline ([RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners]; round of its own),
  /// [RawStyle.shadows], its size ([RawStyle.fixedSize],
  /// [RawStyle.minimumSize], [RawStyle.maximumSize]) and the plate round it
  /// ([RawStyle.overlayColor]); the pointer over it ([RawStyle.mouseCursor],
  /// resolved for the disabled and dragged states). The motion the thumb
  /// follows a key on ([RawStyle.motion]).
  ///
  /// Reads only `fill`, `edge`, `overlay`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `mouseCursor`, `shadows` and
  /// `motion`.
  final CarbonStyle? style;

  @override
  State<CarbonSlider> createState() => _CarbonSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

// Half the grown thumb: the track stands this far in from the slider's
// ends, so the thumb stays inside it at either end.
const double _inset = 10;

// Carbon's `.cds--slider`: 16 over and under the track.
const double _trackHeight = 32;

// The least width that holds the input beside Carbon's least track (200)
// and its range words; and the least that holds the range words.
const double _withInput = 360;
const double _withRange = 200;

// Carbon's least track (`.cds--slider`: min-inline-size 12.5rem) with the
// thumb's room at its ends, and the input's width (`.cds--slider-text-input`).
const double _leastTrack = 200 + 2 * _inset;
const double _inputWidth = 64;

// The room between a two-handle slider's range words and its track's ends
// (Storybook's components-slider--two-handle-slider, measured).
const double _wordsGap = 20;

class _CarbonSliderState extends State<CarbonSlider> {
  bool _dragging = false;

  double _snap(double v) {
    final d = widget.divisions;
    final clamped = v.clamp(widget.min, widget.max).toDouble();
    if (d == null) return clamped;
    final step = (widget.max - widget.min) / d;
    return widget.min + ((clamped - widget.min) / step).round() * step;
  }

  double _at(double dx, double width, bool rtl) {
    final usable = width - 2 * _inset;
    var f = usable <= 0 ? 0.0 : (dx - _inset) / usable;
    f = f.clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final level = CarbonLayer.levelOf(context);
    final enabled = widget.onChanged != null;
    final words = widget.valueText ?? _plain;
    final track = _track(context, theme, level);
    final range = theme.textTheme.bodyCompact01.copyWith(
      color: enabled ? c.textPrimary : c.textDisabled,
    );
    // Carbon's slider row: the range's words either side of the track and
    // the input after them. Narrower than Carbon's 200 + input, the input
    // gives way first, then the range's words, so the track keeps its room.
    // Larger text measures the range's words and keeps Carbon's least
    // track (`.cds--slider`, min-inline-size 12.5rem) beside them; at 100 %
    // the widths are the ones above.
    final scaled = MediaQuery.textScalerOf(context) != TextScaler.noScaling;
    final wordsRoom = widget.showRange && scaled
        ? _wordsWidth(context, words, range) +
              2 * (CarbonSpacing.spacing05 - _inset)
        : 0.0;
    final row = !widget.showRange && !widget.showInput
        ? track
        : LayoutBuilder(
            builder: (context, box) {
              final ranged =
                  widget.showRange &&
                  box.maxWidth >= math.max(_withRange, wordsRoom + _leastTrack);
              final input =
                  widget.showInput &&
                  (ranged || !widget.showRange) &&
                  box.maxWidth >=
                      math.max(
                        _withInput,
                        (ranged ? wordsRoom : 0) +
                            _leastTrack +
                            CarbonSpacing.spacing05 +
                            _inputWidth,
                      );
              if (!input && !ranged) return track;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ranged) ...[
                    ExcludeSemantics(
                      child: Text(words(widget.min), style: range),
                    ),
                    const SizedBox(width: CarbonSpacing.spacing05 - _inset),
                  ],
                  Flexible(
                    child: ConstrainedBox(
                      // Carbon's track: 200 to 640 across.
                      constraints: const BoxConstraints(
                        maxWidth: 640 + 2 * _inset,
                      ),
                      child: track,
                    ),
                  ),
                  if (ranged) ...[
                    const SizedBox(width: CarbonSpacing.spacing05 - _inset),
                    ExcludeSemantics(
                      child: Text(words(widget.max), style: range),
                    ),
                  ],
                  if (input) ...[
                    const SizedBox(width: CarbonSpacing.spacing05),
                    _SliderInput(
                      value: widget.value,
                      enabled: enabled,
                      semanticLabel: widget.semanticLabel ?? widget.labelText,
                      onSubmitted: (v) {
                        final next = _snap(v);
                        if (next != widget.value) widget.onChanged?.call(next);
                      },
                    ),
                  ],
                ],
              );
            },
          );
    if (widget.labelText == null) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.labelText!,
            style: theme.textTheme.label01.copyWith(
              color: enabled ? c.textSecondary : c.textDisabled,
            ),
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing03),
        row,
      ],
    );
  }

  // The range's words, both ends, at the reader's text size.
  double _wordsWidth(
    BuildContext context,
    String Function(double) words,
    TextStyle style,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var sum = 0.0;
    for (final v in [widget.min, widget.max]) {
      final painter = TextPainter(
        text: TextSpan(text: words(v), style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      sum += painter.width;
      painter.dispose();
    }
    return sum;
  }

  Widget _track(BuildContext context, CarbonThemeData theme, int level) {
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.sliderStyle], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = widget.onChanged != null;
    final span = widget.max - widget.min;
    final fraction = ((widget.value - widget.min) / span).clamp(0.0, 1.0);
    final ink = enabled
        ? (layered.backgroundColor ?? c.layerSelectedInverse)
        : c.borderDisabled;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 200 + 2 * _inset;
        void drag(double dx) => widget.onChanged?.call(_at(dx, width, rtl));
        final layers = [widget.style, theme.sliderStyle];
        return MouseRegion(
          cursor: carbonDragCursor(
            layers,
            enabled: enabled,
            dragging: _dragging,
            idle: SystemMouseCursors.click,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // The thumb's handle is the slider to a screen reader.
            excludeFromSemantics: true,
            dragStartBehavior: DragStartBehavior.down,
            onTapDown: enabled ? (d) => drag(d.localPosition.dx) : null,
            onHorizontalDragStart: enabled
                ? (d) {
                    setState(() => _dragging = true);
                    widget.onChangeStart?.call(widget.value);
                    drag(d.localPosition.dx);
                  }
                : null,
            onHorizontalDragUpdate: enabled
                ? (d) => drag(d.localPosition.dx)
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onHorizontalDragCancel: enabled
                ? () {
                    if (!_dragging) return;
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            child: SizedBox(
              width: width,
              height: _trackHeight,
              child: CarbonSpringValue(
                value: fraction,
                spring: _dragging
                    ? CarbonMotion.of(context).pressSpring
                    : carbonSpring(layered) ??
                          CarbonMotion.of(context).stateSpring,
                builder: (context, f, _) {
                  final x = _inset + (rtl ? 1 - f : f) * (width - 2 * _inset);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _LinePainter(
                            fraction: f.clamp(0.0, 1.0),
                            line: layered.sideColor ?? c.borderSubtleAt(level),
                            ink: ink,
                            rtl: rtl,
                            inset: _inset,
                          ),
                        ),
                      ),
                      Positioned(
                        left: x - _inset,
                        top: 0,
                        width: 2 * _inset,
                        height: _trackHeight,
                        child: RawValueHandle(
                          value: widget.value
                              .clamp(widget.min, widget.max)
                              .toDouble(),
                          onChanged: widget.onChanged == null
                              ? null
                              : (v) => widget.onChanged!(_snap(v)),
                          min: widget.min,
                          max: widget.max,
                          divisions: widget.divisions,
                          step: widget.divisions == null ? span / 100 : null,
                          dragging: _dragging,
                          semanticLabel:
                              widget.semanticLabel ?? widget.labelText,
                          semanticFormatterCallback: widget.valueText ?? _plain,
                          focusNode: widget.focusNode,
                          autofocus: widget.autofocus,
                          minimumSize: const Size(2 * _inset, _trackHeight),
                          mouseCursor: carbonDragCursor(
                            layers,
                            enabled: enabled,
                            dragging: _dragging,
                            idle: SystemMouseCursors.grab,
                          ),
                          builder: (context, states) {
                            final thumb = RawStyleOf([
                              widget.style,
                              theme.sliderStyle,
                            ], states);
                            return _thumb(
                              context,
                              theme,
                              thumb,
                              {...states, if (_dragging) WidgetState.dragged},
                              enabled: enabled,
                              ink: ink,
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// Carbon's `.cds--slider-text-input`: 64 x 40, `field` with a
// `border-strong` foot, the value 16 in; Enter or leaving it sets the value.
class _SliderInput extends StatefulWidget {
  const _SliderInput({
    required this.value,
    required this.enabled,
    required this.onSubmitted,
    this.semanticLabel,
  });

  final double value;
  final bool enabled;
  final ValueChanged<double> onSubmitted;
  final String? semanticLabel;

  @override
  State<_SliderInput> createState() => _SliderInputState();
}

class _SliderInputState extends State<_SliderInput> {
  late final TextEditingController _controller = TextEditingController(
    text: _plain(widget.value),
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_SliderInput old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !_focus.hasFocus) {
      _controller.text = _plain(widget.value);
    }
  }

  void _onFocus() {
    if (!_focus.hasFocus) _commit();
    setState(() {});
  }

  void _commit() {
    final typed = double.tryParse(_controller.text.trim());
    if (typed == null) {
      _controller.text = _plain(widget.value);
      return;
    }
    widget.onSubmitted(typed);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final level = CarbonLayer.levelOf(context);
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: SizedBox(
        width: _inputWidth,
        height: 40,
        child: CarbonFocusBorder(
          shown: _focus.hasFocus,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.fieldAt(level),
              border: widget.enabled
                  ? Border(
                      bottom: BorderSide(color: c.borderStrongAt(level + 1)),
                    )
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CarbonSpacing.spacing05,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: CarbonEditable(
                  controller: _controller,
                  focusNode: _focus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]')),
                  ],
                  onEditingComplete: _commit,
                  enabled: widget.enabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Carbon's thumb: a 14 round `layer-selected-inverse` that grows to 20 over
// `fast-02` under a pointer, a press or the keyboard's focus; focused it
// turns `interactive` with a 1 px `layer` ring 2 in, pressed it keeps its
// ink inside a 2 px `interactive` ring.
Widget _thumb(
  BuildContext context,
  CarbonThemeData theme,
  RawStyleOf thumb,
  Set<WidgetState> states, {
  required bool enabled,
  required Color ink,
}) {
  final c = theme.colors;
  final held =
      states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.dragged);
  final focused = states.contains(WidgetState.focused);
  final hovered = states.contains(WidgetState.hovered);
  final own = CarbonMetrics.of(context).sliderThumb;
  final face = carbonIndicatorSize(thumb, Size.square(own));
  final grown =
      enabled && thumb.fixedSize == null && (held || focused || hovered);
  final side = grown ? face.width * 20 / 14 : face.width;
  final level = CarbonLayer.levelOf(context);
  final fill = !enabled
      ? c.borderDisabled
      : focused && !held
      ? c.interactive
      : ink;
  final shape = thumb.shape ?? const CircleBorder();
  final reduce = rawReduceMotionOf(context);
  return Center(
    child: CarbonStateLayer(
      color: !enabled ? null : thumb.overlayColor?.resolve(states),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: side),
        duration: reduce ? Duration.zero : CarbonMotion.fast02,
        curve: CarbonMotion.standardCurve,
        builder: (context, d, _) => SizedBox.square(
          dimension: d,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: fill,
              shape: shape,
              shadows: thumb.shadows,
            ),
            child: !enabled || !(focused || held)
                ? null
                : Padding(
                    padding: EdgeInsets.all(held ? 0 : 2),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: shape.copyWith(
                          side: held
                              ? BorderSide(color: c.interactive, width: 2)
                              : BorderSide(color: c.layerAt(level)),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

// The track, the stretch chosen over it in its ink, and Carbon's 2 x 4 mark
// over the track's middle.
class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.fraction,
    this.from = 0,
    required this.line,
    required this.ink,
    required this.rtl,
    required this.inset,
  });

  final double fraction;
  final double from;
  final Color line;
  final Color ink;
  final bool rtl;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final w = size.width - 2 * inset;
    if (w <= 0) return;
    // x of a fraction along the track, in the reading direction.
    double at(double f) => rtl ? size.width - inset - f * w : inset + f * w;
    final pen = Paint()..color = line;
    canvas
      ..drawRect(Rect.fromLTWH(inset, y - 1, w, 2), pen)
      ..drawRect(Rect.fromLTWH(inset + w / 2 - 1, y - 6, 2, 4), pen);
    if (fraction > from) {
      final a = at(from);
      final b = at(fraction);
      canvas.drawRect(
        Rect.fromLTRB(a < b ? a : b, y - 1, a < b ? b : a, y + 1),
        Paint()..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.fraction != fraction ||
      old.from != from ||
      old.line != line ||
      old.ink != ink ||
      old.rtl != rtl ||
      old.inset != inset;
}

/// A range slider's two values, the lower first.
///
/// {@category Forms}
typedef CarbonRangeValues = RawRangeValues;

/// Carbon's two-handle slider: its label, a number input at each end, the
/// range in words either side of the track, the stretch between the two
/// values in `layer-selected-inverse` and Carbon's caret-and-bar thumb on
/// each value. Each thumb is a slider of its own to the keys and a screen
/// reader ("Minimum", "Maximum" in the app's words, or [startLabel] and
/// [endLabel]); a press on the line moves the nearer thumb.
///
/// ```dart
/// CarbonRangeSlider(labelText: 'Pages', values: const RawRangeValues(20, 45), min: 5, max: 60, onChanged: setSpan)
/// ```
///
/// {@category Forms}
class CarbonRangeSlider extends StatelessWidget {
  /// A range slider at [values].
  const CarbonRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.labelText,
    this.showRange = true,
    this.showInput = true,
    this.startLabel,
    this.endLabel,
    this.valueText,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'min is less than max');

  /// The two values.
  final CarbonRangeValues values;

  /// Its label over it, in label-01 (the screen reader's name for both
  /// thumbs and inputs unless [startLabel] and [endLabel] name them).
  final String? labelText;

  /// Whether [min] and [max] stand in words either side of the track
  /// (through [valueText]) where there is space, as Carbon's.
  final bool showRange;

  /// Whether a number input stands at each end, the lower value's before
  /// the track and the upper's after it, where there is space, as Carbon's.
  final bool showInput;

  /// Called as a thumb moves; null turns it off.
  final ValueChanged<CarbonRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps the line has; smooth when null.
  final int? divisions;

  /// The least space kept between the two values.
  final double minGap;

  /// The lower thumb's name for a screen reader.
  final String? startLabel;

  /// The upper thumb's name.
  final String? endLabel;

  /// A value in words, for a screen reader.
  final String Function(double value)? valueText;

  /// Called as a drag starts.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called as it ends.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// Overrides, over [CarbonThemeData.sliderStyle]: [RawStyle.backgroundColor] the
  /// text colour of the stretch and the thumbs, [RawStyle.sideColor] the line, and the
  /// pointer over the slider ([RawStyle.mouseCursor], resolved per state by
  /// ui_core's `RawRangeSlider`: the click cursor over the track, a grab
  /// over a thumb, grabbing for a whole drag, the arrow when off, of its
  /// own).
  ///
  /// Reads only `fill`, `edge` and `mouseCursor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sliderStyle], const {});
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = onChanged != null;
    final ink = enabled
        ? (layered.backgroundColor ?? c.layerSelectedInverse)
        : c.borderDisabled;
    final level = CarbonLayer.levelOf(context);
    final words = valueText ?? _plain;
    final track = RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      step: divisions == null ? (max - min) / 100 : null,
      startLabel: startLabel ?? labelText,
      endLabel: endLabel ?? labelText,
      semanticFormatterCallback: words,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      thumbSize: const Size(2 * _inset, _trackHeight),
      // Its own cursors (a hand on the track, a grab on a thumb) unless a
      // style gives one.
      mouseCursor:
          style?.mouseCursor == null && theme.sliderStyle?.mouseCursor == null
          ? null
          : carbonCursor([style, theme.sliderStyle]),
      trackBuilder: (context, track) => SizedBox(
        height: _trackHeight,
        child: CustomPaint(
          painter: _LinePainter(
            fraction: track.end,
            from: track.start,
            line: layered.sideColor ?? c.borderSubtleAt(level),
            ink: ink,
            rtl: rtl,
            inset: 0,
          ),
        ),
      ),
      thumbBuilder: (context, index, states) {
        final focused = states.contains(WidgetState.focused);
        final held =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged);
        // Carbon's two-handle thumbs: a caret and a bar, the bar on the
        // value, the lower one before it and the upper one after.
        return CustomPaint(
          size: const Size(2 * _inset, _trackHeight),
          painter: _HandlePainter(
            color: !enabled
                ? c.borderDisabled
                : focused && !held
                ? c.interactive
                : ink,
            before: (index == 0) != rtl,
          ),
        );
      },
    );
    final range = theme.textTheme.bodyCompact01.copyWith(
      color: enabled ? c.textPrimary : c.textDisabled,
    );
    void submit(int index, double typed) {
      final change = onChanged;
      if (change == null) return;
      final v = typed.clamp(min, max).toDouble();
      final next = index == 0
          ? RawRangeValues(math.min(v, values.end - minGap), values.end)
          : RawRangeValues(values.start, math.max(v, values.start + minGap));
      if (next.start != values.start || next.end != values.end) change(next);
    }

    // Carbon's two-handle row: an input, the least value in words, the
    // track (200 to 640), the most in words, an input. Narrower, the inputs
    // give way first, then the words, so the track keeps its least room.
    final row = !showRange && !showInput
        ? track
        : LayoutBuilder(
            builder: (context, box) {
              final wordsRoom = showRange
                  ? _rangeWordsWidth(context, words, range) +
                        2 * (_wordsGap - _inset)
                  : 0.0;
              final ranged =
                  showRange && box.maxWidth >= wordsRoom + _leastTrack;
              final input =
                  showInput &&
                  box.maxWidth >=
                      (ranged ? wordsRoom : 0) +
                          _leastTrack +
                          2 * (CarbonSpacing.spacing05 + _inputWidth);
              if (!input && !ranged) return track;
              Widget field(int index) => _SliderInput(
                value: index == 0 ? values.start : values.end,
                enabled: enabled,
                semanticLabel:
                    (index == 0 ? startLabel : endLabel) ?? labelText,
                onSubmitted: (v) => submit(index, v),
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (input) ...[
                    field(0),
                    const SizedBox(width: CarbonSpacing.spacing05),
                  ],
                  if (ranged) ...[
                    ExcludeSemantics(child: Text(words(min), style: range)),
                    const SizedBox(width: _wordsGap - _inset),
                  ],
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 640 + 2 * _inset,
                      ),
                      child: track,
                    ),
                  ),
                  if (ranged) ...[
                    const SizedBox(width: _wordsGap - _inset),
                    ExcludeSemantics(child: Text(words(max), style: range)),
                  ],
                  if (input) ...[
                    const SizedBox(width: CarbonSpacing.spacing05),
                    field(1),
                  ],
                ],
              );
            },
          );
    if (labelText == null) return row;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            labelText!,
            style: theme.textTheme.label01.copyWith(
              color: enabled ? c.textSecondary : c.textDisabled,
            ),
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing03),
        row,
      ],
    );
  }

  // The range's words, both ends, at the reader's text size.
  double _rangeWordsWidth(
    BuildContext context,
    String Function(double) words,
    TextStyle style,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var sum = 0.0;
    for (final v in [min, max]) {
      final painter = TextPainter(
        text: TextSpan(text: words(v), style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      sum += painter.width;
      painter.dispose();
    }
    return sum;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

// One of Carbon's two-handle thumbs (its 16 by 24 thumb icon): a caret
// pointing along the track and a bar on the value, the lower one [before]
// the value, the upper one after it.
class _HandlePainter extends CustomPainter {
  const _HandlePainter({required this.color, required this.before});

  final Color color;
  final bool before;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final top = size.height / 2 - 12;
    // In the icon's own 16 by 24 box, its bar's edge on the value.
    double x(double own) => before ? cx - 16 + own : cx + 16 - own;
    final paint = Paint()..color = color;
    canvas.drawRect(
      Rect.fromPoints(Offset(x(15.08), top + 6.46), Offset(x(16), top + 17.54)),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(x(4), top + 6.46)
        ..lineTo(x(13.92), top + 12)
        ..lineTo(x(4), top + 17.54)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(_HandlePainter old) =>
      old.color != color || old.before != before;
}
