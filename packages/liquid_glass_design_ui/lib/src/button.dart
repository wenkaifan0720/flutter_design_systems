import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'bar.dart' show glassBarText, inGlassBar;
import 'change.dart';
import 'glass.dart';
import 'hover.dart';
import 'laws.dart';
import 'motion.dart';
import 'ring.dart';
import 'run.dart';
import 'tones.dart';
import 'whole.dart';

/// How large a [GlassButton] is, at the usual size of text.
@immutable
class GlassButtonSize {
  /// Words of size [text] with [padding] around them.
  const GlassButtonSize({required this.text, required this.padding});

  /// 28 points high: beside small text.
  static const small = GlassButtonSize(
    text: 15,
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  );

  /// 34 points high.
  static const medium = GlassButtonSize(
    text: 17,
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  );

  /// 50 points high: for what a screen is about.
  static const large = GlassButtonSize(
    text: 17,
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
  );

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
    this.shown = true,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.expanded,
    this.icon,
    required Widget this.child,
  }) : diameter = null;

  /// Creates a round button with an [icon] on it. Say what it does with [semanticLabel].
  const GlassButton.round({
    super.key,
    required this.onPressed,
    this.onLongPress,
    double this.diameter = 44,
    this.kind = GlassKind.regular,
    this.brightness,
    this.tint,
    this.shown = true,
    this.focusNode,
    this.autofocus = false,
    required this.semanticLabel,
    this.expanded,
    required Widget this.icon,
  }) : size = GlassButtonSize.medium,
       shape = const GlassShape.capsule(),
       child = null;

  /// What a tap, Enter or Space does. The button is off when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// How large it is.
  final GlassButtonSize size;

  /// How large a round one is, at the usual size of text. It grows with the text, but in a [GlassNavigationBar] or a [GlassToolbar] it keeps
  /// this size, as a bar's buttons do, and only its symbol grows.
  final double? diameter;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Its outline.
  final GlassShape shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye it in, for the one thing that matters most on a screen. What is on it is white; on a colour that lets light through,
  /// white or black, whichever reads better.
  ///
  /// Off, the page's accent ([GlassScope.accentOf]) keeps the plain grey, as Apple's accent does, and any other tint keeps a grey as dark as itself.
  final Color? tint;

  /// Whether it is there: see [Glass.shown]. While it isn't, no finger, key or screen reader finds it.
  final bool shown;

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
      ..add(ColorProperty('tint', tint, defaultValue: null));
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

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final button = widget,
        tint = button.tint,
        off = states.contains(WidgetState.disabled),
        dark =
            (button.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    // Clear glass is dark for everyone who asks for less transparency or more contrast.
    final contrast = GlassScope.highContrastOf(context),
        shade =
            button.kind == GlassKind.clear &&
            (contrast || GlassScope.reduceTransparencyOf(context));
    // The page's accent keeps the plain grey when it is off, as Apple's accent does; any other tint keeps a grey as dark as itself.
    final white = tint == null || off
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
    final ink = (white ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
        .withValues(alpha: off ? faint : 1);
    return Glass(
      kind: button.kind,
      shape: button.shape,
      brightness: button.brightness,
      tint: tint == null || !off
          ? tint
          : _faded(tint, dark: dark, darker: darker),
      touch: off ? null : const GlassTouch(),
      shown: button.shown,
      child: CustomPaint(
        painter: off ? null : _Platter(hover, button.shape, white: white),
        child: Ring(
          shown: states.contains(WidgetState.focused),
          shape: button.shape,
          child: TweenAnimationBuilder(
            tween: ColorTween(end: ink),
            duration: Moves.of(context) == Moves.none
                ? Duration.zero
                : const Duration(
                    milliseconds: 1000 * GlassChange.duration ~/ 1,
                  ),
            builder: (context, ink, child) => DefaultTextStyle.merge(
              style: TextStyle(
                fontSize: button.size.text,
                fontWeight: FontWeight.w400,
                decoration: TextDecoration.none,
                color: ink,
              ),
              textAlign: TextAlign.center,
              child: IconTheme.merge(
                data: IconThemeData(
                  size: button.diameter == null
                      ? button.size.text * 1.25
                      : button.diameter! / 2,
                  color: ink,
                  applyTextScaling: true,
                ),
                child: child!,
              ),
            ),
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final icon = widget.icon, diameter = widget.diameter;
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
      padding: widget.size.padding,
      child: WholeWords(
        child: icon == null
            ? child
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: widget.size.text / 2,
                children: [
                  icon,
                  Flexible(child: child),
                ],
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

// What a pointer over a button lays on it on a desktop, in its words' colour: black in the light, white in the dark, all of it at once (from
// 255 to 243.5, from 69 to 78: a 4.6 % black, a 4.8 % white).
class _Platter extends CustomPainter {
  _Platter(this.over, this.shape, {required this.white}) : super(repaint: over);

  final Animation<double> over;
  final GlassShape shape;
  final bool white;

  @override
  void paint(Canvas canvas, Size size) {
    final share = over.value;
    if (share <= 0) return;
    final paint = Paint()
      ..color = (white ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
          .withValues(alpha: (white ? .048 : .046) * share);
    canvas.drawPath(shape.path(Offset.zero & size), paint);
  }

  @override
  bool shouldRepaint(_Platter old) =>
      old.over != over || old.shape != shape || old.white != white;
}
