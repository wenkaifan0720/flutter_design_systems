import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/key_focus.dart';
import '../../parts/knob.dart';
import '../../parts/own_pointer.dart';
import '../../parts/styled.dart';
import '../../theme.dart';

/// A slider: a value along a glass tube 6 tall (the prism bar's track in its
/// hairline), filled to the value in accent text colour, under a
/// white knob 22 across in the toggle's shadow. Drag it or press where it
/// should stand; the arrow keys move it a step. With [divisions] it stands
/// only on the beads along the tube. Read aloud as an adjustable value named
/// [semanticLabel], saying [semanticFormatterCallback]'s words for it (the share of the way by
/// default). [onChangeStart] and [onChangeEnd] bracket a drag, a press or
/// a key step, for work that should wait for the hand to lift (saving the
/// value). A null [onChanged] disables the slider.
///
/// ```dart
/// FrostedSlider(value: alertAt, min: 0, max: 100, divisions: 20, semanticLabel: 'Alert at', semanticFormatterCallback: (v) => '\${v.round()}% of budget', onChanged: setAlertAt, onChangeEnd: saveAlertAt)
/// ```
class FrostedSlider extends StatelessWidget {
  /// Creates a [FrostedSlider].
  const FrostedSlider({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
    this.mouseCursor,
  }) : assert(max > min, 'A slider spans some range.'),
       assert(
         divisions == null || divisions > 0,
         'A stepped slider has steps.',
       ),
       assert(
         value >= min && value <= max,
         'A slider\'s value lies between its min and max.',
       );

  /// Where the knob stands, from [min] to [max].
  final double value;

  /// What the slider reports as it moves; null makes it inert.
  final ValueChanged<double>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The value as a drag, press or key step begins.
  final ValueChanged<double>? onChangeStart;

  /// The value the drag, press or key step ended on: the one to keep.
  final ValueChanged<double>? onChangeEnd;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How many equal steps the range is cut into; null for a continuous
  /// one.
  final int? divisions;

  /// The text for a value, as a screen reader reads it; null says the
  /// share of the way. Flutter's `Slider` takes it under this name.
  final String Function(double value)? semanticFormatterCallback;

  /// This slider's own style, over `FrostedThemeData.components.slider`:
  /// the filled run of the track (fill, a flat colour in place of the
  /// signature band), the thumb's colour (foreground), its edge or side and
  /// its shape, each per state (disabled while inert).
  ///
  /// ```dart
  /// FrostedSlider(
  ///   value: volume,
  ///   onChanged: setVolume,
  ///   semanticLabel: 'Volume',
  ///   style: const FrostedStyle(
  ///     fill: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `depth`
  /// and `shadows`.
  final FrostedStyle? style;

  double get _fraction => ((value - min) / (max - min)).clamp(0.0, 1.0);

  double _at(double fraction) {
    final f = fraction.clamp(0.0, 1.0);
    final steps = divisions;
    final snapped = steps == null ? f : (f * steps).round() / steps;
    return min + (max - min) * snapped;
  }

  String _spoken(double v) =>
      semanticFormatterCallback?.call(v) ??
      '${(((v - min) / (max - min)) * 100).round()}%';

  /// The cursor over the track and the knob; a [WidgetStateMouseCursor]
  /// resolves per state (disabled, dragged), as material_ui's `Slider`
  /// resolves its own. Null: a click over the track, a grab over the
  /// knob, grabbing over both while it is dragged and the basic arrow
  /// while it is off, as ui_core's `RawRangeSlider`.
  final MouseCursor? mouseCursor;

  @override
  Widget build(BuildContext context) =>
      _SliderFocus(focusNode: focusNode, builder: _buildPart);

