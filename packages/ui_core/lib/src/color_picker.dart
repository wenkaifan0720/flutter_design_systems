/// A colour picker: an area for the saturation and the brightness, and sliders
/// for the hue and the alpha.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'drag_escape.dart';
import 'focus_shown.dart';
import 'form_field.dart' show RawInputDecorator;
import 'internal/drags.dart';
import 'internal/key_owner.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'value_handle.dart';

/// Holds the colour of a picker, and keeps the hue when the colour is a grey.
/// You create it and dispose it.
///
/// ```dart
/// RawColorController(const Color(0xFF3366FF))
/// ```
///
/// {@category Forms & fields}
class RawColorController extends ValueNotifier<HSVColor> {
  /// A controller that starts with [initial].
  RawColorController([Color initial = const Color(0xFF000000)])
    : super(HSVColor.fromColor(initial));

  /// The colour.
  Color get color => value.toColor();

  /// Changes the colour. For a grey, the hue stays as it was.
  set color(Color color) {
    final next = HSVColor.fromColor(color);
    final grey = next.saturation == 0 || next.value == 0;
    value = grey ? next.withHue(value.hue) : next;
  }

  /// The hue, from 0 to 360.
  double get hue => value.hue;

  set hue(double hue) => value = value.withHue(hue.clamp(0.0, 360.0));

  /// The saturation, from 0 to 1.
  double get saturation => value.saturation;

  set saturation(double s) => value = value.withSaturation(s.clamp(0.0, 1.0));

  /// The brightness, from 0 to 1.
  double get brightness => value.value;

  set brightness(double v) => value = value.withValue(v.clamp(0.0, 1.0));

  /// The alpha, from 0 to 1.
  double get alpha => value.alpha;

  set alpha(double a) => value = value.withAlpha(a.clamp(0.0, 1.0));

  /// The colour as text: `#RRGGBB`, or `#RRGGBBAA` when it isn't opaque.
  String get hex {
    final c = color;
    String two(double x) =>
        (x * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    final rgb = '#${two(c.r)}${two(c.g)}${two(c.b)}';
    return c.a >= 1 ? rgb : '$rgb${two(c.a)}';
  }

  /// Sets the colour from [text]: `#RGB`, `#RRGGBB` or `#RRGGBBAA`, with or
  /// without the `#`. For anything else it returns false and changes nothing.
  bool setHex(String text) {
    var t = text.trim();
    if (t.startsWith('#')) t = t.substring(1);
    if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(t)) return false;
    if (t.length == 3) t = [for (final ch in t.split('')) '$ch$ch'].join();
    if (t.length == 6) t = '${t}FF';
    if (t.length != 8) return false;
    final n = int.parse(t, radix: 16);
    color = Color(((n & 0xFF) << 24) | (n >> 8));
    return true;
  }
}

/// What a [RawColorSlider] changes.
///
/// {@category Forms & fields}
enum RawColorChannel {
  /// The hue, from 0 to 360.
  hue,

  /// The saturation, from 0 to 1.
  saturation,

  /// The brightness, from 0 to 1.
  brightness,

  /// The alpha, from 0 to 1.
  alpha;

  /// The largest value.
  double get max => this == hue ? 360 : 1;

  /// The value in [color].
  double of(HSVColor color) => switch (this) {
    hue => color.hue,
    saturation => color.saturation,
    brightness => color.value,
    alpha => color.alpha,
  };
}

void _setChannel(RawColorController c, RawColorChannel ch, double v) {
  switch (ch) {
    case RawColorChannel.hue:
      c.hue = v;
    case RawColorChannel.saturation:
      c.saturation = v;
    case RawColorChannel.brightness:
      c.brightness = v;
    case RawColorChannel.alpha:
      c.alpha = v;
  }
}

/// What a [RawColorArea]'s builders get to draw the area and its thumb.
///
/// {@category Forms & fields}
@immutable
class RawColorAreaDetails {
  /// Made by the area.
  const RawColorAreaDetails({required this.color, required this.states});

