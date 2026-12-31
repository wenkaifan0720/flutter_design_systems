/// The slider.
library;

import 'package:ui_core/ui_core.dart';
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/field_label.dart';

import 'parts/corners.dart';

/// A slider for a value in a range.
///
/// The arrow keys move it by one of its [divisions], or by a twentieth of the
/// range. Home and End move it to the ends.
///
/// ```dart
/// ComicSlider(label: 'Budget', value: budget, max: 500, divisions: 10, onChanged: select)
/// ```
class ComicSlider extends StatefulWidget {
  /// A slider from [min] to [max], at [value].
  const ComicSlider({
    super.key,
    this.style,
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChanged,
    this.onChangeEnd,
    this.valueLabel,
    this.focusNode,
    this.quiet = false,
    this.rowWidth = 200,
    this.autofocus = false,
    this.mouseCursor,
  }) : assert(max > min),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  /// Its style, over [ComicComponentThemes.sliderStyle].
  ///
  /// Doesn't use `padding`. Its sizes set only the width.
  final ComicStyle? style;

  /// The label above it, also the name for a screen reader.
  final String label;

  /// The value.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// Writes a value, such as "20 km", also for a screen reader; a percentage of
  /// the range when null.
  final String Function(double)? valueLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether the label and the value above it are left out. A screen reader
  /// still reads them.
  final bool quiet;

  /// The width in a row, where there is no width to fill.
  final double rowWidth;

  /// The distance from an end of the track to the middle of the thumb when it
  /// is there.
  static const double inset = 12;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// The mouse cursor. A [WidgetStateMouseCursor] can differ while it is
  /// dragged or disabled.
  final MouseCursor? mouseCursor;

  @override
  State<ComicSlider> createState() => _ComicSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(double)>.has(
          'valueLabel',
          valueLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'quiet',
          value: quiet,
          ifTrue: 'quiet',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('rowWidth', rowWidth, defaultValue: 200))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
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

class _ComicSliderState extends State<ComicSlider> {
  final _ownedFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _ownedFocus;
  bool _focused = false, _hovered = false, _dragging = false;
  // Focus shows after a key, not after a press of a pointer (a click on the web), as a browser's :focus-visible.
  // Made with the slider, not at its first focus: it hears which input came last from then on, the key that brings the
  // focus too.
  late final RawFocusShown _focusShown;

  @override
  void initState() {
    super.initState();
    _focusShown = RawFocusShown((shown) {
      if (mounted && shown != _focused) setState(() => _focused = shown);
    });
  }

  double? _moved;
  double get _span => widget.max - widget.min;
  double get _step => _span / (widget.divisions ?? 20);
  // Page Up and Page Down.
  double get _page => math.max(_step, _span / 10);
  double _snap(double value) {
    final v = value.clamp(widget.min, widget.max);
    return widget.divisions == null
        ? v
        : widget.min +
              ((v - widget.min) / _span * widget.divisions!).round() /
                  widget.divisions! *
                  _span;
  }

  String _words(double value) =>
      widget.valueLabel?.call(value) ??
      RawWidgetsLocalizations.of(context)
          .formatPercent((value - widget.min) / _span);
  void _set(double value) {
    final next = _snap(value);
    if (next != (_moved ?? widget.value)) widget.onChanged?.call(next);
    _moved = next;
  }

  void _settle() {
    final next = _moved ?? widget.value;
    _moved = null;
    widget.onChangeEnd?.call(next);
  }

  void _stepBy(double by) {
    _set(widget.value + by);
    _settle();
  }

  void _point(Offset point, double width) {
    final ratio = ((point.dx - 12) / math.max(1, width - 24)).clamp(0, 1);
    _set(
      widget.min +
          (Directionality.of(context) == TextDirection.rtl
                  ? 1 - ratio
                  : ratio) *
              _span,
    );
  }

  KeyEventResult _keys(FocusNode node, KeyEvent event) {
    if (widget.onChanged == null ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl,
        key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _set(widget.value + (rtl ? -_step : _step));
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _set(widget.value + (rtl ? _step : -_step));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _set(widget.value + _step);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _set(widget.value - _step);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _set(widget.value + _page);
    } else if (key == LogicalKeyboardKey.pageDown) {
      _set(widget.value - _page);
    } else if (key == LogicalKeyboardKey.home) {
      _set(widget.min);
    } else if (key == LogicalKeyboardKey.end) {
      _set(widget.max);
    } else {
      return KeyEventResult.ignored;
    }
    _settle();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _focusShown.dispose();
    _ownedFocus.dispose();
    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('focusShown', value: _focused, ifTrue: 'focus shown'),
    );
  }

