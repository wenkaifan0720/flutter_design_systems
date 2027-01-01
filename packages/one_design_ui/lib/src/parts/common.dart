import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/fading.dart';
import '../face/face.dart';
import '../face/glow.dart';
import '../face/ground.dart';
import '../face/soft.dart';
import '../face/surface.dart';
import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show OneFootScope;

// What every part shares. Not exported.

/// The distance to the focus ring of a component that has no space around it:
/// the ring is inside.
const double oneInside = -3;

/// Tells components that others are close to them, as in a toolbar or a row of
/// page numbers.
class OneTight extends InheritedWidget {
  /// Marks the components in [child].
  const OneTight({super.key, required super.child});

  /// Whether the components at [context] have others close to them.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneTight>() != null;

  @override
  bool updateShouldNotify(OneTight old) => false;
}

/// The style and the states of a component, for drawing it.
class OnePart {
  /// A component in [states] with the styles [layers], of which the first wins.
  OnePart(BuildContext context, List<OneStyle?> layers, this.states)
    : _layers = layers,
      theme = OneTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      ground = OneGround.of(context),
      isTight = OneTight.of(context),
      isStrong = MediaQuery.maybeHighContrastOf(context) ?? false {
    feel = oneFeelOf(context, style: look);
  }

  final List<OneStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// The theme.
  final OneThemeData theme;

  /// Its style in the [states].
  final RawStyleOf look;

  /// The direction of the text.
  final TextDirection direction;

  /// What it is on.
  final OneGroundKind ground;

  /// Whether others are so close to it that a ring around it has no space.
  final bool isTight;

  /// Whether the system setting for more contrast is on.
  final bool isStrong;

  /// The opacity of the component, which is low when it is disabled.
  double get opacity => isDisabled ? 0.4 : 1;

  /// Its values of [OneFeel].
  late final OneFeel feel;

  /// The grey [fill] of a component that is disabled.
  Color faded(Color fill) => Color.lerp(
    fill,
    ground.isPage ? colors.page : ground.cardColor(colors),
    0.5,
  )!;

  /// The colours of the theme.
  OneColors get colors => theme.colors;

  /// Its accent colour: that of the [feel], or the theme's.
  Color get accent => feel.accent ?? colors.accent;

  /// Text and icons on [accent].
  Color get onAccent =>
      feel.onAccent ??
      (feel.accent == null ? colors.onAccent : oneOn(feel.accent!));

