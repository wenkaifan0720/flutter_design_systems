import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// Reads the theme, the style and the states for one component.
class SpectrumPart {
  /// Reads [layers] in [states]; the first style wins.
  SpectrumPart(
    BuildContext context,
    List<SpectrumStyle?> layers,
    this.states, {
    this.size = SpectrumSize.m,
  }) : theme = SpectrumTheme.of(context),
       look = RawStyleOf(layers, states),
       direction = Directionality.of(context);

  /// The current states.
  final Set<WidgetState> states;

  /// The size.
  final SpectrumSize size;

  /// The theme.
  final SpectrumThemeData theme;

  /// The style for the current states.
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  SpectrumPart._still(SpectrumPart of)
    : states = of.states.difference(const {WidgetState.focused}),
      size = of.size,
      theme = of.theme,
      look = const RawStyleOf([], {}),
      direction = of.direction;

  /// The same without the style and the focus, for something inside that is
  /// drawn as usual.
  SpectrumPart get still => SpectrumPart._still(this);

  /// The colours.
  SpectrumColors get colors => theme.colors;

  /// The text styles.
  SpectrumTextTheme get type => theme.textTheme;

  /// The corners of the theme.
  SpectrumCorners get corners => theme.corners;

  /// The scale of the device.
  SpectrumScale get scale => type.scale;

  /// Whether the sizes are those for a mouse, not for touch.
  bool get isMedium => scale == SpectrumScale.medium;

  /// Whether the pointer is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether it has the keyboard's focus.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// Whether it is selected.
  bool get isSelected => states.contains(WidgetState.selected);

  /// Whether it is hovered, pressed or focused; all three look the same.
  bool get isActive => !isDisabled && (isHovered || isPressed || isFocused);

  /// [value] in the scale of the device.
  double px(double value) => value * scale.factor;

  /// The height of a button or a field of this size.
  double get height => px(size.height);

  /// That height with the user's text size.
  double heightOf(BuildContext context) =>
      height + math.max(0, MediaQuery.textScalerOf(context).scale(line) - line);

  /// The size of a checkbox of this size.
  double get box => px(size.box);

  /// The space before the text of an action button or a field.
  double get edge => height * 3 / 8;

  /// The text style for this size.
  TextStyle get words => type.ui.of(size);

  /// The font size.
  double get em => words.fontSize!;

  /// The height of a line of text, which is also the size of an icon.
  double get line => em * words.height!;

  /// The space between an icon and the text.
  double get gap => em * (scale == SpectrumScale.medium ? 6 / 14 : 8 / 17);

  /// How much closer to the border an icon is than a text.
  double get iconInset => em * 2 / 14;

  /// The space between a checkbox or a switch and its label.
  double get boxGap => em * 10 / 14;

  /// The radius of an action button or a field of this size.
  double get radius => SpectrumCorners.at(corners.control, size);

  /// The colour of [ramp] at [step], or the next one while it [isActive].
  Color step(SpectrumRamp ramp, int step) =>
      isActive ? ramp.after(step) : ramp[step];

  /// The colour of the text for the current states.
  Color get inkOwn => isDisabled
      ? colors.disabled
      : isActive
      ? colors.heading
      : colors.body;

  /// The colour of the border in the style: of `side`, or else `sideColor`.
  Color? get rimColor => look.side?.color ?? look.sideColor;

  /// The width of the border in the style; null when it has no `side`.
  double? get rimWidth => switch (look.side) {
    null => null,
    BorderSide(style: BorderStyle.none) => 0,
    final side => side.width,
  };

  /// The border: the one of the style, or [own] with [width].
  BorderSide rimOr(Color own, {double width = 1}) => rimWidth == 0
      ? BorderSide.none
      : BorderSide(color: rimColor ?? own, width: rimWidth ?? width);

  /// [own] with only the `side` and the `shadows` of the style.
  SpectrumFace rimmed(SpectrumFace own) => own.copyWith(
    line: look.side?.color,
    lineWidth: rimWidth,
    // Round the box it would cover the shadows.
    lineOutside: look.side == null ? null : false,
    isRimmed: look.side == null ? null : true,
    shadows: look.shadows,
  );

