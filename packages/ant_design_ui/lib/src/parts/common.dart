import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// Reads the theme, the style and the states for one component.
class AntPart {
  /// Reads [layers] in [states]; the first style wins.
  AntPart(
    BuildContext context,
    List<AntStyle?> layers,
    Set<WidgetState> states, {
    AntSize size = AntSize.middle,
    bool control = true,
  }) : this._(AntTheme.of(context), context, layers, states, size, control);

  AntPart._(
    this.theme,
    this.context,
    List<AntStyle?> layers,
    Set<WidgetState> given,
    this.asked,
    this.isControl,
  ) : size = theme.device != AntDevice.tablet || !isControl
          ? asked
          : asked == AntSize.small
          ? AntSize.middle
          : AntSize.large,
      // A phone's parts know no pointer over them.
      states = theme.isMobile && given.contains(WidgetState.hovered)
          ? given.difference(const {WidgetState.hovered})
          : given,
      look = RawStyleOf(layers, given),
      direction = Directionality.of(context);

  /// Where it is built.
  final BuildContext context;

  /// The current states.
  final Set<WidgetState> states;

  /// The size it was given.
  final AntSize asked;

  /// The size it is drawn in: a control is a step larger on a tablet.
  final AntSize size;

  /// Whether it is a control, which a finger needs larger.
  final bool isControl;

  /// The theme.
  final AntThemeData theme;

  /// The style for the current states.
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// The colours.
  AntColors get colors => theme.colors;

  /// The text styles.
  AntTextTheme get type => theme.textTheme;

  /// The heights and spaces.
  AntMetrics get metrics => theme.metrics;

  /// Those of what nobody presses, on a tablet as large as on a desktop.
  AntMetrics get still =>
      isMobile ? theme.mobile.metrics : theme.desktop.metrics;

  /// The corners of the theme.
  AntCorners get corners => theme.corners;

  /// Whether the components for a phone are shown.
  bool get isMobile => theme.isMobile;

  /// Whether the pointer is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether it has the focus.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// Whether it is selected.
  bool get isSelected => states.contains(WidgetState.selected);

  /// The height of a control of this size.
  double get height => (isControl ? metrics : still).height(asked);

  /// The radius of a control of this size.
  double get radius => corners.of(size);

  /// The radius of round ends: half the height, or at most
  /// [AntCorners.fullMaxRadius].
  double get roundEnd => corners.fullMaxRadius ?? double.infinity;

  /// The radius [own], or less when [AntCorners.fullMaxRadius] is below 24.
  double corner(double own) =>
      own * math.min(1, (corners.fullMaxRadius ?? 24) / 24);

  /// The text style of a control of this size on a desktop.
  TextStyle get words => size == AntSize.large ? type.large : type.base;

  /// The font size of [words], also for an icon beside them.
  double get em => words.fontSize!;

  /// The colour of [tone] in these states.
  Color toneOf(AntTone tone) => isPressed
      ? tone.active
      : isHovered
      ? tone.hover
      : tone.base;

  /// One of the three colours, by the states.
  Color pick(Color rest, Color hover, Color active) => isPressed
      ? active
      : isHovered
      ? hover
      : rest;

  /// The colour of the text when nothing else sets one.
  Color get inkOwn => isDisabled ? colors.textQuaternary : colors.text;

  /// The colour of the border in the style: of `side`, or else `sideColor`.
  Color? get rimColor => look.side?.color ?? look.sideColor;

  /// The width of the border in the style; null when it has no `side`.
  double? get rimWidth => switch (look.side) {
    null => null,
    BorderSide(style: BorderStyle.none) => 0,
    final side => side.width,
  };

  /// The border: the one of the style, or one of 1 in [own].
  BorderSide rimOr(Color own) => rimWidth == 0
      ? BorderSide.none
      : BorderSide(color: rimColor ?? own, width: rimWidth ?? 1);

  /// [own] with only the `side` and the `shadows` of the style.
  AntFace rimmed(AntFace own) => own.copyWith(
    line: look.side?.color,
    lineWidth: rimWidth,
    isRimmed: look.side == null && look.shadows == null ? null : true,
    shadows: look.shadows,
  );

