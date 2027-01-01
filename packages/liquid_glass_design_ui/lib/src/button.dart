import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'again.dart';
import 'badge_said.dart';
import 'bar.dart' show bareInBar, glassBarText, inGlassBar, isBarButton;
import 'faint.dart';
import 'style.dart' show isGlass;
import 'change.dart';
import 'chosen.dart';
import 'concentric.dart';
import 'dim.dart' show Tinted;
import 'glass.dart';
import 'ground.dart';
import 'hover.dart';
import 'laws.dart';
import 'line.dart';
import 'motion.dart';
import 'near_tap.dart' show NearTap;
import 'return_presses.dart';
import 'ring.dart';
import 'run.dart';
import 'shade.dart';
import 'sizes.dart';
import 'source.dart' show WordsSource;
import 'tone.dart' show GlassStepFill, GlassWords, Toned;
import 'tones.dart';
import 'unmarked.dart';
import 'whole.dart';
import 'window_active.dart' show calmAt, calmSign;

/// How large a [GlassButton] is, at the usual size of text. The three here are a phone's and an iPad's, and smaller where the parts have a Mac's
/// sizes ([GlassDevice]); one of an app's own is the same everywhere.
@immutable
class GlassButtonSize {
  /// Words of size [text] with [padding] around them.
  const GlassButtonSize({required this.text, required this.padding});

  /// 28 points high, 24 on a Mac and 20 off glass there: beside small text.
  static const small = GlassButtonSize(
    text: 15,
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  );

  /// 34 points high, 28 on a Mac and 24 off glass there.
  static const medium = GlassButtonSize(
    text: 17,
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  );

  /// 50 points high, 36 on a Mac and 28 off glass there: for what a screen is about.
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