  /// [own] with the values of the style and the focus ring. `side` and
  /// `shadows` only with [rim].
  SpectrumFace face(SpectrumFace own, {bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The colour of the text: the one of the style, or [own].
  Color ink(Color own) => look.foregroundColor ?? own;

  /// The colour of an icon: the one of the style, or [own].
  Color iconInk(Color own) => look.iconColor ?? look.foregroundColor ?? own;

  /// The text style: [own] with the one of the style over it, in [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The padding: the one of the style, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The mouse cursor: the one of the style, or a hand for a link and an arrow
  /// for everything else.
  static MouseCursor cursor(
    List<SpectrumStyle?> layers, {
    bool enabled = true,
    bool isLink = false,
  }) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
      (isLink && enabled ? SystemMouseCursors.click : SystemMouseCursors.basic);

  /// The surface with the style. It gets smaller while pressed unless [sinks]
  /// is false, and fades to a new look unless [fades] is false.
  Widget surface(
    SpectrumFace own, {
    bool sinks = true,
    bool fades = true,
    bool rim = true,
    Widget? child,
  }) {
    final piece = SpectrumSurface(
      face: face(own, rim: rim),
      fades: fades,
      child: child,
    );
    return sinks
        ? SpectrumSink(pressed: isPressed && !isDisabled, child: piece)
        : piece;
  }
}

/// Tells the button that opens a menu whether the menu is open, so that it
/// looks hovered.
class SpectrumOpener extends InheritedWidget {
  /// Tells [child] whether its menu is open.
  const SpectrumOpener({super.key, required this.isOpen, required super.child});

  /// Whether the menu is open.
  final bool isOpen;

  /// [states] for the button at [context].
  static Set<WidgetState> statesOf(
    BuildContext context,
    Set<WidgetState> states,
  ) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumOpener>()?.isOpen ??
          false
      ? {
          ...states.difference(const {WidgetState.pressed}),
          WidgetState.hovered,
        }
      : states;

  @override
  bool updateShouldNotify(SpectrumOpener old) => old.isOpen != isOpen;
}

/// Tells a tag that the keyboard removes it with Backspace or Delete, so that
/// Tab passes its cross by.
class SpectrumOneStop extends InheritedWidget {
  /// Tells the tag in [child].
  const SpectrumOneStop({super.key, required super.child});

  /// Whether the tag at [context] is one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumOneStop>() != null;

  @override
  bool updateShouldNotify(SpectrumOneStop old) => false;
}

/// [style] with the font weight [weight].
TextStyle spectrumWeight(TextStyle style, int weight) => style.copyWith(
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  fontVariations: style.fontVariations == null
      ? null
      : [FontVariation.weight(weight.toDouble())],
);

/// Makes [child] a little smaller while it is pressed.
class SpectrumSink extends StatefulWidget {
  /// Makes [child] smaller while [pressed].
  const SpectrumSink({super.key, required this.pressed, required this.child});

  /// Whether it is pressed.
  final bool pressed;

  /// The widget that gets smaller.
  final Widget child;

  @override
  State<SpectrumSink> createState() => _SpectrumSinkState();
}

class _SpectrumSinkState extends State<SpectrumSink>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    value: widget.pressed ? 1 : 0,
  );
  late final CurvedAnimation _depth = CurvedAnimation(
    parent: _clock,
    curve: spectrumEase,
    reverseCurve: spectrumEase.flipped,
  );

  @override
  void didUpdateWidget(SpectrumSink old) {
    super.didUpdateWidget(old);
    if (widget.pressed == old.pressed) return;
    if (rawReduceMotionOf(context)) {
      _clock.value = widget.pressed ? 1 : 0;
    } else {
      widget.pressed ? _clock.forward() : _clock.reverse();
    }
  }

  @override
  void dispose() {
    _depth.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Sink(depth: _depth, child: widget.child);
}

class _Sink extends SingleChildRenderObjectWidget {
  const _Sink({required this.depth, super.child});

  final Animation<double> depth;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSink(depth);

  @override
  void updateRenderObject(BuildContext context, _RenderSink box) =>
      box.depth = depth;
}

class _RenderSink extends RenderProxyBox {
  _RenderSink(this._depth);

  Animation<double> _depth;
  set depth(Animation<double> value) {
    if (value == _depth) return;
    if (attached) {
      _depth.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _depth = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _depth.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _depth.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_depth.value == 0) {
      layer = null;
      return super.paint(context, offset);
    }
    final near = math.max(math.max(size.height, size.width / 3), 24.0);
    final share = 1 - (1 - near / (near + 2)) * _depth.value;
    final middle = size.center(Offset.zero);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.identity()
        ..translateByDouble(middle.dx, middle.dy, 0, 1)
        ..scaleByDouble(share, share, 1, 1)
        ..translateByDouble(-middle.dx, -middle.dy, 0, 1),
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}

/// A text whose colour fades to a new one.
class SpectrumWords extends StatefulWidget {
  /// [child] in [style].
  const SpectrumWords({
    super.key,
    required this.style,
    this.icon,
    this.iconSize,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The text style, whose colour is also that of the icons.
  final TextStyle style;

  /// The colour of the icons, when it is another.
  final Color? icon;

  /// The size of the icons.
  final double? iconSize;

  /// The most lines.
  final int? maxLines;

  /// The alignment of the text.
  final TextAlign? textAlign;

  /// The text.
  final Widget child;

  @override
  State<SpectrumWords> createState() => _SpectrumWordsState();
}

class _SpectrumWordsState extends State<SpectrumWords> {
  SpectrumColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = SpectrumTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    final time = turned || RawMotionScope.of(context) == RawMotionMode.off
        ? Duration.zero
        : const Duration(milliseconds: 150);
    return AnimatedDefaultTextStyle(
      duration: time,
      curve: spectrumEase,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: widget.icon ?? const Color(0x00000000)),
        duration: time,
        curve: spectrumEase,
        builder: (context, icon, child) => IconTheme.merge(
          data: IconThemeData(
            color: widget.icon == null
                ? DefaultTextStyle.of(context).style.color
                : icon,
            size: widget.iconSize,
          ),
          child: child!,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Gives a component the least area that can be pressed.
class SpectrumPressable extends StatelessWidget {
  /// Gives [child] an area that is large enough to press.
  const SpectrumPressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required this.child,
  });

  /// The least size of the area; the app's when null.
  final Size? minSize;

  /// Where [child] is in a larger area.
  final AlignmentGeometry alignment;

  /// The component.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RawTapTargetPadding(minSize: minSize, alignment: alignment, child: child);
}

/// The styles [layers] as one, for something inside the component: without the
/// values for its box.
SpectrumStyle spectrumInnerStyle(List<SpectrumStyle?> layers) =>
    spectrumItemStyle(RawStyle.layered(layers))!;

/// [style] without the values for the box of a component, for the rows and
/// items in it.
SpectrumStyle? spectrumItemStyle(SpectrumStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
