import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/ring.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

// What every part shares. Not exported.

/// The style and the states of a component, for drawing it.
class HyperPart {
  /// A component in [states] with the styles [layers], of which the first wins.
  HyperPart(BuildContext context, List<HyperStyle?> layers, this.states)
    : _layers = layers,
      theme = HyperTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      ground = HyperGround.of(context),
      isStrong = MediaQuery.maybeHighContrastOf(context) ?? false {
    feel = hyperFeelOf(context, style: look);
  }

  final List<HyperStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// The theme.
  final HyperThemeData theme;

  /// Its style in the [states].
  final RawStyleOf look;

  /// The direction of the text.
  final TextDirection direction;

  /// What it is on.
  final HyperGroundKind ground;

  /// Whether the system setting for more contrast is on.
  final bool isStrong;

  /// Its values of [HyperFeel].
  late final HyperFeel feel;

  /// The colours of the theme.
  HyperColors get colors => theme.colors;

  /// Its accent colour: that of the [feel], or the theme's.
  Color get accent => feel.accent ?? colors.accent;

  /// The outline of what opens above a page, in dark mode and in a theme
  /// without shadows.
  Color? get floatEdge => colors.isDark && !colors.isScene && !isStrong
      ? const Color(0x1FFFFFFF)
      : flatEdge;

  /// The outline of a bar or a round button above a page, in a theme without
  /// shadows.
  Color? get flatEdge => feel.lift != 0
      ? null
      : colors.isDark
      ? const Color(0x1FFFFFFF)
      : colors.rule;

  /// The colour of the focus ring and of the outline of a field that is typed
  /// in.
  Color get ring => hyperRing(colors, accent);

  /// Text and icons on [accent].
  Color get onAccent =>
      feel.onAccent ??
      (feel.accent == null ? colors.onAccent : hyperOn(feel.accent!));

  /// Whether the mouse is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether it is hovered or pressed, and not disabled.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Whether it has the keyboard focus.
  bool get isFocused => states.contains(WidgetState.focused) && !isDisabled;

  /// Whether it is chosen, or on.
  bool get isSelected => states.contains(WidgetState.selected);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// The height [own] in the theme's density. It makes nothing lower than 28.
  double height(double own) =>
      theme.density.height(own, least: math.min(own, 28));

  /// The space [own] above and below the words in something with a [height],
  /// which loses as much of it as the height does.
  double room(double own) =>
      math.max(own / 3, own + theme.density.heightDelta / 2);

  /// A copy of [own] with only the border and the shadows of the style.
  HyperFace rimmed(HyperFace own) {
    final color = look.sideColor;
    return own.copyWith(
      rim:
          look.side ??
          (color == null
              ? null
              : BorderSide(
                  color: color,
                  width: own.edgeWidth > 0 ? own.edgeWidth : 1,
                )),
      shadows: look.shadows,
    );
  }

