import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/colors.dart';
import '../theme/device.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Whether the components at [context] have the sizes for a finger: by the
/// [AuroraThemeData.device] of the theme, or else by what the page is used with.
bool auroraForFingers(BuildContext context) =>
    switch (AuroraTheme.of(context).device) {
      AuroraDevice.mobile => true,
      AuroraDevice.desktop => false,
      null => RawTapTargets.of(context).inputOn() == RawInput.touch,
    };

// What every part shares. Not exported.

/// The style, the light and the states of a component, for drawing it.
class AuroraPart {
  /// A component in [states] with the styles [layers], of which the first wins.
  AuroraPart(BuildContext context, List<AuroraStyle?> layers, this.states)
    : _layers = layers,
      theme = AuroraTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      isTouch = auroraForFingers(context) {
    effects = auroraEffectsOf(context, style: look);
  }

  final List<AuroraStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// The theme.
  final AuroraThemeData theme;

  /// Its style in the [states].
  final RawStyleOf look;

  /// The direction of the text.
  final TextDirection direction;

  /// Whether it has the sizes for a finger.
  final bool isTouch;

  /// The settings of the light.
  late final AuroraEffects effects;

  /// The colours of the theme.
  AuroraColors get colors => theme.colors;

  /// Whether there is no light, so that its shape has to show its states.
  bool get isPlain => effects.light == 0;

  /// Its [states] without the mouse, for tabs, segments and navigation: only
  /// their text changes under the mouse.
  Set<WidgetState> get still => states.difference(const {WidgetState.hovered});

  /// Whether the mouse is over it.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Whether it is pressed.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Whether it is hovered or pressed, and not disabled.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Whether it has the keyboard focus.
  bool get isFocused => states.contains(WidgetState.focused);

  /// Whether it is disabled.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Whether it has an error.
  bool get isError => states.contains(WidgetState.error);

  /// The grey of a raised surface under the mouse.
  Color get raisedOver => isPlain && !colors.isDark
      ? Color.lerp(colors.raisedOver, colors.chosen, 0.4)!
      : colors.raisedOver;

  /// The height of a control: 38 for a mouse, 44 for a finger.
  double get height => isTouch ? 44 : 38;

  /// A copy of [own] with only the border and the shadows of the style.
  AuroraFace rimmed(AuroraFace own) {
    final color = look.sideColor, shadows = look.shadows;
    final side = look.side ?? (color == null ? null : BorderSide(color: color));
    final shows =
        side != null && side.style != BorderStyle.none ||
        shadows != null && shadows.isNotEmpty;
    final face = own.copyWith(rim: side, shadows: shadows);
    if (own.opacity > 0 || !shows) return face;
    return face.copyWith(
      fill: own.fill.withValues(alpha: 0),
      hairline: 0,
      opacity: isDisabled ? 0.5 : 1,
    );
  }

  /// Whether the style has a border for errors.
  bool get hasErrorSide {
    if (!isError) return false;
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.error}),
    );
    return rest.side != look.side || rest.sideColor != look.sideColor;
  }

  /// A copy of [own] with the style and the states; [rim] adds the style's
  /// border and shadows.
  AuroraFace face(AuroraFace own, {bool rim = true}) {
    final radius = look.borderRadius?.resolve(direction).topLeft.x;
    final given = isDisabled ? own.unlit() : own;
    final face = given.copyWith(
      fill: look.backgroundColor,
      radius: radius,
      opacity: isDisabled ? 0.5 * own.opacity : null,
      line: isFocused && !isDisabled ? 1 : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The colour of an error and of what deletes something.
  Color get danger => colors.danger;

  /// The text colour: the style's, or [own].
  Color ink(Color own) =>
      isDisabled ? colors.inkOff : look.foregroundColor ?? own;

  /// The icon colour: the style's, or [own].
  Color iconInk(Color own) => isDisabled
      ? colors.inkOff
      : look.iconColor ?? look.foregroundColor ?? own;

  /// The text style: [own] with the style's over it, in the colour [ink].
  TextStyle text(TextStyle own, Color ink) =>
      own.merge(look.textStyle).copyWith(color: ink);

  /// The space inside: the style's, or [own].
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The mouse cursor.
  static MouseCursor? cursor(List<AuroraStyle?> layers, {bool enabled = true}) {
    final given = RawStyleOf(layers, {
      if (!enabled) WidgetState.disabled,
    }).mouseCursor;
    return given;
  }

  /// A surface that looks like [own] in these states; [rim] adds the style's
  /// border and shadows.
  Widget surface(
    AuroraFace own, {
    bool rim = true,
    bool busy = false,
    bool running = false,
    Widget? child,
  }) => AuroraSurface(
    face: face(own, rim: rim),
    states: states,
    effects: effects,
    busy: busy,
    running: running,
    child: child,
  );
}

/// Text and icons in one colour.
Widget auroraWords(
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
class AuroraWords extends StatefulWidget {
  /// The text [child] in [style].
  const AuroraWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    required this.child,
  });

  /// The text style; its colour is for icons too.
  final TextStyle style;

  /// The greatest number of lines.
  final int? maxLines;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The text.
  final Widget child;

  @override
  State<AuroraWords> createState() => _AuroraWordsState();
}

