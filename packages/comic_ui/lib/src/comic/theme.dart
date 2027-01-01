// Comic's tokens: the comic page in five print runs. `ComicTheme.of(context)` is the only way in.
// Every colour with a hue lives here. Each means one thing: `caption` is the narrator's lamp, `act` is you and the thing to
// press, `shade` is the group and the halftone, `drama` is sound effects and the burst's back plate, `line` is the contour.
import 'dart:ui' show lerpDouble;
import 'dart:math' as math;

import 'tones.dart';
import 'component_themes.dart';
import 'device.dart';
import 'shapes.dart';
import 'knobs.dart';
import 'ink.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glyphs.dart' show ComicGlyphs;
import 'press.dart' show comicTapTargets;
import 'parts/lettered.dart';

/// The window width from which a page has Comic's layout for a desktop.
const double comicDeskWidth = 1024;

/// Comic's own shapes: square corners, lines 2.5 wide and a print of depth 1.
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

/// Comic's motion: how long things move, and their curves.
///
/// Read it with [of], which gives [none] with Reduce Motion on.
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
    @Deprecated(
      'What closes goes back on the curve it came with. This has no effect. '
      'This was deprecated in comic_ui 5.14.0 and goes in 6.0.',
    )
    this.exit = Curves.easeInCubic,
    this.standard = Curves.easeInOutCubic,
  });

  /// For a button that is pressed.
  final Duration press;

  /// For a control that changes, such as a switch.
  final Duration state;

  /// For something that moves within the page, such as the mark of the selected
  /// tab.
  final Duration move;

  /// For a menu or a dialog that opens.
  final Duration raise;

  /// For a sheet that comes from the bottom.
  final Duration travel;

  /// For something that closes.
  final Duration leave;

  /// One turn of a spinner.
  final Duration spinner;

  /// One run of a progress bar without a value.
  final Duration progress;

  /// One change of brightness of a skeleton.
  final Duration pulse;

  /// The curve of something that opens.
  final Curve enter;

  /// The curve of something that closes. No component uses it: what closes goes
  /// back on the curve it came with.
  @Deprecated(
    'What closes goes back on the curve it came with. This has no effect. '
    'This was deprecated in comic_ui 5.14.0 and goes in 6.0.',
  )
  final Curve exit;

  /// The curve of everything else.
  final Curve standard;

  /// No motion: everything changes at once.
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

  /// The motion at [context]: the theme's, or [none] with Reduce Motion on.
  static ComicMotion of(BuildContext context) => rawReduceMotionOf(context)
      ? none
      : ComicTheme.maybeOf(context)?.motion ?? const ComicMotion();

  /// A copy with the given values replaced.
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
    @Deprecated(
      'What closes goes back on the curve it came with. This has no effect. '
      'This was deprecated in comic_ui 5.14.0 and goes in 6.0.',
    )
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

  /// Between [a] and [b] at [t].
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

  /// [d], or zero with Reduce Motion on.
  static Duration durationOf(BuildContext context, Duration d) =>
      rawReduceMotionOf(context) ? Duration.zero : d;
}

/// How a component shows that it has the keyboard focus. It rises off a print
/// of its outline, or gets a ring, as [ComicThemeData.focusForm] says.
@immutable
class ComicFocusRing {
  /// Creates a [ComicFocusRing].
  const ComicFocusRing({required this.color, this.width = 3, this.gap = 3});

  /// The colour of the ring, and of the print where the component's own colour
  /// wouldn't show.
  final Color color;

  /// How far the print shows below the component and at its end, in logical
  /// pixels.
  final double width;

  /// The space between the print and what is beside the component, in logical
  /// pixels.
  final double gap;

  /// A copy with the given values replaced.
  ComicFocusRing copyWith({Color? color, double? width, double? gap}) =>
      ComicFocusRing(
        color: color ?? this.color,
        width: width ?? this.width,
        gap: gap ?? this.gap,
      );

