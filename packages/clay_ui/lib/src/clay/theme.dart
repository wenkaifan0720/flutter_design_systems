/// Clay's theme: its clay colours and text colours, its type, its spacing, its
/// corners and depths, its motion, its density, the part themes, and the
/// [ClayTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'display.dart' show ClayTagTone;
import 'fonts.dart';
import 'shared/glyph_slot.dart';
import 'shared/platform_words.dart';
import 'page_transitions.dart';

/// How one part of Clay looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// part theme on [ClayThemeData], then from the look's own default.
///
/// A part reads `fill` as its clay's colour (its light, shade and shadow are
/// drawn from it), `foreground` as its text and glyphs, `shape` as its
/// outline (any border, as given), `corners` as the step its corners take
/// (one on every corner, as a surface takes one radius; `shape` wins)
/// where the part has an outline of its own, and `padding`, `minimumSize`, `textStyle` and `iconSize` as
/// Material's buttons do. Clay has no strokes, so `side` and `edge` are not
/// read.
///
/// ```dart
/// const ClayStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)))
/// ```
typedef ClayStyle = RawStyle;

/// How tight Clay's controls stand: [RawDensity.standard] (a 48 px
/// control), [RawDensity.comfortable] (44) or [RawDensity.compact] (40).
/// The default adapts: compact on a desktop, standard on touch. A control's
/// tap target stays at the minimum for the input whatever the density.
typedef ClayDensity = RawDensity;

/// Clay's constants: its heights and breakpoints. They are not settings.
abstract final class ClayMetrics {
  /// A control's height at [RawDensity.standard], before density.
  static const double controlHeight = 48;

  /// Where a field's words start inside it, from its edge; its label, help,
  /// error and count stand on the same line, above and under it.
  static const double fieldInset = ClaySpacing.regular;

  /// A list row's least height, before density.
  static const double rowHeight = 56;

  /// The widest a column of reading or of a form stands: a page holds its
  /// own column to it with `ClayScreen(maxWidth: ClayMetrics.readingWidth)`,
  /// and its top bar and footer keep to the same column.
  static const double readingWidth = 640;

  /// The widest a page's body stands, inside the page's margins. On a
  /// tablet and a desk a page's top bar and its footer stand on the same
  /// column, so an app's own content lines up with them at this width.
  static const double pageWidth = 1080;

  /// From this width the bottom bar gives way to the rail.
  static const double railBreakpoint = 600;

  /// From this width the rail gives way to the sidebar.
  static const double sidebarBreakpoint = 1024;

  /// The rail's width.
  static const double railWidth = 96;

  /// The sidebar's width.
  static const double sidebarWidth = 264;
}

/// Clay's spacing, on a 4 px grid.
abstract final class ClaySpacing {
  /// The grid every space stands on.
  static const double grid = 4;

  /// 2: half a step of the grid, for an optical nudge (a line's words set
  /// under a figure, a hairline's space), never for a gap between parts.
  static const double hairline = 2;

  /// 4.
  static const double tight = 4;

  /// 8.
  static const double small = 8;

  /// 12.
  static const double medium = 12;

  /// 16.
  static const double regular = 16;

  /// 20.
  static const double roomy = 20;

  /// 24.
  static const double large = 24;

  /// 32.
  static const double extraLarge = 32;

  /// 48.
  static const double huge = 48;

  /// The page's margin at [width]: 16 on a phone, 24 on a tablet, 32 on a
  /// desk.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// Clay's motion, as ui_core's motion tokens: springs, settled within about
/// 150 ms where a finger meets them, softer for a panel inflating into place.
/// Each runs under the motion mode in force (`RawMotionScope`, the reader's
/// Reduce Motion), and a part's own style `motion` wins over its token here.
/// A timed token runs where Clay needs a spring as a critically damped one
/// that settles in its time, and [RawMotion.none] lands at once.
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(motion: ClayMotion.off)
/// ```
@immutable
class ClayMotion with Diagnosticable {
  /// Clay's tokens, each replaceable.
  const ClayMotion({
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
    this.lift = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
    this.slide = const RawMotion.spring(dampingRatio: 0.92, stiffness: 1800),
    this.color = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: 0.95, stiffness: 480),
  });

  /// Clay's own motion.
  static const ClayMotion standard = ClayMotion();

  /// No motion: every part lands where it goes at once.
  static const ClayMotion off = ClayMotion(
    press: RawMotion.none,
    lift: RawMotion.none,
    slide: RawMotion.none,
    color: RawMotion.none,
    panel: RawMotion.none,
  );

  /// A press squashing in and coming back: by default settled within
  /// 150 ms, so a quick run of presses never meets a key still moving.
  final RawMotion press;

  /// A part rising on hover or focus.
  final RawMotion lift;

  /// A thumb or a selection sliding to its place.
  final RawMotion slide;

  /// A colour changing (a check filling, a well lighting): by default
  /// settled within 150 ms, so a frequent control never lags a finger.
  final RawMotion color;

  /// A dialog, sheet or menu inflating into place.
  final RawMotion panel;

  /// [press] as a spring ([claySpringOf]).
  ({double dampingRatio, double stiffness}) get pressSpring =>
      claySpringOf(press);

  /// [lift] as a spring ([claySpringOf]).
  ({double dampingRatio, double stiffness}) get liftSpring =>
      claySpringOf(lift);

  /// [slide] as a spring ([claySpringOf]).
  ({double dampingRatio, double stiffness}) get slideSpring =>
      claySpringOf(slide);

  /// [color] as a spring ([claySpringOf]).
  ({double dampingRatio, double stiffness}) get colorSpring =>
      claySpringOf(color);

  /// [panel] as a spring ([claySpringOf]).
  ({double dampingRatio, double stiffness}) get panelSpring =>
      claySpringOf(panel);

  /// A copy with the given tokens replaced.
  ClayMotion copyWith({
    RawMotion? press,
    RawMotion? lift,
    RawMotion? slide,
    RawMotion? color,
    RawMotion? panel,
  }) => ClayMotion(
    press: press ?? this.press,
    lift: lift ?? this.lift,
    slide: slide ?? this.slide,
    color: color ?? this.color,
    panel: panel ?? this.panel,
  );

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
  static ClayMotion lerp(ClayMotion a, ClayMotion b, double t) {
    if (identical(a, b)) return a;
    if (t == 0) return a;
    if (t == 1) return b;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return ClayMotion(
      press: l(a.press, b.press),
      lift: l(a.lift, b.lift),
      slide: l(a.slide, b.slide),
      color: l(a.color, b.color),
      panel: l(a.panel, b.panel),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayMotion &&
      other.press == press &&
      other.lift == lift &&
      other.slide == slide &&
      other.color == color &&
      other.panel == panel;

  @override
  int get hashCode => Object.hash(press, lift, slide, color, panel);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('lift', lift))
      ..add(DiagnosticsProperty<RawMotion>('slide', slide))
      ..add(DiagnosticsProperty<RawMotion>('color', color))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel));
  }
}

/// [motion] as a spring, for Clay's parts and ui_core's that run on one: a
/// spring as it is, a timed token as a critically damped spring that
/// settles (to 1%) in its time, [RawMotion.none] as one stiff enough to land
/// within a frame.
({double dampingRatio, double stiffness}) claySpringOf(RawMotion motion) =>
    switch (motion) {
      RawSpringMotion(:final dampingRatio, :final stiffness) => (
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      ),
      RawTimedMotion(:final duration) => (
        dampingRatio: 1,
        stiffness: duration <= Duration.zero
            ? 1e6
            : math.pow(6.64 / (duration.inMicroseconds / 1e6), 2).toDouble(),
      ),
      _ => (dampingRatio: 1, stiffness: 1e6),
    };

/// A pastel a part can be moulded in (a habit's colour, a card's), each
/// designed in light and dark mode.
enum ClayTint {
  /// Warm apricot.
  peach,

  /// Soft yellow.
  butter,

  /// Fresh green.
  mint,

  /// Clear blue.
  sky,

  /// Pale violet.
  lilac,

  /// Dusty pink.
  rose,
}

// The six pastels by day: soft, light enough for dark words.
const _dayTints = {
  ClayTint.peach: Color(0xFFFFD9C6),
  ClayTint.butter: Color(0xFFFFE9A6),
  ClayTint.mint: Color(0xFFC8EFD9),
  ClayTint.sky: Color(0xFFCFE3FF),
  ClayTint.lilac: Color(0xFFE2D8FF),
  ClayTint.rose: Color(0xFFFFD4E1),
};

// The six pastels by night: deep and saturated, for light words.
const _nightTints = {
  ClayTint.peach: Color(0xFF8E4A33),
  ClayTint.butter: Color(0xFF7A6118),
  ClayTint.mint: Color(0xFF22654F),
  ClayTint.sky: Color(0xFF2B4F86),
  ClayTint.lilac: Color(0xFF4D3E8C),
  ClayTint.rose: Color(0xFF833552),
};