  Widget _buildPart(BuildContext context, FocusNode node) {
    final t = context.frostedTheme;
    final live = onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final s = FrostedStyleLayers(style, t.components.slider, {
      if (!live) WidgetState.disabled,
    }, t);
    final active = s.fill ?? t.colorScheme.accentText;
    final thumb = s.shape;
    final cut = thumb is CircleBorder ? null : s.cut(FrostedCorners.full);
    // The knob at a style's size (the thumb's), else the look's 22; the
    // slider stands at least as tall as its knob.
    const look = Size.square(FrostedChromeMetrics.sliderThumb);
    final knob = (s.sizeConstraints?.constrain(look) ?? look).shortestSide;
    final height = math.max(FrostedChromeMetrics.sliderHeight, knob);
    // The knob is bounded by its shadow and a white reflection on its rim,
    // never a dark traced edge.
    final (thumbEdge, thumbEdges) = s.edgeOf(
      t.glass.rim,
      FrostedStrokes.regular,
    );
    final step = (max - min) / (divisions ?? 20);
    void stepTo(double next) {
      onChangeStart?.call(value);
      onChanged!(next);
      onChangeEnd?.call(next);
    }

    final up = !live || value >= max
        ? null
        : () => stepTo(_at(_fraction + step / (max - min)));
    final down = !live || value <= min
        ? null
        : () => stepTo(_at(_fraction - step / (max - min)));
    final toward = rtl ? down : up;
    final away = rtl ? up : down;
    final trackTop = (height - FrostedChromeMetrics.sliderTrack) / 2;
    Widget slider = _SliderCursor(
      live: live,
      given: mouseCursor,
      builder: (cursorOf) => SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final room = math.max(1.0, width - knob);
            double fractionAt(double dx) {
              final f = (dx - knob / 2) / room;
              return rtl ? 1 - f : f;
            }

            final reach = knob / 2 + room * _fraction;
            final centre = rtl ? width - reach : reach;
            const end = Radius.circular(FrostedChromeMetrics.sliderTrack / 2);
            // The last value reported, for onChangeEnd: the widget's own
            // value is a frame behind while the page rebuilds it.
            var last = value;
            void report(double dx) => onChanged!(last = _at(fractionAt(dx)));
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: live
                  ? (d) {
                      onChangeStart?.call(value);
                      report(d.localPosition.dx);
                    }
                  : null,
              onTapUp: live ? (_) => onChangeEnd?.call(last) : null,
              onHorizontalDragStart: live
                  ? (d) {
                      onChangeStart?.call(value);
                      report(d.localPosition.dx);
                    }
                  : null,
              onHorizontalDragUpdate: live
                  ? (d) => report(d.localPosition.dx)
                  : null,
              onHorizontalDragEnd: live ? (_) => onChangeEnd?.call(last) : null,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // The tracks are paint, which no clearing reaches, and the
                  // keyboard's light falls on the knob alone.
                  Positioned.fill(
                    top: trackTop,
                    bottom: trackTop,
                    child: FrostedClearing(
                      level: 0,
                      child: FrostedGlass(
                        material: FrostedMaterial.paint,
                        radius: const BorderRadius.all(end),
                        color: t.glass.track,
                        ring: t.glass.trackEdge,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    width: reach,
                    top: trackTop,
                    height: FrostedChromeMetrics.sliderTrack,
                    child: FrostedClearing(
                      level: 0,
                      child: FrostedGlass(
                        material: FrostedMaterial.paint,
                        radius: const BorderRadius.all(end),
                        color: active,
                      ),
                    ),
                  ),
                  if (divisions case final steps?)
                    for (var i = 0; i <= steps; i++)
                      Positioned(
                        left:
                            (rtl ? 1 - i / steps : i / steps) * room +
                            knob / 2 -
                            FrostedChromeMetrics.sliderBead / 2,
                        top: (height - FrostedChromeMetrics.sliderBead) / 2,
                        child: SizedBox.square(
                          dimension: FrostedChromeMetrics.sliderBead,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (i / steps <= _fraction)
                                  ? t.glass.plane.withValues(alpha: 0.7)
                                  : t.colorScheme.textTertiary.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          ),
                        ),
                      ),
                  Positioned(
                    left: centre - knob / 2,
                    top: (height - knob) / 2,
                    child: _Knob(
                      cursor: cursorOf(thumb: true),
                      live: live,
                      child: SizedBox.square(
                        dimension: knob,
                        child: FrostedGlass(
                          material: FrostedMaterial.paint,
                          radius: BorderRadius.circular(
                            FrostedStyleLayers.radiusOf(cut, knob, knob / 2),
                          ),
                          shape: cut,
                          // A token theme's dark knob by night (made for a
                          // switch's light ink) takes the ink on the track.
                          color:
                              s.foreground ??
                              (t.colorScheme.toggleKnob.computeLuminance() > .5
                                  ? t.colorScheme.toggleKnob
                                  : t.colorScheme.textPrimary),
                          edge: thumbEdge,
                          edges: thumbEdges,
                          shadows: s.lift(t.shadows.toggleKnob),
                        ),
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
    // The knob answers a pointer and the keyboard in its size (_Knob); the
    // keyboard's light and lift fall on it too, nothing on the tube.
    slider = FrostedKeyFocus(
      focusNode: node,
      autofocus: autofocus,
      enabled: live,
      radius: FrostedStyleLayers.radiusOf(cut, knob, knob / 2),
      ringInsets: EdgeInsets.symmetric(vertical: (height - knob) / 2),
      keys: {
        if (toward != null) ...{
          LogicalKeyboardKey.arrowRight: toward,
          LogicalKeyboardKey.arrowUp: toward,
        },
        if (away != null) ...{
          LogicalKeyboardKey.arrowLeft: away,
          LogicalKeyboardKey.arrowDown: away,
        },
      },
      child: slider,
    );
    // A style's room round the track and its knob, as Flutter's slider pads.
    if (s.paddingIn(Directionality.of(context)) case final room?) {
      slider = Padding(padding: room, child: slider);
    }
    slider = FrostedDim(
      off: !live,
      child: FrostedOwnPointer(child: slider),
    );
    return Semantics(
      slider: true,
      // It says it takes focus and whether it holds it, and takes it when a
      // screen reader or the browser's Tab gives it to its node, as ui_core's
      // sliders do: on the web the browser's focus lands on the node, and
      // without this the keyboard's light never showed.
      focusable: live,
      focused: live && node.hasFocus,
      onFocus: live ? node.requestFocus : null,
      label: semanticLabel,
      value: _spoken(value),
      increasedValue: up == null
          ? null
          : _spoken(_at(_fraction + step / (max - min))),
      decreasedValue: down == null
          ? null
          : _spoken(_at(_fraction - step / (max - min))),
      onIncrease: up,
      onDecrease: down,
      enabled: live,
      excludeSemantics: true,
      child: slider,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'semanticFormatterCallback',
          semanticFormatterCallback,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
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

// The slider's focus node: the page's, else one of its own, rebuilt as the
// focus comes and goes so the slider says whether it holds it.
class _SliderFocus extends StatefulWidget {
  const _SliderFocus({required this.focusNode, required this.builder});

  final FocusNode? focusNode;
  final Widget Function(BuildContext context, FocusNode node) builder;

  @override
  State<_SliderFocus> createState() => _SliderFocusState();
}

class _SliderFocusState extends State<_SliderFocus> {
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'FrostedSlider'));

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
  }

  @override
  void didUpdateWidget(_SliderFocus old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_changed);
      _node.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _node);
}

// The knob: the cursor over it, and its size saying a pointer rests on it
// (a little larger) or the keyboard holds the slider (larger still).
class _Knob extends StatefulWidget {
  const _Knob({required this.cursor, required this.live, required this.child});

  final MouseCursor cursor;
  final bool live;
  final Widget child;

  @override
  State<_Knob> createState() => _KnobState();
}

class _KnobState extends State<_Knob> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: FrostedClearing.litOf(context) >= 1
            ? frostedKnobHeld
            : _hovered && widget.live
            ? frostedKnobPointed
            : 1,
        duration: motion.fast,
        curve: motion.curve,
        child: widget.child,
      ),
    );
  }
}