  /// Between [a] and [b] at [t].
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

/// Comic's colours by their use.
///
/// For a component of your own: [card] and [text] for a panel, [divider]
/// between rows, [outline] or [darkModeLine] for lines, and [primary] with
/// [onPrimary] for the main button.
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
    required this.currentUserBackground,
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
    Color? darkModeLine,
    @Deprecated('Use darkModeLine. This was deprecated after comic_ui 5.5.0.')
    Color? nightLine,
    required this.sky,
    required this.window,
    required this.check,
    required this.ray,
    this._scene,
  }) : assert(
         darkModeLine != null || nightLine != null,
         'Give the line that reads on a dark background: darkModeLine.',
       ),
       darkModeLine = darkModeLine ?? nightLine ?? outline;

  /// The colour of the dots over the page behind a dialog.
  Color get scrim =>
      (dark ? _nightScreen(card, text) : _dayScreen(background, text))
          .withValues(alpha: 0x40 / 0xFF);

  /// The colours for information, success, a warning and danger.
  ComicTones get tones => status ?? (dark ? ComicTones.dark : ComicTones.light);

  /// Your own colours for [tones]; Comic's when null.
  final ComicTones? status;

  /// Light or dark.
  final Brightness brightness;

  /// The background of the page.
  final Color background;

  /// The background of panels, cards, dialogs and menus.
  final Color card;

  /// The background of a quieter area inside a panel.
  final Color inset;

  /// The outline of panels and controls. In dark mode it is black, so use
  /// [darkModeLine] for a line without a light background.
  final Color outline;

  /// The colour of text and icons.
  final Color text;

  /// The colour of quieter text.
  final Color textSecondary;

  /// The line between rows.
  final Color divider;

  /// The yellow of captions, of today and of the first in a list.
  final Color caption;

  /// Text on [caption].
  final Color onCaption;

  /// The accent colour: the main button, and what is selected.
  final Color primary;

  /// Text on [primary].
  final Color onPrimary;

  /// The accent colour for text, such as a link.
  final Color primaryText;

  /// The background of what belongs to the current user, such as a message they
  /// sent.
  final Color currentUserBackground;

  /// The accent colour for large text.
  final Color primaryLargeText;

  /// The second colour: bars, covers and dots.
  final Color shade;

  /// Text on [shade].
  final Color onShade;

  /// [shade] for text.
  final Color shadeText;

  /// The background of a dotted panel.
  final Color shadeTint;

  /// The red of bursts and sound effects. For an error, use [tones].
  final Color drama;

  /// The background of balloons and stamps, light in both modes.
  final Color paper;

  /// Text on [paper].
  final Color onPaper;

  /// Quieter text on [paper].
  final Color onPaperSecondary;

  /// The background of controls.
  final Color control;

  /// The hint in an empty field.
  final Color hint;

  /// The empty part of a progress bar.
  final Color track;

  /// The background of something not reached yet, such as a later step.
  final Color inactive;

  /// The colours of a chart's series, in order.
  final List<Color> series;

  /// The dots of a dotted panel.
  final Color dotTint;

  /// The dots on [caption].
  final Color lampDot;

  /// The background of a cover.
  final Color cover;

  /// The rays of a cover.
  final Color coverRay;

  /// The first dots of a cover.
  final Color coverDot;

  /// The second dots of a cover.
  final Color coverDotSecondary;

  /// The background and the ring of a small avatar, those of the current
  /// user's, and the two other backgrounds for initials.
  final Color head,
      headRing,
      currentUserHead,
      currentUserHeadRing,
      monogramSecondary,
      monogramTertiary;

  /// The first background for a drawing.
  final Color art1;

  /// The second background for a drawing.
  final Color art2;

  /// The third background for a drawing.
  final Color art3;

  /// The fourth background for a drawing.
  final Color art4;

  /// The dots on the first three backgrounds for a drawing.
  final Color artDot;

  /// The dots on [art4].
  final Color art4Dot;

  /// A line that shows on any background: [outline] in light mode and a light
  /// colour in dark mode.
  final Color darkModeLine;

  /// The old name of [darkModeLine].
  @Deprecated('Use darkModeLine. This was deprecated after comic_ui 5.5.0.')
  Color get nightLine => darkModeLine;

  /// The sky in a drawing.
  final Color sky;

  /// A window in a drawing.
  final Color window;

  /// The check mark in a drawing.
  final Color check;

  /// The rays in a drawing.
  final Color ray;

  /// The colours for drawings, such as a sun or a lake. When you give none,
  /// they are made from the other colours.
  ComicSceneColors get scene => _scene ?? _sceneInks(this);

  final ComicSceneColors? _scene;

  /// A copy with the given colours replaced.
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
    Color? darkModeLine,
    @Deprecated('Use darkModeLine. This was deprecated after comic_ui 5.5.0.')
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
    currentUserBackground: currentUserBackground ?? this.currentUserBackground,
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
    darkModeLine: darkModeLine ?? nightLine ?? this.darkModeLine,
    sky: sky ?? this.sky,
    window: window ?? this.window,
    check: check ?? this.check,
    ray: ray ?? this.ray,
    scene: scene ?? _scene,
  );

  /// Between [a] and [b] at [t].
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
      darkModeLine: Color.lerp(a.darkModeLine, b.darkModeLine, t)!,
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
          other.darkModeLine == darkModeLine &&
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
    darkModeLine,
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

  /// The colour of a sound effect on one of the backgrounds for a drawing, from
  /// 1 to 4.
  Color sfxOn(int background) => switch (background) {
    1 => dark ? caption : drama,
    2 => caption,
    3 => dark ? caption : paper,
    4 => caption,
    _ => drama,
  };

  /// One of the backgrounds for a drawing, from 1 to 4.
  Color artBackground(int background) => switch (background) {
    1 => art1,
    2 => art2,
    3 => art3,
    _ => art4,
  };
}