/// Clay's colours: the pale background, the neutral clay most parts are made of,
/// the wells pressed into the background, the text colours, the one accent and its
/// danger twin, and six pastels. Clay's own palettes are chosen so every
/// word reads on what it sits on, in light and dark mode; an app's own colours
/// are drawn as given.
@immutable
class ClayColors with Diagnosticable {
  /// Colours given one by one.
  const ClayColors({
    required this.brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in clay_ui 4.1.0.')
    Color? ground,
    Color? backgroundShade,
    @Deprecated('Use backgroundShade. This was deprecated in clay_ui 4.1.0.')
    Color? groundShade,
    required this.clay,
    required this.clayShade,
    required this.well,
    Color? text,
    @Deprecated('Use text. This was deprecated in clay_ui 4.1.0.') Color? ink,
    Color? textSecondary,
    @Deprecated('Use textSecondary. This was deprecated in clay_ui 4.1.0.')
    Color? inkSecondary,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in clay_ui 4.1.0.')
    Color? inkDisabled,
    required this.accent,
    required this.onAccent,
    Color? accentText,
    @Deprecated('Use accentText. This was deprecated in clay_ui 4.1.0.')
    Color? accentInk,
    required this.danger,
    required this.onDanger,
    Color? dangerText,
    @Deprecated('Use dangerText. This was deprecated in clay_ui 4.1.0.')
    Color? dangerInk,
    required this.success,
    required this.focus,
    required this.inverse,
    required this.onInverse,
    required this.scrim,
    required this.light,
    required this.tints,
    this.paletteTint = ClayTint.lilac,
    Color? chosenTextSecondary,
    @Deprecated(
      'Use chosenTextSecondary. This was deprecated in clay_ui 4.1.0.',
    )
    Color? chosenInkSecondary,
    Color? risenTextSecondary,
    @Deprecated('Use risenTextSecondary. This was deprecated in clay_ui 4.1.0.')
    Color? risenInkSecondary,
    Color? textQuiet,
    @Deprecated('Use textQuiet. This was deprecated in clay_ui 4.1.0.')
    Color? inkQuiet,
    Color? wellAccentText,
    @Deprecated('Use wellAccentText. This was deprecated in clay_ui 4.1.0.')
    Color? wellAccentInk,
    Map<ClayTagTone, Color>? tagTextColors,
    @Deprecated('Use tagTextColors. This was deprecated in clay_ui 4.1.0.')
    Map<ClayTagTone, Color>? tagInks,
  }) : assert(
         (dangerText ?? dangerInk) != null,
         'ClayColors needs dangerText.',
       ),
       dangerText = dangerText ?? dangerInk ?? const Color(0x00000000),
       assert(
         (accentText ?? accentInk) != null,
         'ClayColors needs accentText.',
       ),
       accentText = accentText ?? accentInk ?? const Color(0x00000000),
       assert(
         (textDisabled ?? inkDisabled) != null,
         'ClayColors needs textDisabled.',
       ),
       textDisabled = textDisabled ?? inkDisabled ?? const Color(0x00000000),
       assert(
         (textSecondary ?? inkSecondary) != null,
         'ClayColors needs textSecondary.',
       ),
       textSecondary = textSecondary ?? inkSecondary ?? const Color(0x00000000),
       assert((text ?? ink) != null, 'ClayColors needs text.'),
       text = text ?? ink ?? const Color(0x00000000),
       assert(
         (backgroundShade ?? groundShade) != null,
         'ClayColors needs backgroundShade.',
       ),
       backgroundShade =
           backgroundShade ?? groundShade ?? const Color(0x00000000),
       assert((background ?? ground) != null, 'ClayColors needs background.'),
       background = background ?? ground ?? const Color(0x00000000), // The tones Clay's palettes set for what they sit on; null falls back
       // to the base colour (see each getter).
       // ignore: prefer_initializing_formals
       _chosenInkSecondary = chosenTextSecondary ?? chosenInkSecondary,
       // ignore: prefer_initializing_formals
       _risenInkSecondary = risenTextSecondary ?? risenInkSecondary,
       // ignore: prefer_initializing_formals
       _inkQuiet = textQuiet ?? inkQuiet,
       // ignore: prefer_initializing_formals
       _wellAccentInk = wellAccentText ?? wellAccentInk,
       // ignore: prefer_initializing_formals
       _tagInks = tagTextColors ?? tagInks;

  /// Clay in light mode: white clay on a pale lilac background, a coral accent.
  const ClayColors.light()
    : brightness = Brightness.light,
      background = const Color(0xFFECEAF6),
      backgroundShade = const Color(0xFF6B5FA8),
      clay = const Color(0xFFFBFAFF),
      clayShade = const Color(0xFF7A6EB8),
      well = const Color(0xFFE1DEF0),
      text = const Color(0xFF2A2440),
      textSecondary = const Color(0xFF5E5878),
      textDisabled = const Color(0xFF89869C),
      accent = const Color(0xFFFF7A5C),
      onAccent = const Color(0xFF2B1630),
      accentText = const Color(0xFFB53A1C),
      danger = const Color(0xFFF0577F),
      onDanger = const Color(0xFF2B0E16),
      dangerText = const Color(0xFFB4213C),
      success = const Color(0xFF2E7D5B),
      focus = const Color(0xFFB53A1C),
      inverse = const Color(0xFF2E2848),
      onInverse = const Color(0xFFF6F4FF),
      scrim = const Color(0x592A2440),
      light = const Color(0xFFFFFFFF),
      tints = _dayTints,
      paletteTint = ClayTint.lilac,
      _chosenInkSecondary = null,
      _risenInkSecondary = null,
      _inkQuiet = const Color(0xFF88859B),
      _wellAccentInk = const Color(0xFFB3391B),
      _tagInks = const {
        ClayTagTone.neutral: Color(0xFF544E6E),
        ClayTagTone.accent: Color(0xFF9B280A),
        ClayTagTone.danger: Color(0xFF790020),
      };

  /// Clay in dark mode: the same clay in low light, deep and saturated, darker
  /// shades and no glow.
  const ClayColors.dark()
    : brightness = Brightness.dark,
      background = const Color(0xFF17142A),
      backgroundShade = const Color(0xFF05030D),
      clay = const Color(0xFF29243F),
      clayShade = const Color(0xFF0B0818),
      well = const Color(0xFF100E1F),
      text = const Color(0xFFF3F0FF),
      textSecondary = const Color(0xFFB9B3D6),
      textDisabled = const Color(0xFF6E6889),
      accent = const Color(0xFFF2785A),
      onAccent = const Color(0xFF240F14),
      accentText = const Color(0xFFFF9C82),
      danger = const Color(0xFFE85C76),
      onDanger = const Color(0xFF22080F),
      dangerText = const Color(0xFFFF8FA3),
      success = const Color(0xFFB5E6A0),
      focus = const Color(0xFFFF9C82),
      inverse = const Color(0xFFEDEAFB),
      onInverse = const Color(0xFF221D36),
      scrim = const Color(0x99050310),
      light = const Color(0xFFFFFFFF),
      tints = _nightTints,
      paletteTint = ClayTint.lilac,
      _chosenInkSecondary = const Color(0xFFCEC8EB),
      _risenInkSecondary = const Color(0xFFC6BFE3),
      _inkQuiet = const Color(0xFF736C8E),
      _wellAccentInk = null,
      _tagInks = const {ClayTagTone.danger: Color(0xFFFFD3D8)};

  /// Day or night.
  final Brightness brightness;

  /// The pale background every part floats above, and the page's colour.
  final Color background;

  /// The same as [background].
  @Deprecated('Use background. This was deprecated in clay_ui 4.1.0.')
  Color get ground => background;

  /// The hue of a shadow cast on the background by neutral clay: never grey.
  final Color backgroundShade;

  /// The same as [backgroundShade].
  @Deprecated('Use backgroundShade. This was deprecated in clay_ui 4.1.0.')
  Color get groundShade => backgroundShade;

  /// The neutral clay most parts are made of (groups, keys, menus).
  final Color clay;

  /// The neutral clay's shade: its inner shade and its drop shadow.
  final Color clayShade;

  /// A well pressed into the background (fields, grooves, tracks).
  final Color well;

  /// Words and glyphs.
  final Color text;

  /// The same as [text].
  @Deprecated('Use text. This was deprecated in clay_ui 4.1.0.')
  Color get ink => text;

  /// Secondary words: subtitles, help, captions.
  final Color textSecondary;

  /// The same as [textSecondary].
  @Deprecated('Use textSecondary. This was deprecated in clay_ui 4.1.0.')
  Color get inkSecondary => textSecondary;

  /// Words and glyphs of a part turned off: still there to be read on the
  /// background, the clay and the well, and clearly quieter than [textSecondary].
  final Color textDisabled;

  /// The same as [textDisabled].
  @Deprecated('Use textDisabled. This was deprecated in clay_ui 4.1.0.')
  Color get inkDisabled => textDisabled;

  /// The one confident accent: the primary key, what is on or chosen.
  final Color accent;

  /// Words and glyphs on [accent].
  final Color onAccent;

  /// The accent as words on the background or on clay (a link, a text key).
  final Color accentText;

  /// The same as [accentText].
  @Deprecated('Use accentText. This was deprecated in clay_ui 4.1.0.')
  Color get accentInk => accentText;

  /// The clay of an action that destroys.
  final Color danger;

  /// Words and glyphs on [danger].
  final Color onDanger;

  /// Danger as words on the background or on clay.
  final Color dangerText;

  /// The same as [dangerText].
  @Deprecated('Use dangerText. This was deprecated in clay_ui 4.1.0.')
  Color get dangerInk => dangerText;

  /// A done or healthy state's words and glyphs.
  final Color success;

  /// The border a focused part takes, seen against the clay and the wells it
  /// sits in.
  final Color focus;

  /// A toast's clay: the text colour's colour, for a message that floats over
  /// everything.
  final Color inverse;

  /// Words on [inverse].
  final Color onInverse;

  /// What dims the page under a dialog or a sheet.
  final Color scrim;

  /// The light a volume catches inside its top-leading edge.
  final Color light;

  /// The pastels, by [ClayTint].
  final Map<ClayTint, Color> tints;

  /// The pastel this palette is moulded in, which an icon tile
  /// (`ClayIconTile`) takes when it is given no tint of its own: lilac in Clay's own and in
  /// Lavender, mint, sky, butter and peach in theirs, and for a brand's own
  /// key ([ClayThemeData.from]) the pastel nearest its hue.
  final ClayTint paletteTint;

  /// Secondary words on a chosen row's warm plate; [textSecondary] unless
  /// given. Clay's night palette gives a lighter lilac so they read on the
  /// plate; a palette of an app's own takes [textSecondary] as it is.
  Color get chosenTextSecondary => _chosenInkSecondary ?? textSecondary;

  /// The same as [chosenTextSecondary].
  @Deprecated('Use chosenTextSecondary. This was deprecated in clay_ui 4.1.0.')
  Color get chosenInkSecondary => chosenTextSecondary;
  final Color? _chosenInkSecondary;

  /// Secondary words on risen clay (a time picker's colon on its pill);
  /// [textSecondary] unless given. Clay's night palette gives a lighter lilac.
  Color get risenTextSecondary => _risenInkSecondary ?? textSecondary;

  /// The same as [risenTextSecondary].
  @Deprecated('Use risenTextSecondary. This was deprecated in clay_ui 4.1.0.')
  Color get risenInkSecondary => risenTextSecondary;
  final Color? _risenInkSecondary;

  /// Quiet words still there to be seen, below [textSecondary]: a calendar's
  /// days of the months beside; [textDisabled] unless given.
  Color get textQuiet => _inkQuiet ?? textDisabled;

  /// The same as [textQuiet].
  @Deprecated('Use textQuiet. This was deprecated in clay_ui 4.1.0.')
  Color get inkQuiet => textQuiet;
  final Color? _inkQuiet;

  /// The accent's words on a well (a menu's chosen row under the pointer or
  /// the keys); [accentText] unless given.
  Color get wellAccentText => _wellAccentInk ?? accentText;

  /// The same as [wellAccentText].
  @Deprecated('Use wellAccentText. This was deprecated in clay_ui 4.1.0.')
  Color get wellAccentInk => wellAccentText;
  final Color? _wellAccentInk;

