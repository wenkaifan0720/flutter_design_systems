import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'bar.dart' show bareInBar, glassBarText, inGlassBar;
import 'style.dart' show isGlass;
import 'change.dart';
import 'concentric.dart';
import 'glass.dart';
import 'hover.dart';
import 'laws.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart';
import 'shade.dart';
import 'sizes.dart';
import 'tones.dart';
import 'whole.dart';

/// How large a [GlassButton] is, at the usual size of text. The three here are a phone's and an iPad's, and smaller where the parts have a Mac's
/// sizes ([GlassSizes]); one of an app's own is the same everywhere.
@immutable
class GlassButtonSize {
  /// Words of size [text] with [padding] around them.
  const GlassButtonSize({required this.text, required this.padding});

  /// 28 points high, 24 on a Mac: beside small text.
  static const small = GlassButtonSize(
    text: 15,
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  );

  /// 34 points high, 28 on a Mac.
  static const medium = GlassButtonSize(
    text: 17,
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  );

  /// 50 points high, 36 on a Mac: for what a screen is about.
  static const large = GlassButtonSize(
    text: 17,
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
  );

  // AppKit's regular, large and extra large controls: 24, 28 and 36 high, their words 13 on a line of 16.
  static const _macSmall = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      _macMedium = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      _macLarge = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      );

  /// This one, or a Mac's of its name where the parts at [context] have a Mac's sizes; in a Mac's bar as high as the bar's keys.
  @internal
  GlassButtonSize at(BuildContext context) => !GlassSizes.isDesktopOf(context)
      ? this
      : inGlassBar(context)
      ? _macLarge
      : this == small
      ? _macSmall
      : this == medium
      ? _macMedium
      : this == large
      ? _macLarge
      : this;

  /// The size of its words. They grow with the text of the device, and the button with them.
  final double text;

  /// The room around what is on it.
  final EdgeInsetsGeometry padding;

  @override
  bool operator ==(Object other) =>
      other is GlassButtonSize &&
      other.text == text &&
      other.padding == padding;

  @override
  int get hashCode => Object.hash(text, padding);
}