/// Colours for the drawings of your app: a landscape, a kitchen, and light and
/// shadow. No component uses them.
///
/// Read them from [ComicColors.scene].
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

  /// The dots on [ComicColors.sky].
  final Color skyDot;

  /// The sun.
  final Color sun;

  /// The dots on [sun].
  final Color sunDot;

  /// The hills.
  final Color hill;

  /// The lake.
  final Color lake;

  /// The dots on [lake].
  final Color lakeDot;

  /// The pines.
  final Color pine;

  /// The snow.
  final Color snow;

  /// The falling snow; it can't be seen in light mode.
  final Color flake;

  /// The smoke of a chimney or a pot.
  final Color smoke;

  /// Wood, such as a table or a door.
  final Color wood;

  /// The chili in a pot.
  final Color chili;

  /// The shadow of a thing.
  final Color shadow;

  /// The dots on a pot.
  final Color potDot;

  /// The amber of a lamp or a jar.
  final Color amber;

  /// The light on a round thing.
  final Color highlight;

  /// A copy with the given colours replaced.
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

  /// Between [a] and [b] at [t].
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

/// Skin colours for drawn people. They are the same in every theme.
class ComicSkin {
  const ComicSkin._();

  /// The skin colours.
  static const List<Color> tones = [
    Color(0xFF8B5A3C),
    Color(0xFFF1C7A1),
    Color(0xFFF5D0B3),
    Color(0xFFC98A5C),
    Color(0xFFA8704A),
    Color(0xFFEFC39C),
  ];

  /// The darker colour for each of [tones].
  static const List<Color> shades = [
    Color(0xFF6A4128),
    Color(0xFFD9A27A),
    Color(0xFFE2AD8A),
    Color(0xFFA56A40),
    Color(0xFF875334),
    Color(0xFFD49E74),
  ];

  /// The colour of freckles.
  static const Color freckle = Color(0xFFC47A55);
}

/// The colours a palette is made from, for light or dark mode.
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

/// The colours for drawings, when a palette gives them itself.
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
    // In light mode the contour carries the pale ones; the last is the quieter words' grey, so it's told from the tint.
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
    darkModeLine: dark ? lit : s.outline,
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

/// A palette in light and in dark mode.
class _Palette {
  const _Palette.colors(this.day, this.night);
  _Palette(_Seed day, _Seed night)
    : day = _dress(day, dark: false),
      night = _dress(night, dark: true);
  final ComicColors day, night;
}

/// Comic's own palette.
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

/// A line height that comes out in whole pixels, so that lines and text stay
/// sharp.
double _lh(double size, double ratio) =>
    ((size * ratio).roundToDouble() - .01) / size;

/// Comic's text styles, for the width of the window.
///
/// Titles, buttons and large numbers are in Bangers, everything else is in
/// Shantell Sans. The components show Bangers in capitals; write the text in
/// normal case.
class ComicTextTheme {
  ComicTextTheme._(this.colors, this.desk, this.typeface);