  /// A tag's words by its tone, on the tag's fill: neutral [textSecondary],
  /// accent [accentText], success [text] and danger [dangerText] unless given.
  /// Clay's own palettes give deeper tones in light mode (and a paler danger in
  /// dark mode) so the text reads on the tags' pastel fills.
  Map<ClayTagTone, Color> get tagTextColors => {
    ClayTagTone.neutral: textSecondary,
    ClayTagTone.accent: accentText,
    ClayTagTone.success: text,
    ClayTagTone.danger: dangerText,
    ...?_tagInks,
  };

  /// The same as [tagTextColors].
  @Deprecated('Use tagTextColors. This was deprecated in clay_ui 4.1.0.')
  Map<ClayTagTone, Color> get tagInks => tagTextColors;
  final Map<ClayTagTone, Color>? _tagInks;

  /// The pastel [tint].
  Color tint(ClayTint tint) => tints[tint]!;

  /// The clay a part rises in when it is chosen out of a groove or a list of
  /// places (a segment, a tab, a rail's or a sidebar's place): the clay
  /// itself in light mode; in dark mode lifted toward the light, so it reads beside the
  /// clay and the background.
  Color get risen =>
      brightness == Brightness.dark ? Color.lerp(clay, text, 0.20)! : clay;

  /// A ball rolled along a groove (a switch's, a slider's): white clay in
  /// light mode; in dark mode a pale lilac clay, so it stands apart from its groove,
  /// off or on, as the day's white ball does (dark clay on a dark groove
  /// all but vanished, and lay darker than an off track).
  Color get knob =>
      brightness == Brightness.dark ? Color.lerp(clay, text, 0.85)! : clay;

  /// A disabled [knob]: halfway back to the clay, still seen on its groove.
  Color get knobDisabled => Color.lerp(clay, knob, 0.5)!;

  /// The groove of a control that is off (a switch's track, an unchecked
  /// box's border, an empty cup's): a quiet grey of the text colour, deep enough in light mode
  /// and pale enough in dark mode to stand apart from the clay around it, and
  /// without hue, so off never reads as a second colour of on.
  Color get track =>
      Color.lerp(well, text, brightness == Brightness.dark ? 0.45 : 0.44)!;

  /// The groove of a control turned off: a ghost of [track], still there
  /// to be seen on the background, in light and dark mode.
  Color get trackOff => Color.lerp(well, track, 0.3)!;

  /// Words and glyphs that read on [fill]: [text] or the background's opposite,
  /// whichever stands further from it.
  Color onColor(Color fill) {
    final dark = brightness == Brightness.dark ? onInverse : text;
    final pale = brightness == Brightness.dark ? text : onInverse;
    return RawPalette.contrastRatio(dark, fill) >=
            RawPalette.contrastRatio(pale, fill)
        ? dark
        : pale;
  }

  /// The shade [fill] casts and is shaded by: its own hue, deeper and richer.
  /// Neutral clay takes [clayShade]; the shade is never grey.
  Color shadeOf(Color fill) {
    if (fill == clay) return clayShade;
    if (fill == well || fill == background) return backgroundShade;
    final hsl = HSLColor.fromColor(fill);
    if (hsl.saturation < 0.12) {
      return HSLColor.fromColor(clayShade)
          .withLightness(
            brightness == Brightness.dark
                ? 0.04
                : (hsl.lightness * 0.5).clamp(0.2, 0.5),
          )
          .toColor();
    }
    if (brightness == Brightness.dark) {
      return hsl
          .withLightness((hsl.lightness * 0.28).clamp(0.02, 0.12))
          .withSaturation(math.min(1, hsl.saturation + 0.1))
          .toColor();
    }
    return hsl
        .withLightness((hsl.lightness * 0.62).clamp(0.22, 0.56))
        .withSaturation(math.min(1, hsl.saturation * 0.9 + 0.18))
        .toColor();
  }

  /// A copy with the given colours changed.
  ClayColors copyWith({
    Brightness? brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in clay_ui 4.1.0.')
    Color? ground,
    Color? backgroundShade,
    @Deprecated('Use backgroundShade. This was deprecated in clay_ui 4.1.0.')
    Color? groundShade,
    Color? clay,
    Color? clayShade,
    Color? well,
    Color? text,
    @Deprecated('Use text. This was deprecated in clay_ui 4.1.0.') Color? ink,
    Color? textSecondary,
    @Deprecated('Use textSecondary. This was deprecated in clay_ui 4.1.0.')
    Color? inkSecondary,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in clay_ui 4.1.0.')
    Color? inkDisabled,
    Color? accent,
    Color? onAccent,
    Color? accentText,
    @Deprecated('Use accentText. This was deprecated in clay_ui 4.1.0.')
    Color? accentInk,
    Color? danger,
    Color? onDanger,
    Color? dangerText,
    @Deprecated('Use dangerText. This was deprecated in clay_ui 4.1.0.')
    Color? dangerInk,
    Color? success,
    Color? focus,
    Color? inverse,
    Color? onInverse,
    Color? scrim,
    Color? light,
    Map<ClayTint, Color>? tints,
    ClayTint? paletteTint,
    Color? chosenTextSecondary,
    @Deprecated(
      'Use chosenTextSecondary. This was deprecated in clay_ui 4.1.0.',
    )
    Color? chosenInkSecondary,
    Color? risenTextSecondary,
    @Deprecated('Use risenTextSecondary. This was deprecated in clay_ui 4.1.0.')
    Color? risenInkSecondary,
    Color? textQuiet,
    @Deprecated('Use textQuiet. This was deprecated in clay_ui 4.1.0.')
    Color? inkQuiet,
    Color? wellAccentText,
    @Deprecated('Use wellAccentText. This was deprecated in clay_ui 4.1.0.')
    Color? wellAccentInk,
    Map<ClayTagTone, Color>? tagTextColors,
    @Deprecated('Use tagTextColors. This was deprecated in clay_ui 4.1.0.')
    Map<ClayTagTone, Color>? tagInks,
  }) => ClayColors(
    brightness: brightness ?? this.brightness,
    background: background ?? ground ?? this.background,
    backgroundShade: backgroundShade ?? groundShade ?? this.backgroundShade,
    clay: clay ?? this.clay,
    clayShade: clayShade ?? this.clayShade,
    well: well ?? this.well,
    text: text ?? ink ?? this.text,
    textSecondary: textSecondary ?? inkSecondary ?? this.textSecondary,
    textDisabled: textDisabled ?? inkDisabled ?? this.textDisabled,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentText: accentText ?? accentInk ?? this.accentText,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerText: dangerText ?? dangerInk ?? this.dangerText,
    success: success ?? this.success,
    focus: focus ?? this.focus,
    inverse: inverse ?? this.inverse,
    onInverse: onInverse ?? this.onInverse,
    scrim: scrim ?? this.scrim,
    light: light ?? this.light,
    tints: tints ?? this.tints,
    paletteTint: paletteTint ?? this.paletteTint,
    // A tone Clay's palettes set for what it sits on goes with a change to
    // either: the new colours are then used as given.
    chosenTextSecondary:
        chosenTextSecondary ??
        chosenInkSecondary ??
        (_none([brightness, textSecondary, clay, ink, accent])
            ? _chosenInkSecondary
            : null),
    risenTextSecondary:
        risenTextSecondary ??
        risenInkSecondary ??
        (_none([brightness, textSecondary, clay, ink])
            ? _risenInkSecondary
            : null),
    textQuiet:
        textQuiet ??
        inkQuiet ??
        (_none([brightness, textDisabled, clay, ground]) ? _inkQuiet : null),
    wellAccentText:
        wellAccentText ??
        wellAccentInk ??
        (_none([brightness, accentText, well]) ? _wellAccentInk : null),
    tagTextColors:
        tagTextColors ??
        tagInks ??
        (_none([
              brightness,
              ink,
              textSecondary,
              accentText,
              dangerText,
              accent,
              success,
              danger,
              well,
            ])
            ? _tagInks
            : null),
  );

  static bool _none(List<Object?> given) => given.every((v) => v == null);

  List<Color> get _all => [
    background,
    backgroundShade,
    clay,
    clayShade,
    well,
    text,
    textSecondary,
    textDisabled,
    accent,
    onAccent,
    accentText,
    danger,
    onDanger,
    dangerText,
    success,
    focus,
    inverse,
    onInverse,
    scrim,
    light,
  ];

  static const List<String> _names = [
    'ground',
    'groundShade',
    'clay',
    'clayShade',
    'well',
    'ink',
    'inkSecondary',
    'inkDisabled',
    'accent',
    'onAccent',
    'accentInk',
    'danger',
    'onDanger',
    'dangerInk',
    'success',
    'focus',
    'inverse',
    'onInverse',
    'scrim',
    'light',
  ];