  /// The accent colour for text, dark enough or in dark mode light enough to
  /// read.
  Color get accentInk => feel.accent == null
      ? colors.accentInk
      : OneColors.inkOf(feel.accent!, brightness: colors.brightness);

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
  OneFace rimmed(OneFace own) {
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

  /// The space at the sides of a field's text: none in a field with a line, and
  /// some in one with a box.
  double get fieldInset {
    final side = look.side, shadows = look.shadows;
    final isBoxed =
        side != null && side.style != BorderStyle.none ||
        shadows != null && shadows.isNotEmpty;
    return isBoxed ? 12 : 0;
  }

  /// The surface [face] of a field with the border of the style, in the colour
  /// [says] while it has the focus or an error, unless the style has a border
  /// for that. Without a border in the style it is [width] wide then.
  OneFace rimmedField(
    OneFace face, {
    required Color? says,
    required double width,
  }) {
    final own = rimmed(face);
    final rim = own.rim;
    if (rim == null || says == null) return own;
    // Without a line and without a ground of its own it is part of what stands
    // round it, which has the frame: in no state does it draw one more.
    if (rim.style == BorderStyle.none && look.backgroundColor?.a == 0) {
      return own;
    }
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.focused, WidgetState.error}),
    );
    if (rest.side != look.side || rest.sideColor != look.sideColor) return own;
    return own.copyWith(
      rim: BorderSide(
        color: says,
        width: rim.style == BorderStyle.none ? width : rim.width,
      ),
    );
  }

  /// A copy of [own] with the style, the [feel] and the focus ring; [rim] adds
  /// the style's border and shadows.
  OneFace face(OneFace own, {bool rim = true}) {
    final given = look.borderRadius?.resolve(direction).topLeft.x;
    final face = own.copyWith(
      fill: look.backgroundColor,
      radius: given ?? own.radius * feel.corners!,
      smooth: own.smooth * feel.smooth!,
      line: isFocused ? 1 : null,
      lineGap: isTight && own.lineGap > oneInside ? oneInside : null,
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
  static MouseCursor? cursor(List<OneStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A surface that looks like [own] in these states; [rim] adds the style's
  /// border and shadows, and [ring] the focus ring. Set [isQuiet] beside a
  /// chosen one.
  Widget surface(
    OneFace own, {
    bool rim = true,
    bool ring = true,
    bool washes = true,
    bool sinks = false,
    bool isQuiet = false,
    Color? wash,
    Widget? child,
    Color? foreground,
    Widget Function(BuildContext context, Color foreground)? builder,
  }) => OneSurface(
    face: ring ? face(own, rim: rim) : face(own, rim: rim).copyWith(line: 0),
    states: states,
    feel: feel,
    washes: washes,
    sinks: sinks,
    isQuiet: isQuiet,
    wash: wash,
    foreground: foreground,
    builder: builder,
    child: child,
  );
}

// How much of the page lies over what goes under the buttons at its top, from the
// top of the window down.
const _wayOut = [
  (0.0, 1.0),
  (0.1, 1.0),
  (0.16, 0.95),
  (0.29, 0.84),
  (0.39, 0.73),
  (0.48, 0.58),
  (0.65, 0.38),
  (0.81, 0.22),
  (0.92, 0.08),
  (1.0, 0.0),
];

/// Fades out the page below the buttons at the top, in [box], into the colour
/// [page]; [shown] is the opacity.
void onePaintWayOut(Canvas canvas, Rect box, Color page, double shown) =>
    onePaintRows(canvas, box, [
      for (final (at, share) in _wayOut) (at, _thin(page, share * shown)),
    ]);

/// Fades out a page toward its bottom, behind what is above it there. It covers
/// the lowest [share] of a page with the colours [ground].
class OneFootFade extends Decoration {
  /// The lowest [share] of [ground].
  const OneFootFade(this.ground, {this.share = 0.2, this.under = 0});

  /// The colours of the page.
  final OneGroundLook ground;

  /// How much of the page's height it covers.
  final double share;

  /// How much of the page's height is below it, behind a keyboard.
  final double under;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _FootFadePainter(this);

  @override
  bool operator ==(Object other) =>
      other is OneFootFade &&
      other.ground == ground &&
      other.share == share &&
      other.under == under;

  @override
  int get hashCode => Object.hash(ground, share, under);
}

class _FootFadePainter extends BoxPainter {
  _FootFadePainter(this.fade);

  final OneFootFade fade;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) =>
      onePaintRows(canvas, offset & configuration.size!, [
        for (final (i, much) in const [0.0, 0.1, 0.38, 0.78, 0.95].indexed)
          (
            i / 4,
            _thin(
              fade.ground.at(1 - fade.under - fade.share * (1 - i / 4)),
              much,
            ),
          ),
      ]);
}

Color _thin(Color color, double much) =>
    color.withValues(alpha: color.a * much);

/// The surface of a card or a group of rows on what [part] is on.
OneFace oneCardFace(OnePart part) => OneFace(
  fill: part.ground.cardColor(part.colors),
  smooth: OneFace.running,
  lift: part.ground == OneGroundKind.glow ? OneLift.slight : OneLift.none,
);

/// The space that a field keeps around the line that is typed when the page
/// scrolls to it.
EdgeInsets oneRoomRoundLine(BuildContext context) =>
    const EdgeInsets.all(20) +
    EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);

/// Tells the buttons in [child] that they are above the bottom of a page: they
/// are large there, and one that [isAlone] has a shadow.
class OneAtFoot extends InheritedWidget {
  /// Tells [child].
  const OneAtFoot({super.key, this.isAlone = true, required super.child});

  /// Whether nothing is beside it.
  final bool isAlone;

  static OneAtFoot? _at(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneAtFoot>();

  /// Whether [context] is at the bottom of a page.
  static bool of(BuildContext context) => _at(context) != null;

  /// Whether [context] is there alone.
  static bool isAloneAt(BuildContext context) => _at(context)?.isAlone ?? false;

  @override
  bool updateShouldNotify(OneAtFoot old) => isAlone != old.isAlone;
}

/// Keeps toasts away from [child], which stays where it is. A
/// [RawToasterKeepClear] around [child] would move it together with the
/// navigation bar.
class OneKeepsClear extends StatelessWidget {
  /// Keeps toasts away from [child].
  const OneKeepsClear({super.key, required this.child});

  /// What is at the bottom of the page.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      const Positioned.fill(
        child: RawToasterKeepClear(child: SizedBox.expand()),
      ),
      child,
    ],
  );
}

/// Puts [child], a sheet above the page, in front of the navigation bar and not
/// above it.
class OneOverBar extends StatelessWidget {
  /// Puts [child] in front of the bar.
  const OneOverBar({super.key, required this.child});

  /// What the route of the sheet draws.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToaster(
    focusShortcut: null,
    toastBuilder: (context, details) => const SizedBox.shrink(),
    child: child,
  );
}

