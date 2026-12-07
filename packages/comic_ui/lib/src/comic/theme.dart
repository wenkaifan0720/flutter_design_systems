// Comic's tokens: the comic page in five print runs. `ComicTheme.of(context)` is the only way in.
// Every colour with a hue lives here. Each means one thing: `caption` is the narrator's lamp, `act` is you and the thing to
// press, `shade` is the group and the halftone, `drama` is sound effects and the burst's back plate, `line` is the contour.
import 'dart:ui' show lerpDouble;
import 'dart:math' as math;

import 'tones.dart';
import 'component_themes.dart';
import 'shapes.dart';
import 'knobs.dart';
import 'ink.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:ui_core/ui_core.dart';

import 'glyphs.dart' show ComicGlyphs;
import 'press.dart' show comicTapTargets;
import 'parts/lettered.dart';
import 'parts/platform_words.dart';

/// The width where the phone layout becomes the 12-column desktop layout.
const double comicDeskWidth = 1024;

/// Comic's own [RawShapeScheme]: square corners, a 2.5 border, the print as drawn (`ComicThemeData.shapeScheme`).
const RawShapeScheme comicShapeScheme = RawShapeScheme(
  corners: RawCornerScale(
    extraSmall: 0,
    small: 0,
    medium: 0,
    large: 0,
    extraLarge: 0,
  ),
  stroke: 2.5,
  depth: 1,
);

/// Comic's motion: a page being turned, quick and snappy, with a small overshoot where a panel pops. A press lands in
/// [press]; a control's state (a switch's thumb, a check drawn in, a selected segment) moves in [state]; what moves across
/// the page in [move]; what pops over it in [raise] (a dialog, a menu), or [travel] from the page's foot (a sheet), and
/// leaves in [leave]. Under Reduce Motion, and in every shot, each is a cut: read them through [of] or [durationOf].
@immutable
class ComicMotion {
  /// Creates a [ComicMotion].
  const ComicMotion({
    this.press = const Duration(milliseconds: 80),
    this.state = const Duration(milliseconds: 120),
    this.move = const Duration(milliseconds: 160),
    this.raise = const Duration(milliseconds: 200),
    this.travel = const Duration(milliseconds: 260),
    this.leave = const Duration(milliseconds: 110),
    this.spinner = const Duration(milliseconds: 1000),
    this.progress = const Duration(milliseconds: 1100),
    this.pulse = const Duration(milliseconds: 900),
    this.enter = Curves.easeOutBack,
    this.exit = Curves.easeInCubic,
    this.standard = Curves.easeInOutCubic,
  });

  /// A press landing.
  final Duration press;

  /// A control turning to its new state: a tick drawn in, a switch thrown.
  final Duration state;

  /// Something moving within the page: a plate to the selected tab.
  final Duration move;

  /// A raised surface arriving: a menu, a dialog.
  final Duration raise;

  /// A sheet arriving from the page's foot.
  final Duration travel;

  /// Something leaving: quicker than it came.
  final Duration leave;

  /// One turn of an indeterminate circular indicator.
  final Duration spinner;

  /// One sweep of an indeterminate progress strip.
  final Duration progress;

  /// One fade of a skeleton placeholder.
  final Duration pulse;

  /// How something arrives.
  final Curve enter;

  /// How something goes.
  final Curve exit;

  /// How something moves between two places.
  final Curve standard;

  /// The same tokens with every duration a cut: Comic with its motion off. An app's `RawMotionScope` of
  /// `RawMotionMode.off` or `reduced` gives it to every part, as Reduce Motion does.
  static const ComicMotion none = ComicMotion(
    press: Duration.zero,
    state: Duration.zero,
    move: Duration.zero,
    raise: Duration.zero,
    travel: Duration.zero,
    leave: Duration.zero,
    spinner: Duration.zero,
    progress: Duration.zero,
    pulse: Duration.zero,
  );

  /// The tokens in force at [context]: [none] under Reduce Motion, whichever platform asked (ui_core's
  /// `rawReduceMotionOf`: Android's Remove animations, the web's prefers-reduced-motion, iOS's Reduce Motion), and under
  /// an app's `RawMotionScope` of `RawMotionMode.reduced` or `RawMotionMode.off`.
  /// [context] builds again when it changes; iOS's change comes as a build, so read it in `build` or as you act.
  static ComicMotion of(BuildContext context) => rawReduceMotionOf(context)
      ? none
      : ComicTheme.maybeOf(context)?.motion ?? const ComicMotion();

  /// This with the supplied timing or curves replaced.
  ComicMotion copyWith({
    Duration? press,
    Duration? state,
    Duration? move,
    Duration? raise,
    Duration? travel,
    Duration? leave,
    Duration? spinner,
    Duration? progress,
    Duration? pulse,
    Curve? enter,
    Curve? exit,
    Curve? standard,
  }) => ComicMotion(
    press: press ?? this.press,
    state: state ?? this.state,
    move: move ?? this.move,
    raise: raise ?? this.raise,
    travel: travel ?? this.travel,
    leave: leave ?? this.leave,
    spinner: spinner ?? this.spinner,
    progress: progress ?? this.progress,
    pulse: pulse ?? this.pulse,
    enter: enter ?? this.enter,
    exit: exit ?? this.exit,
    standard: standard ?? this.standard,
  );