  /// The colour. The thumb is at its saturation, from left to right, and at its
  /// brightness, from bottom to top.
  final HSVColor color;

  /// The thumb's states: focused (by the keyboard), hovered, pressed and
  /// dragged, and error while a [RawInputDecorator] round the area has an
  /// error.
  final Set<WidgetState> states;
}

/// An area where the user sets the saturation, from left to right, and the
/// brightness, from bottom to top, for the hue of [controller].
///
/// Give it a limited width and height. It isn't mirrored in right-to-left text.
///
/// ```dart
/// RawColorArea(
///   controller: controller,
///   builder: (context, area) => const SizedBox.expand(),
///   thumbBuilder: (context, area) => const SizedBox(width: 16, height: 16),
/// )
/// ```
///
/// {@category Forms & fields}
class RawColorArea extends StatefulWidget {
  /// An area for the colour of [controller].
  const RawColorArea({
    super.key,
    required this.controller,
    required this.builder,
    required this.thumbBuilder,
    this.step = 0.01,
    this.semanticLabel,
    this.thumbSize = const Size(40, 40),
    this.focusNode,
    this.autofocus = false,
  }) : assert(step > 0);

  /// Holds the colour. You create it and dispose it.
  final RawColorController controller;

  /// Builds the area, such as the hue with two gradients over it.
  final Widget Function(BuildContext context, RawColorAreaDetails area) builder;

  /// Builds the thumb, centred in a box of [thumbSize].
  final Widget Function(BuildContext context, RawColorAreaDetails area)
  thumbBuilder;