/// The route of a sheet at the bottom of the window.
class OneBottomRoute<T> extends RawBottomSheetRoute<T> with OneRouteFade<T> {
  /// Shows what [builder] builds.
  OneBottomRoute({
    required super.builder,
    super.snapSizes,
    super.useSafeArea,
    super.constraints,
    super.dialogFrom,
    super.barrierDismissible,
    super.barrierColor,
    super.semanticLabel,
  }) : super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         motion: OneMotion.sheet,
       );

  // At the foot it doesn't fade, and is built as if it did: what is typed in it
  // stays when it goes to the middle of a window that grows.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final built = super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
    return built is OneFading
        ? built
        : OneFading(opacity: kAlwaysCompleteAnimation, child: built);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => OneOverBar(
    child: super.buildPage(context, animation, secondaryAnimation),
  );
}

/// White or black, whichever is easier to read on [color].
Color oneOn(Color color) => color.computeLuminance() > 0.42
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

/// Text and icons in one colour.
Widget oneWords(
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
class OneWords extends StatefulWidget {
  /// The text [child] in [style].
  const OneWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    this.iconSize,
    required this.child,
  });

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
  State<OneWords> createState() => _OneWordsState();
}

class _OneWordsState extends State<OneWords> {
  OneColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From light to dark the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = OneTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    final time = oneTimed(
      OneMotion.color,
      RawMotionScope.of(context),
      effects: true,
    );
    return AnimatedDefaultTextStyle(
      duration: turned ? Duration.zero : time.duration,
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

/// The height of a field with one line on a page, with or without a button at
/// its end.
double oneFieldHeight(BuildContext context, OnePart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.height(
      RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 36,
    ),
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        12,
  );
}

/// The height of a line in [style] with the text size at [context].
double oneLineHeight(BuildContext context, TextStyle style) {
  final line = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = line.height;
  line.dispose();
  return height;
}

/// [style] in the font weight [weight], also for a font with an axis for it.
TextStyle oneWeight(TextStyle style, double weight) => style.copyWith(
  fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
  fontVariations: style.fontVariations == null
      ? null
      : [FontVariation.weight(weight)],
);

/// A number that moves to a new [value] like a spring. [builder] draws it on
/// its way.
class OneSprung extends StatefulWidget {
  /// [value], moved by [motion].
  const OneSprung({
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
  State<OneSprung> createState() => _OneSprungState();
}

class _OneSprungState extends State<OneSprung>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(OneSprung old) {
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

/// The soft circle around something small while a finger holds it, such as a
/// checkbox or the knob of a switch.
class OneHalo extends StatelessWidget {
  /// A circle of [size] behind [child], while it [shows].
  const OneHalo({
    super.key,
    required this.part,
    required this.shows,
    this.size = 30,
    required this.child,
  });

  /// The component it belongs to.
  final OnePart part;

  /// Whether the ring is shown.
  final bool shows;

  /// Its width.
  final double size;

  /// What it is around.
  final Widget child;

  @override
  Widget build(BuildContext context) => OneSprung(
    value: shows && !part.isDisabled ? 1 : 0,
    motion: shows ? OneMotion.pressIn : OneMotion.pressOut,
    effects: true,
    builder: (context, t, child) => CustomPaint(
      painter: _HaloPainter(
        part.colors.wash.withValues(
          alpha: part.colors.wash.a * t.clamp(0.0, 1.0) * part.feel.press!,
        ),
        size,
      ),
      child: child,
    ),
    child: child,
  );
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color, this.size);

  final Color color;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    if (color.a < 0.002) return;
    canvas.drawCircle(
      box.center(Offset.zero),
      size / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) =>
      color != old.color || size != old.size;
}

/// Something that can be pressed, large enough for a finger.
class OnePressable extends StatelessWidget {
  /// Something that can be pressed, built by [builder].
  const OnePressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    this.merges = true,
    required this.child,
  });

  /// Whether a screen reader reads all that is in it as one. Not for a row with
  /// a control in it.
  final bool merges;

  /// The smallest size that can be pressed; null takes the app's.
  final Size? minSize;

  /// Where [child] is in a larger area that can be pressed.
  final AlignmentGeometry alignment;

  /// What is shown.
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    // The room round a target takes a press anywhere in it, and so does a row.
    behavior: merges ? HitTestBehavior.deferToChild : HitTestBehavior.opaque,
    onPointerDown: (_) {
      OnePressedPlace._note(context);
      OneRowPress._take(context);
    },
    child: merges
        ? RawTapTargetPadding(
            minSize: minSize,
            alignment: alignment,
            child: child,
          )
        : child,
  );
}

/// The place in the window that was just pressed: on a wide window, what opens
/// is beside it.
abstract final class OnePressedPlace {
  static Rect? _place;
  static final Stopwatch _since = Stopwatch();
  // The app it was pressed in, whose place is forgotten once it is gone.
  static WeakReference<BuildContext>? _app;