  /// The fonts.
  final ComicTypeface typeface;

  /// The largest title. Use it once on a page.
  late final TextStyle hero = _letter(desk ? 104 : 60, .95, colors.text);

  /// The title of a section on the page's background.
  late final TextStyle section = _letter(desk ? 40 : 28, .95, colors.text);

  /// The title of a panel.
  late final TextStyle panel = _letter(desk ? 34 : 28, .95, colors.text);

  /// A question.
  late final TextStyle question = _letter(26, 1.02, colors.text, .04);

  /// The title of an item in a row of panels.
  late final TextStyle item = _letter(24, 1, colors.text);

  /// The label of a button.
  late final TextStyle button = _letter(20, 1, colors.text, .05);

  /// The label of a small button.
  late final TextStyle buttonSmall = _letter(18, 1, colors.text, .05);

  /// Normal text.
  late final TextStyle body = _text(16, 1.45, FontWeight.w500, colors.text);

  /// The title of a row.
  late final TextStyle title = _text(16, 1.25, FontWeight.w700, colors.text);

  /// Quieter text beside a title.
  late final TextStyle meta = _text(
    14,
    1.3,
    FontWeight.w600,
    colors.textSecondary,
  );

  /// Quieter text below something.
  late final TextStyle small = _text(
    14,
    1.35,
    FontWeight.w600,
    colors.textSecondary,
  );

  /// A small label. Write it in capitals.
  late final TextStyle label = _text(
    12,
    1.2,
    FontWeight.w800,
    colors.text,
    .06,
  );

  /// The text in a balloon.
  late final TextStyle balloon = _text(
    14,
    1.35,
    FontWeight.w600,
    colors.onPaper,
    .015,
  );

  /// A small number.
  late final TextStyle data = _text(15, 1.25, FontWeight.w800, colors.text);

  /// The colours of the text.
  final ComicColors colors;

  /// Whether the styles are for a desktop.
  final bool desk;

  /// A style of any size in the font for titles.
  TextStyle letter(
    double size, {
    double lineHeight = .95,
    Color? color,
    double tracking = .035,
  }) => _letter(size, lineHeight, color ?? colors.text, tracking);

  /// A style of any size in the font for text.
  TextStyle text(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double tracking = 0,
  }) => _text(size, lineHeight, weight, color ?? colors.text, tracking);

  /// A style of any size for numbers.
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
    // Every face goes by its registered name and no style by a `package:`: a style keeps its package under another
    // (TextStyle.merge), which would put it before an app's own family.
    fontFamily: typeface.display.fontFamily,
    // A glyph the lettering face lacks (an accent, Cyrillic) comes from the text face, then from the platform's own
    // fonts (on the web, the engine's Noto fallbacks): never a box.
    fontFamilyFallback: rawWithKeySigns(switch (typeface.text.fontFamily) {
      null => null,
      final text => [text],
    }),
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
    fontFamily: typeface.text.fontFamily,
    fontFamilyFallback: rawWithKeySigns(null),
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

/// Short ways to change a text style.
extension ComicTextStyle on TextStyle {
  /// With digits of the same width, so that numbers align.
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// With a letter spacing of [em] times the font size.
  TextStyle tracked(double em) =>
      copyWith(letterSpacing: (fontSize ?? 14) * em);

  /// With a line height of [ratio] times the font size, in whole pixels.
  TextStyle leading(double ratio) =>
      copyWith(height: _lh(fontSize ?? 14, ratio));
}