  /// Between [a] and [b].
  static ClayColors lerp(ClayColors a, ClayColors b, double t) {
    if (identical(a, b)) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return ClayColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: l(a.background, b.background),
      backgroundShade: l(a.backgroundShade, b.backgroundShade),
      clay: l(a.clay, b.clay),
      clayShade: l(a.clayShade, b.clayShade),
      well: l(a.well, b.well),
      text: l(a.text, b.text),
      textSecondary: l(a.textSecondary, b.textSecondary),
      textDisabled: l(a.textDisabled, b.textDisabled),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      accentText: l(a.accentText, b.accentText),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      dangerText: l(a.dangerText, b.dangerText),
      success: l(a.success, b.success),
      focus: l(a.focus, b.focus),
      inverse: l(a.inverse, b.inverse),
      onInverse: l(a.onInverse, b.onInverse),
      scrim: l(a.scrim, b.scrim),
      light: l(a.light, b.light),
      tints: {
        for (final tint in ClayTint.values)
          tint: l(a.tints[tint]!, b.tints[tint]!),
      },
      paletteTint: t < 0.5 ? a.paletteTint : b.paletteTint,
      chosenTextSecondary: l(a.chosenTextSecondary, b.chosenTextSecondary),
      risenTextSecondary: l(a.risenTextSecondary, b.risenTextSecondary),
      textQuiet: l(a.textQuiet, b.textQuiet),
      wellAccentText: l(a.wellAccentText, b.wellAccentText),
      tagTextColors: {
        for (final tone in ClayTagTone.values)
          tone: l(a.tagTextColors[tone]!, b.tagTextColors[tone]!),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all) &&
      mapEquals(other.tints, tints) &&
      other.paletteTint == paletteTint &&
      listEquals(other._tones, _tones);

  // The tones Clay's palettes set for what they sit on, as drawn.
  List<Color> get _tones => [
    chosenTextSecondary,
    risenTextSecondary,
    textQuiet,
    wellAccentText,
    for (final tone in ClayTagTone.values) tagTextColors[tone]!,
  ];

  @override
  int get hashCode => Object.hash(
    brightness,
    Object.hashAll(_all),
    Object.hashAll(tints.values),
    paletteTint,
    Object.hashAll(_tones),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    for (final (i, c) in _all.indexed) {
      properties.add(ColorProperty(_names[i], c));
    }
    properties
      ..add(EnumProperty<ClayTint>('paletteTint', paletteTint))
      ..add(ColorProperty('chosenInkSecondary', chosenTextSecondary))
      ..add(ColorProperty('risenInkSecondary', risenTextSecondary))
      ..add(ColorProperty('inkQuiet', textQuiet))
      ..add(ColorProperty('wellAccentInk', wellAccentText));
    for (final tone in ClayTagTone.values) {
      properties.add(
        ColorProperty('tagInks.${tone.name}', tagTextColors[tone]),
      );
    }
  }
}

/// Clay's type: one typeface (Rubik by default) in seven styles, with even
/// leading so a one-line label centres in its box.
@immutable
class ClayTextTheme with Diagnosticable {
  /// Styles given one by one.
  const ClayTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// Clay's ramp in [typeface] (the bundled Rubik by default), coloured [color]
  /// and [secondaryColor]. The surface's `fallback` reaches every style, as
  /// [ThemeData.fontFamilyFallback] does: the typefaces a script the typeface lacks
  /// is drawn in (a Japanese surface for Japanese words, say).
  factory ClayTextTheme.from({
    Color? color,
    @Deprecated('Use color. This was deprecated in clay_ui 4.1.0.') Color? ink,
    Color? secondaryColor,
    @Deprecated('Use secondaryColor. This was deprecated in clay_ui 4.1.0.')
    Color? secondaryInk,
    RawTypeface typeface = ClayThemeData.rubik,
  }) {
    assert(color != null || ink != null, 'ClayTextTheme.from needs color.');
    assert(
      secondaryColor != null || secondaryInk != null,
      'ClayTextTheme.from needs secondaryColor.',
    );
    color ??= ink!;
    secondaryColor ??= secondaryInk!;
    TextStyle s(double size, double height, FontWeight weight, Color colour) =>
        TextStyle(
          // The package's name prefixes the face by hand
          // (RawTypeface.fontFamily): TextStyle.package would prefix the
          // app's fallback faces too.
          fontFamily: typeface.fontFamily,
          fontFamilyFallback: typeface.fallback.isEmpty
              ? null
              : typeface.fallback,
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          fontVariations: clayWeight(weight),
          color: colour,
          leadingDistribution: TextLeadingDistribution.even,
          decoration: TextDecoration.none,
        );
    return ClayTextTheme(
      display: s(32, 40, FontWeight.w700, color),
      headline: s(24, 30, FontWeight.w600, color),
      title: s(18, 24, FontWeight.w600, color),
      body: s(16, 24, FontWeight.w400, color),
      label: s(16, 20, FontWeight.w500, color),
      secondary: s(14, 20, FontWeight.w400, secondaryColor),
      caption: s(12, 16, FontWeight.w500, secondaryColor),
    );
  }

  /// A screen's one big figure or a page's hero title: 32.
  final TextStyle display;

  /// A page title: 24.
  final TextStyle headline;

  /// A card's or a dialog's title, a row's strong words: 18.
  final TextStyle title;

  /// Reading text: 16.
  final TextStyle body;

  /// A control's words (a key, a tab, a field's value): 16.
  final TextStyle label;

  /// Supporting words: a row's subtitle, help under a field: 14.
  final TextStyle secondary;

  /// Small words a person still reads: a section's name, a count: 12.
  final TextStyle caption;

  /// A copy with the given styles changed.
  ClayTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? secondary,
    TextStyle? caption,
  }) => ClayTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    secondary: secondary ?? this.secondary,
    caption: caption ?? this.caption,
  );

  /// These styles in [typeface], their sizes, weights and colours kept; these
  /// styles as they are when they are in it already (its family and its
  /// fallbacks).
  ClayTextTheme inTypeface(RawTypeface typeface) {
    TextStyle f(TextStyle s) => TextStyle(
      inherit: s.inherit,
      color: s.color,
      fontSize: s.fontSize,
      fontWeight: s.fontWeight,
      fontStyle: s.fontStyle,
      letterSpacing: s.letterSpacing,
      wordSpacing: s.wordSpacing,
      height: s.height,
      leadingDistribution: s.leadingDistribution,
      decoration: s.decoration,
      fontFeatures: s.fontFeatures,
      fontVariations: s.fontVariations,
      fontFamily: typeface.fontFamily,
      fontFamilyFallback: typeface.fallback.isEmpty ? null : typeface.fallback,
    );
    final set = f(body);
    if (body.fontFamily == set.fontFamily &&
        listEquals(body.fontFamilyFallback, set.fontFamilyFallback)) {
      return this;
    }
    return ClayTextTheme(
      display: f(display),
      headline: f(headline),
      title: f(title),
      body: f(body),
      label: f(label),
      secondary: f(secondary),
      caption: f(caption),
    );
  }

  /// The same as [inTypeface].
  @Deprecated('Use inTypeface. This was deprecated in clay_ui 4.1.0.')
  ClayTextTheme inFace(RawTypeface typeface) => inTypeface(typeface);

  List<TextStyle> get _all => [
    display,
    headline,
    title,
    body,
    label,
    secondary,
    caption,
  ];

  /// Between [a] and [b].
  static ClayTextTheme lerp(ClayTextTheme a, ClayTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return ClayTextTheme(
      display: l(a.display, b.display),
      headline: l(a.headline, b.headline),
      title: l(a.title, b.title),
      body: l(a.body, b.body),
      label: l(a.label, b.label),
      secondary: l(a.secondary, b.secondary),
      caption: l(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const names = [
      'display',
      'headline',
      'title',
      'body',
      'label',
      'secondary',
      'caption',
    ];
    for (final (i, s) in _all.indexed) {
      properties.add(DiagnosticsProperty<TextStyle>(names[i], s));
    }
  }
}

/// How strong Clay's relief is, each a factor of Clay's own (1): the light
/// inside a raised part's lit edge, the shade inside its far edge, its drop
/// shadow, and how soft all three fall. How far a part stands from the background
/// is [RawShapeScheme.depth].
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(relief: const ClayRelief(light: 1.2, shadow: 0.6))
/// ```
@immutable
class ClayRelief with Diagnosticable {
  /// A relief of the given strengths.
  const ClayRelief({
    this.light = 1,
    this.shade = 1,
    this.shadow = 1,
    this.softness = 1,
  });

  /// Clay's own relief.
  static const ClayRelief standard = ClayRelief();

  /// The light inside a raised part's lit edge (a well's lower lip).
  final double light;

  /// The shade inside a raised part's far edge (a well's upper border).
  final double shade;

  /// The shadow a raised part casts on the background.
  final double shadow;

  /// How far the light, the shade and the shadow spread: below 1 crisper,
  /// above 1 softer.
  final double softness;

  /// A copy with the given strengths changed.
  ClayRelief copyWith({
    double? light,
    double? shade,
    double? shadow,
    double? softness,
  }) => ClayRelief(
    light: light ?? this.light,
    shade: shade ?? this.shade,
    shadow: shadow ?? this.shadow,
    softness: softness ?? this.softness,
  );

  /// Between [a] and [b].
  static ClayRelief lerp(ClayRelief a, ClayRelief b, double t) {
    if (identical(a, b)) return a;
    // An app can supply an unbounded relief factor.
    double l(double x, double y) =>
        x.isFinite && y.isFinite ? lerpDouble(x, y, t)! : (t < 0.5 ? x : y);
    return ClayRelief(
      light: l(a.light, b.light),
      shade: l(a.shade, b.shade),
      shadow: l(a.shadow, b.shadow),
      softness: l(a.softness, b.softness),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayRelief &&
      other.light == light &&
      other.shade == shade &&
      other.shadow == shadow &&
      other.softness == softness;

  @override
  int get hashCode => Object.hash(light, shade, shadow, softness);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('light', light, defaultValue: 1.0))
      ..add(DoubleProperty('shade', shade, defaultValue: 1.0))
      ..add(DoubleProperty('shadow', shadow, defaultValue: 1.0))
      ..add(DoubleProperty('softness', softness, defaultValue: 1.0));
  }
}

/// The finish of Clay's surface.
enum ClaySheenKind {
  /// Chalky: the light inside the highlighted edge spreads wide and dim.
  matte,

  /// Clay's own: a soft light inside the highlighted edge.
  satin,

  /// Glazed: the satin light and a bright streak across the highlighted side.
  gloss,
}

/// The finish of Clay's surface: [kind], and for a gloss how bright its
/// streak is ([strength], 0 to 1).
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 0.8))
/// ```
@immutable
class ClaySheen with Diagnosticable {
  /// A finish of [kind].
  const ClaySheen({this.kind = ClaySheenKind.satin, this.strength = 0.6});

  /// Chalky.
  static const ClaySheen matte = ClaySheen(kind: ClaySheenKind.matte);

  /// Clay's own.
  static const ClaySheen satin = ClaySheen();

  /// Glazed.
  static const ClaySheen gloss = ClaySheen(kind: ClaySheenKind.gloss);

  /// The finish.
  final ClaySheenKind kind;

  /// How bright a gloss's streak is, 0 to 1.
  final double strength;

  /// A copy with the given values changed.
  ClaySheen copyWith({ClaySheenKind? kind, double? strength}) =>
      ClaySheen(kind: kind ?? this.kind, strength: strength ?? this.strength);

  /// Between [a] and [b]: the finish switches halfway, the strength moves.
  static ClaySheen lerp(ClaySheen a, ClaySheen b, double t) {
    if (identical(a, b)) return a;
    return ClaySheen(
      kind: t < 0.5 ? a.kind : b.kind,
      strength: a.strength + (b.strength - a.strength) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClaySheen && other.kind == kind && other.strength == strength;

  @override
  int get hashCode => Object.hash(kind, strength);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ClaySheenKind>('kind', kind))
      ..add(DoubleProperty('strength', strength));
  }
}

/// The colour a raised part's drop shadow takes: the part's own shade, in
/// its hue ([ofFill], Clay's own), a grey of the same depth ([neutral]), or
/// any [color].
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(shadowTint: const ClayShadowTint.color(Color(0xFF7C4DFF)))
/// ```
@immutable
class ClayShadowTint with Diagnosticable {
  /// Every drop shadow in [color] (its alpha kept as the part's shade's).
  const ClayShadowTint.color(Color this.color) : _neutral = false;

  const ClayShadowTint._(this.color, this._neutral);