  /// [own] with the values of the style: with [rim] also its `side` and
  /// `shadows`, and with [ring] the focus ring.
  AntFace face(AntFace own, {bool ring = true, bool rim = true}) {
    final face = own.copyWith(
      fill: look.backgroundColor,
      line: look.sideColor,
      corners: look.borderRadius?.resolve(direction),
      focus: ring && isFocused && !isDisabled ? true : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The corners of [own], or those of the style.
  BorderRadius cornersOf(AntFace own) =>
      look.borderRadius?.resolve(direction) ??
      own.corners ??
      BorderRadius.circular(own.radius.isFinite ? own.radius : 999);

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

  /// The mouse cursor: the one of the style, or a hand, and a forbidden sign
  /// when not [enabled].
  static MouseCursor cursor(List<AntStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor ??
      (enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden);

  /// A box that looks like [own] with the values of the style over it. [ring]
  /// and [rim] are as in [face].
  Widget surface(
    AntFace own, {
    Duration duration = antMid,
    Curve curve = Curves.ease,
    bool ring = true,
    bool rim = true,
    Widget? child,
  }) => AntSurface(
    face: face(own, ring: ring, rim: rim),
    duration: duration,
    curve: curve,
    child: child,
  );
}

/// Tells a menu about the side menu it is in: the background, whether the text
/// is white, and whether it is collapsed.
class AntSideScope extends InheritedWidget {
  /// Tells the menus in [child].
  const AntSideScope({
    super.key,
    required this.ground,
    required this.dark,
    required this.collapsed,
    required super.child,
  });

  /// The background.
  final Color ground;

  /// Whether the text is white.
  final bool dark;

  /// Whether only the icons are shown.
  final bool collapsed;

  /// The side menu around [context]; null when there is none.
  static AntSideScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntSideScope>();

  @override
  bool updateShouldNotify(AntSideScope old) =>
      old.ground != ground || old.dark != dark || old.collapsed != collapsed;
}

/// The colour over a component on a phone while it is pressed.
const Color antVeil = Color(0x14000000);

/// The line height on a phone where Ant Design Mobile sets none.
const double antOwnLine = 7 / 6;

/// The opacity of a disabled component on a phone.
const double antOffShare = 0.4;

/// [child], paler when it is disabled on a phone. On a desktop it stays as it
/// is.
Widget antPale(AntPart part, Widget child) => part.isMobile && part.isDisabled
    ? Opacity(opacity: antOffShare, child: child)
    : child;

/// A text whose colour fades to the next when it changes.
class AntWords extends StatefulWidget {
  /// [child] in [style].
  const AntWords({
    super.key,
    required this.style,
    this.icon,
    this.iconSize,
    this.maxLines,
    this.textAlign,
    this.duration = antMid,
    this.curve = Curves.ease,
    required this.child,
  });

  /// The text style, whose colour is also that of the icons.
  final TextStyle style;

  /// The colour of the icons; that of the text when null.
  final Color? icon;

  /// The size of the icons; that of the text when null.
  final double? iconSize;

  /// How many lines it has at most; null for no limit.
  final int? maxLines;

  /// The alignment of the text.
  final TextAlign? textAlign;

  /// How long a change takes.
  final Duration duration;

  /// The curve of a change.
  final Curve curve;

  /// The text.
  final Widget child;

  @override
  State<AntWords> createState() => _AntWordsState();
}

class _AntWordsState extends State<AntWords> {
  AntColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final theme = AntTheme.of(context);
    final turned = _colors != null && _colors != theme.colors;
    _colors = theme.colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration:
          turned ||
              theme.isMobile ||
              RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : widget.duration,
      curve: widget.curve,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: widget.icon == null || widget.icon == widget.style.color
                ? DefaultTextStyle.of(context).style.color
                : widget.icon,
            size: widget.iconSize ?? widget.style.fontSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Gives a component the least area that can be pressed.
class AntPressable extends StatelessWidget {
  /// Gives [child] an area that is large enough to press.
  const AntPressable({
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

/// [layers] as one style for something inside the component, without
/// background, border, corners, shadows, padding and `minimumSize`.
AntStyle antInnerStyle(List<AntStyle?> layers) =>
    antItemStyle(RawStyle.layered(layers))!;

/// [style] for the rows or items of a component, without background, border,
/// corners, shadows, padding and `minimumSize`.
AntStyle? antItemStyle(AntStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// [style], from a theme, without `side` and `shadows`, for a button without a
/// box.
AntStyle? antBoxlessStyle(AntStyle? style) => style?.copyWith(
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// Tells [builder] whether to show the focus: only when it came with the
/// keyboard.
class AntFocusShown extends StatefulWidget {
  /// Watches whether the component is [focused].
  const AntFocusShown({
    super.key,
    required this.focused,
    required this.builder,
  });

  /// Whether the component has the focus.
  final bool focused;

  /// Builds the component.
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<AntFocusShown> createState() => _AntFocusShownState();
}

class _AntFocusShownState extends State<AntFocusShown> {
  late final RawFocusShown _ring;
  // The part is about to be built with what it hears.
  bool _building = true;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (!_building && mounted) setState(() {});
    });
    if (widget.focused) _ring.onFocusChange(true);
    _building = false;
  }

  @override
  void didUpdateWidget(AntFocusShown old) {
    super.didUpdateWidget(old);
    if (old.focused == widget.focused) return;
    _building = true;
    _ring.onFocusChange(widget.focused);
    _building = false;
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ring.value);
}

/// Lets a small button react to a press around it, without more space in the
/// layout.
class AntReach extends SingleChildRenderObjectWidget {
  /// A larger area to press for [child].
  const AntReach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn());

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context).sizeOn();
}

class _RenderReach extends RenderProxyBox {
  _RenderReach(this.least);

  Size least;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final middle = size.center(Offset.zero);
    final reach = Rect.fromCenter(
      center: middle,
      width: math.max(size.width, least.width),
      height: math.max(size.height, least.height),
    );
    if (!reach.contains(position)) return false;
    // The nearest place in it, or its middle where that is only its edge.
    final nearest = Offset(
      position.dx.clamp(0, math.max(0, size.width - 0.1)),
      position.dy.clamp(0, math.max(0, size.height - 0.1)),
    );
    return antHit(result, child!, nearest) || antHit(result, child!, middle);
  }
}

/// Whether [box] is hit at [place], wherever the pointer is.
bool antHit(BoxHitTestResult result, RenderBox box, Offset place) =>
    result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(place),
      position: place,
      hitTest: (result, _) => box.hitTest(result, position: place),
    );

/// The border of something above the page on a phone in dark mode, where both
/// have the same background; null otherwise.
Color? antEdge(AntPart part) =>
    part.isMobile && part.colors.isDark ? part.colors.border : null;

/// A line, 1 thick.
class AntHairline extends StatelessWidget {
  /// A line in [color].
  const AntHairline({super.key, this.color, this.direction = Axis.horizontal});

  /// The colour; that of the lines in a card when null.
  final Color? color;

  /// Whether the line is horizontal or vertical.
  final Axis direction;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: direction == Axis.vertical ? 1 : null,
    height: direction == Axis.horizontal ? 1 : null,
    child: ColoredBox(
      color: color ?? AntTheme.of(context).colors.borderSecondary,
    ),
  );
}