  /// The surface [face] of a field with the border of the style. If the style
  /// has one border for all states, focus and an error give it the colour
  /// [says]. If the style takes the border away, there is none in any state.
  HyperFace rimmedField(HyperFace face, {required Color? says}) {
    final own = rimmed(face);
    final rim = own.rim;
    if (rim == null || says == null || rim.style == BorderStyle.none) {
      return own;
    }
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.focused, WidgetState.error}),
    );
    if (rest.side != look.side || rest.sideColor != look.sideColor) return own;
    return own.copyWith(
      rim: BorderSide(color: says, width: rim.width),
    );
  }

  /// A copy of [own] with the style, the [feel] and the focus ring; [rim] adds
  /// the style's border and shadows.
  HyperFace face(HyperFace own, {bool rim = true}) {
    final given = look.borderRadius?.resolve(direction).topLeft.x;
    final face = own.copyWith(
      fill: look.backgroundColor,
      radius: given ?? own.radius * feel.corners!,
      smooth: own.smooth * feel.smooth!,
      line: isFocused ? 1 : null,
      edge: isStrong && own.edge == null && own.opacity == 1
          ? colors.rule
          : null,
      edgeWidth: isStrong && own.edge == null ? 1 : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The text colour: the style's, or [own].
  Color ink(Color own) =>
      isDisabled ? colors.inkOff : look.foregroundColor ?? own;

  /// The icon colour: the style's, or [own].
  Color iconInk(Color own) => isDisabled
      ? colors.inkOff
      : look.iconColor ?? look.foregroundColor ?? own;

  /// The text style: [own] with the style's over it, in the colour [ink].
  TextStyle text(TextStyle own, Color ink) {
    final given = look.textStyle;
    // A colour in the style's words counts where it sets none for the part.
    final color = isDisabled || look.foregroundColor != null
        ? ink
        : given?.color ?? ink;
    return own.merge(given).copyWith(color: color);
  }

  /// The space inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The mouse cursor of the style.
  static MouseCursor? cursor(List<HyperStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A surface that looks like [own] in these states; [rim] adds the style's
  /// border and shadows.
  Widget surface(
    HyperFace own, {
    bool rim = true,
    double? sink,
    bool tilts = false,
    bool washes = true,
    Color? wash,
    double hoverBy = 1,
    EdgeInsets overhang = EdgeInsets.zero,
    Widget? child,
    Color? foreground,
    Widget Function(BuildContext context, Color foreground)? builder,
  }) => HyperSurface(
    face: face(own, rim: rim),
    states: states,
    feel: feel,
    sink: sink,
    tilts: tilts,
    washes: washes,
    wash: wash,
    hoverBy: hoverBy,
    overhang: overhang,
    foreground: foreground,
    builder: builder,
    child: child,
  );
}

/// Options in a bar that is lower than a finger needs: they can be pressed a
/// little above and below it too.
class HyperReach extends SingleChildRenderObjectWidget {
  /// [child] with that space.
  const HyperReach({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReach(RawTapTargets.of(context).sizeOn().height);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderReach).least = RawTapTargets.of(context)
          .sizeOn()
          .height;
}

class _RenderReach extends RenderShiftedBox {
  _RenderReach(this._least) : super(null);

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  Size _with(Size child, BoxConstraints constraints) =>
      constraints.constrain(Size(child.width, math.max(child.height, _least)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _least);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _least);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _with(child!.getDryLayout(constraints), constraints);

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    size = _with(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      ((size.height - child.size.height) / 2).floorToDouble(),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child!;
    final at = (child.parentData! as BoxParentData).offset;
    final y = (position.dy - at.dy).clamp(0.0, child.size.height - 0.01);
    return result.addWithPaintOffset(
      offset: Offset(at.dx, position.dy - y),
      position: position,
      hitTest: (result, at) => child.hitTest(result, position: at),
    );
  }
}

/// [own] in the font weight of a row's title, for the hint in an empty field.
TextStyle hyperFirm(TextStyle own, HyperPart part) {
  final firm = part.theme.textTheme.bodyStrong;
  return own.copyWith(
    fontWeight: firm.fontWeight,
    fontVariations: firm.fontVariations,
  );
}

/// Tells a round button that it is beside the bar of a phone, where it is of
/// glass too.
class HyperDockScope extends InheritedWidget {
  /// Tells [child].
  const HyperDockScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperDockScope>() != null;

  @override
  bool updateShouldNotify(HyperDockScope old) => false;
}

/// Whether the bar at the bottom of a phone, with the style and the feel of
/// [part], can be seen through.
bool hyperFootIsGlass(HyperPart part) =>
    part.colors.bar.a * part.feel.glass!.tint! < 0.995;

/// The colour of the glass of the bar at the bottom of a phone and of the
/// button beside it. A [HyperColors.bar] of the app stays as it is.
Color hyperFootFill(HyperPart part) {
  final c = part.colors;
  if (!hyperFootIsGlass(part)) return c.bar;
  final page = c.page;
  if (c.isScene) {
    return c.bar == page.withValues(alpha: 0.42)
        ? _clearer(page).withValues(alpha: 0.78)
        : c.bar;
  }
  final own = c.isDark ? HyperColors.dark : HyperColors.light;
  if (c.bar == own.onPicture.bar) return c.bar.withValues(alpha: 0.74);
  return !c.isDark && c.bar == page.withValues(alpha: 0.58)
      ? Color.lerp(page, const Color(0xFFFFFFFF), 0.45)!.withValues(alpha: 0.56)
      : c.bar;
}

// [shade] stronger, and brighter as long as white words read well on it.
Color _clearer(Color shade) {
  final own = HSLColor.fromColor(shade);
  var clear = own.withSaturation(math.min(own.saturation * 1.25, 1));
  for (var i = 0; i < 10; i++) {
    final next = clear.withLightness(math.min(clear.lightness + 0.01, 1));
    if (1.05 / (next.toColor().computeLuminance() + 0.05) < 6) break;
    clear = next;
  }
  return clear.toColor();
}

/// A group of its own in the order of the Tab key, so that a page's bar and the
/// rows behind it don't mix.
class HyperTabRun extends StatelessWidget {
  /// For a box or a sliver.
  const HyperTabRun({super.key, required this.child});

  /// What the Tab key goes through as one group.
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: RawReadingOrderTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    ),
    child: child,
  );
}

/// Tells what is in it that it is in a toolbar: a menu opens beside the bar
/// then, and the focus ring of a button is inside the bar.
class HyperToolbarScope extends InheritedWidget {
  /// Tells [child].
  const HyperToolbarScope({super.key, required super.child});

  /// Whether [context] is in one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperToolbarScope>() != null;

  /// The surface [face] of a button in a toolbar, as round as the bar.
  static HyperFace faceOf(BuildContext context, HyperFace face) =>
      of(context) ? face.copyWith(radius: 100, smooth: 0, lineGap: -2.5) : face;

  @override
  bool updateShouldNotify(HyperToolbarScope old) => false;
}

/// Tells a search field below a large title how far it has gone away.
class HyperFolding extends InheritedWidget {
  /// Tells [child].
  const HyperFolding({super.key, required this.words, required super.child});

  /// The opacity of its text.
  final Animation<double> words;

  /// That of the field at [context]; null for a field that stays.
  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperFolding>()?.words;

  @override
  bool updateShouldNotify(HyperFolding old) => words != old.words;
}

/// The colour behind what is chosen in a bar at the top, or [atFoot] in one at
/// the bottom.
Color hyperChosenInBar(HyperColors c, {bool atFoot = false}) => c.isScene
    ? c.chosen
    : c.chosen.withValues(
        alpha:
            c.chosen.a *
            (!c.isDark
                ? 0.75
                : atFoot
                ? 0.83
                : 1),
      );

/// White or black, whichever is easier to read on [color].
Color hyperOn(Color color) => color.computeLuminance() > 0.42
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

/// Text and icons in one colour.
Widget hyperWords(
  Widget child, {
  required TextStyle style,
  Color? icon,
  double? iconSize,
  int? maxLines,
  TextAlign? textAlign,
}) => IconTheme.merge(
  data: IconThemeData(color: icon ?? style.color, size: iconSize),
  child: DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    child: child,
  ),
);