  /// The part's own shade, in its hue: Clay's own.
  static const ClayShadowTint ofFill = ClayShadowTint._(null, false);

  /// A grey as deep as the part's shade, without its hue.
  static const ClayShadowTint neutral = ClayShadowTint._(null, true);

  /// The colour given, or null for [ofFill] and [neutral].
  final Color? color;

  final bool _neutral;

  /// The shadow's colour for a part whose shade is [shade].
  Color of(Color shade) {
    if (color case final c?) return c.withValues(alpha: shade.a);
    if (!_neutral) return shade;
    return HSLColor.fromColor(shade).withSaturation(0).toColor();
  }

  /// Between [a] and [b]: two colours mix, else the tint switches halfway.
  static ClayShadowTint lerp(ClayShadowTint a, ClayShadowTint b, double t) {
    if (identical(a, b)) return a;
    if (a.color != null && b.color != null) {
      return ClayShadowTint.color(Color.lerp(a.color, b.color, t)!);
    }
    return t < 0.5 ? a : b;
  }

  @override
  bool operator ==(Object other) =>
      other is ClayShadowTint &&
      other.color == color &&
      other._neutral == _neutral;

  @override
  int get hashCode => Object.hash(color, _neutral);

  @override
  String toStringShort() => color != null
      ? 'ClayShadowTint.color'
      : (_neutral ? 'ClayShadowTint.neutral' : 'ClayShadowTint.ofFill');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color, defaultValue: null));
  }
}

/// Where Clay's light falls from, on a part's box: [topStart] (Clay's own,
/// the top left in a left-to-right app), [top], [topEnd], any other
/// [AlignmentGeometry] ([ClayLight.new]) or an angle ([ClayLight.angle]).
///
/// The light sets which edges of every part catch it and which take the
/// shade, and where a glaze's streak lies. The drop shadow always falls
/// below the part, as under a space's light.
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(light: ClayLight.angle(-math.pi / 6))
/// ```
@immutable
class ClayLight with Diagnosticable {
  /// Light from [direction] on a part's box: the edges that surface it catch
  /// it. The centre is taken as the top.
  const ClayLight(this.direction);

  /// Light from [radians] clockwise from straight above, toward the end side
  /// (so it mirrors right to left): 0 from the top, -π/4 from the top start,
  /// π/4 from the top end, π/2 from the end.
  ClayLight.angle(double radians)
    : direction = AlignmentDirectional(math.sin(radians), -math.cos(radians));

  /// The top start corner: Clay's own.
  static const ClayLight topStart = ClayLight(AlignmentDirectional.topStart);

  /// Straight down from the top: the highlighted band runs along the top edge.
  static const ClayLight top = ClayLight(Alignment.topCenter);

  /// The top end corner.
  static const ClayLight topEnd = ClayLight(AlignmentDirectional.topEnd);

  /// Where the light comes from on a part's box.
  final AlignmentGeometry direction;

  /// Between [a] and [b]: the light swings from one direction to the other.
  static ClayLight lerp(ClayLight a, ClayLight b, double t) {
    if (a == b || t == 0) return a;
    if (t == 1) return b;
    return ClayLight(AlignmentGeometry.lerp(a.direction, b.direction, t)!);
  }

  @override
  bool operator ==(Object other) =>
      other is ClayLight && other.direction == direction;

  @override
  int get hashCode => direction.hashCode;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>('direction', direction),
    );
  }
}

/// What a press does to a raised part: it sinks into the clay and dents
/// (Clay's own), squashes a little where it stands, or stays put.
enum ClayPress {
  /// Sinks into the background and dents, its shadow gone: Clay's own.
  sink,

  /// Squashes a little where it stands, its shadow tightening.
  squash,

  /// Stays put: only its colours answer.
  none,
}

/// Everything Clay's parts read: [colors], [textTheme], [density], the look's
/// signature ([relief], [sheen], [shadowTint], [light], [press], [edge]),
/// and one part theme per part, each a [ClayStyle] that every one of that
/// part reads under its own `style:`.
@immutable
class ClayThemeData with Diagnosticable {
  /// A theme of [colors] (Clay in light mode when null), its text in [textTheme]
  /// (Clay's ramp in Rubik when null), at [density] (the platform's when
  /// null: compact on a desktop).
  ClayThemeData({
    ClayColors? colors,
    ClayTextTheme? textTheme,
    ClayDensity? density,
    RawShapeScheme? shapeScheme,
    this.typeface = rubik,
    this.glyphs = lucide,
    this.motion = ClayMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.tapTargets = RawTapTargets.fallback,
    this.relief = ClayRelief.standard,
    this.sheen = ClaySheen.satin,
    this.shadowTint = ClayShadowTint.ofFill,
    this.light = ClayLight.topStart,
    this.press = ClayPress.sink,
    this.edge = BorderSide.none,
    this.buttonStyle,
    this.filledButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.segmentedButtonStyle,
    this.chipStyle,
    this.listTileStyle,
    this.groupStyle,
    this.cardStyle,
    this.sectionHeaderStyle,
    this.tabBarStyle,
    this.topBarStyle,
    this.navigationBarStyle,
    this.navigationRailStyle,
    this.sidebarStyle,
    this.dialogStyle,
    this.sheetStyle,
    this.menuStyle,
    this.toastStyle,
    this.progressStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.searchFieldStyle,
    this.inputGroupStyle,
    this.otpFieldStyle,
    this.numberFieldStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.sliderStyle,
    this.ratingStyle,
    this.fileDropStyle,
    this.calendarStyle,
    this.timeFieldStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.dataTableStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.treeStyle,
    this.iconTileStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.timelineStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.tagStyle,
    this.meterStyle,
    this.bannerStyle,
    this.stateViewStyle,
    this.lineChartStyle,
    this.areaChartStyle,
    this.barChartStyle,
    this.pieChartStyle,
    this.sparklineStyle,
    this.datePickerStyle,
    this.dateRangePickerStyle,
    this.wheelPickerStyle,
    this.timePickerStyle,
    this.colorPickerStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeRowStyle,
    this.pullToRefreshStyle,
    this.descriptionListStyle,
    this.avatarGroupStyle,
    this.mediaStyle,
    this.skeletonStyle,
    this.formFieldStyle,
    this.spinnerStyle,
    this.grooveStyle,
    this.scaffoldStyle,
    this.contextMenuStyle,
    this.fieldLabelStyle,
    this.fieldMessageStyle,
  }) : colors = colors ?? const ClayColors.light(),
       textTheme =
           textTheme ??
           ClayTextTheme.from(
             color: (colors ?? const ClayColors.light()).text,
             secondaryColor: (colors ?? const ClayColors.light()).textSecondary,
             typeface: typeface,
           ),
       density = density ?? ClayDensity.adaptivePlatformDensity,
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Clay in light mode, set in [typeface] (Rubik by default; its `fallback`
  /// reaches every text style, as [ThemeData.fontFamilyFallback] does).
  factory ClayThemeData.light({
    ClayDensity? density,
    RawTypeface typeface = rubik,
  }) => _of(const ClayColors.light(), density, typeface);

  /// Clay in dark mode, set in [typeface] (Rubik by default; its `fallback`
  /// reaches every text style, as [ThemeData.fontFamilyFallback] does).
  factory ClayThemeData.dark({
    ClayDensity? density,
    RawTypeface typeface = rubik,
  }) => _of(const ClayColors.dark(), density, typeface);

  /// The clay preset at [brightness].
  factory ClayThemeData.clay(
    Brightness brightness, {
    ClayDensity? density,
    RawTypeface typeface = rubik,
  }) => brightness == Brightness.dark
      ? ClayThemeData.dark(density: density, typeface: typeface)
      : ClayThemeData.light(density: density, typeface: typeface);

  // A preset's colours, set in [typeface].
  static ClayThemeData _of(
    ClayColors colors,
    ClayDensity? density,
    RawTypeface typeface,
  ) => ClayThemeData(colors: colors, typeface: typeface, density: density);

  /// Clay in a brand's own [accent], at [brightness], set in the brand's
  /// [typeface] when given (Clay's Rubik else). The accent is drawn as
  /// given: the colour of the one key and of what is on or chosen, its text
  /// Clay's text colour or its light, whichever stands further from it. Its text text colour
  /// and the focus border are the accent's own hue at the tone of Clay's own
  /// accent text colour, so its text sits on the background as Clay's coral words do. A
  /// surface of the brand's own gives its `capHeight` so labels stay centred
  /// on their pills.
  ///
  /// ```dart
  /// ClayThemeData.from(accent: const Color(0xFF4F7BF7), brightness: Brightness.light)
  /// ```
  factory ClayThemeData.from({
    required Color accent,
    Brightness brightness = Brightness.light,
    RawTypeface typeface = rubik,
    ClayDensity? density,
  }) {
    final base = brightness == Brightness.dark
        ? const ClayColors.dark()
        : const ClayColors.light();
    // The accent is drawn as given; its words are the ink or the ground's
    // opposite, whichever stands further from it. Its text ink and the focus
    // rim: its hue at the tone of Clay's own accent ink.
    final ink = RawHct.fromColor(accent)
        .withTone(RawHct.fromColor(base.accentText).tone)
        .toColor();
    final colors = base.copyWith(
      accent: accent,
      onAccent: base.onColor(accent),
      accentText: ink,
      focus: ink,
      paletteTint: _nearestTint(accent),
    );
    return ClayThemeData(colors: colors, typeface: typeface, density: density);
  }

  // The pastel whose hue stands nearest [accent]'s, round the colour wheel:
  // a brand's own palette's tiles follow its key.
  static ClayTint _nearestTint(Color accent) {
    final hue = HSVColor.fromColor(accent).hue;
    double apart(ClayTint tint) {
      final d = (HSVColor.fromColor(_dayTints[tint]!).hue - hue).abs() % 360;
      return math.min(d, 360 - d);
    }

    return ClayTint.values.reduce((a, b) => apart(b) < apart(a) ? b : a);
  }

  /// Clay's own palette, the default, for an app's palette menu: its id
  /// (`clay`), its name, and its key and background in light and dark mode (what
  /// [ClayPaletteSwatch] draws). An app's own palettes go beside it as
  /// [RawNamedPalette]s; [ClayThemeData.fromPalette] turns any of them into a
  /// theme, and [ClayHost.palette] and [ClayApp.palette] take the stored
  /// choice.
  ///
  /// ```dart
  /// ClayApp(palette: ClayThemeData.defaultPalette, home: const Text('Shelf'))
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'clay',
    label: 'Clay',
    swatches: [Color(0xFFFF7A5C), Color(0xFFECEAF6)],
    darkSwatches: [Color(0xFFF2785A), Color(0xFF17142A)],
  );