// One cursor from a slider's state, as ui_core's RawRangeSlider: the given
// one at the state (disabled, dragged); else the arrow while off, grabbing
// while a pointer holds it (over the knob and the track alike: a quick
// hand is past the knob before a frame brings it), a grab over the knob
// and a click elsewhere. Held: from a press on it to its release.
class _SliderCursor extends StatefulWidget {
  const _SliderCursor({
    required this.live,
    required this.given,
    required this.builder,
  });

  final bool live;
  final MouseCursor? given;
  final Widget Function(MouseCursor Function({required bool thumb}) cursorOf)
  builder;

  @override
  State<_SliderCursor> createState() => _SliderCursorState();
}

class _SliderCursorState extends State<_SliderCursor> {
  bool _held = false;

  void _hold(bool on) {
    if (_held != on) setState(() => _held = on);
  }

  MouseCursor _cursorOf({required bool thumb}) {
    final given = widget.given;
    if (given != null) {
      return WidgetStateProperty.resolveAs<MouseCursor>(given, {
        if (!widget.live) WidgetState.disabled,
        if (widget.live && _held) WidgetState.dragged,
      });
    }
    if (!widget.live) return SystemMouseCursors.basic;
    if (_held) return SystemMouseCursors.grabbing;
    return thumb ? SystemMouseCursors.grab : SystemMouseCursors.click;
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.live ? (_) => _hold(true) : null,
    onPointerUp: (_) => _hold(false),
    onPointerCancel: (_) => _hold(false),
    child: MouseRegion(
      cursor: _cursorOf(thumb: false),
      child: widget.builder(_cursorOf),
    ),
  );
}