class _AuroraWordsState extends State<AuroraWords> {
  AuroraColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From dark to light the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = AuroraTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    return AnimatedDefaultTextStyle(
      duration: turned || RawMotionScope.of(context) == RawMotionMode.off
          ? Duration.zero
          : const Duration(milliseconds: 150),
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(color: DefaultTextStyle.of(context).style.color),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Something that can be pressed, large enough for a finger, with its light
/// under the pointer.
class AuroraPressable extends StatelessWidget {
  /// Something that can be pressed, built by [builder].
  const AuroraPressable({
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
    child: AuroraTouch(child: child),
  );
}

/// The greatest radius of round ends. A higher surface has this radius too.
const double auroraRound = 22;

/// The smallest height at which the content of a dialog or a sheet scrolls by
/// itself.
double auroraFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The buttons at the bottom of a dialog or a sheet: beside each other, or
/// below each other where they don't fit. Null if there are none.
Widget? auroraFoot(List<Widget> actions, {double gap = 24}) => actions.isEmpty
    ? null
    : Padding(
        padding: EdgeInsets.only(top: gap),
        child: RawActionBar(children: actions),
      );

/// One style from [layers] for a component inside another one, without the
/// background and the corners.
AuroraStyle auroraInnerStyle(List<AuroraStyle?> layers) {
  final whole = auroraItemStyle(RawStyle.layered(layers))!;
  return whole.copyWith(
    slots: {
      ...whole.slots,
      AuroraEffects.slot: WidgetStateProperty.resolveWith((states) {
        AuroraEffects? light;
        for (final layer in layers.reversed) {
          final given = layer?.slots[AuroraEffects.slot]?.resolve(states);
          if (given is AuroraEffects) light = light?.merge(given) ?? given;
        }
        return light;
      }),
    },
  );
}

/// A copy of [style] without its border and its shadows, for a component
/// without a box.
AuroraStyle? auroraBoxlessStyle(AuroraStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// A copy of [style] without its background and its corners, for the rows of a
/// list.
AuroraStyle? auroraItemStyle(AuroraStyle? style) =>
    auroraBoxlessStyle(style)?.copyWith(
      backgroundColor: const WidgetStatePropertyAll(null),
      borderRadius: const WidgetStatePropertyAll(null),
      padding: const WidgetStatePropertyAll(null),
      minimumSize: const WidgetStatePropertyAll(null),
    );

/// The text style of the initials on an avatar of [size].
TextStyle auroraAvatarLetters(AuroraPart part, double size) => part.text(
  part.theme.textTheme.caption.copyWith(
    fontSize: size / 3,
    height: 1.2,
    fontVariations: const [FontVariation.weight(600)],
  ),
  part.ink(part.colors.ink),
);

/// The height of a field with one line, which grows with the text size.
double auroraFieldHeight(BuildContext context, AuroraPart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.height + (part.isTouch ? 2 : 4),
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        22,
  );
}