  /// The theme of [palette] at [brightness]: [defaultPalette] gives Clay's
  /// own ([ClayThemeData.clay]); an app's own gives [ClayThemeData.from]
  /// its first swatch at [brightness] as the key. For a palette whose every
  /// colour is the app's, build its [ClayColors] (`ClayColors.light()`
  /// with `copyWith`) and hand `ClayThemeData(colors:)` to the host instead.
  factory ClayThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    ClayDensity? density,
    RawTypeface typeface = rubik,
  }) {
    if (palette == defaultPalette) {
      return ClayThemeData.clay(
        brightness,
        density: density,
        typeface: typeface,
      );
    }
    return ClayThemeData.from(
      accent: palette.swatchesFor(brightness).first,
      brightness: brightness,
      typeface: typeface,
      density: density,
    );
  }

  /// The colours.
  final ClayColors colors;

  /// The type.
  final ClayTextTheme textTheme;

  /// How tight controls stand.
  final ClayDensity density;

  /// The shapes, drawn as given: Clay's corner
  /// steps, which its parts take by size (a checkbox and a tag
  /// [RawCorner.small], a control [RawCorner.medium], a group of rows, a
  /// card and a menu [RawCorner.large], a dialog and a sheet
  /// [RawCorner.extraLarge], a chart's bars [RawCorner.extraSmall]), and the
  /// [RawShapeScheme.depth] of its relief: how soft and far its shadows
  /// fall, how deep its light and shade reach in, how far a press sinks.
  /// Round parts (a radio, a switch's ball, a chip, the dock's places) stay
  /// stadiums and circles, and the dock's corners follow its places'.
  /// Clay draws no lines, so it opens no stroke.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(depth: 1.25))
  /// ```
  final RawShapeScheme shapeScheme;

  /// The surface every word is set in, with its cap height: Clay's Rubik
  /// ([rubik]) unless given. Every label and title is centred by its
  /// capitals on its pill (`RawCapCenter`); a surface of the app's own gives
  /// its `capHeight` (or `RawTypeface.fromAsset` reads it from the font),
  /// else Clay's 0.70 stands.
  ///
  /// ```dart
  /// ClayThemeData.from(accent: const Color(0xFF2F9E8F), typeface: const RawTypeface(family: 'Nunito', capHeight: 0.705))
  /// ```
  final RawTypeface typeface;

  /// Clay's surface: Rubik, bundled, its capitals 0.70 of its size.
  static const RawTypeface rubik = RawTypeface(
    family: clayFontFamily,
    package: clayFontPackage,
    capHeight: clayCapHeightFactor,
  );

  /// The capitals of [typeface] as a fraction of its size: its own
  /// `capHeight`, else Rubik's.
  double get capHeightFactor => typeface.capHeight ?? clayCapHeightFactor;

  /// The glyphs Clay's parts draw by role (a close, a check, the chevrons,
  /// search, a calendar, the sort marks, a grip, a field's reveal, a state's
  /// mark): Lucide's by default ([lucide]). `glyphs.merge` swaps a few, any
  /// widget a role.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(glyphs: ClayThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close: Icons.close})))
  /// ```
  final RawGlyphs glyphs;

  /// Clay's motion tokens: a press, a lift, a slide, a colour and a panel
  /// ([ClayMotion.standard]; [ClayMotion.off] for none).
  final ClayMotion motion;

  /// An app's own tokens on Clay's theme, found by type ([extension]),
  /// lerped with the theme.
  final RawThemeExtensions extensions;

  /// The app's extension of type [T] on this theme, or null.
  T? extension<T>() => extensions.get<T>();

  /// Clay's glyphs: Lucide's, by role.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.chevronRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loader,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    ClayGlyph.pull: LucideIcons.arrowDown,
    ClayGlyph.dateRange: LucideIcons.calendarRange,
    ClayGlyph.attach: LucideIcons.paperclip,
    ClayGlyph.file: LucideIcons.file,
    ClayGlyph.image: LucideIcons.image,
    ClayGlyph.empty: LucideIcons.inbox,
    ClayGlyph.offline: LucideIcons.cloudOff,
  });

  /// The least a finger and a pointer can hit, in every part (ui_core's
  /// [RawTapTargetScope]): 40 by 40 for a finger, 24 by 24 for a pointer
  /// unless given, as ui_core's defaults.
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(tapTargets: const RawTapTargets(touch: Size(48, 48)))
  /// ```
  final RawTapTargets tapTargets;

  /// How strong the light, the shade and the shadow of every part are, and
  /// how soft: [ClayRelief.standard] unless given.
  final ClayRelief relief;

  /// The finish of every part: [ClaySheen.satin] unless given.
  final ClaySheen sheen;

  /// The colour of every drop shadow: [ClayShadowTint.ofFill] unless given.
  final ClayShadowTint shadowTint;

  /// Where the light falls from: [ClayLight.topStart] unless given.
  final ClayLight light;

  /// What a press does to a raised part: [ClayPress.sink] unless given.
  final ClayPress press;

  /// A line round every piece of clay, drawn inside its edge: none unless
  /// given (Clay draws no lines; a paper cut-out look may want one).
  ///
  /// ```dart
  /// ClayThemeData.clay(Brightness.light).copyWith(edge: const BorderSide(color: Color(0x33000000)))
  /// ```
  final BorderSide edge;

  /// Clay's own shapes: continuous corners (a rounded superellipse, so a
  /// corner flows into its side with no join) of 6, 9, 16, 24 and 32, and
  /// its relief at 1.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      style: RawCornerStyle.continuous,
      extraSmall: 6,
      small: 9,
      medium: 16,
      large: 24,
      extraLarge: 32,
    ),
    depth: 1,
  );

  /// Every `ClayButton`'s style.
  final ClayStyle? buttonStyle;

  /// Every `ClayButton.filled`'s style.
  final ClayStyle? filledButtonStyle;

  /// Every `ClayButton.text`'s style.
  final ClayStyle? textButtonStyle;

  /// Every `ClayIconButton`'s style.
  final ClayStyle? iconButtonStyle;

  /// Every `ClayTextField`'s style.
  final ClayStyle? textFieldStyle;

  /// Every `ClaySelect`'s style.
  final ClayStyle? selectStyle;

  /// Every `ClayCheckbox`'s style.
  final ClayStyle? checkboxStyle;

  /// Every `ClayRadio`'s style.
  final ClayStyle? radioStyle;

  /// Every `ClaySwitch`'s style.
  final ClayStyle? switchStyle;

  /// Every `ClaySegmentedButton`'s style.
  final ClayStyle? segmentedButtonStyle;

  /// Every `ClayChip`'s style.
  final ClayStyle? chipStyle;

  /// Every `ClayListTile`'s style.
  final ClayStyle? listTileStyle;

  /// Every `ClayGroup`'s style.
  final ClayStyle? groupStyle;

  /// Every `ClayCard`'s style.
  final ClayStyle? cardStyle;

  /// Every `ClaySectionHeader`'s style.
  final ClayStyle? sectionHeaderStyle;

  /// Every `ClayTabBar`'s style.
  final ClayStyle? tabBarStyle;

  /// Every `ClayTopBar`'s style.
  final ClayStyle? topBarStyle;

  /// Every `ClayNavigationBar`'s style.
  final ClayStyle? navigationBarStyle;

  /// Every `ClayNavigationRail`'s style.
  final ClayStyle? navigationRailStyle;

  /// Every `ClaySidebar`'s style.
  final ClayStyle? sidebarStyle;

  /// Every `ClayDialog`'s style.
  final ClayStyle? dialogStyle;

  /// Every bottom sheet's style.
  final ClayStyle? sheetStyle;

  /// Every menu's and open list's style.
  final ClayStyle? menuStyle;

  /// Every toast's style.
  final ClayStyle? toastStyle;

  /// Every progress ring's and bar's style.
  final ClayStyle? progressStyle;

  /// Every button group's style.
  final ClayStyle? buttonGroupStyle;

  /// Every toggle group's style.
  final ClayStyle? toggleGroupStyle;

  /// Every split key's style.
  final ClayStyle? splitButtonStyle;

  /// Every link's style.
  final ClayStyle? linkStyle;

  /// Every keycap's style.
  final ClayStyle? kbdStyle;

  /// Every search field's style.
  final ClayStyle? searchFieldStyle;

  /// Every input group's style.
  final ClayStyle? inputGroupStyle;

  /// Every one-time code's cups' style.
  final ClayStyle? otpFieldStyle;

  /// Every number field's style.
  final ClayStyle? numberFieldStyle;

  /// Every combobox's style.
  final ClayStyle? comboboxStyle;

  /// Every tag input's style.
  final ClayStyle? tagInputStyle;

  /// Every slider's style: fill the run, foreground the ball.
  final ClayStyle? sliderStyle;

  /// Every rating's style: fill the stars given.
  final ClayStyle? ratingStyle;

  /// Every file tray's style.
  final ClayStyle? fileDropStyle;

  /// Every calendar's style: fill the chosen day's ball.
  final ClayStyle? calendarStyle;

  /// Every time field's style.
  final ClayStyle? timeFieldStyle;

  /// Every breadcrumb's style: foreground the current place.
  final ClayStyle? breadcrumbStyle;

  /// Every pagination's style: fill the current page.
  final ClayStyle? paginationStyle;

  /// Every step bar's style: fill the steps done.
  final ClayStyle? stepProgressStyle;

  /// Every set of page dots' style: fill the current dot.
  final ClayStyle? pageDotsStyle;

  /// Every menu bar's style: fill the slab.
  final ClayStyle? menuBarStyle;

  /// Every command palette's style.
  final ClayStyle? commandPaletteStyle;

  /// Every popover's and hover card's style.
  final ClayStyle? popoverStyle;

  /// Every tooltip's style: fill the slab.
  final ClayStyle? tooltipStyle;

  /// Every data table's style: fill the card; under selected, a chosen row's dent.
  final ClayStyle? dataTableStyle;

  /// Every scroll area's style: fill the thumb.
  final ClayStyle? scrollAreaStyle;

  /// Every split view's style: fill the grip.
  final ClayStyle? splitViewStyle;

  /// Every tree's style: fill the chosen row's dent.
  final ClayStyle? treeStyle;

  /// Every icon tile's style.
  final ClayStyle? iconTileStyle;

  /// Every disclosure's style.
  final ClayStyle? disclosureStyle;

  /// Every plain table's style.
  final ClayStyle? tableStyle;

  /// Every timeline's style.
  final ClayStyle? timelineStyle;

  /// Every avatar's style.
  final ClayStyle? avatarStyle;

  /// Every count badge's style.
  final ClayStyle? badgeStyle;

  /// Every tag's style.
  final ClayStyle? tagStyle;

  /// Every meter's style.
  final ClayStyle? meterStyle;

  /// Every banner's style.
  final ClayStyle? bannerStyle;

  /// Every state view's style.
  final ClayStyle? stateViewStyle;

  /// Every line chart's style.
  final ClayStyle? lineChartStyle;

  /// Every area chart's style.
  final ClayStyle? areaChartStyle;

  /// Every bar chart's style.
  final ClayStyle? barChartStyle;

  /// Every pie chart's style.
  final ClayStyle? pieChartStyle;

  /// Every sparkline's style.
  final ClayStyle? sparklineStyle;

  /// Every date field's style.
  final ClayStyle? datePickerStyle;

  /// Every date-range field's style.
  final ClayStyle? dateRangePickerStyle;

  /// Every wheel's style.
  final ClayStyle? wheelPickerStyle;

  /// Every time picker's style.
  final ClayStyle? timePickerStyle;

  /// Every colour picker's style.
  final ClayStyle? colorPickerStyle;

  /// Every carousel's style.
  final ClayStyle? carouselStyle;

  /// Every reorderable list's style.
  final ClayStyle? reorderableListStyle;

  /// Every swipe row's style.
  final ClayStyle? swipeRowStyle;

  /// Every pull-to-refresh's style.
  final ClayStyle? pullToRefreshStyle;

  /// Every description list's style.
  final ClayStyle? descriptionListStyle;

  /// Every avatar group's style.
  final ClayStyle? avatarGroupStyle;

  /// Every media frame's style.
  final ClayStyle? mediaStyle;

  /// Every skeleton's style.
  final ClayStyle? skeletonStyle;

  /// Every form field's style.
  final ClayStyle? formFieldStyle;

  /// Every spinner's style.
  final ClayStyle? spinnerStyle;

  /// Every groove's style.
  final ClayStyle? grooveStyle;

  /// Every scaffold's style.
  final ClayStyle? scaffoldStyle;

  /// Every context menu's style.
  final ClayStyle? contextMenuStyle;

  /// Every field label's style.
  final ClayStyle? fieldLabelStyle;

  /// Every field message's style.
  final ClayStyle? fieldMessageStyle;

  /// Day or night.
  Brightness get brightness => colors.brightness;

  /// A control's height at this [density].
  double get controlHeight =>
      density.height(ClayMetrics.controlHeight, least: 16);

  /// A list row's least height at this [density].
  double get rowHeight => density.height(ClayMetrics.rowHeight, least: 16);

  /// A copy with the given fields changed.
  ClayThemeData copyWith({
    ClayColors? colors,
    ClayTextTheme? textTheme,
    ClayDensity? density,
    RawShapeScheme? shapeScheme,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    ClayMotion? motion,
    RawThemeExtensions? extensions,
    RawTapTargets? tapTargets,
    ClayRelief? relief,
    ClaySheen? sheen,
    ClayShadowTint? shadowTint,
    ClayLight? light,
    ClayPress? press,
    BorderSide? edge,
    ClayStyle? buttonStyle,
    ClayStyle? filledButtonStyle,
    ClayStyle? textButtonStyle,
    ClayStyle? iconButtonStyle,
    ClayStyle? textFieldStyle,
    ClayStyle? selectStyle,
    ClayStyle? checkboxStyle,
    ClayStyle? radioStyle,
    ClayStyle? switchStyle,
    ClayStyle? segmentedButtonStyle,
    ClayStyle? chipStyle,
    ClayStyle? listTileStyle,
    ClayStyle? groupStyle,
    ClayStyle? cardStyle,
    ClayStyle? sectionHeaderStyle,
    ClayStyle? tabBarStyle,
    ClayStyle? topBarStyle,
    ClayStyle? navigationBarStyle,
    ClayStyle? navigationRailStyle,
    ClayStyle? sidebarStyle,
    ClayStyle? dialogStyle,
    ClayStyle? sheetStyle,
    ClayStyle? menuStyle,
    ClayStyle? toastStyle,
    ClayStyle? progressStyle,
    ClayStyle? buttonGroupStyle,
    ClayStyle? toggleGroupStyle,
    ClayStyle? splitButtonStyle,
    ClayStyle? linkStyle,
    ClayStyle? kbdStyle,
    ClayStyle? searchFieldStyle,
    ClayStyle? inputGroupStyle,
    ClayStyle? otpFieldStyle,
    ClayStyle? numberFieldStyle,
    ClayStyle? comboboxStyle,
    ClayStyle? tagInputStyle,
    ClayStyle? sliderStyle,
    ClayStyle? ratingStyle,
    ClayStyle? fileDropStyle,
    ClayStyle? calendarStyle,
    ClayStyle? timeFieldStyle,
    ClayStyle? breadcrumbStyle,
    ClayStyle? paginationStyle,
    ClayStyle? stepProgressStyle,
    ClayStyle? pageDotsStyle,
    ClayStyle? menuBarStyle,
    ClayStyle? commandPaletteStyle,
    ClayStyle? popoverStyle,
    ClayStyle? tooltipStyle,
    ClayStyle? dataTableStyle,
    ClayStyle? scrollAreaStyle,
    ClayStyle? splitViewStyle,
    ClayStyle? treeStyle,
    ClayStyle? iconTileStyle,
    ClayStyle? disclosureStyle,
    ClayStyle? tableStyle,
    ClayStyle? timelineStyle,
    ClayStyle? avatarStyle,
    ClayStyle? badgeStyle,
    ClayStyle? tagStyle,
    ClayStyle? meterStyle,
    ClayStyle? bannerStyle,
    ClayStyle? stateViewStyle,
    ClayStyle? lineChartStyle,
    ClayStyle? areaChartStyle,
    ClayStyle? barChartStyle,
    ClayStyle? pieChartStyle,
    ClayStyle? sparklineStyle,
    ClayStyle? datePickerStyle,
    ClayStyle? dateRangePickerStyle,
    ClayStyle? wheelPickerStyle,
    ClayStyle? timePickerStyle,
    ClayStyle? colorPickerStyle,
    ClayStyle? carouselStyle,
    ClayStyle? reorderableListStyle,
    ClayStyle? swipeRowStyle,
    ClayStyle? pullToRefreshStyle,
    ClayStyle? descriptionListStyle,
    ClayStyle? avatarGroupStyle,
    ClayStyle? mediaStyle,
    ClayStyle? skeletonStyle,
    ClayStyle? formFieldStyle,
    ClayStyle? spinnerStyle,
    ClayStyle? grooveStyle,
    ClayStyle? scaffoldStyle,
    ClayStyle? contextMenuStyle,
    ClayStyle? fieldLabelStyle,
    ClayStyle? fieldMessageStyle,
  }) => ClayThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (typeface == null
            ? this.textTheme
            : this.textTheme.inTypeface(typeface)),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    typeface: typeface ?? this.typeface,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    tapTargets: tapTargets ?? this.tapTargets,
    relief: relief ?? this.relief,
    sheen: sheen ?? this.sheen,
    shadowTint: shadowTint ?? this.shadowTint,
    light: light ?? this.light,
    press: press ?? this.press,
    edge: edge ?? this.edge,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    groupStyle: groupStyle ?? this.groupStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    topBarStyle: topBarStyle ?? this.topBarStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    sidebarStyle: sidebarStyle ?? this.sidebarStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    searchFieldStyle: searchFieldStyle ?? this.searchFieldStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileDropStyle: fileDropStyle ?? this.fileDropStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    iconTileStyle: iconTileStyle ?? this.iconTileStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    stateViewStyle: stateViewStyle ?? this.stateViewStyle,
    lineChartStyle: lineChartStyle ?? this.lineChartStyle,
    areaChartStyle: areaChartStyle ?? this.areaChartStyle,
    barChartStyle: barChartStyle ?? this.barChartStyle,
    pieChartStyle: pieChartStyle ?? this.pieChartStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    dateRangePickerStyle: dateRangePickerStyle ?? this.dateRangePickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeRowStyle: swipeRowStyle ?? this.swipeRowStyle,
    pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    avatarGroupStyle: avatarGroupStyle ?? this.avatarGroupStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    formFieldStyle: formFieldStyle ?? this.formFieldStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    grooveStyle: grooveStyle ?? this.grooveStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    contextMenuStyle: contextMenuStyle ?? this.contextMenuStyle,
    fieldLabelStyle: fieldLabelStyle ?? this.fieldLabelStyle,
    fieldMessageStyle: fieldMessageStyle ?? this.fieldMessageStyle,
  );

  List<ClayStyle?> get _styles => [
    buttonStyle,
    filledButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    segmentedButtonStyle,
    chipStyle,
    listTileStyle,
    groupStyle,
    cardStyle,
    sectionHeaderStyle,
    tabBarStyle,
    topBarStyle,
    navigationBarStyle,
    navigationRailStyle,
    sidebarStyle,
    dialogStyle,
    sheetStyle,
    menuStyle,
    toastStyle,
    progressStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    searchFieldStyle,
    inputGroupStyle,
    otpFieldStyle,
    numberFieldStyle,
    comboboxStyle,
    tagInputStyle,
    sliderStyle,
    ratingStyle,
    fileDropStyle,
    calendarStyle,
    timeFieldStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    popoverStyle,
    tooltipStyle,
    dataTableStyle,
    scrollAreaStyle,
    splitViewStyle,
    treeStyle,
    iconTileStyle,
    disclosureStyle,
    tableStyle,
    timelineStyle,
    avatarStyle,
    badgeStyle,
    tagStyle,
    meterStyle,
    bannerStyle,
    stateViewStyle,
    lineChartStyle,
    areaChartStyle,
    barChartStyle,
    pieChartStyle,
    sparklineStyle,
    datePickerStyle,
    dateRangePickerStyle,
    wheelPickerStyle,
    timePickerStyle,
    colorPickerStyle,
    carouselStyle,
    reorderableListStyle,
    swipeRowStyle,
    pullToRefreshStyle,
    descriptionListStyle,
    avatarGroupStyle,
    mediaStyle,
    skeletonStyle,
    formFieldStyle,
    spinnerStyle,
    grooveStyle,
    scaffoldStyle,
    contextMenuStyle,
    fieldLabelStyle,
    fieldMessageStyle,
  ];

  static const List<String> _styleNames = [
    'buttonStyle',
    'filledButtonStyle',
    'textButtonStyle',
    'iconButtonStyle',
    'textFieldStyle',
    'selectStyle',
    'checkboxStyle',
    'radioStyle',
    'switchStyle',
    'segmentedButtonStyle',
    'chipStyle',
    'listTileStyle',
    'groupStyle',
    'cardStyle',
    'sectionHeaderStyle',
    'tabBarStyle',
    'topBarStyle',
    'navigationBarStyle',
    'navigationRailStyle',
    'sidebarStyle',
    'dialogStyle',
    'sheetStyle',
    'menuStyle',
    'toastStyle',
    'progressStyle',
    'buttonGroupStyle',
    'toggleGroupStyle',
    'splitButtonStyle',
    'linkStyle',
    'kbdStyle',
    'searchFieldStyle',
    'inputGroupStyle',
    'otpFieldStyle',
    'numberFieldStyle',
    'comboboxStyle',
    'tagInputStyle',
    'sliderStyle',
    'ratingStyle',
    'fileDropStyle',
    'calendarStyle',
    'timeFieldStyle',
    'breadcrumbStyle',
    'paginationStyle',
    'stepProgressStyle',
    'pageDotsStyle',
    'menuBarStyle',
    'commandPaletteStyle',
    'popoverStyle',
    'tooltipStyle',
    'dataTableStyle',
    'scrollAreaStyle',
    'splitViewStyle',
    'treeStyle',
    'iconTileStyle',
    'disclosureStyle',
    'tableStyle',
    'timelineStyle',
    'avatarStyle',
    'badgeStyle',
    'tagStyle',
    'meterStyle',
    'bannerStyle',
    'stateViewStyle',
    'lineChartStyle',
    'areaChartStyle',
    'barChartStyle',
    'pieChartStyle',
    'sparklineStyle',
    'datePickerStyle',
    'dateRangePickerStyle',
    'wheelPickerStyle',
    'timePickerStyle',
    'colorPickerStyle',
    'carouselStyle',
    'reorderableListStyle',
    'swipeRowStyle',
    'pullToRefreshStyle',
    'descriptionListStyle',
    'avatarGroupStyle',
    'mediaStyle',
    'skeletonStyle',
    'formFieldStyle',
    'spinnerStyle',
    'grooveStyle',
    'scaffoldStyle',
    'contextMenuStyle',
    'fieldLabelStyle',
    'fieldMessageStyle',
  ];

  /// Between [a] and [b]: colours, type and density move; a part's style
  /// changes at the middle.
  static ClayThemeData lerp(ClayThemeData a, ClayThemeData b, double t) {
    if (identical(a, b)) return a;
    final s = t < 0.5 ? a : b;
    return s.copyWith(
      colors: ClayColors.lerp(a.colors, b.colors, t),
      textTheme: ClayTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: ClayDensity.lerp(a.density, b.density, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: ClayMotion.lerp(a.motion, b.motion, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      relief: ClayRelief.lerp(a.relief, b.relief, t),
      sheen: ClaySheen.lerp(a.sheen, b.sheen, t),
      shadowTint: ClayShadowTint.lerp(a.shadowTint, b.shadowTint, t),
      light: ClayLight.lerp(a.light, b.light, t),
      press: t < 0.5 ? a.press : b.press,
      edge: BorderSide.lerp(a.edge, b.edge, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ClayThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.typeface == typeface &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      other.tapTargets == tapTargets &&
      other.relief == relief &&
      other.sheen == sheen &&
      other.shadowTint == shadowTint &&
      other.light == light &&
      other.press == press &&
      other.edge == edge &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    typeface,
    glyphs,
    motion,
    extensions,
    tapTargets,
    relief,
    sheen,
    shadowTint,
    light,
    press,
    edge,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ClayColors>('colors', colors))
      ..add(DiagnosticsProperty<ClayTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<ClayDensity>('density', density))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: rubik,
        ),
      )
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<ClayMotion>('motion', motion))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions))
      ..add(
        DiagnosticsProperty<RawTapTargets>(
          'tapTargets',
          tapTargets,
          defaultValue: RawTapTargets.fallback,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayRelief>(
          'relief',
          relief,
          defaultValue: ClayRelief.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<ClaySheen>(
          'sheen',
          sheen,
          defaultValue: ClaySheen.satin,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayShadowTint>(
          'shadowTint',
          shadowTint,
          defaultValue: ClayShadowTint.ofFill,
        ),
      )
      ..add(
        DiagnosticsProperty<ClayLight>(
          'light',
          light,
          defaultValue: ClayLight.topStart,
        ),
      )
      ..add(
        EnumProperty<ClayPress>('press', press, defaultValue: ClayPress.sink),
      )
      ..add(
        DiagnosticsProperty<BorderSide>(
          'edge',
          edge,
          defaultValue: BorderSide.none,
        ),
      );
    for (final (i, s) in _styles.indexed) {
      properties.add(
        DiagnosticsProperty<ClayStyle>(_styleNames[i], s, defaultValue: null),
      );
    }
  }
}

/// Clay's theme for [child] and everything below: its colours, type,
/// density, minimum tap targets, spacing grid, the Material theme its parts draw with
/// inside (no text colour, no splash, the look's own selection), and the text for
/// everything below. Put it once in an app's `builder:`, above the
/// navigator, with a `ClayToaster` inside it.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: clayPageTransitions)), builder: (context, child) => ClayTheme(data: ClayThemeData.clay(Brightness.light), child: ClayToaster(child: child!)), home: const Placeholder())
/// ```
class ClayTheme extends StatelessWidget {
  /// [data] for [child] and everything below it.
  const ClayTheme({super.key, required this.data, required this.child});

  /// The theme.
  final ClayThemeData data;

  /// What the theme is for.
  final Widget child;

  static final ClayThemeData _fallback = ClayThemeData.light();

  /// The theme above [context], or Clay in light mode when there is none.
  static ClayThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static ClayThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedClayTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final base = _bridges[data] ??= _materialUnder(data);
    // An app's own choice of page transitions stays; Flutter's default
    // becomes Clay's.
    final host = Theme.of(context).pageTransitionsTheme;
    final material = host == const PageTransitionsTheme()
        ? base
        : base.copyWith(pageTransitionsTheme: host);
    Widget under = _InheritedClayTheme(
      theme: this,
      child: Theme(
        data: material,
        // Clay's own thin bar on a desktop, never Material's or Flutter's grey
        // one, whatever app widget hosts it.
        child: ScrollConfiguration(
          behavior: ClayScrollBehavior(colors.textSecondary),
          child: RawTypefaceScope(
            typefaces: [data.typeface],
            child: RawSpacingScope(
              // Clay keeps ui_core's 4 px grid.
              spacing: RawSpacing.fallback,
              child: RawTapTargetScope(
                targets: data.tapTargets,
                child: DefaultSelectionStyle(
                  cursorColor: colors.accentText,
                  selectionColor: colors.accent.withValues(alpha: 0.32),
                  child: IconTheme(
                    data: IconThemeData(color: colors.text, size: 20),
                    child: DefaultTextStyle(
                      style: data.textTheme.body,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Clay's text field asks for the words of the Material library it is
    // built on, and its menu on iOS for Cupertino's. An app with neither gets
    // Clay's own (English), never a throw; an app that has them keeps its
    // own.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              clayMaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              clayCupertinoWords,
          ];
    if (missing.isNotEmpty) {
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: missing,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    return under;
  }

  static final Expando<ThemeData> _bridges = Expando('ClayTheme bridges');

  static ThemeData _materialUnder(ClayThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: clayPageTransitions,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: colors.brightness,
        primary: colors.accentText,
        onPrimary: colors.onAccent,
        surface: colors.background,
        onSurface: colors.text,
        error: colors.dangerText,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accentText,
        selectionColor: colors.accent.withValues(alpha: 0.32),
        selectionHandleColor: colors.accentText,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayThemeData>('data', data));
  }
}

class _InheritedClayTheme extends InheritedTheme {
  const _InheritedClayTheme({required this.theme, required super.child});

  final ClayTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ClayTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedClayTheme old) =>
      theme.data != old.theme.data;
}

/// [ClayTheme] that moves to each new [data] over [duration], as
/// `AnimatedTheme` does: day to night, one accent to another. Under Reduce
/// Motion it changes at once.
class AnimatedClayTheme extends ImplicitlyAnimatedWidget {
  /// [child] under a theme that moves to [data].
  const AnimatedClayTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 220),
    super.onEnd,
  });

  /// The theme to arrive at.
  final ClayThemeData data;

  /// What the theme is for.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedClayTheme> createState() =>
      _AnimatedClayThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ClayThemeData>('data', data));
  }
}

class _AnimatedClayThemeState
    extends AnimatedWidgetBaseState<AnimatedClayTheme> {
  _ClayThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _ClayThemeTween(begin: value as ClayThemeData),
    ) as _ClayThemeTween?;
  }

  @override
  Widget build(BuildContext context) => ClayTheme(
    data: MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? widget.data
        : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _ClayThemeTween extends Tween<ClayThemeData> {
  _ClayThemeTween({super.begin});

  @override
  ClayThemeData lerp(double t) => ClayThemeData.lerp(begin!, end!, t);
}

/// Reads the [ClayThemeData] above a context as `context.clayTheme`.
extension ClayThemeContext on BuildContext {
  /// The [ClayThemeData] above this context ([ClayTheme.of]).
  ClayThemeData get clayTheme => ClayTheme.of(this);
}

/// Clay's page change on every platform, for an app's own `ThemeData`:
/// `PageTransitionsTheme(builders: clayPageTransitions)`. On iOS the swipe
/// from the screen's edge still pops a page, round Clay's own push.
const Map<TargetPlatform, PageTransitionsBuilder> clayPageTransitions = {
  TargetPlatform.android: ClayPageTransitionsBuilder(),
  TargetPlatform.fuchsia: ClayPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    ClayPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: ClayPageTransitionsBuilder(),
  TargetPlatform.macOS: ClayPageTransitionsBuilder(),
  TargetPlatform.windows: ClayPageTransitionsBuilder(),
};

/// How a scroll looks under Clay: a thin bar in [thumb] on a desktop (macOS,
/// Windows, Linux, a browser on one), the stretch on Android, and nothing of
/// Material's. [ClayTheme] installs it, so an app's own scroll views take it
/// under [ClayApp] and under any other app widget's host; a part that draws
/// its own bar (`ClayScrollArea`) turns this one off for its scroll view.
///
/// ```dart
/// ScrollConfiguration(behavior: ClayScrollBehavior(ClayTheme.of(context).colors.textSecondary), child: ListView(children: const [Text('Stoner')]))
/// ```
@immutable
class ClayScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const ClayScrollBehavior(this.thumb);

  /// The bar's colour, drawn at a little under half its strength.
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
      thumbColor: thumb.withValues(alpha: 0.45),
      thickness: 6,
      radius: const Radius.circular(3),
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
  bool shouldNotify(ClayScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