/// The theme: Comic's colours, text styles, shapes and motion, and a style for
/// each kind of component.
///
/// Get it with `context.comicTheme`.
///
/// ```dart
/// final dark = ComicThemeData.offset(Brightness.dark);
/// final other = dark.copyWith(colors: dark.colors.copyWith(primary: const Color(0xFF7B3FF2)));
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
    this._density,
    this.device,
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

  /// The theme in the colours of [palette], or Comic's own when null, with the
  /// values you give.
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
    ComicDevice? device,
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
            device == null &&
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
            device: device,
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

  /// Comic's own theme: yellow, pink and blue on warm paper.
  factory ComicThemeData.offset([Brightness brightness = Brightness.light]) =>
      _run('offset', brightness);

  /// A theme from your own colours.
  ///
  /// [primary] is the accent colour. [caption] is yellow and [shade] blue
  /// unless you give them; [shade] is another colour when [primary] is blue.
  /// [background] is the page in light mode.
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

  /// The corners, the width of lines and the depth of the print, which is the
  /// solid shadow under a component.
  ///
  /// Small steps are for chips, buttons and fields, larger ones for cards and
  /// dialogs.
  ///
  /// Start from Comic's own, [comicShapeScheme]: a `RawShapeScheme()` without
  /// values has round corners.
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

  /// The outline of each kind of component.
  final ComicShapes shapes;

  /// How high the controls are.
  ComicDensity get density =>
      _density ?? device?.density ?? ComicDensity.standard;
  final ComicDensity? _density;

  /// The device that the components are made for: [ComicDevice.desktop] or
  /// [ComicDevice.mobile]. When null, they have the sizes of [ComicDevice.mobile] everywhere.
  final ComicDevice? device;

  /// The fonts, and how large they are.
  final ComicTypeface typeface;

  /// The style of each component.
  final ComicComponentThemes components;

  /// How things move. Read it with [ComicMotion.of], which stops it with Reduce
  /// Motion on.
  final ComicMotion motion;

  /// The pen of all outlines: an even line, or one that seems drawn by hand.
  ///
  /// ```dart
  /// final brushed = ComicThemeData(pen: const ComicPen(kind: ComicPenKind.brush, weight: 3));
  /// ```
  final ComicPen pen;

  /// The pattern of lighter areas: [ComicDots], [ComicLines],
  /// [ComicCrosshatch], [ComicStipple], or [ComicScreen.flat] for none.
  final ComicScreen screen;

  /// The print under components: where it is, how deep, and in which colour.
  final ComicPrint print;

  /// Whether a component with the keyboard focus rises or gets a ring.
  final ComicFocusForm focusForm;

  /// The icons that the components use, such as the one to close.
  ///
  /// Those you give with [copyWith] replace Comic's; the others stay.
  final RawGlyphs glyphs;

  /// The smallest area to press; [comicTapTargets] when null, unless there is a
  /// `RawTapTargetScope` above.
  final RawTapTargets? tapTargets;

  /// Your app's own theme values.
  final RawThemeExtensions extensions;

  /// The width of outlines: that of [pen], or of [shapeScheme], or 2.5.
  double get stroke => pen.weight ?? shapeScheme.stroke ?? 2.5;

  /// The depth of the print: that of [print], or of [shapeScheme], or 1.
  double get depth => print.depth ?? shapeScheme.depth ?? 1;

  /// The width of an outline that is [own] wide at Comic's own [stroke].
  double borderWidth([double own = 2.5]) => own * stroke / 2.5;

  /// The width of a line inside a component that is [own] wide at Comic's own
  /// [stroke].
  double rule([double own = 2]) => own * stroke / 2.5;

  /// The name of the theme: `offset` for Comic's own, and the palette's for one
  /// from [ComicThemeData.fromPalette].
  final String id;
  final _Palette _palette;

  /// The colours.
  final ComicColors colors;

  /// The text styles.
  final ComicTextTheme type;

  /// The width of the window that the text styles are for. [ComicTheme] sets
  /// it.
  ///
  /// It doesn't change with every pixel; for that, use `MediaQuery.widthOf`.
  final double width;

  /// Whether the theme is for a dotted or tinted panel, where quieter text is
  /// as dark as [ComicColors.text].
  final bool onDots;

  /// The theme above [context], as [ComicTheme.of].
  static ComicThemeData of(BuildContext context) => ComicTheme.of(context);

  /// Comic's own colours: pink, yellow, blue and the page.
  ///
  /// Put your own palettes next to it, with their colours in the same order.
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

  /// The theme in the colours of [palette].
  ///
  /// Its colours are, in this order: the accent colour, that of captions, the
  /// second colour and the page. Only the first is needed.
  ///
  /// To choose every colour, give a [ComicColors] to [copyWith].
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

  /// The same theme with text styles for [width].
  ComicThemeData atWidth(double width) =>
      width == this.width ? this : copyWith(width: width);

  /// The style of a title.
  TextStyle get h1 => type.panel;

  /// The style of normal text.
  TextStyle get body => type.body;

  /// Whether the window is as wide as a desktop, from 1024.
  bool get desk => width >= comicDeskWidth;

  /// The size class of the window, with Material's widths.
  RawWindowSizeClass get window => RawWindowSizeClass.fromWidth(width);

  late final ComicFocusRing _focus = ComicFocusRing(
    color: print.focusColor ?? _comicFocusColor(colors),
    width: 3 * stroke / 2.5,
  );

  /// How the keyboard focus shows.
  ComicFocusRing get focus => _focus;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// The theme for a dotted or tinted panel, where quieter text is as dark as
  /// [ComicColors.text].
  ComicThemeData get dotted {
    if (onDots) return this;
    final c = colors;
    return copyWith(colors: _withInks(c, c.text, c.text), onDots: true);
  }

  /// The theme with all text in [letters], for a coloured background.
  ComicThemeData lettersOn(Color letters) =>
      copyWith(colors: _withInks(colors, letters, letters));

  /// A copy with the values you give.
  ///
  /// A new [shapeScheme] also makes new [shapes], unless you give them too.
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
    ComicDevice? device,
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
    density: density ?? _density,
    device: device ?? this.device,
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

  /// Between [a] and [b], to animate a change of theme.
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
      density: a._density == null && b._density == null
          ? null
          : ComicDensity.lerp(a.density, b.density, t),
      device: t < .5 ? a.device : b.device,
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
          other._density == _density &&
          other.device == device &&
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
    _density,
    device,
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
    properties.add(
      EnumProperty<ComicDevice>('device', device, defaultValue: null),
    );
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
      darkModeLine: c.darkModeLine,
      sky: c.sky,
      window: c.window,
      check: c.check,
      ray: c.ray,
      scene: c.scene,
    );

