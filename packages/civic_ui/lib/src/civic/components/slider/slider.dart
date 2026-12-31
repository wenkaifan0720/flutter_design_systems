import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/bidi.dart';
import '../../parts/field_frame.dart';
import '../../parts/slider_parts.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

// A range slider's caller holds its two values.
export 'package:ui_core/ui_core.dart' show RawRangeValues;

// A value in the reader's figures: whole, or to one place.
String _figure(BuildContext context, double v) =>
    RawWidgetsLocalizations.of(context)
        .formatDecimal(v, fractionDigits: v == v.roundToDouble() ? 0 : 1);

/// A slider to set a value, with the value above it as text.
///
/// When people need an exact number, use a [CivicNumberField].
///
/// ```dart
/// CivicSlider(
///   labelText: 'Text size',
///   value: size,
///   min: 100,
///   max: 200,
///   divisions: 4,
///   valueLabel: (v) => '${v.round()}%',
///   onChanged: (v) => setState(() => size = v),
/// )
/// ```
class CivicSlider extends StatefulWidget {
  /// A slider at [value].
  const CivicSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isQuestion = false,
    this.valueLabel,
    this.showLimits = true,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.mouseCursor,
  }) : assert(min < max, 'a slider has a range'),
       assert(divisions == null || divisions > 0);

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps there are; null for none.
  final int? divisions;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// Writes a value, such as "40 minutes", also for a screen reader; a number
  /// when null.
  final String Function(double value)? valueLabel;

  /// Whether [min] and [max] are shown below it.
  final bool showLimits;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// The style of the handle, over [CivicThemeData.sliderStyle].
  ///
  /// Doesn't use `foreground`, `padding` and `iconSize`. Also uses `depth`.
  final CivicStyle? style;

  /// The mouse cursor over it, which can be a [WidgetStateMouseCursor]; the
  /// usual ones when null.
  final MouseCursor? mouseCursor;

  @override
  State<CivicSlider> createState() => _CivicSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _CivicSliderState extends State<CivicSlider> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());
  bool _dragging = false;

  // One cursor from the slider's state, as ui_core's RawRangeSlider: the
  // given one at the state; else the arrow while off, grabbing while dragged
  // (over the thumb and the track alike: a quick hand is past the thumb
  // before a frame brings it), a grab over the thumb, a click elsewhere.
  MouseCursor _cursor({required bool thumb}) {
    final enabled = widget.onChanged != null;
    final given = widget.mouseCursor;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!enabled) WidgetState.disabled,
        if (enabled && _dragging) WidgetState.dragged,
      });
    }
    if (!enabled) return SystemMouseCursors.basic;
    if (_dragging) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  // Where the press or drag last moved it: its end is told this, though the
  // page has not yet rebuilt with it.
  double? _moved;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  String _say(double v) => widget.valueLabel?.call(v) ?? _figure(context, v);

  double _snap(double v) {
    final n = widget.divisions;
    final c = v.clamp(widget.min, widget.max).toDouble();
    if (n == null) return c;
    final step = (widget.max - widget.min) / n;
    return widget.min + ((c - widget.min) / step).round() * step;
  }

  double _at(double dx, double width, bool rtl, double inset) {
    var f = ((dx - inset) / (width - 2 * inset)).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  void _move(double v) {
    _moved = v;
    if (v != widget.value) widget.onChanged?.call(v);
  }

  void _start(double value) {
    _moved = null;
    widget.onChangeStart?.call(value);
  }

  void _end([double? _]) {
    final end = _moved ?? widget.value;
    _moved = null;
    widget.onChangeEnd?.call(end);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final live = widget.onChanged != null;
    final value = widget.value.clamp(widget.min, widget.max).toDouble();
    final f = (value - widget.min) / (widget.max - widget.min);
    final hasError =
        widget.errorText != null || RawInputDecorator.isErrorOf(context);
    // An app's thumb as given: the strip grows to hold a taller one, the
    // track keeps step with it.
    final own = RawStyleOf([widget.style, t.sliderStyle], const {});
    final trackSide = civicSignalSide(
      t,
      own.at({
        if (!live) WidgetState.disabled,
        if (hasError) WidgetState.error,
      }),
    );
    final thumb = civicSliderThumbSize(own);
    final high = math.max(CivicSliderMetrics.strip, thumb.height);
    final strip = LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final inset = thumb.width / 2;
        final x = inset + (rtl ? 1 - f : f) * (width - 2 * inset);
        return RawDragEscape<double>(
          value: widget.value,
          onEscape: live
              ? (before) => widget.onChanged!(_moved = before)
              : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: live
                ? (d) {
                    _focus.requestFocus();
                    _start(value);
                    _move(_at(d.localPosition.dx, width, rtl, inset));
                  }
                : null,
            onTapUp: live ? (_) => _end() : null,
            onHorizontalDragStart: live
                ? (d) {
                    _focus.requestFocus();
                    setState(() => _dragging = true);
                    _start(value);
                    _move(_at(d.localPosition.dx, width, rtl, inset));
                  }
                : null,
            onHorizontalDragUpdate: live
                ? (d) => _move(_at(d.localPosition.dx, width, rtl, inset))
                : null,
            onHorizontalDragEnd: live
                ? (_) {
                    setState(() => _dragging = false);
                    _end();
                  }
                : null,
            child: MouseRegion(
              cursor: _cursor(thumb: false),
              child: SizedBox(
                height: high,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: CivicTrackPainter(
                          stateSide: trackSide,
                          from: 0,
                          to: f,
                          inset: inset,
                          rtl: rtl,
                          well: live ? t.background : t.disabledFill,
                          edge: hasError
                              ? t.danger
                              : live
                              ? t.border
                              : t.textDisabled,
                          fill: live ? t.action : t.textDisabled,
                          ticks: widget.divisions ?? 0,
                          tick: live ? t.textSecondary : t.textDisabled,
                          height: civicSliderTrack(thumb),
                        ),
                      ),
                    ),
                    Positioned(
                      // The thumb's target is a finger's 48 (or an app's
                      // taller thumb), its face in the middle of it.
                      left: x - high / 2,
                      top: 0,
                      width: high,
                      height: high,
                      child: RawValueHandle(
                        value: value,
                        onChanged: live ? (v) => _move(_snap(v)) : null,
                        min: widget.min,
                        max: widget.max,
                        divisions: widget.divisions,
                        onChangeStart: _start,
                        onChangeEnd: _end,
                        dragging: _dragging,
                        mouseCursor: _cursor(thumb: true),
                        semanticLabel: widget.labelText,
                        semanticFormatterCallback: _say,
                        focusNode: _focus,
                        autofocus: widget.autofocus,
                        minimumSize: Size.square(high),
                        builder: (context, states) => Center(
                          child: CivicSliderThumb(
                            states: {
                              ...states,
                              if (hasError) WidgetState.error,
                            },
                            styles: [widget.style, t.sliderStyle],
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
    final reading = ExcludeSemantics(
      child: Text(
        _say(value),
        style: text.headingS
            .merge(own.textStyle)
            .copyWith(color: live ? t.textPrimary : t.textDisabled),
      ),
    );
    final limits = widget.showLimits
        ? ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _say(widget.min),
                    style: text.bodySmall
                        .merge(own.textStyle)
                        .copyWith(color: t.textSecondary),
                  ),
                ),
                Expanded(
                  child: Text(
                    _say(widget.max),
                    textAlign: TextAlign.end,
                    style: text.bodySmall
                        .merge(own.textStyle)
                        .copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
          )
        : null;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [reading, strip, ?limits],
    );
    if (widget.labelText == null &&
        widget.helperText == null &&
        widget.errorText == null) {
      return body;
    }
    return RawInputDecorator(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: live,
      builder: (context, parts) =>
          CivicFieldFrame(parts: parts, isLegend: widget.isQuestion),
      child: body,
    );
  }
}

/// A slider with two handles to set a range, with the range above it as text.
///
/// ```dart
/// CivicRangeSlider(
///   labelText: 'Monthly cost',
///   values: cost,
///   max: 100,
///   valueLabel: (v) => '£${v.round()}',
///   onChanged: (range) => setState(() => cost = range),
/// )
/// ```
class CivicRangeSlider extends StatelessWidget {
  /// A slider for the range [values].
  const CivicRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.labelText,
    this.helperText,
    this.errorText,
    this.isQuestion = false,
    this.valueLabel,
    this.rangeLabel,
    this.startLabel,
    this.endLabel,
    this.showLimits = true,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'a slider has a range');

  /// The range.
  final RawRangeValues values;

  /// Called with the new range while it changes; null disables it.
  final ValueChanged<RawRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps there are; null for none.
  final int? divisions;

  /// The least difference between the two values.
  final double minGap;

  /// The label.
  final String? labelText;

  /// The help text under the label.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// Whether the label is larger, for a question that isn't one of several
  /// fields in a form.
  final bool isQuestion;

  /// Writes a value, such as "£20", also for a screen reader; a number when
  /// null.
  final String Function(double value)? valueLabel;

  /// Writes the range from its two values as text; when null, such as "£20 to
  /// £60".
  final String Function(String start, String end)? rangeLabel;

  /// The name of the first handle for a screen reader; in the app's language
  /// when null.
  final String? startLabel;

  /// The name of the second handle for a screen reader; in the app's language
  /// when null.
  final String? endLabel;

  /// Whether [min] and [max] are shown below it.
  final bool showLimits;

  /// Called with the range when the user starts to change it.
  final ValueChanged<RawRangeValues>? onChangeStart;

  /// Called with the range when the user is done.
  final ValueChanged<RawRangeValues>? onChangeEnd;

  /// The style of the handles, over [CivicThemeData.sliderStyle].
  ///
  /// Doesn't use `foreground`, `padding` and `iconSize`. Also uses `depth`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final live = onChanged != null;
    String say(double v) => valueLabel?.call(v) ?? _figure(context, v);
    final hasError = errorText != null || RawInputDecorator.isErrorOf(context);
    final own = RawStyleOf([style, t.sliderStyle], const {});
    final trackSide = civicSignalSide(
      t,
      own.at({
        if (!live) WidgetState.disabled,
        if (hasError) WidgetState.error,
      }),
    );
    final thumb = civicSliderThumbSize(own);
    final high = math.max(CivicSliderMetrics.strip, thumb.height);
    final slider = RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      semanticFormatterCallback: say,
      startLabel: startLabel,
      endLabel: endLabel,
      thumbSize: Size(math.max(48, thumb.width), high),
      trackBuilder: (context, track) => SizedBox(
        height: high,
        child: CustomPaint(
          painter: CivicTrackPainter(
            stateSide: trackSide,
            // The box spans the thumbs' centres; the well runs on under
            // the thumbs to the row's ends.
            from: track.start,
            to: track.end,
            inset: 0,
            overhang: 24,
            rtl: rtl,
            well: live ? t.background : t.disabledFill,
            edge: hasError
                ? t.danger
                : live
                ? t.border
                : t.textDisabled,
            fill: live ? t.action : t.textDisabled,
            ticks: divisions ?? 0,
            tick: live ? t.textSecondary : t.textDisabled,
            height: civicSliderTrack(thumb),
          ),
        ),
      ),
      thumbBuilder: (context, index, states) => Center(
        child: CivicSliderThumb(
          states: {...states, if (hasError) WidgetState.error},
          styles: [style, t.sliderStyle],
        ),
      ),
    );
    final start = say(values.start);
    final end = say(values.end);
    // Each end set apart, so an amount keeps its order in a sentence that
    // reads right to left.
    final words =
        rangeLabel?.call(start, end) ??
        RawWidgetsLocalizations.of(context)
            .chartRangeLabel(civicIsolate(start), civicIsolate(end));
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            words,
            style: text.headingS
                .merge(own.textStyle)
                .copyWith(color: live ? t.textPrimary : t.textDisabled),
          ),
        ),
        slider,
        if (showLimits)
          ExcludeSemantics(
            child: Row(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              children: [
                Expanded(
                  child: Text(
                    say(min),
                    style: text.bodySmall
                        .merge(own.textStyle)
                        .copyWith(color: t.textSecondary),
                  ),
                ),
                Expanded(
                  child: Text(
                    say(max),
                    textAlign: TextAlign.end,
                    style: text.bodySmall
                        .merge(own.textStyle)
                        .copyWith(color: t.textSecondary),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    if (labelText == null && helperText == null && errorText == null) {
      return body;
    }
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      enabled: live,
      builder: (context, parts) =>
          CivicFieldFrame(parts: parts, isLegend: isQuestion),
      child: body,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawRangeValues>('values', values))
      ..add(
        ObjectFlagProperty<ValueChanged<RawRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