  // Off glass a Mac's are SwiftUI's `.bordered` buttons in its small, regular and large control size: 20, 24 and 28 high, the small one's
  // words 11 on a line of 14.
  static const _macFlatSmall = GlassButtonSize(
        text: 11,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      ),
      _macFlatMedium = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      _macFlatLarge = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      );

  // One on a pane: as high as those of a bar's group (_GlassButtonState._paneHigh), also with a small picture beside its words.
  static const _pane = GlassButtonSize(
        text: 17,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      _macPane = GlassButtonSize(
        text: 13,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      );

  // The corners a Mac's small and regular ones have off glass; the large one is a capsule.
  double? get _flatCorner => this == _macFlatSmall
      ? 5
      : this == _macFlatMedium
      ? 6
      : null;

  /// This one, or a Mac's of its name where the parts at [context] have a Mac's sizes, [flat] for a button off glass on the page; in a Mac's
  /// bar as high as the bar's keys.
  @internal
  GlassButtonSize at(BuildContext context, {bool flat = false}) =>
      !macSizesAt(context)
      ? this
      : this == _pane
      ? _macPane
      : inGlassBar(context)
      ? _macLarge
      : flat && this == small
      ? _macFlatSmall
      : flat && this == medium
      ? _macFlatMedium
      : flat && this == large
      ? _macFlatLarge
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
/// Off glass ([GlassSettings.glass]) it has Apple's own face, as `.bordered` and `.borderedProminent` draw it: a grey with its words in the
/// accent on an iPhone and an iPad and near black or near white on a Mac, and in a colour of its own ([tint]) that colour with white words.
/// Apple's grey lets the page through; this one is opaque, so that its words read over a photograph too. On a Mac's page it is a little lower
/// than one of glass and has slightly round corners, only the large one round ends, and a round one is smaller than the room it takes.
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
    this.repeats = false,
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
    this.isDefaultAction = false,
    this.semanticLabel,
    this.expanded,
    this.icon,
    required Widget this.child,
  }) : assert(!repeats || onLongPress == null),
       diameter = null,
       selected = null,
       _round = false,
       _plain = false,
       _onPane = false;

  /// Creates a round button with an [icon] on it. Say what it does with [semanticLabel].
  const GlassButton.round({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.repeats = false,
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
    this.isDefaultAction = false,
    required this.semanticLabel,
    this.expanded,
    required Widget this.icon,
  }) : assert(!repeats || onLongPress == null),
       size = GlassButtonSize.medium,
       shape = const GlassShape.capsule(),
       child = null,
       selected = null,
       _round = true,
       _plain = false,
       _onPane = false;

  /// Creates a button without glass, for signs and words inside a page, as a row's key at its end or "Show all" over a list: an [icon], words
  /// ([child]) or both.
  ///
  /// It is in the page's accent, or in [color], and takes no more room than what is on it, though a finger reaches it as far round as it
  /// reaches any button. Held, it goes pale at once and comes back as it is let go, as Apple's borderless buttons do; off, it is grey. One that
  /// has only an [icon] says what it does with [semanticLabel].
  ///
  /// ```dart
  /// GlassButton.plain(onPressed: showAll, child: const Text('Show all'))
  /// ```
  const GlassButton.plain({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.repeats = false,
    this.size = GlassButtonSize.medium,
    this.brightness,
    this.color,
    this.focusNode,
    this.autofocus = false,
    this.isDefaultAction = false,
    this.semanticLabel,
    this.expanded,
    this.icon,
    this.child,
  }) : assert(icon != null || child != null),
       assert(!repeats || onLongPress == null),
       kind = GlassKind.regular,
       shape = const GlassShape.capsule(),
       tint = null,
       shown = true,
       from = null,
       union = null,
       diameter = null,
       selected = null,
       _round = false,
       _plain = true,
       _onPane = false;

  /// Creates a button that lies on glass that is already there, as on a [Glass] of an app's own: an [icon], words ([child]) or both, without
  /// glass of its own.
  ///
  /// It is in the pane's colour, or in [color], and as high as a button of a [GlassButtonGroup]. [diameter] makes one with only an [icon] larger,
  /// for the main one of several, and [size] one with words. Under a finger the pane lights up if it answers one ([Glass.touch]); on another
  /// what is on the button goes pale. One that has only an [icon] says what it does with [semanticLabel].
  ///
  /// With [selected] it is one of several to choose from, or turns something on and off: while it is true, what is on it is white on the accent.
  ///
  /// ```dart
  /// Glass(
  ///   child: GlassButton.onGlass(onPressed: play, semanticLabel: 'Play', icon: const Icon(CupertinoIcons.play_fill)),
  /// )
  /// ```
  const GlassButton.onGlass({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.repeats = false,
    this.icon,
    this.child,
    this.semanticLabel,
    this.selected,
    this.expanded,
    GlassButtonSize? size,
    this.diameter,
    this.color,
    this.focusNode,
    this.autofocus = false,
    this.isDefaultAction = false,
  }) : assert(icon != null || child != null),
       assert(!repeats || onLongPress == null),
       assert(
         diameter == null || child == null,
         'A diameter is for an icon alone; words have a size.',
       ),
       assert(
         size == null || child != null,
         'A size is for words; an icon alone has a diameter.',
       ),
       size = size ?? GlassButtonSize._pane,
       kind = GlassKind.regular,
       shape = const GlassShape.capsule(),
       brightness = null,
       tint = null,
       shown = true,
       from = null,
       union = null,
       _round = child == null,
       _plain = false,
       _onPane = true;

  final bool _round, _plain, _onPane;

  /// What a tap, Enter or Space does. The button is off when this and [onLongPress] are null.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// Whether it does [onPressed] again and again while it is held, as SwiftUI's `buttonRepeatBehavior(.enabled)`: for steps through pages, frames or
  /// numbers. It begins after half a second and gets quicker, until it is let go or the button is off; a tap, and a screen reader's, does it once. Such a
  /// button has no [onLongPress].
  ///
  /// ```dart
  /// GlassButton.round(
  ///   onPressed: frame < last ? () => setState(() => frame++) : null,
  ///   repeats: true,
  ///   semanticLabel: 'Next frame',
  ///   icon: const Icon(CupertinoIcons.forward_end_fill),
  /// )
  /// ```
  final bool repeats;

  /// How large it is.
  final GlassButtonSize size;

  /// How large a round one is, at the usual size of text: 44 when null, or 36 where the parts have a Mac's sizes ([GlassDevice]); on a pane
  /// ([GlassButton.onGlass]) 36, or 28. It grows with the text, but in a [GlassNavigationBar] or a [GlassToolbar] it keeps
  /// this size, as a bar's buttons do, and only its symbol grows.
  final double? diameter;

  /// Regular or clear glass.
  final GlassKind kind;

  /// Its outline. Off glass on a Mac's page the round ends of a small and a medium one are slightly round corners, as Apple's have there; a
  /// [GlassShape.rounded] stays as it is.
  final GlassShape shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye it in, for the one thing that matters most on a screen. What is on it is white, as Apple's is; on a colour that lets
  /// light through, white or black, whichever reads better. White is hard to read on yellow, mint and cyan: set [color] there.
  ///
  /// For someone who asks for more contrast an opaque colour gets deeper, until what is on it reads well. Off glass ([GlassSettings.glass])
  /// it fills the button, opaque, as deep as it is.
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

  /// Whether Return presses it wherever the keyboard is in the [GlassSheet] or [GlassPopover] it lies in, as the default button on a Mac and on
  /// an iPad with a keyboard. Space presses the button the keyboard is on.
  ///
  /// Return stays with a field where it starts a line, and with one that has a use for it: an `onSubmitted`, a `textInputAction` that goes to the next
  /// field, or an open list of suggestions. In a browser on a phone or a tablet it stays with every field, as the return key of the keyboard on
  /// the screen can't be told from a real one there. One button of a sheet at most; it doesn't look different, so mostly give it a [tint].
  final bool isDefaultAction;

  /// What a screen reader calls it; the words on it when null.
  final String? semanticLabel;

  /// Whether what it opens is open, for a screen reader (a button that shows more); null leaves it out.
  final bool? expanded;

  /// Whether it is chosen, on a button that can be ([GlassButton.onGlass]); null for any other.
  final bool? selected;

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
      ..add(FlagProperty('repeats', value: repeats, ifTrue: 'repeats'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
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
  //
  // The page's accent off is a thin layer of mid grey with a trace of its own hue left: over a page of any brightness.
  static Color _faded(
    Color tint, {
    required bool dark,
    double darker = 0,
    bool accent = false,
  }) {
    if (accent) {
      final own = .2126 * tint.r + .7152 * tint.g + .0722 * tint.b,
          grey = dark ? own : .5;
      double trace(double channel) =>
          (grey + .03 * (channel - own)).clamp(0.0, 1.0);
      return Color.from(
        alpha: (dark ? .25 : .23) * tint.a,
        red: trace(tint.r),
        green: trace(tint.g),
        blue: trace(tint.b),
      );
    }
    final v = dark
        ? .2126 * tint.r + .7152 * tint.g + .0722 * tint.b
        : math.max(.5 - darker / 91, 0.0);
    final strength = dark || darker <= 45.5
        ? (dark ? .34 : .3)
        : math.min(.3 + (darker - 45.5) / 232, 1.0);
    return Color.from(alpha: strength * tint.a, red: v, green: v, blue: v);
  }

  // Whether it lies on the page off glass, where it has the size and the corners of Apple's bordered button as well.
  bool _flat(BuildContext context) => !isGlass(context) && !inGlassBar(context);

  // How large a round one is drawn: off glass as SwiftUI's round bordered button, smaller than the room it takes. An app's own diameter is
  // the size it is drawn in.
  double _across(BuildContext context) =>
      widget.diameter ??
      (!_flat(context)
          ? Sizes.of(context).key
          : macSizesAt(context)
          ? 24
          : 34.7);

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final corner = _flat(context) && widget.shape == const GlassShape.capsule()
        ? widget.size.at(context, flat: true)._flatCorner
        : null;
    final face = placedGlass(
      context,
      corner == null || widget._round
          ? widget.shape
          : GlassShape.rounded(corner),
      builder: (shape) => _glass(context, states, shape),
    );
    if (!widget._round || widget.diameter != null || !_flat(context)) {
      return face;
    }
    final room = _grown(context, Sizes.of(context).key);
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: room, minHeight: room),
      child: Center(widthFactor: 1, heightFactor: 1, child: face),
    );
  }

  // [diameter] at the size of text here: half of it grows with the text, and it never gets smaller.
  static double _grown(BuildContext context, double diameter) =>
      diameter / 2 +
      math.max(
        MediaQuery.textScalerOf(context).scale(diameter / 2),
        diameter / 2,
      );

  Widget _glass(
    BuildContext context,
    Set<WidgetState> states,
    GlassShape shape,
  ) {
    final button = widget,
        size = button.size.at(context, flat: _flat(context)),
        across = button._round ? _across(context) : null,
        tint = button.tint,
        off = states.contains(WidgetState.disabled),
        dark =
            (button.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark;
    final glassy = isGlass(context),
        contrast = GlassScope.highContrastOf(context),
        shade = clearTurnsDark(context, button.kind);
    // Off glass a button has Apple's own face (see _bordered); in a bar one without a colour of its own has none, and clear glass keeps the
    // colours of glass.
    final bordered =
        !glassy &&
            button.kind == GlassKind.regular &&
            (tint != null || !bareInBar(context))
        ? _bordered(
            context,
            tint: tint,
            off: off,
            pressed: states.contains(WidgetState.pressed),
            dark: dark,
          )
        : null;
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
        darker = tint == null || !off || white || isAccent(context, tint)
            ? 0.0
            : _darker(tint);
    // Off, the words keep the same distance below the fill as Apple's do: 81 levels, 108 with more contrast.
    final faint = darker == 0
        ? (white ? .26 : .32) + (tint == null ? 0 : .05) + (contrast ? .12 : 0)
        : (contrast ? 108 / (223 - darker) : 81 / (219 - darker));
    final ink =
        bordered?.words ??
        words ??
        // A sign in a bar goes with the bar's others.
        (tint == null &&
                !off &&
                (inGlassBar(context) || isBarButton(context)) &&
                calmAt(context)
            ? calmSign.at(dark ? 1 : 0, contrast ? 1 : 0)
            : null) ??
        (white ? const Color(0xFFFFFFFF) : const Color(0xFF000000)).withValues(
          alpha: off ? faint : 1,
        );
    final face = PointerShade(
      over: hover,
      path: (size) => shape.path(Offset.zero & size),
      // Held off glass it has Apple's colour for that, and nothing of the pointer's over it.
      color: bordered != null && states.contains(WidgetState.pressed)
          ? const Color(0x00000000)
          : shadeOver(
              dark || shade ? 1 : 0,
              dyed: tint != null,
              bar: inGlassBar(context),
            ),
      child: Ring(
        shown: states.contains(WidgetState.focused),
        shape: shape,
        child: TweenAnimationBuilder(
          tween: ColorTween(end: ink),
          duration: Moves.of(context) == Moves.none || bordered != null
              ? Duration.zero
              : const Duration(milliseconds: 1000 * GlassChange.duration ~/ 1),
          builder: (context, ink, child) => DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: size.text,
              // A Mac's words of 13 stand on a line of 16, whatever the font: its buttons are 24, 28 and 36 high. Those of 11 on one of 14.
              height: !macSizesAt(context)
                  ? null
                  : size.text == 11
                  ? 14 / 11
                  : macLineHeight,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
              color: ink,
            ),
            textAlign: TextAlign.center,
            child: IconTheme.merge(
              data: IconThemeData(
                size: across == null
                    ? size.text * 1.25
                    : !_flat(context) || button.diameter != null
                    ? across / 2
                    // So the star of cupertino_icons is as wide as Apple's, 18.7 in the 34.7 of an iPhone's and 14.3 in the 24 of a Mac's.
                    : macSizesAt(context)
                    ? 15.5
                    : 20,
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
    if (bordered != null) {
      return Glass.internal(
        kind: button.kind,
        shape: shape,
        brightness: button.brightness,
        face: const Color(0x00000000),
        shown: button.shown,
        from: button.from,
        union: button.union,
        name: button.key,
        child: CustomPaint(painter: _Face(shape, bordered.fill), child: face),
      );
    }
    // Off glass in a bar it has no background, as Apple's hidesSharedBackground leaves a bar's button, and is fainter while held.
    if (tint == null && bareInBar(context)) {
      return Strength(
        strength: states.contains(WidgetState.pressed) ? .3 : 1,
        child: face,
      );
    }
    return Glass.internal(
      kind: button.kind,
      shape: shape,
      brightness: button.brightness,
      tint: tint == null
          ? null
          : off
          ? _faded(
              tint,
              dark: dark,
              darker: darker,
              accent: isAccent(context, tint),
            )
          : contrast
          ? strongTint(tint, ink)
          : tint,
      fade: tint == null || off
          ? null
          : controlFade(context, tint, contrast ? ink : null),
      touch: off ? null : const GlassTouch(),
      shown: button.shown,
      from: button.from,
      union: button.union,
      name: button.key,
      child: face,
    );
  }

  // Off glass ([GlassSettings.glass]) a button has Apple's own face, as on iOS 27.2 and macOS: `.bordered`, a grey with its words in the
  // page's accent on an iPhone and an iPad and in near black or near white on a Mac, or `.borderedProminent` in a colour of its own, with
  // white words. Apple's grey lets the page through; this one is opaque, so that its words read over a photograph too: the grey Apple's makes
  // over what the button lies on, a card or a page of the app's colour (see Ground), where that is about as light as a light page or as dark
  // as a dark one, and else over a white page in the light and over a black one in the dark (a Mac's window of 30). On glass, as on a sheet, it
  // lets that through as Apple's does: an opaque one would be as light as the glass, or lighter. The colours are Apple's:
  // only someone who asks for more contrast gets the deeper tone of the accent, or of a colour under white words.
  //
  // Pressed, an iPhone's goes lighter: in the light a quarter of the way to white, its words at three quarters over that; in the dark the grey a
  // twentieth of the way and its words a tenth, a colour a fifth of the way under words at three quarters. A Mac's goes a tenth of the way to
  // black in the light and to white in the dark. Off, an iPhone's is the grey with grey words, in a colour too; a Mac's grey is lighter in the light and
  // darker in the dark under words at a quarter, and its colour keeps 69 % of itself under white at half.
  ({Color fill, Color words}) _bordered(
    BuildContext context, {
    required Color? tint,
    required bool off,
    required bool pressed,
    required bool dark,
  }) {
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    // In a window that isn't in use a Mac's loses its colour, and with it the words' own, which were chosen for that.
    final calm = tint != null && !off && calmAt(context),
        given = calm ? null : widget.color;
    if (calm) tint = null;
    final mac = macSizesAt(context),
        contrast = GlassScope.highContrastOf(context),
        ground = Ground.of(context),
        light = ground?.computeLuminance(),
        page = ground != null && (dark ? light! < .05 : light! > .7)
            ? ground
            : !dark
            ? white
            : mac
            ? const Color(0xFF1E1E1E)
            : black,
        through = ground == null && Ground.isGlassAt(context),
        down = pressed && !off;
    Color toward(Color colour, Color to, double t) =>
        Color.lerp(colour, to, t)!;
    Color over(Color words, double share, Color fill) =>
        Color.alphaBlend(words.withValues(alpha: words.a * share), fill);
    if (tint != null && (!off || mac)) {
      final own = Color.alphaBlend(controlTint(context, tint), page),
          rest = off
              ? Color.alphaBlend(own.withValues(alpha: .69), page)
              : contrast
              ? strongTint(own, white)
              : own,
          words = off
              ? const Color(0x80FFFFFF)
              : given ??
                    (tint.a < 1 && rest.computeLuminance() > .179
                        ? black
                        : white);
      if (!down) return (fill: rest, words: words);
      if (mac) {
        return (fill: toward(rest, dark ? white : black, .1), words: words);
      }
      final fill = toward(rest, white, dark ? .2 : .25);
      return (fill: fill, words: over(words, .75, fill));
    }
    // Words at a share of themselves: mixed with an opaque fill, and as they are over one that lets the glass through.
    Color on(Color words, double share, Color fill) => through
        ? words.withValues(alpha: words.a * share)
        : over(words, share, fill);
    final grey = mac
            ? (dark ? white : black).withValues(
                alpha: !off
                    ? .078
                    : dark
                    ? .036
                    : .039,
              )
            : const Color(0xFF787880).withValues(alpha: dark ? .32 : .16),
        rest = through ? grey : Color.alphaBlend(grey, page),
        words = off
            ? mac
                  ? (dark ? white : black).withValues(alpha: .25)
                  : on(
                      dark ? const Color(0xFFEBEBF5) : const Color(0xFF3C3C43),
                      .225,
                      rest,
                    )
            : given ??
                  (mac
                      ? (dark ? white : black).withValues(
                          alpha: contrast ? 1 : .85,
                        )
                      : controlTint(
                          context,
                          GlassScope.accentOf(context),
                          Tinted.words,
                        ));
    if (!down) return (fill: rest, words: words);
    Color under(Color veil, double t) =>
        Color.alphaBlend(veil.withValues(alpha: t), rest);
    if (mac) return (fill: under(dark ? white : black, .1), words: words);
    if (dark) return (fill: under(white, .05), words: toward(words, white, .1));
    final fill = under(white, .25);
    return (fill: fill, words: on(words, .75, fill));
  }

  // A plain one off: Apple's grey for it, with nothing of the colour left (197, 197, 199 on white and 70, 70, 73 on black).
  static const _bareOff = Tones(
    Color(0x4D3C3C43),
    Color(0x4DEBEBF5),
    Color(0xB33C3C43),
    Color(0xB3EBEBF5),
  );

  // A plain button: what is on it in its ink. Held, .3 of it is left on white and .39 on black, from the first frame on; let go, it comes back
  // on a spring in about .3 s, half of it after .12.
  Widget _bare(BuildContext context, Set<WidgetState> states) {
    final size = widget.size.at(context, flat: true),
        desk = macSizesAt(context),
        held = states.contains(WidgetState.pressed),
        icon = widget.icon,
        child = widget.child;
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = states.contains(WidgetState.disabled)
            ? _bareOff.at(dark, strong)
            : widget.color ?? controlTone(context, dark, strong, Tinted.words);
        return Eased(
          to: held ? .3 + .09 * dark : 1,
          seconds: held || Moves.of(context) == Moves.none ? 0 : .5,
          curve: const _LetGo(),
          // The keyboard's ring goes along with it into a menu and back.
          builder: (context, there, child) => WordsSource(
            child: Ring(
              shown: states.contains(WidgetState.focused),
              child: Strength(strength: there, child: child),
            ),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: size.text,
              height: !desk
                  ? null
                  : size.text == 11
                  ? 14 / 11
                  : macLineHeight,
              leadingDistribution: TextLeadingDistribution.even,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
              color: ink,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                size: size.text * 1.25,
                color: ink,
                applyTextScaling: true,
              ),
              child: child == null
                  ? icon!
                  : icon == null
                  ? SystemLine(child: child)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: size.text / 2,
                      children: [
                        icon,
                        Flexible(child: SystemLine(child: child)),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  // How high one on a pane is at least.
  static double _paneHigh(BuildContext context) =>
      macSizesAt(context) ? 28 : 36;

  // The share of a round one on a pane that its icon has: 26 of 36, as in a bar's group.
  static const _sign = 26 / 36;

  // A button on a pane that is there: the same as one of a [GlassButtonGroup], in its colour, with its mark when it is chosen.
  Widget _lying(BuildContext context, Set<WidgetState> states) {
    final size = widget.size.at(context),
        desk = macSizesAt(context),
        across = widget._round ? widget.diameter ?? _paneHigh(context) : null,
        off = states.contains(WidgetState.disabled),
        held = states.contains(WidgetState.pressed),
        chosen = widget.selected ?? false,
        still = desk || Moves.of(context) == Moves.none,
            // A pane that answers a finger lights up round it.
            lights =
            isGlass(context) && GlassMotion.of(context) != null;
    return Ring(
      shown: states.contains(WidgetState.focused),
      // It begins where the ring of a group's button does: round the mark.
      out: Ring.within,
      child: TonesChange(
        brightness: GlassWords.of(context)?.brightness,
        builder: (context, dark, strong) {
          final plain = Color.lerp(
                const Color(0xFF000000),
                const Color(0xFFFFFFFF),
                dark,
              )!,
              mark = chosenMark(
                context,
                plain: plain,
                night: dark,
                strong: strong,
                off: off,
                own: widget.color,
              ),
              ink = chosen
                  ? mark.ink
                  : off
                  ? plain.withValues(
                      alpha: .32 + (.23 - .32) * dark + .12 * strong,
                    )
                  : widget.color ?? plain;
          return Eased(
            to: !chosen
                ? 0
                : held && !desk
                ? 1 - .25 * (1 - dark)
                : 1,
            seconds: still
                ? 0
                : !chosen
                ? .13
                : held
                ? .1
                : .3,
            curve: Curves.easeOut,
            builder: (context, there, child) => GlassStepFill(
              toned: chosen && mark.lit,
              painter: ChosenDisc(
                EdgeInsets.zero,
                mark.fill,
                mark.lit ? dark : null,
                there,
              ),
              child: child,
            ),
            child: PointerShade(
              over: hover,
              path: (size) =>
                  ButtonCell.of(Offset.zero & size, EdgeInsets.zero),
              color: shadeOver(dark, dyed: false, bar: true),
              held: held,
              child: Toned(
                on: chosen && mark.lit,
                child: Eased(
                  to: !held
                      ? 1
                      : !lights
                      ? .3 + .09 * dark
                      : widget.selected != null
                      ? .9
                      : 1,
                  seconds: held || Moves.of(context) == Moves.none ? 0 : .5,
                  curve: const _LetGo(),
                  builder: (context, there, child) =>
                      Strength(strength: there, child: child),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: size.text,
                      height: !desk ? null : macLineHeight,
                      leadingDistribution: TextLeadingDistribution.even,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none,
                      color: ink,
                    ),
                    textAlign: TextAlign.center,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: across == null
                            ? size.text * 1.25
                            : across * _sign,
                        color: ink,
                        applyTextScaling: true,
                      ),
                      child: across != null
                          ? _content(context, size, across)
                          : ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: _paneHigh(context),
                              ),
                              child: _content(context, size, null),
                            ),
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
        dimension: _grown(context, diameter),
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
              ? SystemLine(child: child)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: size.text / 2,
                  children: [
                    icon,
                    Flexible(child: SystemLine(child: child)),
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
        child: _returns(child: _button()),
      ),
    ),
  );

  // What holds it down, while it repeats.
  Again? _again;

  @override
  void dispose() {
    _again?.dispose();
    super.dispose();
  }

  Widget _button() {
    if (!widget.repeats) {
      _again?.dispose();
      _again = null;
      return _raw(widget.onPressed);
    }
    final again = _again ??= Again(() => widget.onPressed);
    return Listener(
      onPointerDown: again.down,
      onPointerUp: again.up,
      onPointerCancel: again.up,
      child: _raw(widget.onPressed == null ? null : again.tap, again),
    );
  }

  Widget _raw(VoidCallback? onPressed, [Again? again]) => RawButton(
    onPressed: onPressed,
    onLongPress: widget.onLongPress,
    onKeyEvent: again?.key,
    focusNode: widget.focusNode,
    autofocus: widget.autofocus,
    semanticLabel: widget.semanticLabel,
    expanded: widget.expanded,
    semanticSelected: widget.selected,
    onStatesChanged: again == null
        ? follow
        : (states) {
            follow(states);
            again.follow(states);
          },
    builder: (context, states, _) => NameFirst(
      child: unmarked(
        context,
        widget._plain
            ? _bare(context, states)
            : widget._onPane
            ? _lying(context, states)
            : _face(context, states),
      ),
    ),
  );

  Widget _returns({required Widget child}) {
    child = RawTapTargetPadding(child: child);
    child = NearTap(on: widget.onPressed != null, child: child);
    return widget.isDefaultAction
        ? ReturnButton(
            onPressed: widget.shown ? widget.onPressed : null,
            child: child,
          )
        : child;
  }
}

// How a plain button comes back: a spring without a swing.
class _LetGo extends Curve {
  const _LetGo();

  static double _at(double x) => 1 - (1 + x) * math.exp(-x);

  @override
  double transformInternal(double t) => _at(7 * t) / _at(7);
}

// A button's own face off glass (see _GlassButtonState._bordered), under what is on it.
class _Face extends CustomPainter {
  const _Face(this.shape, this.color);

  final GlassShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(shape.path(Offset.zero & size), Paint()..color = color);

  @override
  bool shouldRepaint(_Face oldDelegate) =>
      oldDelegate.color != color || oldDelegate.shape != shape;
}