  // Where _SliderInk puts the thumb's centre on a slider [width] wide.
  double _thumbX(double width, BuildContext context) {
    final at = ((widget.value - widget.min) / _span).clamp(0.0, 1.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ComicSlider.inset +
        (rtl ? 1 - at : at) * math.max(0, width - 2 * ComicSlider.inset);
  }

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

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), live = widget.onChanged != null;
    final look = comicStyleOf(
      [widget.style, t.components.sliderStyle],
      comicStates(
        enabled: live,
        focused: _focused,
        hovered: _hovered,
        pressed: _dragging,
      ),
    );
    final track = LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth ? box.maxWidth : widget.rowWidth;
        return SizedBox(
          width: width,
          height: 48,
          child: RawArrowKeyControl(
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onKeyEvent: _keys,
              child: FocusableActionDetector(
                autofocus: widget.autofocus,
                enabled: live,
                focusNode: _focus,
                mouseCursor: _cursor(thumb: false),
                onFocusChange: (focused) {
                  _focusShown.onFocusChange(focused);
                  // The node says whether it holds the focus.
                  if (mounted) setState(() {});
                },
                onShowHoverHighlight: (value) =>
                    setState(() => _hovered = value),
                child: RawDragEscape<double>(
                  value: widget.value,
                  onEscape: live
                      ? (before) => widget.onChanged!(_moved = before)
                      : null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapDown: live
                        ? (event) {
                            _focus.requestFocus();
                            _point(event.localPosition, width);
                          }
                        : null,
                    onTapUp: live ? (_) => _settle() : null,
                    onTapCancel: () => _moved = null,
                    onHorizontalDragStart: live
                        ? (event) {
                            _focus.requestFocus();
                            setState(() => _dragging = true);
                            _point(event.localPosition, width);
                          }
                        : null,
                    onHorizontalDragUpdate: live
                        ? (event) => _point(event.localPosition, width)
                        : null,
                    onHorizontalDragEnd: live
                        ? (_) {
                            setState(() => _dragging = false);
                            _settle();
                          }
                        : null,
                    onHorizontalDragCancel: () {
                      setState(() => _dragging = false);
                      _moved = null;
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AnimatedComicShape(
                          shape: comicPartShape(t, look, RawCorner.extraSmall),
                          builder: (context, shape) => CustomPaint(
                            painter: _SliderInk(
                              (widget.value - widget.min) / _span,
                              t.colors,
                              Directionality.of(context) == TextDirection.rtl,
                              live,
                              _focused,
                              // The thumb grows under the drag, never under the pointer's approach.
                              _dragging,
                              t.focus,
                              fill: look.backgroundColor,
                              foreground: look.foregroundColor,
                              side: comicBorderSide(
                                t,
                                look,
                                t.colors.darkModeLine,
                                2,
                              ),
                              shape: shape,
                              thumb: t.shapes.full,
                            ),
                          ),
                        ),
                        // The thumb grabs: a region over it, where _SliderInk
                        // puts it.
                        Positioned(
                          left: _thumbX(width, context) - 12,
                          width: 24,
                          top: 0,
                          bottom: 0,
                          child: MouseRegion(cursor: _cursor(thumb: true)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    final node = Semantics(
      container: true,
      slider: true,
      label: ComicFieldLabel.unsaid(context, widget.label),
      value: _words(widget.value),
      enabled: live,
      // It says it takes the focus and whether it holds it, and takes it when
      // a screen reader or the browser's Tab gives it to its node, as
      // ui_core's sliders do: on the web the browser's focus lands on the
      // node, and without this the slider was two Tab stops, one of them
      // with no pop.
      focusable: live,
      focused: live && _focus.hasFocus,
      onFocus: live ? _focus.requestFocus : null,
      increasedValue: live ? _words(_snap(widget.value + _step)) : null,
      decreasedValue: live ? _words(_snap(widget.value - _step)) : null,
      onIncrease: live ? () => _stepBy(_step) : null,
      onDecrease: live ? () => _stepBy(-_step) : null,
      child: ExcludeSemantics(child: track),
    );
    return comicWidthSized(
      look,
      LimitedBox(
        maxWidth: widget.rowWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.quiet)
              ExcludeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: ComicSpace.near,
                  runSpacing: ComicSpace.tight,
                  children: [
                    Text(
                      widget.label,
                      style: t.type.title.merge(look.textStyle),
                    ),
                    Text(
                      _words(widget.value),
                      style: t.type.body.merge(look.textStyle),
                    ),
                  ],
                ),
              ),
            node,
          ],
        ),
      ),
    );
  }
}

class _SliderInk extends CustomPainter {
  _SliderInk(
    this.at,
    this.colors,
    this.rtl,
    this.enabled,
    this.focused,
    this.held,
    this.focus, {
    this.fill,
    this.foreground,
    this.side,
    this.shape,
    required this.thumb,
  });
  final Color? fill, foreground;
  final BorderSide? side;
  final OutlinedBorder? shape;
  final OutlinedBorder thumb;
  final double at;
  final ComicColors colors;
  final bool rtl, enabled, focused, held;
  final ComicFocusRing focus;
  @override
  void paint(Canvas canvas, Size size) {
    // The rail's ink meets the slider's edges: its rim, drawn on the path's line, stands half its width inside.
    final rim = (side?.width ?? 2) / 2;
    final rect = Rect.fromLTWH(
          rim,
          size.height / 2 - 4,
          math.max(0, size.width - 2 * rim),
          8,
        ),
        x =
            ComicSlider.inset +
            (rtl ? 1 - at : at) *
                math.max(0, size.width - 2 * ComicSlider.inset);
    final paint = Paint();
    final path =
        shape?.getOuterPath(
          rect,
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        ) ??
        (Path()..addRect(rect));
    canvas.drawPath(path, paint..color = colors.track);
    canvas.save();
    canvas.clipPath(path);
    canvas.drawRect(
      Rect.fromLTRB(
        rtl ? x : rect.left,
        rect.top,
        rtl ? rect.right : x,
        rect.bottom,
      ),
      paint
        ..color = fill ?? (enabled ? colors.primaryText : colors.textSecondary),
    );
    canvas.restore();
    canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = side?.width ?? 2
        ..color = side?.color ?? colors.darkModeLine,
    );
    final rest = Rect.fromCenter(
      center: Offset(x, size.height / 2),
      width: held || focused ? 24 : 22,
      height: held || focused ? 24 : 22,
    );
    // Under the keyboard the thumb pops off the rail, as every part does: it lifts up and to the start off a hard
    // print of itself, down and to the end.
    final end = rtl ? -1.0 : 1.0;
    var knob = focused
        ? rest.shift(Offset(-end * _focusLift, -_focusLift))
        : rest;
    var print = focused
        ? rest.shift(Offset(end * focus.width, focus.width))
        : null;
    // At either end of the track the thumb keeps within the slider's edges, as the rail does: the knob with its ink,
    // and under the keyboard its lift and its print, stand in by what would pass the edge. Along the track it stands
    // on its value.
    final from = math.min(knob.left - _knobInk / 2, print?.left ?? knob.left);
    final to = math.max(knob.right + _knobInk / 2, print?.right ?? knob.right);
    final inward = from < 0
        ? -from
        : to > size.width
        ? size.width - to
        : 0.0;
    knob = knob.shift(Offset(inward, 0));
    print = print?.shift(Offset(inward, 0));
    if (print != null) {
      canvas.drawPath(
        thumb.getOuterPath(print),
        paint
          ..style = PaintingStyle.fill
          ..color = colors.darkModeLine,
      );
    }
    final knobPath = thumb.getOuterPath(knob);
    canvas.drawPath(
      knobPath,
      paint
        ..style = PaintingStyle.fill
        ..color = foreground ?? (enabled ? colors.caption : colors.inactive),
    );
    canvas.drawPath(
      knobPath,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = _knobInk
        ..color = colors.darkModeLine,
    );
  }

  @override
  bool shouldRepaint(_SliderInk old) =>
      old.at != at ||
      old.colors != colors ||
      old.rtl != rtl ||
      old.enabled != enabled ||
      old.focused != focused ||
      old.held != held ||
      old.focus != focus ||
      old.fill != fill ||
      old.foreground != foreground ||
      old.side != side ||
      old.thumb != thumb ||
      old.shape != shape;
}

const double _focusLift = 2;

// The knob's inked outline, drawn on its edge.
const double _knobInk = 2.5;