  /// Timings interpolate; curves switch at the midpoint.
  static ComicMotion lerp(ComicMotion a, ComicMotion b, double t) {
    Duration d(Duration x, Duration y) => Duration(
      microseconds: lerpDouble(x.inMicroseconds, y.inMicroseconds, t)!.round(),
    );
    return ComicMotion(
      press: d(a.press, b.press),
      state: d(a.state, b.state),
      move: d(a.move, b.move),
      raise: d(a.raise, b.raise),
      travel: d(a.travel, b.travel),
      leave: d(a.leave, b.leave),
      spinner: d(a.spinner, b.spinner),
      progress: d(a.progress, b.progress),
      pulse: d(a.pulse, b.pulse),
      enter: t < .5 ? a.enter : b.enter,
      exit: t < .5 ? a.exit : b.exit,
      standard: t < .5 ? a.standard : b.standard,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicMotion &&
      other.press == press &&
      other.state == state &&
      other.move == move &&
      other.raise == raise &&
      other.travel == travel &&
      other.leave == leave &&
      other.spinner == spinner &&
      other.progress == progress &&
      other.pulse == pulse &&
      other.enter == enter &&
      other.exit == exit &&
      other.standard == standard;
  @override
  int get hashCode => Object.hash(
    press,
    state,
    move,
    raise,
    travel,
    leave,
    spinner,
    progress,
    pulse,
    enter,
    exit,
    standard,
  );

  /// [d], or a cut where motion is off at [context].
  static Duration durationOf(BuildContext context, Duration d) =>
      rawReduceMotionOf(context) ? Duration.zero : d;
}

/// The keyboard's focus colour and space. A focused part pops: it lifts up and to the start off a hard print of its
/// outline in the plate's colour, [width] down and to the end. [color] colours that print where the plate's colour would not show
/// on the background beside the part (a light control in dark mode), and a splitter's handle. [width] and [gap] together are
/// the space a focused part keeps from what stands beside it.
@immutable
class ComicFocusRing {
  /// Creates a [ComicFocusRing].
  const ComicFocusRing({required this.color, this.width = 3, this.gap = 3});

  /// The focus colour, drawn as given: Comic's own is the most readable of its colours on the page, card and control
  /// backgrounds.
  final Color color;

  /// How far a focused part's print stands down and to the end of it, in logical pixels.
  final double width;

  /// The space a focused part keeps from what stands beside it past its print's [width], in logical pixels.
  final double gap;

  /// This focus with the named values changed.
  ComicFocusRing copyWith({Color? color, double? width, double? gap}) =>
      ComicFocusRing(
        color: color ?? this.color,
        width: width ?? this.width,
        gap: gap ?? this.gap,
      );

  /// The focus [t] of the way from [a] to [b].
  static ComicFocusRing lerp(ComicFocusRing a, ComicFocusRing b, double t) =>
      ComicFocusRing(
        color: Color.lerp(a.color, b.color, t)!,
        width: lerpDouble(a.width, b.width, t)!,
        gap: lerpDouble(a.gap, b.gap, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is ComicFocusRing &&
      other.color == color &&
      other.width == width &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(color, width, gap);
}

/// Colours. Backgrounds first, then what stands on them.
///
/// For a small part of an app's own: [background] is the page and [card] a panel's fill; [text] and [textSecondary]
/// are words on a panel; [divider] rules rows apart; [outline] is the contour, which in dark mode is the black edge of a
/// light fill; [nightLine] is a line that reads on any background, the contour in light mode and the light colour in dark mode (the edge
/// of [ComicPaletteSwatch]); [primary] fills the thing to press.
@immutable
class ComicColors with Diagnosticable {
  /// Creates a [ComicColors].
  const ComicColors({
    this.status,
    required this.brightness,
    required this.background,
    required this.card,
    required this.inset,
    required this.outline,
    required this.text,
    required this.textSecondary,
    required this.divider,
    required this.caption,
    required this.onCaption,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primaryLargeText,
    Color? currentUserBackground,
    @Deprecated(
      'Use currentUserBackground. This was deprecated in comic_ui 4.1.0.',
    )
    Color? currentUserTint,
    required this.shade,
    required this.onShade,
    required this.shadeText,
    required this.shadeTint,
    required this.drama,
    required this.paper,
    required this.onPaper,
    required this.onPaperSecondary,
    required this.control,
    required this.hint,
    required this.track,
    required this.inactive,
    required this.series,
    required this.dotTint,
    required this.lampDot,
    required this.cover,
    required this.coverRay,
    required this.coverDot,
    required this.coverDotSecondary,
    required this.head,
    required this.headRing,
    required this.currentUserHead,
    required this.currentUserHeadRing,
    required this.monogramSecondary,
    required this.monogramTertiary,
    required this.art1,
    required this.art2,
    required this.art3,
    required this.art4,
    required this.artDot,
    required this.art4Dot,
    required this.nightLine,
    required this.sky,
    required this.window,
    required this.check,
    required this.ray,
    this._scene,
  }) : assert(
         currentUserBackground != null || currentUserTint != null,
         'ComicColors needs a currentUserBackground.',
       ),
       currentUserBackground =
           currentUserBackground ?? currentUserTint ?? const Color(0x00000000);

  /// The colour of the Ben-Day screen over the page behind an open surface, its alpha the share of the page the dots
  /// cover, a quarter. Denser, the dots run together into a checker.
  ///
  /// In light mode it's newsprint ([background]) with a little over a quarter of the text's colour ([text]) in it, and
  /// [ComicScreenScrim] prints it so it only darkens: a dot that lands on a letter leaves it whole. A quiet tone, as the
  /// night's is; dots in the text's full colour turned the page behind into noise. In dark mode [ComicScreenScrim] first dims
  /// the page under its own background ([background]), and the dots are the panels' navy ([card]) lifted a thirtieth of the
  /// way toward the lettering: a quiet screen that keeps the page behind darker than the panel open over it. Cream dots
  /// made the page behind glare brighter than the dialog, and black ones punched holes in its cream lettering.
  Color get scrim =>
      (dark ? _nightScreen(card, text) : _dayScreen(background, text))
          .withValues(alpha: 0x40 / 0xFF);

  /// Semantic status colours on the current panel background.
  ComicTones get tones => status ?? (dark ? ComicTones.dark : ComicTones.light);

  /// Custom semantic colours; null uses the appearance defaults.
  final ComicTones? status;

  /// Whether these colours are for a light page or a dark one, as `ThemeData.brightness`.
  final Brightness brightness;

  /// The page's background: newsprint in light mode, the black gutter in dark mode.
  final Color background;

  /// A panel's fill.
  final Color card;

  /// A quiet well inside a panel.
  final Color inset;

  /// The contour. In light mode it reads everywhere. In dark mode it's black, the edge of a light fill: a control in dark mode reads by
  /// its fill ([control]), not by this line.
  final Color outline;

  /// Words on a panel.
  final Color text;

  /// Quieter words on a panel.
  final Color textSecondary;

  /// The hairline between rows.
  final Color divider;

  /// The narrator's lamp: captions, the hero burst, today, the leader.
  final Color caption;

  /// The letters on [caption].
  final Color onCaption;

  /// You, and the thing to press: the fill.
  final Color primary;

  /// The letters on [primary].
  final Color onPrimary;

  /// [primary]'s meaning as words on a panel.
  final Color primaryText;

  /// The pale background of the current user's own items (a sent message, your row).
  final Color currentUserBackground;

  /// The pale background of the current user's own items.
  @Deprecated(
    'Use currentUserBackground. This was deprecated in comic_ui 4.1.0.',
  )
  Color get currentUserTint => currentUserBackground;

  /// You, as big lettering: stays lit on dots, where [primaryText] gives way to the colour. Large type only, its bar is 3.
  final Color primaryLargeText;

  /// The group and the halftone: bars, links, the cover.
  final Color shade;

  /// The letters on [shade].
  final Color onShade;

  /// [shade]'s meaning as words on a panel.
  final Color shadeText;

  /// The pale background of a dotted panel, in [shade]'s hue.
  final Color shadeTint;

  /// Drama: the burst's back plate and sound effects. Large or outlined only, and never a status colour.
  final Color drama;

  /// Balloons, corner boxes, stamps: paper at any hour.
  final Color paper;

  /// The text on [paper].
  final Color onPaper;

  /// Quieter words on [paper].
  final Color onPaperSecondary;

  /// A control's fill (paper in dark mode, the light thing).
  final Color control;

  /// The text waiting in an empty field.
  final Color hint;

  /// An empty bar's background.
  final Color track;

  /// A mark not lit: a step not reached, a cell not begun. In light mode the well inside its contour; in dark mode the contour is lost
  /// in the dark, so it's a light grey that reads by itself, with [onPaper] letters.
  final Color inactive;

  /// A chart's own colours, in order: a pie's slices and its key. Each reads on the page and stands apart from the others. At
  /// night the quiet ones are lit (a grey, the act's pale, paper) where the day's would sink into the dark.
  final List<Color> series;

  /// The dots of a shaded panel.
  final Color dotTint;

  /// The drama's dots where they stand on the lamp: a lead bar's fill, the month that's now.
  final Color lampDot;

  /// The cover's background.
  final Color cover;

  /// The cover's action lines.
  final Color coverRay;

  /// The cover's first halftone.
  final Color coverDot;

  /// The cover's second halftone.
  final Color coverDotSecondary;

  /// A small head's fill and ring, plain and yours; a monogram's other two fills.
  final Color head,
      headRing,
      currentUserHead,
      currentUserHeadRing,
      monogramSecondary,
      monogramTertiary;

  /// The first art background behind a drawing.
  final Color art1;

  /// The second art background behind a drawing.
  final Color art2;

  /// The third art background behind a drawing.
  final Color art3;

  /// The fourth art background behind a drawing.
  final Color art4;

  /// The dots laid over the first three art backgrounds.
  final Color artDot;

  /// The dots laid over [art4].
  final Color art4Dot;

  /// A loose line that must read on a night background: the contour in light mode, the light colour in dark mode.
  final Color nightLine;

  /// The scene's sky colour.
  final Color sky;

  /// The scene's window colour.
  final Color window;

  /// The check-mark colour used by the drawing.
  final Color check;

  /// The ray colour used by the drawing.
  final Color ray;

  /// The colours a drawing prints in beside the roles (a scene's sun, hills and lake, a kitchen's smoke, wood and chili):
  /// an app's own art reads them, as the example's illustrations do, so its drawings print in the same run as its
  /// parts. Left out of the constructor, they come from this run's roles ([ComicSceneColors] says how).
  ComicSceneColors get scene => _scene ?? _sceneInks(this);

  final ComicSceneColors? _scene;

  /// Copies the palette, replacing only supplied roles.
  ComicColors copyWith({
    ComicTones? status,
    Brightness? brightness,
    Color? background,
    Color? card,
    Color? inset,
    Color? outline,
    Color? text,
    Color? textSecondary,
    Color? divider,
    Color? caption,
    Color? onCaption,
    Color? primary,
    Color? onPrimary,
    Color? primaryText,
    Color? primaryLargeText,
    Color? currentUserBackground,
    @Deprecated(
      'Use currentUserBackground. This was deprecated in comic_ui 4.1.0.',
    )
    Color? currentUserTint,
    Color? shade,
    Color? onShade,
    Color? shadeText,
    Color? shadeTint,
    Color? drama,
    Color? paper,
    Color? onPaper,
    Color? onPaperSecondary,
    Color? control,
    Color? hint,
    Color? track,
    Color? inactive,
    List<Color>? series,
    Color? dotTint,
    Color? lampDot,
    Color? cover,
    Color? coverRay,
    Color? coverDot,
    Color? coverDotSecondary,
    Color? head,
    Color? headRing,
    Color? currentUserHead,
    Color? currentUserHeadRing,
    Color? monogramSecondary,
    Color? monogramTertiary,
    Color? art1,
    Color? art2,
    Color? art3,
    Color? art4,
    Color? artDot,
    Color? art4Dot,
    Color? nightLine,
    Color? sky,
    Color? window,
    Color? check,
    Color? ray,
    ComicSceneColors? scene,
  }) => ComicColors(
    status: status ?? this.status,
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    card: card ?? this.card,
    inset: inset ?? this.inset,
    outline: outline ?? this.outline,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    divider: divider ?? this.divider,
    caption: caption ?? this.caption,
    onCaption: onCaption ?? this.onCaption,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryText: primaryText ?? this.primaryText,
    primaryLargeText: primaryLargeText ?? this.primaryLargeText,
    currentUserBackground:
        currentUserBackground ?? currentUserTint ?? this.currentUserBackground,
    shade: shade ?? this.shade,
    onShade: onShade ?? this.onShade,
    shadeText: shadeText ?? this.shadeText,
    shadeTint: shadeTint ?? this.shadeTint,
    drama: drama ?? this.drama,
    paper: paper ?? this.paper,
    onPaper: onPaper ?? this.onPaper,
    onPaperSecondary: onPaperSecondary ?? this.onPaperSecondary,
    control: control ?? this.control,
    hint: hint ?? this.hint,
    track: track ?? this.track,
    inactive: inactive ?? this.inactive,
    series: series ?? this.series,
    dotTint: dotTint ?? this.dotTint,
    lampDot: lampDot ?? this.lampDot,
    cover: cover ?? this.cover,
    coverRay: coverRay ?? this.coverRay,
    coverDot: coverDot ?? this.coverDot,
    coverDotSecondary: coverDotSecondary ?? this.coverDotSecondary,
    head: head ?? this.head,
    headRing: headRing ?? this.headRing,
    currentUserHead: currentUserHead ?? this.currentUserHead,
    currentUserHeadRing: currentUserHeadRing ?? this.currentUserHeadRing,
    monogramSecondary: monogramSecondary ?? this.monogramSecondary,
    monogramTertiary: monogramTertiary ?? this.monogramTertiary,
    art1: art1 ?? this.art1,
    art2: art2 ?? this.art2,
    art3: art3 ?? this.art3,
    art4: art4 ?? this.art4,
    artDot: artDot ?? this.artDot,
    art4Dot: art4Dot ?? this.art4Dot,
    nightLine: nightLine ?? this.nightLine,
    sky: sky ?? this.sky,
    window: window ?? this.window,
    check: check ?? this.check,
    ray: ray ?? this.ray,
    scene: scene ?? _scene,
  );

  /// Between [a] and [b]: every colour blends; the appearance flips at the middle.
  static ComicColors lerp(ComicColors a, ComicColors b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicColors(
      status: ComicTones.lerp(a.tones, b.tones, t),
      brightness: t < .5 ? a.brightness : b.brightness,
      background: Color.lerp(a.background, b.background, t)!,
      card: Color.lerp(a.card, b.card, t)!,
      inset: Color.lerp(a.inset, b.inset, t)!,
      outline: Color.lerp(a.outline, b.outline, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      caption: Color.lerp(a.caption, b.caption, t)!,
      onCaption: Color.lerp(a.onCaption, b.onCaption, t)!,
      primary: Color.lerp(a.primary, b.primary, t)!,
      onPrimary: Color.lerp(a.onPrimary, b.onPrimary, t)!,
      primaryText: Color.lerp(a.primaryText, b.primaryText, t)!,
      primaryLargeText: Color.lerp(a.primaryLargeText, b.primaryLargeText, t)!,
      currentUserBackground: Color.lerp(
        a.currentUserBackground,
        b.currentUserBackground,
        t,
      )!,
      shade: Color.lerp(a.shade, b.shade, t)!,
      onShade: Color.lerp(a.onShade, b.onShade, t)!,
      shadeText: Color.lerp(a.shadeText, b.shadeText, t)!,
      shadeTint: Color.lerp(a.shadeTint, b.shadeTint, t)!,
      drama: Color.lerp(a.drama, b.drama, t)!,
      paper: Color.lerp(a.paper, b.paper, t)!,
      onPaper: Color.lerp(a.onPaper, b.onPaper, t)!,
      onPaperSecondary: Color.lerp(a.onPaperSecondary, b.onPaperSecondary, t)!,
      control: Color.lerp(a.control, b.control, t)!,
      hint: Color.lerp(a.hint, b.hint, t)!,
      track: Color.lerp(a.track, b.track, t)!,
      inactive: Color.lerp(a.inactive, b.inactive, t)!,
      series: <Color>[
        for (var i = 0; i < a.series.length; i++)
          Color.lerp(
            a.series[i],
            i < b.series.length ? b.series[i] : a.series[i],
            t,
          )!,
      ],
      dotTint: Color.lerp(a.dotTint, b.dotTint, t)!,
      lampDot: Color.lerp(a.lampDot, b.lampDot, t)!,
      cover: Color.lerp(a.cover, b.cover, t)!,
      coverRay: Color.lerp(a.coverRay, b.coverRay, t)!,
      coverDot: Color.lerp(a.coverDot, b.coverDot, t)!,
      coverDotSecondary: Color.lerp(
        a.coverDotSecondary,
        b.coverDotSecondary,
        t,
      )!,
      head: Color.lerp(a.head, b.head, t)!,
      headRing: Color.lerp(a.headRing, b.headRing, t)!,
      currentUserHead: Color.lerp(a.currentUserHead, b.currentUserHead, t)!,
      currentUserHeadRing: Color.lerp(
        a.currentUserHeadRing,
        b.currentUserHeadRing,
        t,
      )!,
      monogramSecondary: Color.lerp(
        a.monogramSecondary,
        b.monogramSecondary,
        t,
      )!,
      monogramTertiary: Color.lerp(a.monogramTertiary, b.monogramTertiary, t)!,
      art1: Color.lerp(a.art1, b.art1, t)!,
      art2: Color.lerp(a.art2, b.art2, t)!,
      art3: Color.lerp(a.art3, b.art3, t)!,
      art4: Color.lerp(a.art4, b.art4, t)!,
      artDot: Color.lerp(a.artDot, b.artDot, t)!,
      art4Dot: Color.lerp(a.art4Dot, b.art4Dot, t)!,
      nightLine: Color.lerp(a.nightLine, b.nightLine, t)!,
      sky: Color.lerp(a.sky, b.sky, t)!,
      window: Color.lerp(a.window, b.window, t)!,
      check: Color.lerp(a.check, b.check, t)!,
      ray: Color.lerp(a.ray, b.ray, t)!,
      scene: ComicSceneColors.lerp(a.scene, b.scene, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicColors &&
          other.tones == tones &&
          other.brightness == brightness &&
          other.background == background &&
          other.card == card &&
          other.inset == inset &&
          other.outline == outline &&
          other.text == text &&
          other.textSecondary == textSecondary &&
          other.divider == divider &&
          other.caption == caption &&
          other.onCaption == onCaption &&
          other.primary == primary &&
          other.onPrimary == onPrimary &&
          other.primaryText == primaryText &&
          other.primaryLargeText == primaryLargeText &&
          other.currentUserBackground == currentUserBackground &&
          other.shade == shade &&
          other.onShade == onShade &&
          other.shadeText == shadeText &&
          other.shadeTint == shadeTint &&
          other.drama == drama &&
          other.paper == paper &&
          other.onPaper == onPaper &&
          other.onPaperSecondary == onPaperSecondary &&
          other.control == control &&
          other.hint == hint &&
          other.track == track &&
          other.inactive == inactive &&
          listEquals(other.series, series) &&
          other.dotTint == dotTint &&
          other.lampDot == lampDot &&
          other.cover == cover &&
          other.coverRay == coverRay &&
          other.coverDot == coverDot &&
          other.coverDotSecondary == coverDotSecondary &&
          other.head == head &&
          other.headRing == headRing &&
          other.currentUserHead == currentUserHead &&
          other.currentUserHeadRing == currentUserHeadRing &&
          other.monogramSecondary == monogramSecondary &&
          other.monogramTertiary == monogramTertiary &&
          other.art1 == art1 &&
          other.art2 == art2 &&
          other.art3 == art3 &&
          other.art4 == art4 &&
          other.artDot == artDot &&
          other.art4Dot == art4Dot &&
          other.nightLine == nightLine &&
          other.sky == sky &&
          other.window == window &&
          other.check == check &&
          other.ray == ray &&
          other.scene == scene;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    tones,
    brightness,
    background,
    card,
    inset,
    outline,
    text,
    textSecondary,
    divider,
    caption,
    onCaption,
    primary,
    onPrimary,
    primaryText,
    primaryLargeText,
    currentUserBackground,
    shade,
    onShade,
    shadeText,
    shadeTint,
    drama,
    paper,
    onPaper,
    onPaperSecondary,
    control,
    hint,
    track,
    inactive,
    ...series,
    dotTint,
    lampDot,
    cover,
    coverRay,
    coverDot,
    coverDotSecondary,
    head,
    headRing,
    currentUserHead,
    currentUserHeadRing,
    monogramSecondary,
    monogramTertiary,
    art1,
    art2,
    art3,
    art4,
    artDot,
    art4Dot,
    nightLine,
    sky,
    window,
    check,
    ray,
    scene,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    properties.add(ColorProperty('background', background));
    properties.add(ColorProperty('card', card));
    properties.add(ColorProperty('text', text));
    properties.add(ColorProperty('outline', outline));
    properties.add(ColorProperty('primary', primary));
    properties.add(ColorProperty('caption', caption));
    properties.add(ColorProperty('shade', shade));
    properties.add(ColorProperty('drama', drama));
  }

  /// A sound effect's fill on an art background, 1 to 4: drama where it shows, the lamp or paper where it wouldn't.
  Color sfxOn(int background) => switch (background) {
    1 => dark ? caption : drama,
    2 => caption,
    3 => dark ? caption : paper,
    4 => caption,
    _ => drama,
  };

  /// The art background, 1 to 4.
  Color artBackground(int background) => switch (background) {
    1 => art1,
    2 => art2,
    3 => art3,
    _ => art4,
  };
}

/// The colours a drawing prints in beside the run's roles: a scene's sun, hills, lake, pines and snow, a kitchen's smoke,
/// wood and chili, and the shadow and light on a drawn thing. No part draws with them; an app's own art does (the
/// example's illustrations do), so its drawings print in the same run as its parts.
///
/// [ComicColors.scene] holds them. A [ComicColors] that leaves them out takes them from its roles: in light mode the sun is
/// [ComicColors.caption], the hills and the lake [ComicColors.shade], the snow [ComicColors.paper]; in dark mode each is
/// let down toward the panels' colour, as [ComicThemeData.from] gives them. Comic's own run picks its own.
@immutable
class ComicSceneColors with Diagnosticable {
  /// Creates a [ComicSceneColors].
  const ComicSceneColors({
    required this.skyDot,
    required this.sun,
    required this.sunDot,
    required this.hill,
    required this.lake,
    required this.lakeDot,
    required this.pine,
    required this.snow,
    required this.flake,
    required this.smoke,
    required this.wood,
    required this.chili,
    required this.shadow,
    required this.potDot,
    required this.amber,
    required this.highlight,
  });

  /// The dots laid over [ComicColors.sky].
  final Color skyDot;

  /// The sun.
  final Color sun;

  /// The dots laid over [sun].
  final Color sunDot;

  /// The hills.
  final Color hill;

  /// The lake.
  final Color lake;

  /// The dots laid over [lake].
  final Color lakeDot;

  /// The pines.
  final Color pine;

  /// The snow on the background and the roofs.
  final Color snow;

  /// The falling snowflakes: clear in light mode, white in dark mode.
  final Color flake;

  /// The smoke over a chimney or a pot.
  final Color smoke;

  /// The wood: a table, a door, a spoon.
  final Color wood;

  /// The chili in the pot.
  final Color chili;

  /// The shadow a drawn thing casts.
  final Color shadow;

  /// The dots laid over the pot.
  final Color potDot;

  /// The amber of a lamp or a jar.
  final Color amber;

  /// The light on a drawn thing's rounded side.
  final Color highlight;

  /// Copies the colours, replacing only those given.
  ComicSceneColors copyWith({
    Color? skyDot,
    Color? sun,
    Color? sunDot,
    Color? hill,
    Color? lake,
    Color? lakeDot,
    Color? pine,
    Color? snow,
    Color? flake,
    Color? smoke,
    Color? wood,
    Color? chili,
    Color? shadow,
    Color? potDot,
    Color? amber,
    Color? highlight,
  }) => ComicSceneColors(
    skyDot: skyDot ?? this.skyDot,
    sun: sun ?? this.sun,
    sunDot: sunDot ?? this.sunDot,
    hill: hill ?? this.hill,
    lake: lake ?? this.lake,
    lakeDot: lakeDot ?? this.lakeDot,
    pine: pine ?? this.pine,
    snow: snow ?? this.snow,
    flake: flake ?? this.flake,
    smoke: smoke ?? this.smoke,
    wood: wood ?? this.wood,
    chili: chili ?? this.chili,
    shadow: shadow ?? this.shadow,
    potDot: potDot ?? this.potDot,
    amber: amber ?? this.amber,
    highlight: highlight ?? this.highlight,
  );

  /// Between [a] and [b], as a theme change eases.
  static ComicSceneColors lerp(
    ComicSceneColors a,
    ComicSceneColors b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return ComicSceneColors(
      skyDot: Color.lerp(a.skyDot, b.skyDot, t)!,
      sun: Color.lerp(a.sun, b.sun, t)!,
      sunDot: Color.lerp(a.sunDot, b.sunDot, t)!,
      hill: Color.lerp(a.hill, b.hill, t)!,
      lake: Color.lerp(a.lake, b.lake, t)!,
      lakeDot: Color.lerp(a.lakeDot, b.lakeDot, t)!,
      pine: Color.lerp(a.pine, b.pine, t)!,
      snow: Color.lerp(a.snow, b.snow, t)!,
      flake: Color.lerp(a.flake, b.flake, t)!,
      smoke: Color.lerp(a.smoke, b.smoke, t)!,
      wood: Color.lerp(a.wood, b.wood, t)!,
      chili: Color.lerp(a.chili, b.chili, t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
      potDot: Color.lerp(a.potDot, b.potDot, t)!,
      amber: Color.lerp(a.amber, b.amber, t)!,
      highlight: Color.lerp(a.highlight, b.highlight, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicSceneColors &&
      other.skyDot == skyDot &&
      other.sun == sun &&
      other.sunDot == sunDot &&
      other.hill == hill &&
      other.lake == lake &&
      other.lakeDot == lakeDot &&
      other.pine == pine &&
      other.snow == snow &&
      other.flake == flake &&
      other.smoke == smoke &&
      other.wood == wood &&
      other.chili == chili &&
      other.shadow == shadow &&
      other.potDot == potDot &&
      other.amber == amber &&
      other.highlight == highlight;

  @override
  int get hashCode => Object.hash(
    skyDot,
    sun,
    sunDot,
    hill,
    lake,
    lakeDot,
    pine,
    snow,
    flake,
    smoke,
    wood,
    chili,
    shadow,
    potDot,
    amber,
    highlight,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('skyDot', skyDot));
    properties.add(ColorProperty('sun', sun));
    properties.add(ColorProperty('sunDot', sunDot));
    properties.add(ColorProperty('hill', hill));
    properties.add(ColorProperty('lake', lake));
    properties.add(ColorProperty('lakeDot', lakeDot));
    properties.add(ColorProperty('pine', pine));
    properties.add(ColorProperty('snow', snow));
    properties.add(ColorProperty('flake', flake));
    properties.add(ColorProperty('smoke', smoke));
    properties.add(ColorProperty('wood', wood));
    properties.add(ColorProperty('chili', chili));
    properties.add(ColorProperty('shadow', shadow));
    properties.add(ColorProperty('potDot', potDot));
    properties.add(ColorProperty('amber', amber));
    properties.add(ColorProperty('highlight', highlight));
  }
}

/// Skin tones and their halftone shade, for the drawn cast. They belong to the people drawn, so no preset moves them.
class ComicSkin {
  const ComicSkin._();

  /// Base colours for fictional skin tones.
  static const List<Color> tones = [
    Color(0xFF8B5A3C),
    Color(0xFFF1C7A1),
    Color(0xFFF5D0B3),
    Color(0xFFC98A5C),
    Color(0xFFA8704A),
    Color(0xFFEFC39C),
  ];

  /// Shaded colours corresponding to the fictional skin tones.
  static const List<Color> shades = [
    Color(0xFF6A4128),
    Color(0xFFD9A27A),
    Color(0xFFE2AD8A),
    Color(0xFFA56A40),
    Color(0xFF875334),
    Color(0xFFD49E74),
  ];

  /// The freckle colour used by fictional portraits.
  static const Color freckle = Color(0xFFC47A55);
}

/// What a designer picks for one appearance of a print run. The rest follows in [_dress].
class _Seed {
  const _Seed({
    required this.background,
    required this.card,
    required this.inset,
    required this.text,
    required this.textSecondary,
    required this.caption,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.currentUserBackground,
    required this.shade,
    required this.onShade,
    required this.shadeText,
    required this.shadeTint,
    required this.drama,
    this.outline = const Color(0xFF15121C),
    this.coverRay,
    this.art1,
    this.art3,
    this.art4,
    this.track,
    this.scene,
  });
  final Color background,
      card,
      inset,
      text,
      textSecondary,
      caption,
      primary,
      onPrimary,
      primaryText;
  final Color currentUserBackground,
      shade,
      onShade,
      shadeText,
      shadeTint,
      drama,
      outline;
  final Color onCaption = const Color(0xFF15121C);
  final Color paper = const Color(0xFFFFFCF4);
  final Color onPaper = const Color(0xFF15121C);
  final Color onPaperSecondary = const Color(0xFF5A5262);
  final Color hint = const Color(0xFF6B6273);
  final Color? coverRay, art1, art3, art4;
  final Color? track;
  final _Scene? scene;
}

/// A scene's colours, when a print run wants them exact.
class _Scene {
  const _Scene(
    this.sky,
    this.skyDot,
    this.sun,
    this.sunDot,
    this.hill,
    this.lake,
    this.lakeDot,
    this.pine,
    this.snow,
    this.flake,
    this.smoke,
    this.wood,
    this.chili,
    this.check,
    this.potDot,
    this.ray,
  );
  final Color sky, skyDot, sun, sunDot, hill, lake, lakeDot, pine, snow, flake;
  final Color smoke, wood, chili, check, potDot, ray;
}

Color _mix(Color a, Color b, double k) => Color.lerp(a, b, k)!;
const Color _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

ComicColors _dress(_Seed s, {required bool dark}) {
  final lit = s.text;
  final sc = s.scene;
  final monogramTertiary = dark
      ? _mix(s.primary, _white, .5)
      : s.currentUserBackground;
  final inactive = dark ? _mix(s.background, s.paper, .55) : s.inset;
  final colors = ComicColors(
    brightness: dark ? Brightness.dark : Brightness.light,
    background: s.background,
    card: s.card,
    inset: s.inset,
    outline: s.outline,
    text: s.text,
    textSecondary: s.textSecondary,
    divider: dark
        ? s.textSecondary.withValues(alpha: .22)
        : s.outline.withValues(alpha: .16),
    caption: s.caption,
    onCaption: s.onCaption,
    primary: s.primary,
    onPrimary: s.onPrimary,
    primaryText: s.primaryText,
    primaryLargeText: s.primaryText,
    currentUserBackground: s.currentUserBackground,
    shade: s.shade,
    onShade: s.onShade,
    shadeText: s.shadeText,
    shadeTint: s.shadeTint,
    drama: s.drama,
    paper: s.paper,
    onPaper: s.onPaper,
    onPaperSecondary: s.onPaperSecondary,
    control: dark ? lit : s.paper,
    hint: s.hint,
    track: s.track ?? (dark ? _mix(s.background, s.card, .4) : s.inset),
    inactive: inactive,
    // By day the contour carries the pale ones; the last is the quieter words' grey, so it's told from the tint.
    series: dark
        ? [s.caption, s.drama, s.shade, inactive, monogramTertiary, s.paper]
        : [
            s.caption,
            s.drama,
            s.shade,
            s.shadeTint,
            s.primary,
            s.textSecondary,
          ],
    dotTint: s.shadeTint,
    lampDot: s.drama,
    cover: dark ? s.card : s.shade,
    coverRay:
        s.coverRay ??
        (dark ? _mix(s.card, s.shade, .1) : _mix(s.shade, _white, .08)),
    coverDot: s.primary,
    coverDotSecondary: dark ? s.shade : s.caption,
    head: dark ? _mix(s.shade, _white, .55) : s.shadeTint,
    headRing: dark ? lit : s.outline,
    currentUserHead: dark
        ? _mix(s.primary, _white, .55)
        : s.currentUserBackground,
    currentUserHeadRing: dark ? s.primary : s.outline,
    monogramSecondary: dark ? _mix(s.shade, _white, .3) : s.shadeTint,
    monogramTertiary: monogramTertiary,
    art1:
        s.art1 ??
        (dark ? _mix(_black, s.caption, .22) : _mix(s.caption, _white, .4)),
    art2: dark ? _mix(s.card, s.shade, .22) : s.shadeTint,
    art3:
        s.art3 ??
        (dark ? _mix(_black, s.primary, .26) : s.currentUserBackground),
    art4: s.art4 ?? _mix(s.shade, _black, dark ? .6 : .55),
    artDot: dark
        ? _white.withValues(alpha: .09)
        : _white.withValues(alpha: .55),
    art4Dot: _mix(s.shade, _white, .25).withValues(alpha: .35),
    nightLine: dark ? lit : s.outline,
    sky: sc?.sky ?? (dark ? _mix(s.background, s.card, .4) : s.shadeTint),
    window: s.caption,
    check: sc?.check ?? (dark ? _mix(s.card, s.shade, .3) : s.shadeTint),
    ray:
        sc?.ray ??
        (dark ? _mix(s.card, s.shade, .1) : _mix(s.caption, _white, .6)),
  );
  // The scene's inks from the run's roles, those the run picks over them.
  return sc == null
      ? colors.copyWith(scene: _sceneInks(colors))
      : colors.copyWith(
          scene: _sceneInks(colors).copyWith(
            skyDot: sc.skyDot,
            sun: sc.sun,
            sunDot: sc.sunDot,
            hill: sc.hill,
            lake: sc.lake,
            lakeDot: sc.lakeDot,
            pine: sc.pine,
            snow: sc.snow,
            flake: sc.flake,
            smoke: sc.smoke,
            wood: sc.wood,
            chili: sc.chili,
            potDot: sc.potDot,
          ),
        );
}

// A run's scene inks from its roles: what [ComicColors.scene] is when a run leaves it out.
ComicSceneColors _sceneInks(ComicColors c) {
  final dark = c.brightness == Brightness.dark;
  return ComicSceneColors(
    skyDot: dark ? _mix(c.card, c.shade, .3) : c.shadeTint,
    sun: dark ? _mix(c.caption, _white, .55) : c.caption,
    sunDot: _mix(c.caption, c.drama, .35),
    hill: dark ? _mix(c.card, c.shade, .18) : c.shade,
    lake: dark ? _mix(c.background, c.card, .7) : c.shade,
    lakeDot: dark ? _mix(c.card, c.shade, .3) : c.shade,
    pine: c.outline,
    snow: dark ? _mix(c.shade, _white, .75) : c.paper,
    flake: dark ? _white : const Color(0x00FFFFFF),
    smoke: dark ? _mix(c.shade, _white, .6) : c.paper,
    wood: dark ? _mix(c.caption, _black, .35) : c.caption,
    chili: _mix(c.drama, _black, .45),
    shadow: dark
        ? _black.withValues(alpha: .45)
        : c.outline.withValues(alpha: .18),
    potDot: _mix(c.drama, _black, .5),
    amber: _mix(c.caption, c.drama, .3),
    highlight: _mix(c.shade, _white, dark ? .1 : .2),
  );
}

/// One print run, designed in both appearances.
class _Palette {
  const _Palette.colors(this.day, this.night);
  _Palette(_Seed day, _Seed night)
    : day = _dress(day, dark: false),
      night = _dress(night, dark: true);
  final ComicColors day, night;
}

/// Comic: the concept's own. The Sunday edition in light mode: newsprint gutters, white panels, process blue. The night issue:
/// black gutters, colour-blue panels, and paper things (balloons, captions, controls) lit like windows.
final _Palette _offset = _Palette(
  const _Seed(
    background: Color(0xFFF3E8CF),
    card: Color(0xFFFFFCF4),
    inset: Color(0xFFFBF1DC),
    text: Color(0xFF15121C),
    textSecondary: Color(0xFF5A5262),
    caption: Color(0xFFFFD83A),
    primary: Color(0xFFFF3E92),
    onPrimary: Color(0xFF15121C),
    primaryText: Color(0xFFC8136A),
    currentUserBackground: Color(0xFFFFC6DE),
    shade: Color(0xFF1D63D1),
    onShade: Color(0xFFFFFFFF),
    shadeText: Color(0xFF1D63D1),
    shadeTint: Color(0xFFCFE0FA),
    drama: Color(0xFFDE2D26),
    coverRay: Color(0xFF2F74E0),
    art1: Color(0xFFFFE68A),
    art4: Color(0xFF1B2A6B),
    scene: _Scene(
      Color(0xFFCFE0FA),
      Color(0xFF8DB4F0),
      Color(0xFFFFD83A),
      Color(0xFFF2A62B),
      Color(0xFF6E9BE6),
      Color(0xFF2F6FD6),
      Color(0xFF1A4FA8),
      Color(0xFF15121C),
      Color(0xFFFFFCF4),
      Color(0x00FFFFFF),
      Color(0xFFFFFCF4),
      Color(0xFFF2C14E),
      Color(0xFF8E2318),
      Color(0xFFCFE0FA),
      Color(0xFF8E2318),
      Color(0xFFFFF1B0),
    ),
  ),
  const _Seed(
    background: Color(0xFF06081A),
    card: Color(0xFF131C47),
    inset: Color(0xFF1B2860),
    outline: Color(0xFF000000),
    text: Color(0xFFF4EDD8),
    textSecondary: Color(0xFFA9B6DC),
    caption: Color(0xFFFFD83A),
    primary: Color(0xFFFF4FA0),
    onPrimary: Color(0xFF15121C),
    primaryText: Color(0xFFFF6FB1),
    currentUserBackground: Color(0xFF7A2453),
    shade: Color(0xFF5B8CFF),
    onShade: Color(0xFF06081A),
    shadeText: Color(0xFF8FB0FF),
    shadeTint: Color(0xFF2A3C85),
    drama: Color(0xFFFF5A4E),
    coverRay: Color(0xFF1C2A66),
    art1: Color(0xFF3B3410),
    art3: Color(0xFF4A1838),
    art4: Color(0xFF1B2A6B),
    track: Color(0xFF0C1336),
    scene: _Scene(
      Color(0xFF0B1238),
      Color(0xFF22357C),
      Color(0xFFFFF0B5),
      Color(0xFFE9CF72),
      Color(0xFF1A2763),
      Color(0xFF0E1A4D),
      Color(0xFF22357C),
      Color(0xFF000000),
      Color(0xFFD9E2FF),
      Color(0xFFEAF0FF),
      Color(0xFFB9C6EC),
      Color(0xFFB98A2E),
      Color(0xFF7A1C12),
      Color(0xFF22357C),
      Color(0xFF6E140C),
      Color(0xFF1C2A66),
    ),
  ),
);

/// Line height in whole pixels. Flutter rounds a paragraph's height up, Blink keeps the fraction; asking for a hair
/// under the nearest whole pixel keeps a stack of text from drifting and keeps rules on whole pixels.
double _lh(double size, double ratio) =>
    ((size * ratio).roundToDouble() - .01) / size;

/// The type scale. Bangers is the lettering: titles, numbers from 24 up, buttons. Shantell Sans is the text. Every style is
/// already right for the current width. Bangers styles are set in caps by the parts; write them in plain case.
class ComicTextTheme {
  ComicTextTheme._(this.colors, this.desk, this.typeface);

  /// Font families and scale used by every generated style.
  final ComicTypeface typeface;

  /// The hero text role.
  late final TextStyle hero = _letter(desk ? 104 : 60, .95, colors.text);

  /// The section text role.
  late final TextStyle section = _letter(desk ? 40 : 28, .95, colors.text);

  /// The panel text role.
  late final TextStyle panel = _letter(desk ? 34 : 28, .95, colors.text);

  /// The question text role.
  late final TextStyle question = _letter(26, 1.02, colors.text, .04);

  /// The item text role.
  late final TextStyle item = _letter(24, 1, colors.text);

  /// The button text role.
  late final TextStyle button = _letter(20, 1, colors.text, .05);

  /// The buttonSmall text role.
  late final TextStyle buttonSmall = _letter(18, 1, colors.text, .05);

  /// The body text role.
  late final TextStyle body = _text(16, 1.45, FontWeight.w500, colors.text);

  /// The title text role.
  late final TextStyle title = _text(16, 1.25, FontWeight.w700, colors.text);

  /// The meta text role.
  late final TextStyle meta = _text(
    14,
    1.3,
    FontWeight.w600,
    colors.textSecondary,
  );

  /// The small text role.
  late final TextStyle small = _text(
    14,
    1.35,
    FontWeight.w600,
    colors.textSecondary,
  );

  /// The label text role.
  late final TextStyle label = _text(
    12,
    1.2,
    FontWeight.w800,
    colors.text,
    .06,
  );

  /// The balloon text role.
  late final TextStyle balloon = _text(
    14,
    1.35,
    FontWeight.w600,
    colors.onPaper,
    .015,
  );

  /// The data text role.
  late final TextStyle data = _text(15, 1.25, FontWeight.w800, colors.text);

  /// The palette used by the component.
  final ComicColors colors;

  /// Whether the layout uses its expanded form.
  final bool desk;

  /// Bangers. hero: a splash's title, one per screen. section: a head on the gutter. panel: a panel's title. question:
  /// a question said out loud. item: a row of panels' titles. button: controls.

  /// Shantell Sans. body 16 plain text; title row titles; meta and small quieter lines; label caps 12 (write them in caps
  /// or use `ComicCaption`); balloon the text in a balloon; data a number under 24, which stays out of Bangers: its 7
  /// reads as a 1 when small.

  /// The lettering typeface at any size.
  TextStyle letter(
    double size, {
    double lineHeight = .95,
    Color? color,
    double tracking = .035,
  }) => _letter(size, lineHeight, color ?? colors.text, tracking);

  /// The text typeface at any size.
  TextStyle text(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double tracking = 0,
  }) => _text(size, lineHeight, weight, color ?? colors.text, tracking);

  /// A number: Bangers from 24 up, Shantell 800 below, whichever a size needs.
  TextStyle number(double size, {Color? color}) => size >= 24
      ? _letter(size, 1, color ?? colors.text, .03)
      : _text(
          size,
          1.25,
          FontWeight.w800,
          color ?? colors.text,
        ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  TextStyle _letter(
    double size,
    double ratio,
    Color color, [
    double tracking = .035,
  ]) => TextStyle(
    inherit: false,
    fontFamily: typeface.display.family,
    package: typeface.display.package,
    // A glyph the lettering face lacks (an accent, Cyrillic) comes from the text face, then from the platform's own
    // fonts (on the web, the engine's Noto fallbacks): never a box.
    fontFamilyFallback:
        typeface.display.package == typeface.text.package &&
            typeface.text.family != null
        ? [typeface.text.family!]
        : null,
    fontSize: size,
    height: _lh(size, ratio),
    letterSpacing: size * tracking,
    fontWeight: FontWeight.w400,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  TextStyle _text(
    double size,
    double ratio,
    FontWeight weight,
    Color color, [
    double tracking = 0,
  ]) => TextStyle(
    inherit: false,
    fontFamily: typeface.text.family,
    package: typeface.text.package,
    fontSize: size,
    height: _lh(size, ratio),
    letterSpacing: size * tracking,
    fontWeight: weight,
    color: color,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

/// Convenient text-style variants used by Comic typography.
extension ComicTextStyle on TextStyle {
  /// Tabular figures: every number that aligns.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Tracking in em, like CSS letter-spacing.
  TextStyle tracked(double em) =>
      copyWith(letterSpacing: (fontSize ?? 14) * em);

  /// Exact line height ratio on the whole-pixel grid.
  TextStyle leading(double ratio) =>
      copyWith(height: _lh(fontSize ?? 14, ratio));
}

/// What `ComicTheme.of(context)` returns: a print run in one appearance, as Material's `ThemeData` is a theme. Immutable,
/// with [copyWith], [lerp], `==`, `hashCode` and `debugFillProperties`.
///
/// ```dart
/// final night = ComicThemeData.offset(Brightness.dark);
/// final other = night.copyWith(colors: night.colors.copyWith(primary: const Color(0xFF7B3FF2)));
/// ```
@immutable
class ComicThemeData with Diagnosticable {
  ComicThemeData._(
    this.id,
    this._palette,
    this.colors,
    this.width,
    this.onDots, {
    this.shapeScheme = comicShapeScheme,
    ComicShapes? shapes,
    this.density = ComicDensity.standard,
    this.typeface = ComicTypeface.look,
    this.components = const ComicComponentThemes(),
    this.motion = const ComicMotion(),
    this.pen = ComicPen.technical,
    this.screen = const ComicDots(),
    this.print = const ComicPrint(),
    this.focusForm = ComicFocusForm.pop,
    this.glyphs = ComicGlyphs.roles,
    this.tapTargets,
    this.extensions = RawThemeExtensions.empty,
  }) : shapes = shapes ?? ComicShapes.of(shapeScheme),
       type = ComicTextTheme._(colors, width >= comicDeskWidth, typeface);

  /// The theme of [palette] ([defaultPalette] or an app's own, as [ComicThemeData.fromPalette] makes it; null: Comic's
  /// own) in [brightness], with any knob set, as Material's `ThemeData()` gives its default.
  ///
  /// ```dart
  /// ComicThemeData(palette: ComicThemeData.defaultPalette, brightness: Brightness.dark)
  /// ```
  factory ComicThemeData({
    Brightness brightness = Brightness.light,
    RawNamedPalette? palette,
    RawShapeScheme? shapeScheme,
    ComicShapes? shapes,
    ComicDensity? density,
    ComicTypeface? typeface,
    ComicComponentThemes? components,
    ComicMotion? motion,
    ComicPen? pen,
    ComicScreen? screen,
    ComicPrint? print,
    ComicFocusForm? focusForm,
    RawGlyphs? glyphs,
    RawTapTargets? tapTargets,
    RawThemeExtensions? extensions,
  }) {
    final theme = ComicThemeData.fromPalette(
      palette ?? defaultPalette,
      brightness,
    );
    return shapeScheme == null &&
            shapes == null &&
            density == null &&
            typeface == null &&
            components == null &&
            motion == null &&
            pen == null &&
            screen == null &&
            print == null &&
            focusForm == null &&
            glyphs == null &&
            tapTargets == null &&
            extensions == null
        ? theme
        : theme.copyWith(
            shapeScheme: shapeScheme,
            shapes: shapes,
            density: density,
            typeface: typeface,
            components: components,
            motion: motion,
            pen: pen,
            screen: screen,
            print: print,
            focusForm: focusForm,
            glyphs: glyphs,
            tapTargets: tapTargets,
            extensions: extensions,
          );
  }

  /// The offset preset: process yellow, pink and blue on warm newsprint, a Sunday comic.
  factory ComicThemeData.offset([Brightness brightness = Brightness.light]) =>
      _run('offset', brightness);

  /// Builds a complete print palette from app colours, each printed as given: [primary] is the act (buttons, what is
  /// chosen). [caption] (the caption boxes) defaults to the look's
  /// process yellow and [shade] (the group: tabs, covers, links) to its process blue, or, for an act near that blue,
  /// to whichever of the other runs' group colours stands farthest from it. In dark mode the backgrounds are the night issue's
  /// in [shade]'s hue (a blue group prints a colour-blue night, a teal one a deep-sea one); in light mode a dark [background]
  /// keeps its hue on light stock.
  ///
  /// ```dart
  /// ComicThemeData.from(primary: Color(0xffa32d67), caption: Color(0xffffdf57), shade: Color(0xff325e98))
  /// ```
  factory ComicThemeData.from({
    required Color primary,
    Color? caption,
    Color? shade,
    Color background = const Color(0xfff3e8cf),
    Brightness brightness = Brightness.light,
    ComicTones? tones,
  }) {
    final yellow = caption ?? _offset.day.caption;
    final group = shade ?? _groupInkFor(primary);
    final palette = _Palette.colors(
      _comicFrom(primary, yellow, group, background, false, tones),
      _comicFrom(primary, yellow, group, background, true, tones),
    );
    return ComicThemeData._(
      'custom',
      palette,
      brightness == Brightness.dark ? palette.night : palette.day,
      0,
      false,
    );
  }

  /// The corners, the line's weight and the print's depth. Comic's own is [comicShapeScheme]: square corners, a 2.5 border,
  /// the print as drawn. Every value is drawn as given; the table is what Comic's own and its presets keep to, and why.
  /// Start from it (`comicShapeScheme.copyWith(stroke: 4)`): a bare `RawShapeScheme()` brings ui_core's rounded corners.
  ///
  /// | Value | Comic's | What it moves | What Comic's presets keep to |
  /// |---|---|---|---|
  /// | extraSmall | 0 | Chips, tags, badges, switches, segmented choices and tracks. | 0 to 8 |
  /// | small | 0 | Buttons and fields. | 0 to 8: rounder, a 40 px control reads as a pill |
  /// | medium | 0 | Cards, menus, snack bars and tooltips. | 0 to 12: rounder, a panel reads as a bubble |
  /// | large | 0 | Dialogs and sheets. | 0 to 16: rounder, a panel reads as a balloon, which Comic keeps for speech |
  /// | extraLarge | 0 | A part's own corners at the extra large step. | 0 |
  /// | stroke | 2.5 | A part's border, with its rules and the focus print in proportion (at 4: a 4 border, 3.2 rules, a 4.8 print). | 2 to 4 |
  /// | depth | 1 | The print under a control (3 at 1), a raised panel's plate (4) and a focused part's lift (2); 0 prints none. | 0.5 to 1.5 |
  ///
  /// A style's `corners` ([RawCorners]) sets each corner of one part to a step of this scale, start and end mirrored right
  /// to left; a style's `shape` wins, as given.
  ///
  /// ```dart
  /// final rounder = ComicThemeData(
  ///   shapeScheme: comicShapeScheme.copyWith(
  ///     corners: comicShapeScheme.corners.copyWith(extraSmall: 6, small: 6, medium: 10, large: 14),
  ///     stroke: 3,
  ///     depth: 1.25,
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// The outlines [shapeScheme]'s corners draw, part by part.
  final ComicShapes shapes;

  /// Density changes the part while preserving accessible targets.
  final ComicDensity density;

  /// Families and scale for all printed type.
  final ComicTypeface typeface;

  /// Component styles, below a widget's explicit style.
  final ComicComponentThemes components;

  /// Timing and curves, cut under Reduce Motion by ComicMotion.of.
  final ComicMotion motion;

  /// The pen every border, balloon and burst is drawn with: its kind and weight. Comic's own is [ComicPen.technical], an
  /// even line at [shapeScheme]'s stroke.
  ///
  /// ```dart
  /// final brushed = ComicThemeData(pen: const ComicPen(kind: ComicPenKind.brush, weight: 3));
  /// ```
  final ComicPen pen;

  /// The screen a lighter shade is printed in: [ComicDots] (Comic's own Ben-Day dots), [ComicLines],
  /// [ComicCrosshatch], [ComicStipple] or [ComicScreen.flat].
  final ComicScreen screen;

  /// The plate a part stands on: where it falls, how deep, in what colour, and how far a colour plate slips off its line.
  final ComicPrint print;

  /// How a part shows the keyboard's focus: it pops (Comic's own) or wears a ring.
  final ComicFocusForm focusForm;

  /// The glyphs parts draw by role: the close key, the chevrons, a check, the tones' marks. [ComicGlyphs.roles] unless
  /// given; `copyWith(glyphs:)` draws an app's roles in place of those and keeps the rest.
  final RawGlyphs glyphs;

  /// The least area a tap reaches on a control, for a finger and a pointer. Null: Comic's [comicTapTargets] (40 for
  /// both: its surfaces are drawn for a thumb on every platform), unless a `RawTapTargetScope` above the theme gives its
  /// own.
  final RawTapTargets? tapTargets;

  /// An app's own tokens on the theme, found by type (`theme.extensions.get<BrandTokens>()`), lerped with it.
  final RawThemeExtensions extensions;

  /// The colour's weight: [pen]'s weight, else [shapeScheme]'s stroke, 2.5 unless an app sets it.
  double get stroke => pen.weight ?? shapeScheme.stroke ?? 2.5;

  /// The print's depth: [print]'s, else [shapeScheme]'s, 1 (the print as drawn) unless an app sets it.
  double get depth => print.depth ?? shapeScheme.depth ?? 1;

  /// A contour's width: [own], the part's drawing at a 2.5 [stroke], in proportion to the stroke (a heavier pen draws
  /// every line heavier, each as much as the next).
  double borderWidth([double own = 2.5]) => own * stroke / 2.5;

  /// A border's width: [own] scaled by [stroke].
  @Deprecated('Use borderWidth. This was deprecated in comic_ui 4.1.0.')
  double rim([double own = 2.5]) => borderWidth(own);

  /// A rule's width inside a part: [own] at a 2.5 [stroke], in proportion to it, as [borderWidth].
  double rule([double own = 2]) => own * stroke / 2.5;

  /// Which print run this is (`offset`, `reprint`, ...).
  final String id;
  final _Palette _palette;

  /// Current colours.
  final ComicColors colors;

  /// The type, set for [width].
  final ComicTextTheme type;

  /// The width of the page this was set for: the type and the window class follow it. [ComicTheme] sets it from the
  /// window and tells the parts under it when the window class changes, not at every pixel of a resize; a part that
  /// follows the window's every pixel reads `MediaQuery.widthOf`.
  final double width;

  /// Whether secondary text uses the full-strength colour on a tinted panel.
  final bool onDots;

  /// What's in scope at [context]; the same as [ComicTheme.of].
  static ComicThemeData of(BuildContext context) => ComicTheme.of(context);

  /// Comic's own print run, the default, for an app's palette menu: its id (`offset`), its name, and its act, its
  /// captions, its group colour and its page in light and dark mode (what [ComicPaletteSwatch] draws). An app's own palettes go
  /// beside it as [RawNamedPalette]s, their swatches in the same order; [ComicThemeData.fromPalette] turns any of them
  /// into a theme, and [ComicHost.palette] and [ComicApp.palette] take the stored choice.
  ///
  /// ```dart
  /// ComicApp(palette: ComicThemeData.defaultPalette, home: const Text('Shelf'))
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'offset',
    label: 'Offset',
    swatches: [
      Color(0xFFFF3E92),
      Color(0xFFFFD83A),
      Color(0xFF1D63D1),
      Color(0xFFF3E8CF),
    ],
    darkSwatches: [
      Color(0xFFFF4FA0),
      Color(0xFFFFD83A),
      Color(0xFF5B8CFF),
      Color(0xFF06081A),
    ],
  );

  static final Map<String, _Palette> _palettes = {'offset': _offset};
  static final Map<(String, Brightness), ComicThemeData> _cache = {};

  static ComicThemeData _run(String id, Brightness brightness) {
    final palette = _palettes[id];
    if (palette == null) {
      throw ArgumentError.value(
        id,
        'id',
        'not a Comic print run (${_palettes.keys.join(', ')})',
      );
    }
    return _cache[(id, brightness)] ??= ComicThemeData._(
      id,
      palette,
      brightness == Brightness.dark ? palette.night : palette.day,
      0,
      false,
    );
  }

  /// The theme of [palette] at [brightness]: [defaultPalette] gives Comic's own ([ComicThemeData.offset]); an app's
  /// own is printed as [ComicThemeData.from] prints its seeds (its act, then its captions, its group colour and its page,
  /// as many as it names): the day from its swatches, the night from its dark swatches, both on its day page, the night
  /// page in the night group colour's hue. The theme's [id] is the palette's. For a palette whose every colour is the
  /// app's, build its [ComicColors] and hand `copyWith(colors:)` to the host's `light` and `dark` instead.
  ///
  /// ```dart
  /// ComicThemeData.fromPalette(ComicThemeData.defaultPalette, Brightness.dark)
  /// ```
  factory ComicThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) return _run(defaultPalette.id, brightness);
    Color? at(List<Color> swatches, int i) =>
        swatches.length > i ? swatches[i] : null;
    final day = palette.swatches;
    final night = palette.darkSwatches.isEmpty ? day : palette.darkSwatches;
    final ground = at(day, 3) ?? _offset.day.background;
    ComicColors inks(List<Color> seeds, bool dark) => _comicFrom(
      seeds.first,
      at(seeds, 1) ?? _offset.day.caption,
      at(seeds, 2) ?? _groupInkFor(seeds.first),
      ground,
      dark,
    );
    final made = _Palette.colors(inks(day, false), inks(night, true));
    return ComicThemeData._(
      palette.id,
      made,
      brightness == Brightness.dark ? made.night : made.day,
      0,
      false,
    );
  }

  /// The same preset and appearance, its type set for [width].
  ComicThemeData atWidth(double width) =>
      width == this.width ? this : copyWith(width: width);

  /// A page's title style (`type.panel`).
  TextStyle get h1 => type.panel;

  /// Body text: `type.body`.
  TextStyle get body => type.body;

  /// True from 1024 wide up: the 12-column layout.
  bool get desk => width >= comicDeskWidth;

  /// The window class of the page this theme was built for: ui_core's, Material's breakpoints (compact under 600,
  /// medium under 840, expanded under 1200, large under 1600, extra large above). Comic's 12-column desktop starts at
  /// [comicDeskWidth], inside expanded.
  RawWindowSizeClass get window => RawWindowSizeClass.fromWidth(width);

  late final ComicFocusRing _focus = ComicFocusRing(
    color: print.focusColor ?? _comicFocusColor(colors),
    width: 3 * stroke / 2.5,
  );

  /// The keyboard's focus colour and space, legible on page, card and control backgrounds.
  ComicFocusRing get focus => _focus;

  /// Whether this is a light page or a dark one: `colors.brightness`, as `ThemeData.brightness`.
  Brightness get brightness => colors.brightness;

  /// A palette with full-strength secondary text for a tinted panel.
  ComicThemeData get dotted {
    if (onDots) return this;
    final c = colors;
    return copyWith(colors: _withInks(c, c.text, c.text), onDots: true);
  }

  /// Rescopes every text colour for a filled background without discarding style knobs.
  ComicThemeData lettersOn(Color letters) =>
      copyWith(colors: _withInks(colors, letters, letters));

  /// This theme with the named settings replaced, as `ThemeData.copyWith`. Every value is drawn as given: a
  /// [shapeScheme] with round corners rounds Comic's panels, a heavier stroke colours every border heavier, a depth of 0 prints
  /// no plate. A [shapeScheme] without [shapes] makes the outlines from the scheme ([ComicShapes.of]); give [shapes] for
  /// any [OutlinedBorder] of your own.
  ///
  /// ```dart
  /// ComicThemeData.offset().copyWith(shapes: const ComicShapes(small: StadiumBorder()))
  /// ```
  ComicThemeData copyWith({
    ComicColors? colors,
    double? width,
    bool? onDots,
    RawShapeScheme? shapeScheme,
    ComicShapes? shapes,
    ComicDensity? density,
    ComicTypeface? typeface,
    ComicComponentThemes? components,
    ComicMotion? motion,
    ComicTones? tones,
    ComicPen? pen,
    ComicScreen? screen,
    ComicPrint? print,
    ComicFocusForm? focusForm,
    RawGlyphs? glyphs,
    RawTapTargets? tapTargets,
    RawThemeExtensions? extensions,
  }) => ComicThemeData._(
    id,
    _palette,
    (colors ?? this.colors).copyWith(status: tones),
    width ?? this.width,
    onDots ?? this.onDots,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    shapes: shapes ?? (shapeScheme == null ? this.shapes : null),
    density: density ?? this.density,
    typeface: typeface ?? this.typeface,
    motion: motion ?? this.motion,
    components: components ?? this.components,
    pen: pen ?? this.pen,
    screen: screen ?? this.screen,
    print: print ?? this.print,
    focusForm: focusForm ?? this.focusForm,
    // An app's roles over the theme's: the rest stay drawn as they were.
    glyphs: this.glyphs.merge(glyphs),
    tapTargets: tapTargets ?? this.tapTargets,
    extensions: extensions ?? this.extensions,
  );

  /// Between [a] and [b], as `ThemeData.lerp` takes two themes: colours blend, the width eases, the preset and the
  /// dots flip at the middle. `AnimatedComicTheme` animates with it.
  static ComicThemeData lerp(ComicThemeData a, ComicThemeData b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return ComicThemeData._(
      t < .5 ? a.id : b.id,
      t < .5 ? a._palette : b._palette,
      ComicColors.lerp(a.colors, b.colors, t),
      lerpDouble(a.width, b.width, t)!,
      t < .5 ? a.onDots : b.onDots,
      // Between two held schemes, not held again.
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      shapes: ComicShapes.lerp(a.shapes, b.shapes, t),
      density: ComicDensity.lerp(a.density, b.density, t),
      typeface: ComicTypeface.lerp(a.typeface, b.typeface, t),
      components: ComicComponentThemes.lerp(a.components, b.components, t),
      motion: ComicMotion.lerp(a.motion, b.motion, t),
      pen: ComicPen.lerp(a.pen, b.pen, t),
      screen: ComicScreen.lerp(a.screen, b.screen, t),
      print: ComicPrint.lerp(a.print, b.print, t),
      focusForm: t < .5 ? a.focusForm : b.focusForm,
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      tapTargets: switch ((a.tapTargets, b.tapTargets)) {
        (final from?, final to?) => RawTapTargets.lerp(from, to, t),
        (final from, final to) => t < .5 ? from : to,
      },
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicThemeData &&
          other.id == id &&
          other.colors == colors &&
          other.width == width &&
          other.onDots == onDots &&
          other.shapeScheme == shapeScheme &&
          other.shapes == shapes &&
          other.density == density &&
          other.typeface == typeface &&
          other.components == components &&
          other.motion == motion &&
          other.pen == pen &&
          other.screen == screen &&
          other.print == print &&
          other.focusForm == focusForm &&
          other.glyphs == glyphs &&
          other.tapTargets == tapTargets &&
          other.extensions == extensions;

  @override
  int get hashCode => Object.hash(
    id,
    colors,
    width,
    onDots,
    shapeScheme,
    shapes,
    density,
    typeface,
    components,
    motion,
    pen,
    screen,
    print,
    focusForm,
    glyphs,
    tapTargets,
    extensions,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('id', id));
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    properties.add(FlagProperty('onDots', value: onDots, ifTrue: 'on dots'));
    properties.add(DoubleProperty('width', width));
    properties.add(DiagnosticsProperty('shapeScheme', shapeScheme));
    properties.add(DiagnosticsProperty('shapes', shapes));
    properties.add(DiagnosticsProperty('density', density));
    properties.add(DiagnosticsProperty('typeface', typeface));
    properties.add(DiagnosticsProperty('components', components));
    properties.add(DiagnosticsProperty('motion', motion));
    properties.add(
      DiagnosticsProperty('pen', pen, defaultValue: ComicPen.technical),
    );
    properties.add(
      DiagnosticsProperty('screen', screen, defaultValue: const ComicDots()),
    );
    properties.add(
      DiagnosticsProperty('print', print, defaultValue: const ComicPrint()),
    );
    properties.add(
      EnumProperty('focusForm', focusForm, defaultValue: ComicFocusForm.pop),
    );
    properties.add(
      DiagnosticsProperty<RawGlyphs>(
        'glyphs',
        glyphs,
        defaultValue: ComicGlyphs.roles,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawTapTargets>(
        'tapTargets',
        tapTargets,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<RawThemeExtensions>(
        'extensions',
        extensions,
        defaultValue: RawThemeExtensions.empty,
      ),
    );

    properties.add(DiagnosticsProperty<ComicColors>('colors', colors));
  }
}

ComicColors _withInks(ComicColors c, Color ink, Color textSecondary) =>
    ComicColors(
      status: c.status,
      brightness: c.brightness,
      background: c.background,
      card: c.card,
      inset: c.inset,
      outline: c.outline,
      text: ink,
      textSecondary: textSecondary,
      divider: c.divider,
      caption: c.caption,
      onCaption: c.onCaption,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryText: c.textSecondary == textSecondary ? c.primaryText : ink,
      primaryLargeText: c.primaryLargeText,
      currentUserBackground: c.currentUserBackground,
      shade: c.shade,
      onShade: c.onShade,
      shadeText: c.textSecondary == textSecondary ? c.shadeText : ink,
      shadeTint: c.shadeTint,
      drama: c.drama,
      paper: c.paper,
      onPaper: c.onPaper,
      onPaperSecondary: c.onPaperSecondary,
      control: c.control,
      hint: c.hint,
      track: c.track,
      inactive: c.inactive,
      series: c.series,
      dotTint: c.dotTint,
      lampDot: c.lampDot,
      cover: c.cover,
      coverRay: c.coverRay,
      coverDot: c.coverDot,
      coverDotSecondary: c.coverDotSecondary,
      head: c.head,
      headRing: c.headRing,
      currentUserHead: c.currentUserHead,
      currentUserHeadRing: c.currentUserHeadRing,
      monogramSecondary: c.monogramSecondary,
      monogramTertiary: c.monogramTertiary,
      art1: c.art1,
      art2: c.art2,
      art3: c.art3,
      art4: c.art4,
      artDot: c.artDot,
      art4Dot: c.art4Dot,
      nightLine: c.nightLine,
      sky: c.sky,
      window: c.window,
      check: c.check,
      ray: c.ray,
      scene: c.scene,
    );

/// Puts Comic in scope for everything under it, its type set for the window's width, as Material's `Theme` does. It is the
/// whole install: put one in any app's `builder:`, under a `MaterialApp`, a `CupertinoApp` or a `WidgetsApp`, and every
/// look installs the same way (`<Look>Theme(data: <Look>ThemeData.fromPalette(...))`). Under it, Flutter's own text field and
/// scroll bar wear Comic's caret, selection and bar, with no colour. `ComicHost` puts one at the root; another restyles a
/// part of the tree. An `InheritedTheme`, so what a route or an overlay captures keeps the Comic it was raised in.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => ComicTheme(
///     data: ComicThemeData.offset(MediaQuery.platformBrightnessOf(context)),
///     child: child!,
///   ),
///   home: const IssuePage(),
/// )
/// ```
///
/// A nested one restyles a part of the tree:
///
/// ```dart
/// ComicTheme(
///   data: ComicThemeData.offset(Brightness.dark),
///   child: const ComicPanel(child: Text('Meanwhile...')),
/// )
/// ```
class ComicTheme extends InheritedTheme {
  /// Scopes [data] over [child].
  ComicTheme({super.key, required this.data, required Widget child})
    : super(
        child: _ComicInstall(data: data, child: child),
      );
  const ComicTheme._scope({required this.data, required super.child});

  /// The theme for what is under it.
  final ComicThemeData data;

  /// The theme in scope at [context]: the nearest [ComicTheme], `ComicDotsScope` or `ComicLetteringScope`, else
  /// Comic's default ([ComicThemeData.offset] in light mode), as `Theme.of` gives Material's. `context.comicTheme` is the
  /// same; [maybeOf] tells whether one is there.
  static ComicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      _fallback.atWidth(MediaQuery.maybeWidthOf(context) ?? 0);

  static final ComicThemeData _fallback = ComicThemeData.offset();

  /// The theme in scope at [context], or null when no [ComicTheme] is above it.
  static ComicThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicTheme>()?.data;

  /// What an overlay entry or a route carries over: the whole install but Material's words. Those come in a
  /// `Localizations`, whose box would stand between the overlay and an entry placed by a `Positioned` (a reorderable
  /// row's lifted copy) and break it; Comic's own routes add the localizations where they open ([comicMaterialWords]).
  @override
  Widget wrap(BuildContext context, Widget child) => ComicTheme._scope(
    data: data,
    child: _ComicInstall(data: data, words: false, child: child),
  );
  @override
  bool updateShouldNotify(ComicTheme oldWidget) {
    final old = oldWidget.data;
    if (identical(data, old)) return false;
    // A resize inside one window class tells no part: the type and the layout follow the class, and a part that follows
    // every pixel reads MediaQuery, as under Material's Theme.
    return data.window != old.window ||
        data.desk != old.desk ||
        data.atWidth(old.width) != old;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ComicThemeData>('data', data));
  }
}

/// Applies an error outline to field controls below [child] while [error] is true.
Widget comicFieldTrouble({required bool error, required Widget child}) =>
    _FieldTrouble(error: error, child: child);

/// Whether an enclosing form field is showing an error.
bool comicFieldInError(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_FieldTrouble>()?.error ?? false;

class _FieldTrouble extends InheritedWidget {
  const _FieldTrouble({required this.error, required super.child});

  final bool error;

  @override
  bool updateShouldNotify(_FieldTrouble oldWidget) => error != oldWidget.error;
}

/// Supplies missing Material and Cupertino localizations to an overlay route.
@Deprecated(
  'ComicApp and ComicTheme install the localizations Comic\'s parts need; an app\'s own Material and Cupertino widgets '
  'take flutter_localizations\' delegates. This was deprecated in comic_ui 4.1.0 and goes in 5.0.',
)
List<LocalizationsDelegate<dynamic>> comicMaterialWords(BuildContext context) {
  if (Localizations.maybeLocaleOf(context) == null) return const [];
  return [
    if (Localizations.of<MaterialLocalizations>(
          context,
          MaterialLocalizations,
        ) ==
        null)
      comicMaterialWordsDelegate,
    if (Localizations.of<CupertinoLocalizations>(
          context,
          CupertinoLocalizations,
        ) ==
        null)
      comicCupertinoWordsDelegate,
  ];
}

class _ComicInstall extends StatelessWidget {
  const _ComicInstall({
    required this.data,
    required this.child,
    this.words = true,
  });
  final ComicThemeData data;
  final Widget child;
  final bool words;
  @override
  Widget build(BuildContext context) {
    Widget under = child;
    final List<LocalizationsDelegate<dynamic>> material = words
        ? comicMaterialWords(context)
        : const [];
    if (material.isNotEmpty) {
      // Localizations sets a direction from its words; the app's own direction, in force here, stands under it.
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: material,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    // The theme's tap floors; with none given, Comic's (40 for a finger and a pointer alike) unless the app declares its
    // own above.
    if (data.tapTargets case final targets?) {
      under = RawTapTargetScope(targets: targets, child: under);
    } else if (RawTapTargets.maybeOf(context) == null) {
      under = RawTapTargetScope(targets: comicTapTargets, child: under);
    }
    // Comic's faces with their cap heights, over any an app scopes above: each label centres by its own capitals.
    under = RawTypefaceScope.merge(
      typefaces: data.typeface.typefaces,
      child: under,
    );
    // The theme set for the window's width, resolved here once: the parts under it read only the theme.
    final scoped = _sizedFor(data, MediaQuery.widthOf(context));
    return ComicTheme._scope(
      data: scoped,
      child: Theme(
        data: _comicMaterialUnder(data.colors, data.typeface),
        child: ScrollConfiguration(
          behavior: ComicScrollBehavior(data.colors.outline),
          child: IconTheme.merge(
            data: IconThemeData(color: scoped.colors.text),
            child: DefaultTextStyle.merge(
              style: scoped.type.body,
              child: under,
            ),
          ),
        ),
      ),
    );
  }
}

final Expando<ComicThemeData> _sized = Expando<ComicThemeData>();

// [data] set for [width], kept while the width holds: a rebuild at the same width makes no new theme.
ComicThemeData _sizedFor(ComicThemeData data, double width) {
  final kept = _sized[data];
  if (kept != null && kept.width == width) return kept;
  return _sized[data] = data.atWidth(width);
}

final Expando<(ComicTypeface, ThemeData)> _bridges =
    Expando<(ComicTypeface, ThemeData)>();

/// What Flutter's own widgets under Comic read (the text field's caret, selection and density), in Comic's colours and
/// its text typeface, with no colour, splash or highlight. Not part of the package's barrel: an app never sees a Material type
/// in Comic's API.
ThemeData _comicMaterialUnder(ComicColors c, ComicTypeface face) {
  final kept = _bridges[c];
  // ThemeData fixes its platform when made: one made for another platform (a test's platform variant) is made again.
  if (kept != null &&
      kept.$1 == face &&
      kept.$2.platform == defaultTargetPlatform) {
    return kept.$2;
  }
  final made = _comicMaterialOf(c, face);
  _bridges[c] = (face, made);
  return made;
}

ThemeData _comicMaterialOf(ComicColors c, ComicTypeface face) => ThemeData(
  useMaterial3: true,
  brightness: c.brightness,
  visualDensity: VisualDensity.standard,
  fontFamily: face.text.family,
  package: face.text.package,
  scaffoldBackgroundColor: c.background,
  canvasColor: c.background,
  colorScheme: ColorScheme(
    brightness: c.brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    secondary: c.shade,
    onSecondary: c.onShade,
    error: c.drama,
    onError: c.onPrimary,
    surface: c.card,
    onSurface: c.text,
  ),
  // Every platform's page change is Comic's panel wipe, so a page an app pushes under Comic never flies in.
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: comicPageTransitions,
  ),
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  hoverColor: Colors.transparent,
  focusColor: Colors.transparent,
  splashColor: Colors.transparent,
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: c.onPaper,
    selectionColor: c.shade.withValues(alpha: .35),
  ),
);

/// Comic's page change for every platform, a map of the widgets layer's `PageTransitionsBuilder`s: one map fits both
/// Materials' `PageTransitionsTheme`. Comic's own Material theme carries it, for apps on material_ui. An app on Flutter's
/// own `MaterialApp` puts it in its own `ThemeData`, as the example does: Flutter's `MaterialPageRoute` reads Flutter's
/// theme, which Comic doesn't reach, and would fly in. See [ComicPageTransitionsBuilder]. On iOS the wipe stands in
/// ui_core's `SwipeBackPageTransitionsBuilder`, so the swipe from the screen's leading edge still takes a page
/// back, the wipe following the finger.
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     pageTransitionsTheme: const PageTransitionsTheme(
///       builders: comicPageTransitions,
///     ),
///   ),
///   home: const Text('The first page'),
/// )
/// ```
const Map<TargetPlatform, PageTransitionsBuilder> comicPageTransitions = {
  TargetPlatform.android: ComicPageTransitionsBuilder(),
  TargetPlatform.fuchsia: ComicPageTransitionsBuilder(),
  // iOS's swipe back from the screen's edge, round Comic's wipe.
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    ComicPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: ComicPageTransitionsBuilder(),
  TargetPlatform.macOS: ComicPageTransitionsBuilder(),
  TargetPlatform.windows: ComicPageTransitionsBuilder(),
};

/// Comic's page change: a panel wipe, as a motion comic turns to its next panel. The page pushed is drawn whole, at full
/// colour in every frame, and revealed from the reading start behind a hard rule across [transitionDuration]; popped,
/// it is wiped back the other way, quicker, in [reverseTransitionDuration]. Nothing travels in from a side, fades or
/// zooms (laws 1 and 3); under Reduce Motion the change is a cut. [ComicTheme] gives it to the routes it reaches (Comic's
/// own pages among them); an app's `MaterialApp` gives [comicPageTransitions] to its own theme, so a
/// `MaterialPageRoute` it pushes wipes too. [comicPageTransitions] wraps it on iOS in ui_core's
/// `SwipeBackPageTransitionsBuilder`, which keeps the swipe from the leading edge, the wipe following the finger;
/// a map of your own does the same.
class ComicPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates Comic's page change.
  const ComicPageTransitionsBuilder();

  /// [ComicMotion.move]'s 160 ms: the page's turn, as a plate moving within it.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 160);

  /// [ComicMotion.leave]'s 110 ms: going is quicker than coming.
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 110);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => rawReduceMotionOf(context)
      ? child
      : _PanelWipe(animation: animation, child: child);
}

/// Comic's panel wipe for a pane whose content changes in place: the item open beside a list, a detail that follows a
/// choice. When [child] becomes another widget (another key or type, as `AnimatedSwitcher` tells them apart), the new
/// one is revealed over the old from the reading start behind a hard rule, as [ComicPageTransitionsBuilder] turns a
/// page, in 160 ms; the old one stands whole under it until it is covered, taking no pointer and not heard. Under Reduce
/// Motion the change is a cut. A child that stays the same widget updates in place, with no wipe.
///
/// Key the child by what it shows, so a change to the item's fields keeps the pane and choosing another item wipes it
/// in:
///
/// ```dart
/// ComicPanelSwitcher(
///   child: ComicPanel(
///     key: ValueKey(issue.id),
///     caption: Text(issue.title),
///     child: Text(issue.blurb),
///   ),
/// )
/// ```
class ComicPanelSwitcher extends StatefulWidget {
  /// Wipes [child] in over the one before it whenever it becomes another widget.
  const ComicPanelSwitcher({super.key, required this.child});

  /// What the pane shows.
  final Widget child;

  @override
  State<ComicPanelSwitcher> createState() => _ComicPanelSwitcherState();
}

class _ComicPanelSwitcherState extends State<ComicPanelSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wipe = AnimationController(
    vsync: this,
    duration: const ComicPageTransitionsBuilder().transitionDuration,
    value: 1,
  )..addStatusListener(_settled);

  // Each child stands under a key of its own turn, so the one leaving keeps its state while it is covered.
  int _turn = 0;
  Widget? _leaving;

  void _settled(AnimationStatus status) {
    if (status == AnimationStatus.completed && _leaving != null) {
      setState(() => _leaving = null);
    }
  }

  @override
  void didUpdateWidget(ComicPanelSwitcher old) {
    super.didUpdateWidget(old);
    if (Widget.canUpdate(old.child, widget.child)) return;
    if (rawReduceMotionOf(context)) {
      _leaving = null;
      _turn++;
      _wipe.value = 1;
      return;
    }
    _leaving = old.child;
    _turn++;
    _wipe.forward(from: 0);
  }

  @override
  void dispose() {
    _wipe.dispose();
    super.dispose();
  }

  Widget _pane(
    int turn,
    Widget child,
    Animation<double> animation,
    bool leaving,
  ) => KeyedSubtree(
    key: ValueKey<int>(turn),
    child: IgnorePointer(
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: _PanelWipe(animation: animation, child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final leaving = _leaving;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        if (leaving != null)
          _pane(_turn - 1, leaving, kAlwaysCompleteAnimation, true),
        _pane(_turn, widget.child, _wipe, false),
      ],
    );
  }
}

// The page revealed from the reading start up to [animation]'s share of its width, a hard ink rule on the edge; whole,
// with no clip, once it stands.
class _PanelWipe extends StatefulWidget {
  const _PanelWipe({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_PanelWipe> createState() => _PanelWipeState();
}

class _PanelWipeState extends State<_PanelWipe> {
  late CurvedAnimation _curve = _curved();

  CurvedAnimation _curved() => CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void didUpdateWidget(_PanelWipe old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _curve.dispose();
      _curve = _curved();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final ink =
        ComicTheme.maybeOf(context)?.colors.onPaper ?? const Color(0xFF000000);
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final share = _curve.value.clamp(0.0, 1.0);
        if (share >= 1) return child!;
        return CustomPaint(
          foregroundPainter: _WipeRule(share: share, rtl: rtl, ink: ink),
          child: ClipRect(
            clipper: _WipeClip(share: share, rtl: rtl),
            child: child,
          ),
        );
      },
    );
  }
}

class _WipeClip extends CustomClipper<Rect> {
  const _WipeClip({required this.share, required this.rtl});

  final double share;
  final bool rtl;

  @override
  Rect getClip(Size size) {
    final w = size.width * share;
    return rtl
        ? Rect.fromLTWH(size.width - w, 0, w, size.height)
        : Rect.fromLTWH(0, 0, w, size.height);
  }

  @override
  bool shouldReclip(_WipeClip old) => old.share != share || old.rtl != rtl;
}

class _WipeRule extends CustomPainter {
  const _WipeRule({required this.share, required this.rtl, required this.ink});

  final double share;
  final bool rtl;
  final Color ink;

  // A rim's weight: the panel's own border.
  static const double _width = 3;

  @override
  void paint(Canvas canvas, Size size) {
    if (share <= 0) return;
    final edge = rtl ? size.width * (1 - share) : size.width * share;
    final x = rtl ? edge : edge - _width;
    canvas.drawRect(
      Rect.fromLTWH(x.clamp(0.0, size.width - _width), 0, _width, size.height),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_WipeRule old) =>
      old.share != share || old.rtl != rtl || old.ink != ink;
}

/// Animates to a new [data] over [duration] (200 ms, Material's `AnimatedTheme` default), as `AnimatedTheme` does:
/// colours blend through [ComicThemeData.lerp].
///
/// ```dart
/// AnimatedComicTheme(
///   data: ComicThemeData.offset(dark ? Brightness.dark : Brightness.light),
///   child: page,
/// )
/// ```
class AnimatedComicTheme extends ImplicitlyAnimatedWidget {
  /// Animates [child]'s theme to [data].
  const AnimatedComicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to arrive at.
  final ComicThemeData data;

  /// What it styles.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedComicTheme> createState() =>
      _AnimatedComicThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ComicThemeData>('data', data));
  }
}

class _AnimatedComicThemeState
    extends AnimatedWidgetBaseState<AnimatedComicTheme> {
  ComicThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => ComicThemeDataTween(begin: value as ComicThemeData),
    ) as ComicThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      ComicTheme(data: _data!.evaluate(animation), child: widget.child);
}

/// How a scroll looks under Comic: a thin bar in the contour's colour on a desktop, the stretch on Android, and nothing of
/// Material's. `ComicTheme` installs it.
class ComicScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const ComicScrollBehavior(this.thumb);

  /// The bar's colour.
  final Color thumb;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: thumb,
      thickness: 6,
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  bool shouldNotify(ComicScrollBehavior oldDelegate) =>
      oldDelegate.thumb != thumb;
}

/// A tween between two Comic themes, through [ComicThemeData.lerp].
class ComicThemeDataTween extends Tween<ComicThemeData> {
  /// From [begin] to [end].
  ComicThemeDataTween({super.begin, super.end});

  @override
  ComicThemeData lerp(double t) => ComicThemeData.lerp(begin!, end!, t);
}

/// Uses the primary text colour for secondary text on a tinted surface.
///
/// ```dart
/// ComicDotsScope(child: Text('On the tinted panel'))
/// ```
class ComicDotsScope extends StatelessWidget {
  /// Creates a [ComicDotsScope].
  const ComicDotsScope({super.key, required this.child});

  /// Content displayed on the tinted surface.
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ComicTheme._scope(data: ComicTheme.of(context).dotted, child: child);
}

/// Re-scopes everything under it for words on a filled background: every colour answers with [letters].
///
/// ```dart
/// ComicLetteringScope(Color(0xFFFFFFFF), child: Text('On the lamp'))
/// ```
class ComicLetteringScope extends StatelessWidget {
  /// Creates a [ComicLetteringScope].
  const ComicLetteringScope(this.letters, {super.key, required this.child});

  /// The colour every colour answers with.
  final Color letters;

  /// What stands on the filled background.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context).lettersOn(letters);
    return ComicTheme._scope(
      data: t,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: letters),
        child: IconTheme.merge(
          data: IconThemeData(color: letters),
          child: ComicLettered(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('letters', letters));
  }
}

/// The theme in scope as `context.comicTheme`.
extension ComicThemeContext on BuildContext {
  /// The Comic theme in scope: `ComicTheme.of(this)`.
  ComicThemeData get comicTheme => ComicTheme.of(this);
}

/// Default semantic colours for light paper.
// The inks live here, with every colour of the theme; ComicTones.light and .dark name them.
// ignore: use_named_constants
const comicLightTones = ComicTones(
  info: Color(0xff164e8a),
  success: Color(0xff24602f),
  warning: Color(0xff754400),
  danger: Color(0xffa02028),
);

/// Default semantic colours for dark paper.
// ignore: use_named_constants
const comicDarkTones = ComicTones(
  info: Color(0xff9ccaff),
  success: Color(0xff9fdfa6),
  warning: Color(0xffffd181),
  danger: Color(0xffffa7ab),
);

// Comic's own disabled words on a muted fill, by the fill under them: the inks 1.0 printed there, by day and by night.
const Map<int, Color> _ownDayWords = {
  0xFFFFD83A: Color(0xFF737071),
  0xFFFF3E92: Color(0xFF6A6769),
  0xFFA02028: Color(0xFF656263),
  0xFF15121C: Color(0xFF615E60),
};
const Map<int, Color> _ownNightWords = {
  0xFFFF4FA0: Color(0xFF93939F),
  0xFFFF4E9F: Color(0xFF93939F),
  0xFFFFD83A: Color(0xFFA0A1AC),
  0xFFFFA7AB: Color(0xFF9C9DA8),
};

/// The same as [comicDisabledTextColors].
@Deprecated(
  'Use comicDisabledTextColors. This was deprecated in comic_ui 4.1.0.',
)
Map<int, Color>? comicOwnWords(ComicColors colors) =>
    comicDisabledTextColors(colors);

/// The colours [colors] keeps for its disabled words by the fill under them, keyed by the fill's ARGB: Comic's own
/// palette's, else none. Hidden from the barrel.
Map<int, Color>? comicDisabledTextColors(ComicColors colors) =>
    colors == _offset.day
    ? _ownDayWords
    : colors == _offset.night
    ? _ownNightWords
    : null;

// Comic's own night ring: the grey 1.0 drew on the night issue, whose paper controls stand lit on its dark page.
const Color _offsetNightFocus = Color(0xFF878989);

// The keyboard's ring: the mix of the page's two inks (its words' and the paper's) that reads best on the ground it
// reads worst on (page, panel and control). By day that is the words' ink; a dark page with lit paper controls gets
// the grey between them. Comic's own night keeps 1.0's grey.
Color _comicFocusColor(ComicColors colors) {
  if (colors == _offset.night) return _offsetNightFocus;
  final grounds = [colors.background, colors.card, colors.control];
  double worst(Color c) =>
      grounds.map((g) => RawPalette.contrastRatio(c, g)).reduce(math.min);
  var best = colors.text;
  for (var i = 1; i <= 64; i++) {
    final mix = Color.lerp(colors.text, colors.onPaper, i / 64)!;
    if (worst(mix) > worst(best)) best = mix;
  }
  return best;
}

// The other print runs' group inks by day (reprint's teal, newsstand's green, pulp's bottle green, sunday's lilac,
// cosmic's cyan): the choice for an act too near the process blue.
const List<Color> _otherGroupInks = [
  Color(0xFF007C8A),
  Color(0xFF0B7F43),
  Color(0xFF2B5A4C),
  Color(0xFF5F47C4),
  Color(0xFF00A3C4),
];

/// The group's colour for an act of [act]'s colour when an app names none: the process blue, as the look's own run
/// prints it, unless the act is a colour within 40 degrees of that blue's hue (a navy); then whichever of the other
/// runs' group colours stands farthest from the act in hue.
Color _groupInkFor(Color act) {
  final blue = _offset.day.shade, own = RawHct.fromColor(act);
  double apart(Color ink) {
    final d = (RawHct.fromColor(ink).hue - own.hue).abs() % 360;
    return math.min(d, 360 - d);
  }

  if (own.chroma < 16 || apart(blue) >= 40) return blue;
  return _otherGroupInks.reduce((a, b) => apart(a) >= apart(b) ? a : b);
}

double _comicDistance(Color a, Color b) {
  List<double> lab(Color c) {
    double linear(double v) =>
        v <= .04045 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    final r = linear(c.r), g = linear(c.g), b = linear(c.b);
    double f(double t) =>
        t > .008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final x = f((r * .4124 + g * .3576 + b * .1805) / .95047);
    final y = f(r * .2126 + g * .7152 + b * .0722);
    final z = f((r * .0193 + g * .1192 + b * .9505) / 1.08883);
    return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
  }

  final x = lab(a), y = lab(b);
  return math.sqrt(
    List.generate(
      3,
      (i) => math.pow(x[i] - y[i], 2).toDouble(),
    ).reduce((a, b) => a + b),
  );
}

/// The look's own shorthand for a dark page, inside the library: `brightness == Brightness.dark`. Hidden from the
/// barrel; a caller reads `brightness`.
extension ComicDarkPage on ComicColors {
  /// Whether these are the night colours.
  bool get dark => brightness == Brightness.dark;
}

/// The same shorthand on the theme, inside the library.
extension ComicDarkTheme on ComicThemeData {
  /// Whether this is the night palette.
  bool get dark => colors.brightness == Brightness.dark;
}

ComicColors _comicFrom(
  Color act,
  Color caption,
  Color shade,
  Color ground,
  bool dark, [
  ComicTones? given,
]) {
  final base = dark ? _offset.night : _offset.day;
  const black = Color(0xff111111), white = Color(0xffffffff);
  Color blend(Color a, Color b, double amount) => Color.lerp(a, b, amount)!;
  final anchor = dark ? black : white, ink = dark ? white : black;
  // Keep the grounds in one luminance family, even when given hostile input.
  final Color paperGround, card, well;
  if (dark) {
    // The night issue's gutters, panels and wells (the look's own run prints them ink-blue) in the group ink's hue, at
    // their tones and colour: a teal group gives a deep-sea night, a violet one an aubergine one, a grey one charcoal.
    Color night(double tone, double chroma) =>
        RawNeutralTones.of(shade, darkChroma: chroma).tone(tone);
    paperGround = night(4, 15);
    card = night(13, 26);
    well = night(19, 30);
  } else {
    // A dark neutral by day keeps its hue on light stock: the page stays in the light band, never a grey one.
    final neutral = RawNeutralTones.of(ground);
    paperGround = neutral.ownTone < 60 ? neutral.tone(92) : ground;
    card = blend(paperGround, anchor, .55);
    well = blend(paperGround, anchor, .2);
  }
  final paper = blend(ground, white, .94), onPaper = black;
  final quiet = blend(ink, card, .3);
  // The inks Comic derives (drama, the inactive lamp) stand apart from the app's own: the nearest of the candidates to
  // the one wanted that no colour already printed sits beside.
  final choices = <Color>[];
  Color choose(Color wanted) {
    bool valid(Color color) =>
        choices.every((other) => _comicDistance(color, other) >= 20);
    Color chosen = wanted;
    if (!valid(chosen)) {
      final candidates =
          [
            for (final l in [.35, .5, .65, .8])
              for (var h = 0; h < 360; h += 15)
                HSLColor.fromAHSL(1, h.toDouble(), .65, l).toColor(),
            base.primary,
            base.shade,
            base.caption,
            base.drama,
            base.inactive,
          ].where(valid).toList()..sort(
            (a, b) =>
                _comicDistance(a, wanted).compareTo(_comicDistance(b, wanted)),
          );
      if (candidates.isNotEmpty) chosen = candidates.first;
    }
    choices.add(chosen);
    return chosen;
  }

  // The app's own colours are printed as given; the inks Comic derives (drama, the inactive lamp) stand apart from them.
  final actFill = act, shadeFill = shade, captionFill = caption;
  choices.addAll([actFill, shadeFill, captionFill]);
  final drama = choose(base.drama);
  final inactive = choose(base.inactive);
  // Words on a fill: black or white, whichever stands farther from it.
  Color on(Color fill) =>
      RawPalette.contrastRatio(black, fill) >=
          RawPalette.contrastRatio(white, fill)
      ? black
      : white;
  final onPrimary = on(actFill);
  final onShade = on(shadeFill);
  final onCaption = on(captionFill);
  final you = blend(actFill, card, .88), tint = blend(shadeFill, card, .9);
  // A screen's tint: a quarter of its colour on its ground.
  Color dots(Color color, Color ground) => blend(color, ground, .75);

  final dotTint = dots(shadeFill, tint);
  final settledTones = given ?? base.tones;
  final onPaperSecondary = blend(onPaper, paper, .3);
  return base.copyWith(
    status: settledTones,
    background: paperGround,
    card: card,
    inset: well,
    text: ink,
    textSecondary: quiet,
    outline: ink,
    divider: blend(ink, card, .65),
    primary: actFill,
    onPrimary: onPrimary,
    primaryText: actFill,
    primaryLargeText: actFill,
    caption: captionFill,
    onCaption: onCaption,
    shade: shadeFill,
    onShade: onShade,
    shadeText: shadeFill,
    shadeTint: tint,
    currentUserBackground: you,
    drama: drama,
    paper: paper,
    onPaper: onPaper,
    onPaperSecondary: onPaperSecondary,
    control: paper,
    hint: quiet,
    track: well,
    inactive: inactive,
    dotTint: dotTint,
    lampDot: drama,
    cover: shadeFill,
    coverRay: blend(shadeFill, onShade, .2),
    coverDot: blend(shadeFill, onShade, .15),
    coverDotSecondary: blend(shadeFill, onShade, .3),
    head: captionFill,
    headRing: ink,
    currentUserHead: actFill,
    currentUserHeadRing: ink,
    monogramSecondary: captionFill,
    monogramTertiary: captionFill,
    art1: captionFill,
    art2: tint,
    art3: you,
    art4: shadeFill,
    artDot: dotTint,
    art4Dot: blend(shadeFill, onShade, .2),
    nightLine: ink,
    series: base.series,
  );
}

// The day screen's dot: newsprint with a little over a quarter of the words' ink in it (Comic's own dot).
const double _dayScreenMix = 0.2699500322341919;

// The night screen's dot: the panels' navy lifted a thirtieth of the way toward the lettering (Comic's own dot).
const double _nightScreenMix = 0.029076337814331055;

Color _dayScreen(Color ground, Color lettering) =>
    Color.lerp(ground, lettering, _dayScreenMix)!;

Color _nightScreen(Color panel, Color lettering) =>
    Color.lerp(panel, lettering, _nightScreenMix)!;