/// Text whose colour fades to a new one.
class HyperWords extends StatefulWidget {
  /// The text [child] in [style].
  const HyperWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    this.iconSize,
    this.fades = true,
    required this.child,
  });

  /// Whether a new colour fades in. It doesn't inside a [HyperSurface.builder].
  final bool fades;

  /// The text style; its colour is for icons too.
  final TextStyle style;

  /// The greatest number of lines.
  final int? maxLines;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The size of the icons in it.
  final double? iconSize;

  /// The text.
  final Widget child;

  @override
  State<HyperWords> createState() => _HyperWordsState();
}

class _HyperWordsState extends State<HyperWords> {
  HyperColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From light to dark the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = HyperTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    final time = hyperTimed(
      HyperMotion.color,
      RawMotionScope.of(context),
      effects: true,
    );
    return AnimatedDefaultTextStyle(
      duration: turned || !widget.fades ? Duration.zero : time.duration,
      curve: time.curve,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: DefaultTextStyle.of(context).style.color,
            size: widget.iconSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// A number that moves to a new [value] like a spring. [builder] draws it on
/// its way.
class HyperSprung extends StatefulWidget {
  /// [value], moved by [motion].
  const HyperSprung({
    super.key,
    required this.value,
    required this.motion,
    this.effects = false,
    required this.builder,
    this.child,
  });

  /// The number to move to.
  final double value;

  /// How it moves.
  final RawMotion motion;

  /// Whether it is a colour or an opacity, which also change with the system
  /// setting for less motion; a position and a size don't.
  final bool effects;

  /// Draws it.
  final ValueWidgetBuilder<double> builder;

  /// What doesn't change with it.
  final Widget? child;

  @override
  State<HyperSprung> createState() => _HyperSprungState();
}

class _HyperSprungState extends State<HyperSprung>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(HyperSprung old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final mode = RawMotionScope.of(context);
      widget.motion.drive(
        _at,
        widget.value,
        mode: widget.effects || mode == RawMotionMode.full
            ? mode
            : RawMotionMode.off,
        effects: widget.effects,
      );
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _at,
    builder: (context, child) => widget.builder(context, _at.value, child),
    child: widget.child,
  );
}

/// Something that can be pressed, large enough for a finger.
class HyperPressable extends StatelessWidget {
  /// Something that can be pressed, built by [builder].
  const HyperPressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    required this.child,
  });

  /// The smallest size that can be pressed; null takes the app's.
  final Size? minSize;

  /// Where [child] is in a larger area that can be pressed.
  final AlignmentGeometry alignment;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawTapTargetPadding(
    minSize: minSize,
    alignment: alignment,
    child: HyperTouch(child: child),
  );
}

/// The smallest height at which the content of a dialog or a sheet scrolls by
/// itself.
double hyperFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The width of a round picture that is [size] wide, with the text size of the
/// system: never smaller, and at most twice as large.
double hyperGrown(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

/// The buttons at the bottom of a dialog or a sheet: two of the same width
/// beside each other, or below each other where their labels don't fit. Null if
/// there are none.
Widget? hyperFoot(List<Widget> actions, {double gap = 23}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        // Over each other the last, the main one, stands on top.
        child: RawActionBar(
          spacing: 12,
          overflowSpacing: 12,
          expanded: true,
          children: actions,
        ),
      );

/// A copy of [style] without its background and its corners, for the rows in a
/// component.
HyperStyle? hyperItemStyle(HyperStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// A copy of [style] without its border and its shadows, for a component
/// without a box.
HyperStyle? hyperBoxlessStyle(HyperStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// The height of a line in the style [words], with the text size of the system.
double hyperLineHeight(BuildContext context, TextStyle words) {
  final painter = TextPainter(
    text: TextSpan(text: '0', style: words),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

/// The height of a field with one line: 54, or more with a larger text size.
double hyperFieldHeight(BuildContext context, HyperPart part) => math.max(
  part.height(54),
  hyperLineHeight(context, part.theme.textTheme.body) + part.room(15) * 2,
);