  /// How much an arrow key changes the saturation or the brightness, of 1. With
  /// Shift it is ten times as much.
  final double step;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.colorAreaLabel].
  final String? semanticLabel;

  /// The size of the thumb's tap target.
  final Size thumbSize;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<RawColorArea> createState() => _RawColorAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawColorController>('controller', controller))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawColorAreaDetails area)
        >.has('builder', builder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawColorAreaDetails area)
        >.has('thumbBuilder', thumbBuilder),
      )
      ..add(DoubleProperty('step', step, defaultValue: 0.01))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Size>(
          'thumbSize',
          thumbSize,
          defaultValue: const Size(40, 40),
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
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawColorAreaState extends State<RawColorArea> {
  bool _focused = false;
  // Shown as a browser's :focus-visible shows it (internal/focus_visible.dart).
  late final RawFocusShown _focus;
  bool _hovered = false;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _focused = on));
    RawWebSemantics.ensure();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  RawColorController get _c => widget.controller;

  void _at(Offset p, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _c.value = _c.value
        .withSaturation((p.dx / size.width).clamp(0.0, 1.0))
        .withValue((1 - p.dy / size.height).clamp(0.0, 1.0));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    final step =
        widget.step * (HardwareKeyboard.instance.isShiftPressed ? 10 : 1);
    final v = _c.value;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _c.saturation = v.saturation + step;
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _c.saturation = v.saturation - step;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _c.brightness = v.value + step;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _c.brightness = v.value - step;
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    // The reader's direction, for what a screen reader says of the area.
    final reading = Directionality.maybeOf(context);
    final wrong = RawInputDecorator.isErrorOf(context);
    // A colour area is not mirrored right to left: saturation grows rightward.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ValueListenableBuilder<HSVColor>(
        valueListenable: _c,
        builder: (context, hsv, _) {
          final area = RawColorAreaDetails(
            color: hsv,
            states: {
              if (_focused) WidgetState.focused,
              if (_hovered) WidgetState.hovered,
              if (_dragging) ...{WidgetState.pressed, WidgetState.dragged},
              if (wrong) WidgetState.error,
            },
          );
          // "Saturation 40%, Brightness 60%", in the reader's words, digits
          // and percent sign.
          String said(double brightness) => [
            '${words.colorChannelLabel(RawColorChannel.saturation)} '
                '${words.formatPercent(hsv.saturation)}',
            '${words.colorChannelLabel(RawColorChannel.brightness)} '
                '${words.formatPercent(brightness)}',
          ].join(words.listSeparator);
          final page = widget.step * 10;
          // A screen reader's slider goes one way: the area's own node sets
          // the brightness, and one after it the saturation. That one is a
          // pixel tall, so it takes no press meant for the area.
          Widget sliders(Widget area) => Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              area,
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 1,
                child: Semantics(
                  container: true,
                  slider: true,
                  textDirection: reading,
                  label: words.colorChannelLabel(RawColorChannel.saturation),
                  value: words.formatPercent(hsv.saturation),
                  increasedValue: words.formatPercent(
                    (hsv.saturation + page).clamp(0.0, 1.0),
                  ),
                  decreasedValue: words.formatPercent(
                    (hsv.saturation - page).clamp(0.0, 1.0),
                  ),
                  onIncrease: () => _c.saturation = hsv.saturation + page,
                  onDecrease: () => _c.saturation = hsv.saturation - page,
                ),
              ),
            ],
          );
          return sliders(
            Semantics(
              container: true,
              slider: true,
              textDirection: reading,
              label: widget.semanticLabel ?? words.colorAreaLabel,
              value: said(hsv.value),
              increasedValue: said((hsv.value + page).clamp(0.0, 1.0)),
              decreasedValue: said((hsv.value - page).clamp(0.0, 1.0)),
              onIncrease: () => _c.brightness = hsv.value + page,
              onDecrease: () => _c.brightness = hsv.value - page,
              validationResult: wrong
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onKeyEvent: _key,
                child: FocusableActionDetector(
                  focusNode: widget.focusNode,
                  autofocus: widget.autofocus,
                  mouseCursor: SystemMouseCursors.precise,
                  // The focus and the hover themselves, not the detector's
                  // highlights: it reads Flutter's highlight mode as it is
                  // built, and a mouse that connects before any input turns
                  // that mode traditional without telling it.
                  onFocusChange: _focus.onFocusChange,
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final size = Size(box.maxWidth, box.maxHeight);
                        final t = widget.thumbSize;
                        return RawDragEscape<HSVColor>(
                          value: hsv,
                          onEscape: (before) => _c.value = before,
                          child: RawGestureDetector(
                            behavior: HitTestBehavior.opaque,
                            gestures: {
                              PressPanRecognizer:
                                  GestureRecognizerFactoryWithHandlers<
                                    PressPanRecognizer
                                  >(
                                    () => PressPanRecognizer(debugOwner: this),
                                    (drag) => drag
                                      ..onDown = ((d) {
                                        Focus.maybeOf(
                                          context,
                                          createDependency: false,
                                        )?.requestFocus();
                                        _at(d.localPosition, size);
                                      })
                                      ..onStart = ((_) =>
                                          setState(() => _dragging = true))
                                      ..onUpdate = ((d) =>
                                          _at(d.localPosition, size))
                                      ..onEnd = ((_) =>
                                          setState(() => _dragging = false))
                                      ..onCancel = (() =>
                                          setState(() => _dragging = false))
                                      ..gestureSettings =
                                          MediaQuery.maybeGestureSettingsOf(
                                            context,
                                          ),
                                  ),
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: widget.builder(context, area),
                                ),
                                Positioned(
                                  left:
                                      hsv.saturation * size.width - t.width / 2,
                                  top:
                                      (1 - hsv.value) * size.height -
                                      t.height / 2,
                                  width: t.width,
                                  height: t.height,
                                  child: Center(
                                    child: widget.thumbBuilder(context, area),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A slider for one [channel] of a colour, such as the hue.
///
/// ```dart
/// RawColorSlider(
///   controller: controller,
///   channel: RawColorChannel.hue,
///   trackBuilder: (context, channel, color) => const SizedBox(height: 8),
///   thumbBuilder: (context, states) => const SizedBox(width: 16, height: 16),
/// )
/// ```
///
/// {@category Forms & fields}
class RawColorSlider extends StatefulWidget {
  /// A slider for the [channel] of the colour in [controller].
  const RawColorSlider({
    super.key,
    required this.controller,
    required this.channel,
    required this.trackBuilder,
    required this.thumbBuilder,
    this.semanticLabel,
    this.thumbSize = const Size(40, 40),
    this.focusNode,
    this.autofocus = false,
  });

  /// Holds the colour. You create it and dispose it.
  final RawColorController controller;

  /// What it changes.
  final RawColorChannel channel;

  /// Builds the track, such as with all the hues.
  final Widget Function(
    BuildContext context,
    RawColorChannel channel,
    HSVColor color,
  )
  trackBuilder;

  /// Builds the thumb.
  final RawHandleBuilder thumbBuilder;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.colorChannelLabel].
  final String? semanticLabel;

  /// The size of the thumb's tap target.
  final Size thumbSize;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<RawColorSlider> createState() => _RawColorSliderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawColorController>('controller', controller))
      ..add(EnumProperty<RawColorChannel>('channel', channel))
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawColorChannel channel,
            HSVColor color,
          )
        >.has('trackBuilder', trackBuilder),
      )
      ..add(
        ObjectFlagProperty<RawHandleBuilder>.has('thumbBuilder', thumbBuilder),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<Size>(
          'thumbSize',
          thumbSize,
          defaultValue: const Size(40, 40),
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
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

class _RawColorSliderState extends State<RawColorSlider> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final ch = widget.channel;
    final c = widget.controller;
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final t = widget.thumbSize;
    return ValueListenableBuilder<HSVColor>(
      valueListenable: c,
      builder: (context, hsv, _) => LayoutBuilder(
        builder: (context, box) {
          final usable = box.maxWidth - t.width;
          void at(double dx) {
            if (usable <= 0) return;
            var f = ((dx - t.width / 2) / usable).clamp(0.0, 1.0);
            if (rtl) f = 1 - f;
            _setChannel(c, ch, f * ch.max);
          }

          final f = ch.of(hsv) / ch.max;
          // A press on the track moves the thumb there (the click cursor);
          // the thumb grabs, and a drag holds (grabbing) over the slider.
          return MouseRegion(
            cursor: _dragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.click,
            child: RawDragEscape<HSVColor>(
              value: hsv,
              onEscape: (before) => c.value = before,
              child: GestureDetector(
                supportedDevices: controlDragDevices,
                behavior: HitTestBehavior.opaque,
                // The handle is the slider to a screen reader.
                excludeFromSemantics: true,
                // As RawSlider's: a finger that scrolls the page from here
                // leaves the colour as it is.
                onTapDown: (d) => at(d.localPosition.dx),
                onHorizontalDragStart: (d) {
                  at(d.localPosition.dx);
                  setState(() => _dragging = true);
                },
                onHorizontalDragUpdate: (d) => at(d.localPosition.dx),
                onHorizontalDragEnd: (_) => setState(() => _dragging = false),
                onHorizontalDragCancel: () => setState(() => _dragging = false),
                child: SizedBox(
                  height: t.height,
                  width: box.maxWidth,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: t.width / 2,
                        right: t.width / 2,
                        top: 0,
                        bottom: 0,
                        // The track spans the row; its own height, centred.
                        child: Center(
                          child: SizedBox(
                            width: double.infinity,
                            child: ExcludeSemantics(
                              // Anew in the other reading direction: a
                              // BoxDecoration keeps its gradient otherwise.
                              child: KeyedSubtree(
                                key: ValueKey(rtl),
                                child: widget.trackBuilder(context, ch, hsv),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (rtl ? 1 - f : f) * usable,
                        top: 0,
                        width: t.width,
                        height: t.height,
                        child: RawValueHandle(
                          value: ch.of(hsv),
                          max: ch.max,
                          step: ch == RawColorChannel.hue ? 1 : 0.01,
                          pageStep: ch == RawColorChannel.hue ? 10 : 0.1,
                          dragging: _dragging,
                          minimumSize: t,
                          focusNode: widget.focusNode,
                          autofocus: widget.autofocus,
                          semanticLabel:
                              widget.semanticLabel ??
                              words.colorChannelLabel(ch),
                          // In the reader's digits: the hue in degrees ("270°"),
                          // the others as a percentage.
                          semanticFormatterCallback: ch == RawColorChannel.hue
                              ? (v) => '${words.formatDecimal(v.round())}°'
                              : words.formatPercent,
                          onChanged: (v) => _setChannel(c, ch, v),
                          builder: widget.thumbBuilder,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A colour picker: a [RawColorArea] for the saturation and the brightness, a
/// slider for the hue and, with [showAlpha], one for the alpha.
///
/// ```dart
/// RawColorPicker(
///   controller: controller,
///   areaBuilder: (context, area) => const SizedBox.expand(),
///   areaThumbBuilder: (context, area) =>
///       const SizedBox(width: 16, height: 16),
///   trackBuilder: (context, channel, color) => const SizedBox(height: 8),
///   thumbBuilder: (context, states) => const SizedBox(width: 16, height: 16),
/// )
/// ```
///
/// {@category Forms & fields}
class RawColorPicker extends StatelessWidget {
  /// A picker for the colour of [controller].
  const RawColorPicker({
    super.key,
    required this.controller,
    required this.areaBuilder,
    required this.areaThumbBuilder,
    required this.trackBuilder,
    required this.thumbBuilder,
    this.showAlpha = false,
    this.areaHeight = 180,
    this.layoutBuilder,
  }) : assert(areaHeight > 0);

  /// Holds the colour. You create it and dispose it.
  final RawColorController controller;

  /// Builds the area.
  final Widget Function(BuildContext context, RawColorAreaDetails area)
  areaBuilder;

  /// Builds the thumb of the area.
  final Widget Function(BuildContext context, RawColorAreaDetails area)
  areaThumbBuilder;

  /// Builds the track of a slider.
  final Widget Function(
    BuildContext context,
    RawColorChannel channel,
    HSVColor color,
  )
  trackBuilder;

  /// Builds the thumb of a slider.
  final RawHandleBuilder thumbBuilder;

  /// Whether it has a slider for the alpha.
  final bool showAlpha;

  /// The height of the area.
  final double areaHeight;

  /// Lays out the area and the sliders, such as with a field for the hex value;
  /// null puts them in a column.
  final Widget Function(BuildContext context, List<Widget> parts)?
  layoutBuilder;

  @override
  Widget build(BuildContext context) {
    final parts = [
      SizedBox(
        height: areaHeight,
        child: RawColorArea(
          controller: controller,
          builder: areaBuilder,
          thumbBuilder: areaThumbBuilder,
        ),
      ),
      RawColorSlider(
        controller: controller,
        channel: RawColorChannel.hue,
        trackBuilder: trackBuilder,
        thumbBuilder: thumbBuilder,
      ),
      if (showAlpha)
        RawColorSlider(
          controller: controller,
          channel: RawColorChannel.alpha,
          trackBuilder: trackBuilder,
          thumbBuilder: thumbBuilder,
        ),
    ];
    return layoutBuilder?.call(context, parts) ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: parts,
        );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawColorController>('controller', controller))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawColorAreaDetails area)
        >.has('areaBuilder', areaBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawColorAreaDetails area)
        >.has('areaThumbBuilder', areaThumbBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawColorChannel channel,
            HSVColor color,
          )
        >.has('trackBuilder', trackBuilder),
      )
      ..add(
        ObjectFlagProperty<RawHandleBuilder>.has('thumbBuilder', thumbBuilder),
      )
      ..add(
        FlagProperty(
          'showAlpha',
          value: showAlpha,
          ifTrue: 'showAlpha',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('areaHeight', areaHeight, defaultValue: 180))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> parts)
        >.has('layoutBuilder', layoutBuilder),
      );
  }
}