  static void _note(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _place = box.localToGlobal(Offset.zero) & box.size;
    _app = WeakReference(
      Navigator.maybeOf(context, rootNavigator: true)?.context ?? context,
    );
    _since
      ..reset()
      ..start();
  }

  /// The place; null if nothing was just pressed.
  static Rect? get now {
    final isThere = _app?.target?.mounted ?? false;
    if (isThere && _since.elapsedMilliseconds < 1500) return _place;
    // With the keyboard it is what has the focus.
    final focus = FocusManager.instance.primaryFocus;
    // What has just left the app has no place.
    final there = focus?.context?.findRenderObject()?.attached ?? false;
    return !there ||
            focus is FocusScopeNode ||
            FocusManager.instance.highlightMode !=
                FocusHighlightMode.traditional
        ? null
        : focus!.rect;
  }
}

/// The smallest height at which the content of a dialog or a sheet scrolls by
/// itself.
double oneFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The buttons at the bottom of a dialog or a sheet: beside each other with a
/// short line between two, or below each other where they don't fit. Null if
/// there are none.
Widget? oneFoot(List<Widget> actions, {double gap = 10}) => actions.isEmpty
    ? null
    // Lines part them.
    : OneTight(
        child: _Foot(gap: gap, actions: actions),
      );

class _Foot extends StatefulWidget {
  const _Foot({required this.gap, required this.actions});

  final double gap;
  final List<Widget> actions;

  @override
  State<_Foot> createState() => _FootState();
}

class _FootState extends State<_Foot> {
  bool _stacked = false;

  @override
  Widget build(BuildContext context) => OneFootScope(
    child: Padding(
      padding: EdgeInsets.only(top: widget.gap),
      child: RawActionBar(
        spacing: 9,
        overflowSpacing: 0,
        expanded: true,
        onStackedChanged: (stacked) => setState(() => _stacked = stacked),
        children: [
          for (final (i, action) in widget.actions.indexed)
            if (i == 0)
              action
            else
              Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                alignment: AlignmentDirectional.centerStart,
                children: [
                  action,
                  // In the middle of the room between the two.
                  if (!_stacked)
                    const PositionedDirectional(
                      start: -5,
                      top: 0,
                      bottom: 0,
                      child: Center(child: OneSplit(height: 16)),
                    ),
                ],
              ),
        ],
      ),
    ),
  );
}

/// The short upright line before a switch and between two buttons of a dialog.
class OneSplit extends StatelessWidget {
  /// A line that is [height] high.
  const OneSplit({super.key, this.height = 22});

  /// The height.
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1,
    height: height,
    child: ColoredBox(color: OneTheme.of(context).colors.split),
  );
}

/// A copy of [style] without its background and its corners, for the rows in a
/// component.
OneStyle? oneItemStyle(OneStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// A group of its own in the order of the Tab key, so that a page's bar and the
/// rows behind it don't mix.
class OneTabRun extends StatelessWidget {
  /// For a box or a sliver.
  const OneTabRun({super.key, required this.child});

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

/// A row with something in it that can be pressed by itself, such as a switch.
/// The row doesn't show that press.
class OneRowPress extends StatefulWidget {
  /// Builds the row.
  const OneRowPress({super.key, required this.builder});

  /// Builds the row, with those of its states that it shows.
  final Widget Function(
    BuildContext context,
    Set<WidgetState> Function(Set<WidgetState> states) own,
    Widget Function(Widget child) inside,
  )
  builder;

  static void _take(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InRowPress>()?.row._isTaken = true;

  @override
  State<OneRowPress> createState() => _OneRowPressState();
}

class _OneRowPressState extends State<OneRowPress> {
  // Whether the press now going down began on something in the row, and
  // whether the last one did. The innermost hears of it first, and the row's
  // own button asks once all have.
  bool _isTaken = false, _wasTaken = false;

  Set<WidgetState> _own(Set<WidgetState> states) =>
      _wasTaken ? ({...states}..remove(WidgetState.pressed)) : states;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      _wasTaken = _isTaken;
      _isTaken = false;
    },
    child: widget.builder(
      context,
      _own,
      (child) => _InRowPress(row: this, child: child),
    ),
  );
}

class _InRowPress extends InheritedWidget {
  const _InRowPress({required this.row, required super.child});

  final _OneRowPressState row;

  @override
  bool updateShouldNotify(_InRowPress old) => false;
}

/// Tells a field that it is in a row, which has a line of its own.
class OneInRow extends InheritedWidget {
  /// Tells [child].
  const OneInRow({super.key, required super.child});

  /// Whether [context] is in a row.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneInRow>() != null;

  @override
  bool updateShouldNotify(OneInRow old) => false;
}

/// A copy of [style] without its border and its shadows, for a component
/// without a box.
OneStyle? oneBoxlessStyle(OneStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