/// Gives Comic's theme to [child], with its text style, icons, selection
/// colours and scroll bars.
///
/// Put it once in your app's `builder:`. Another one further down changes the
/// theme there.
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
/// ```dart
/// ComicTheme(
///   data: ComicThemeData.offset(Brightness.dark),
///   child: const ComicPanel(child: Text('Meanwhile...')),
/// )
/// ```
class ComicTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  /// Gives [data] to [child].
  ComicTheme({super.key, required this.data, required Widget child})
    : _ofPart = false,
      super(
        child: _ComicInstall(data: data, child: child),
      );
  const ComicTheme._scope({required this.data, required super.child})
    : _ofPart = false;
  const ComicTheme._part({required this.data, required super.child})
    : _ofPart = true;

  /// The theme.
  final ComicThemeData data;

  // Whether a part put it round what stands on it.
  final bool _ofPart;

  /// The theme above [context]; the light one when there is none.
  static ComicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      _fallback.atWidth(MediaQuery.maybeWidthOf(context) ?? 0);

  static final ComicThemeData _fallback = ComicThemeData.offset();

  /// The theme above [context], or null.
  static ComicThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ComicTheme>()?.data;

  /// Gives a route or an overlay the same theme.
  @override
  Widget wrap(BuildContext context, Widget child) => ComicTheme._scope(
    data: data,
    child: _ComicInstall(data: data, child: child),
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

/// Shows the fields below [child] as wrong while [error] is true.
Widget comicFieldTrouble({required bool error, required Widget child}) =>
    _FieldTrouble(error: error, child: child);

/// Whether a form field around [context] shows an error.
bool comicFieldInError(BuildContext context) =>
    (context.dependOnInheritedWidgetOfExactType<_FieldTrouble>()?.error ??
        false) ||
    RawInputDecorator.isErrorOf(context);

class _FieldTrouble extends InheritedWidget {
  const _FieldTrouble({required this.error, required super.child});

  final bool error;

  @override
  bool updateShouldNotify(_FieldTrouble oldWidget) => error != oldWidget.error;
}

class _ComicInstall extends StatelessWidget {
  const _ComicInstall({required this.data, required this.child});
  final ComicThemeData data;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // The theme's tap floors; with none given, Comic's (40 for a finger and a pointer alike) unless the app declares its
    // own above.
    final above = RawTapTargets.maybeOf(context);
    final tall = data.device == ComicDevice.mobile;
    if (data.tapTargets != null || above == null || tall) {
      final targets = data.tapTargets ?? above ?? comicTapTargets;
      under = RawTapTargetScope(
        // What is made for a finger is as large to press with a mouse.
        targets: tall ? targets.copyWith(pointer: targets.touch) : targets,
        child: under,
      );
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
      child: DefaultSelectionStyle(
        cursorColor: data.colors.onPaper,
        selectionColor: data.colors.shade.withValues(alpha: .35),
        child: ScrollConfiguration(
          behavior: ComicScrollBehavior(data.colors.darkModeLine),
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

/// Comic's page transition on every platform, for the `PageTransitionsTheme` of
/// a `ThemeData`.
///
/// You need it only for pages of Material's `MaterialPageRoute`. On iOS,
/// swiping back from the edge still works.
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

/// Comic's page transition: the new page is uncovered from the side where
/// reading starts.
///
/// With Reduce Motion on, it is there at once.
class ComicPageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates Comic's page transition.
  const ComicPageTransitionsBuilder();

  /// How long a page takes to open: 160 milliseconds.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 160);

  /// How long a page takes to close: 110 milliseconds.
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

/// Animates a change of [child] as a new page does, for the area beside a list.
///
/// It animates only when the new child has another type or key, so give it a
/// key from what it shows.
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
  /// Shows [child] and animates to the next one.
  const ComicPanelSwitcher({super.key, required this.child});

  /// The content.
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
        final whole = share >= 1;
        // The same boxes while it comes and once it stands, so what the panel
        // holds keeps its state; whole, they draw and clip nothing.
        return CustomPaint(
          foregroundPainter: whole
              ? null
              : _WipeRule(share: share, rtl: rtl, ink: ink),
          child: ClipRect(
            clipper: whole ? null : _WipeClip(share: share, rtl: rtl),
            clipBehavior: whole ? Clip.none : Clip.hardEdge,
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

/// Animates to a new [data] over [duration] (200 ms, Material's `AnimatedTheme`
/// default), as `AnimatedTheme` does: colours blend through
/// [ComicThemeData.lerp].
///
/// ```dart
/// AnimatedComicTheme(
///   data: ComicThemeData.offset(dark ? Brightness.dark : Brightness.light),
///   child: page,
/// )
/// ```
class AnimatedComicTheme extends ImplicitlyAnimatedWidget {
  /// [child] in a theme that changes to [data].
  const AnimatedComicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to change to.
  final ComicThemeData data;

  /// The widgets that use the theme.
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

/// Comic's scroll bars on a desktop, and Android's stretching on Android.
/// [ComicTheme] sets it.
class ComicScrollBehavior extends ScrollBehavior {
  /// Scroll bars in the colour [thumb].
  const ComicScrollBehavior(this.thumb);

  /// The colour of the scroll bar.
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

/// The context that a route opened from [context] takes its theme from: outside
/// a coloured component, such as a toast.
BuildContext comicThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! ComicTheme) return true;
    if (scope._ofPart) from = element;
    return scope._ofPart;
  });
  return from;
}

/// Between two themes, for an animation.
class ComicThemeDataTween extends Tween<ComicThemeData> {
  /// From [begin] to [end].
  ComicThemeDataTween({super.begin, super.end});

  @override
  ComicThemeData lerp(double t) => ComicThemeData.lerp(begin!, end!, t);
}

/// Makes the quieter text below it as dark as normal text, for a dotted or
/// tinted background.
///
/// ```dart
/// ComicDotsScope(child: Text('On the tinted panel'))
/// ```
class ComicDotsScope extends StatelessWidget {
  /// Creates a [ComicDotsScope].
  const ComicDotsScope({super.key, required this.child});

  /// The content.
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      ComicTheme._part(data: ComicTheme.of(context).dotted, child: child);
}

/// Shows all text and icons below it in one colour, for a coloured background.
///
/// ```dart
/// ComicLetteringScope(Color(0xFFFFFFFF), child: Text('On the lamp'))
/// ```
class ComicLetteringScope extends StatelessWidget {
  /// Creates a [ComicLetteringScope].
  const ComicLetteringScope(this.letters, {super.key, required this.child});

  /// The colour of the text and icons.
  final Color letters;

  /// The content.
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final around = ComicTheme.of(context);
    final t = around.lettersOn(letters);
    return ComicTheme._part(
      data: t,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: letters),
        child: IconTheme.merge(
          data: IconThemeData(color: letters),
          child: ComicLettered(
            page: ComicLettered.pageOf(context) ?? around,
            child: child,
          ),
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

/// Reads the theme as `context.comicTheme`.
extension ComicThemeContext on BuildContext {
  /// The nearest theme.
  ComicThemeData get comicTheme => ComicTheme.of(this);
}

/// The colours of [ComicTones] in light mode.
// The inks live here, with every colour of the theme; ComicTones.light and .dark name them.
// ignore: use_named_constants
const comicLightTones = ComicTones(
  info: Color(0xff164e8a),
  success: Color(0xff24602f),
  warning: Color(0xff754400),
  danger: Color(0xffa02028),
);

/// The colours of [ComicTones] in dark mode.
// ignore: use_named_constants
const comicDarkTones = ComicTones(
  info: Color(0xff9ccaff),
  success: Color(0xff9fdfa6),
  warning: Color(0xffffd181),
  danger: Color(0xffffa7ab),
);

// Comic's own disabled words on a muted fill, by the fill under them: the inks 1.0 printed there, in light and dark
// mode.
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

/// The colours of disabled text on Comic's own colours, by the background; null
/// for other palettes.
Map<int, Color>? comicDisabledTextColors(ComicColors colors) =>
    colors == _offset.day
    ? _ownDayWords
    : colors == _offset.night
    ? _ownNightWords
    : null;

// Comic's own dark ring: the grey 1.0 drew on the dark issue, whose paper controls stand lit on its dark page.
const Color _offsetNightFocus = Color(0xFF878989);

// The keyboard's ring: the mix of the page's two inks (its words' and the paper's) that reads best on the ground it
// reads worst on (page, panel and control). In light mode that is the words' ink; a dark page with lit paper controls
// gets the grey between them. Comic's own dark mode keeps 1.0's grey.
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

// The other print runs' group inks in light mode (reprint's teal, newsstand's green, pulp's bottle green, sunday's
// lilac, cosmic's cyan): the choice for an act too near the process blue.
const List<Color> _otherGroupInks = [
  Color(0xFF007C8A),
  Color(0xFF0B7F43),
  Color(0xFF2B5A4C),
  Color(0xFF5F47C4),
  Color(0xFF00A3C4),
];

/// The second colour when an app gives none: blue, or another colour when [act]
/// is a blue too.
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

/// A short way to ask for dark mode.
extension ComicDarkPage on ComicColors {
  /// Whether these are the colours of dark mode.
  bool get dark => brightness == Brightness.dark;
}

/// A short way to ask for dark mode.
extension ComicDarkTheme on ComicThemeData {
  /// Whether this is a theme in dark mode.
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
    // The dark issue's gutters, panels and wells (the look's own run prints them ink-blue) in the group ink's hue, at
    // their tones and colour: a teal group gives a deep-sea dark mode, a violet one an aubergine one, a grey one
    // charcoal.
    Color night(double tone, double chroma) =>
        RawNeutralTones.of(shade, darkChroma: chroma).tone(tone);
    paperGround = night(4, 15);
    card = night(13, 26);
    well = night(19, 30);
  } else {
    // A dark neutral in light mode keeps its hue on light stock: the page stays in the light band, never a grey one.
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
    darkModeLine: ink,
    series: base.series,
  );
}

// The day screen's dot: newsprint with a little over a quarter of the words' ink in it (Comic's own dot).
const double _dayScreenMix = 0.2699500322341919;

// The dark screen's dot: the panels' navy lifted a thirtieth of the way toward the lettering (Comic's own dot).
const double _nightScreenMix = 0.029076337814331055;

Color _dayScreen(Color ground, Color lettering) =>
    Color.lerp(ground, lettering, _dayScreenMix)!;

Color _nightScreen(Color panel, Color lettering) =>
    Color.lerp(panel, lettering, _nightScreenMix)!;