/// A button of glass.
///
/// It lights up and swells under a finger and stretches after it; on a desktop a pointer over it shades it faintly. What is on it is black on light glass, white on
/// dark and on tinted glass, and faint where the button is off.
///
/// ```dart
/// GlassButton(onPressed: save, child: const Text('Save'))
/// ```
class GlassButton extends StatefulWidget {
  /// Creates a button with [child] on it, mostly a [Text], and an [icon] before that.
  const GlassButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.size = GlassButtonSize.medium,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.tint,
    this.color,
    this.shown = true,
    this.from,
    this.union,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.expanded,
    this.icon,
    required Widget this.child,
  }) : diameter = null,
       _round = false;

  /// Creates a round button with an [icon] on it. Say what it does with [semanticLabel].
  const GlassButton.round({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.diameter,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
    this.color,
    this.shown = true,
    this.from,
    this.union,
    this.focusNode,
    this.autofocus = false,
    required this.semanticLabel,
    this.expanded,
    required Widget this.icon,
  }) : size = GlassButtonSize.medium,
       shape = const GlassShape.capsule(),
       child = null,
       _round = true;

  final bool _round;

  /// What a tap, Enter or Space does. The button is off when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// How large it is.
  final GlassButtonSize size;

  /// How large a round one is, at the usual size of text: 44 when null, or 36 where the parts have a Mac's sizes ([GlassSizes]). It grows with the text, but in a [GlassNavigationBar] or a [GlassToolbar] it keeps
  /// this size, as a bar's buttons do, and only its symbol grows.
  final double? diameter;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Its outline.
  final GlassShape shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye it in, for the one thing that matters most on a screen. What is on it is white, as Apple's is; on a colour that lets
  /// light through, white or black, whichever reads better. White is hard to read on yellow, mint and cyan: set [color] there.
  ///
  /// For someone who asks for more contrast an opaque colour gets deeper, until what is on it reads at 4.5:1.
  ///
  /// Off, the page's accent ([GlassScope.accentOf]) keeps the plain grey, as Apple's accent does, and any other tint keeps a grey as dark as itself.
  final Color? tint;

  /// The colour of what is on it, while it is on; when null it goes by the glass and the [tint].
  final Color? color;

  /// Whether it is there: see [Glass.shown]. While it isn't, no finger, key or screen reader finds it.
  final bool shown;

  /// The glass it comes out of and goes back into, by its key: see [Glass.from].
  final Key? from;

  /// The glass it is drawn as one with in its [GlassGroup]: see [Glass.union].
  final Object? union;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// What a screen reader calls it; the words on it when null.
  final String? semanticLabel;

  /// Whether what it opens is open, for a screen reader (a button that shows more); null leaves it out.
  final bool? expanded;

  /// Comes before the [child].
  final Widget? icon;

  /// What is on it.
  final Widget? child;

  @override
  State<GlassButton> createState() => _GlassButtonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'enabled',
          value: onPressed != null || onLongPress != null,
          ifFalse: 'off',
        ),
      )
      ..add(EnumProperty('kind', kind))
      ..add(ColorProperty('tint', tint, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin, Hovers {
  // Off, a dye is gone but for a little grey: the same for all on light glass, after its own brightness on dark glass. How much darker
  // than the plain one Apple's off button is in the light, by the tint's lightness: levels out of 255 (8 tints).
  static double _darker(Color tint) =>
      .53 *
      math.max(
        153 - 255 * (.2126 * tint.r + .7152 * tint.g + .0722 * tint.b),
        0,
      );

  // The grey an off button keeps of its tint. In the light it gets [darker] levels darker than the plain grey: first the grey goes down,
  // then, where that is not enough, it gets stronger (fitted to the glass's own tint law).
  static Color _faded(Color tint, {required bool dark, double darker = 0}) {
    final v = dark
        ? .2126 * tint.r + .7152 * tint.g + .0722 * tint.b
        : math.max(.5 - darker / 91, 0.0);
    final strength = dark || darker <= 45.5
        ? (dark ? .34 : .3)
        : math.min(.3 + (darker - 45.5) / 232, 1.0);
    return Color.from(alpha: strength * tint.a, red: v, green: v, blue: v);
  }

  Widget _face(BuildContext context, Set<WidgetState> states) => placedGlass(
    context,
    widget.shape,
    builder: (shape) => _glass(context, states, shape),
  );

  Widget _glass(
    BuildContext context,
    Set<WidgetState> states,
    GlassShape shape,
  ) {
    final button = widget,
        size = button.size.at(context),
        across = button._round
            ? button.diameter ?? Sizes.of(context).key
            : null,
        tint = button.tint,
        off = states.contains(WidgetState.disabled),
        dark =
            (button.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    // Off glass (GlassSettings.glass) a colour of its own is flat, as deep as its words need to be read on it. Clear glass is dark for everyone
    // who asks for less transparency or more contrast.
    final glassy = isGlass(context),
        contrast = GlassScope.highContrastOf(context),
        shade =
            button.kind == GlassKind.clear &&
            (contrast || GlassScope.reduceTransparencyOf(context));
    // The page's accent keeps the plain grey when it is off, as Apple's accent does; any other tint keeps a grey as dark as itself.
    final words = off ? null : button.color,
        white = words != null
            ? words.computeLuminance() > .179
            : tint == null || off
            ? dark || shade
            : wordsOn(
                    tint,
                    dark || shade ? Brightness.dark : Brightness.light,
                    white: 1,
                  ) ==
                  Brightness.dark,
        darker =
            tint == null ||
                !off ||
                white ||
                tint == GlassScope.accentOf(context)
            ? 0.0
            : _darker(tint);
    // Off, the words keep the same distance below the fill as Apple's do: 81 levels, 108 with more contrast.
    final faint = darker == 0
        ? (white ? .26 : .32) + (tint == null ? 0 : .05) + (contrast ? .12 : 0)
        : (contrast ? 108 / (223 - darker) : 81 / (219 - darker));
    final ink =
        words ??
        (white ? const Color(0xFFFFFFFF) : const Color(0xFF000000)).withValues(
          alpha: off ? faint : 1,
        );
    final face = PointerShade(
      over: hover,
      path: (size) => shape.path(Offset.zero & size),
      color: shadeOver(
        dark || shade ? 1 : 0,
        dyed: tint != null,
        bar: inGlassBar(context),
      ),
      child: Ring(
        shown: states.contains(WidgetState.focused),
        shape: shape,
        child: TweenAnimationBuilder(
          tween: ColorTween(end: ink),
          duration: Moves.of(context) == Moves.none
              ? Duration.zero
              : const Duration(milliseconds: 1000 * GlassChange.duration ~/ 1),
          builder: (context, ink, child) => DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: size.text,
              // A Mac's words of 13 stand on a line of 16, whatever the font: its buttons are 24, 28 and 36 high.
              height: GlassSizes.isDesktopOf(context) ? 16 / 13 : null,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
              color: ink,
            ),
            textAlign: TextAlign.center,
            child: IconTheme.merge(
              data: IconThemeData(
                size: across == null ? size.text * 1.25 : across / 2,
                color: ink,
                applyTextScaling: true,
              ),
              child: child!,
            ),
          ),
          child: _content(context, size, across),
        ),
      ),
    );
    // Off glass in a bar it has no background, as Apple's hidesSharedBackground leaves a bar's button, and is fainter while held; one in a
    // colour of its own keeps that, flat.
    if (tint == null && bareInBar(context)) {
      return Opacity(
        opacity: states.contains(WidgetState.pressed) ? .3 : 1,
        child: face,
      );
    }
    return Glass(
      kind: button.kind,
      shape: shape,
      brightness: button.brightness,
      tint: tint == null
          ? null
          : off
          ? _faded(tint, dark: dark, darker: darker)
          : contrast || !glassy
          ? strongTint(tint, ink)
          : tint,
      fade: tint == null || off
          ? null
          : controlFade(context, tint, contrast || !glassy ? ink : null),
      touch: off ? null : const GlassTouch(),
      shown: button.shown,
      from: button.from,
      union: button.union,
      name: button.key,
      child: face,
    );
  }

  Widget _content(
    BuildContext context,
    GlassButtonSize size,
    double? diameter,
  ) {
    final icon = widget.icon;
    if (diameter != null) {
      // In a bar it keeps its size at every size of text, as Apple's bar buttons do (45 at accessibility2 as at the usual
      // size); only its symbol grows, and no further than a bar's words.
      if (inGlassBar(context)) {
        return glassBarText(
          context,
          SizedBox.square(
            dimension: diameter,
            child: Center(child: icon),
          ),
        );
      }
      return SizedBox.square(
        dimension:
            diameter / 2 +
            math.max(
              MediaQuery.textScalerOf(context).scale(diameter / 2),
              diameter / 2,
            ),
        child: Center(child: icon),
      );
    }
    final child = widget.child!;
    return Padding(
      padding: size.padding,
      // In a button made larger than they need, the icon and the words lie in its middle together.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: WholeWords(
          child: icon == null
              ? child
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: size.text / 2,
                  children: [
                    icon,
                    Flexible(child: child),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: !widget.shown,
    child: ExcludeFocus(
      excluding: !widget.shown,
      child: IgnorePointer(
        ignoring: !widget.shown,
        child: RawTapTargetPadding(
          child: RawButton(
            onPressed: widget.onPressed,
            onLongPress: widget.onLongPress,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            semanticLabel: widget.semanticLabel,
            expanded: widget.expanded,
            onStatesChanged: follow,
            builder: (context, states, _) => _face(context, states),
          ),
        ),
      ),
    ),
  );
}
