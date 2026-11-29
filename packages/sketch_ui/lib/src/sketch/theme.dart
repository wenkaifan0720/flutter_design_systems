/// Sketch's theme: its paper and inks, its two hands, its measures, its
/// motion, its pencil (the shape scheme and how rough the line runs), and
/// the [SketchTheme] every app installs once in its `builder:`.
library;

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'effects.dart';
import 'fonts.dart';
import 'page_transitions.dart';

/// How one part of Sketch looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [SketchThemeData], then from the look's own default.
/// [RawStyle.fill] is the paper inside the line, [RawStyle.edge] the
/// line's colour, [RawStyle.foreground] the words.
///
/// ```dart
/// final wide = SketchStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef SketchStyle = RawStyle;

/// How tight Sketch's controls stand: ui_core's [RawDensity] under Sketch's
/// name. [RawDensity.standard] (a 44 px key), [RawDensity.comfortable] (40)
/// or [RawDensity.compact] (36). A control's tap target stays at the floor
/// whatever the density.
typedef SketchDensity = RawDensity;

/// The relative luminance contrast of [a] on [b], 1 to 21, as WCAG measures
/// it ([RawPalette.contrastRatio]).
///
/// ```dart
/// sketchContrast(colors.ink, colors.paper) >= 4.5
/// ```
double sketchContrast(Color a, Color b) => RawPalette.contrastRatio(a, b);

/// Sketch's paper and inks for one appearance.
///
/// By day: warm paper, a graphite pencil for every line, one ink (the
/// accent) for the main action, the focus scribble and what is chosen. By
/// night: soft dark paper under a lamp, pale pencil lines, a light ink.
/// Night is designed, not inverted: its paper is warm grey, never black,
/// and its accents are re-mixed to read on it.
///
/// ```dart
/// final night = SketchColors.preset('forest', Brightness.dark);
/// ```
@immutable
class SketchColors with Diagnosticable {
  /// Every ink given.
  const SketchColors({
    required this.brightness,
    required this.paper,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.hairline,
    required this.pencil,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.inkDisabled,
    required this.disabledFill,
    required this.scrim,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.info,
  });

  /// Day or night.
  final Brightness brightness;

  /// The page's paper.
  final Color paper;

  /// A sheet laid on the paper: a card, a side column, a bar.
  final Color surface;

  /// The brightest sheet: a switch's thumb, a menu.
  final Color raised;

  /// Paper pressed in: a field's floor, a segmented row's track.
  final Color sunk;

  /// The straight hairline between rows and under tabs: data stays neat.
  final Color hairline;

  /// The pencil: every drawn outline at rest.
  final Color pencil;

  /// The words.
  final Color ink;

  /// Words that step back: a row's second line, a section's name.
  final Color inkMuted;

  /// The line of a part that is off: under its words, as faint as a
  /// pencil line held back.
  final Color inkFaint;

  /// Words and marks of a part that is off: still 4.5:1 on [disabledFill]
  /// and on every paper, the state told by the muted fill and the single
  /// faint line instead.
  final Color inkDisabled;

  /// The paper inside a part that is off.
  final Color disabledFill;

  /// What dims the page under a dialog or a sheet.
  final Color scrim;

  /// The one ink: the main action, the focus scribble, what is chosen.
  final Color accent;

  /// Words on the accent.
  final Color onAccent;

  /// Done, saved, read.
  final Color success;

  /// Needs a look.
  final Color warning;

  /// A loss, an error.
  final Color danger;

  /// Words on [danger].
  final Color onDanger;

  /// A note, for information.
  final Color info;

  /// The accent under a finger: darker by day, toward [onAccent] by night.
  Color get accentPressed => brightness == Brightness.light
      ? Color.lerp(accent, const Color(0xFF000000), 0.38)!
      : Color.lerp(accent, onAccent, 0.28)!;

  /// [danger] under a finger.
  Color get dangerPressed => brightness == Brightness.light
      ? Color.lerp(danger, const Color(0xFF000000), 0.3)!
      : Color.lerp(danger, onDanger, 0.28)!;

  /// The accent under a pointer: halfway to [accentPressed].
  Color get accentHovered => mix(accentPressed, 0.5, accent);

  /// [danger] under a pointer: halfway to [dangerPressed].
  Color get dangerHovered => mix(dangerPressed, 0.5, danger);

  /// The faint graphite wash under a pointer: under 3:1 on purpose, as a
  /// state layer is; the part's own line still marks it.
  Color get hoverWash => pencil.withValues(alpha: 0.07);

  /// The deeper wash under a finger.
  Color get pressWash => pencil.withValues(alpha: 0.14);

  /// [tone] mixed [share] over [under], as CSS's `color-mix`.
  static Color mix(Color tone, double share, Color under) =>
      Color.lerp(under, tone, share)!;

  /// The palettes by name, each by day and by night: `blue` (the default),
  /// `graphite`, `indigo`, `sepia`, `forest` and `plum`.
  ///
  /// ```dart
  /// SketchColors.preset('sepia', Brightness.light)
  /// ```
  static SketchColors preset(String name, Brightness brightness) {
    final p = _palettes[name];
    assert(p != null, 'Sketch has no palette $name.');
    final palette = p ?? _palettes['blue']!;
    return brightness == Brightness.light ? palette.$1 : palette.$2;
  }

  /// A brand's Sketch: the paper and pencil of the look, the main ink in
  /// [accent] (words on it in [onAccent], else white or near-black, which
  /// reads better).
  ///
  /// ```dart
  /// SketchColors.from(brightness: Brightness.light, accent: const Color(0xFF0F766E))
  /// ```
  factory SketchColors.from({
    required Brightness brightness,
    Color? accent,
    Color? onAccent,
  }) {
    final base = preset('blue', brightness);
    if (accent == null) return base;
    final on =
        onAccent ??
        (sketchContrast(const Color(0xFFFFFFFF), accent) >=
                sketchContrast(const Color(0xFF15161A), accent)
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF15161A));
    return base.copyWith(accent: accent, onAccent: on);
  }

  static const _day = SketchColors(
    brightness: Brightness.light,
    paper: Color(0xFFF6F4EE),
    surface: Color(0xFFFCFBF7),
    raised: Color(0xFFFFFFFF),
    sunk: Color(0xFFFBFAF6),
    hairline: Color(0xFFD9D5CB),
    pencil: Color(0xFF625E56),
    ink: Color(0xFF202124),
    inkMuted: Color(0xFF57544D),
    inkFaint: Color(0xFF9C978C),
    inkDisabled: Color(0xFF6A6762),
    disabledFill: Color(0xFFEBE8E1),
    scrim: Color(0x661E1C18),
    accent: Color(0xFF2453C0),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF23743E),
    warning: Color(0xFF965700),
    danger: Color(0xFFBF3128),
    onDanger: Color(0xFFFFFFFF),
    info: Color(0xFF0D6F86),
  );

  static const _night = SketchColors(
    brightness: Brightness.dark,
    paper: Color(0xFF1C1D20),
    surface: Color(0xFF222327),
    raised: Color(0xFF292A2F),
    sunk: Color(0xFF1F2023),
    hairline: Color(0xFF3A3B40),
    pencil: Color(0xFFB7B4AC),
    ink: Color(0xFFECEBE6),
    inkMuted: Color(0xFFAEACA4),
    inkFaint: Color(0xFF6E6D68),
    inkDisabled: Color(0xFF95948F),
    disabledFill: Color(0xFF2A2B2F),
    scrim: Color(0x99000000),
    accent: Color(0xFF94B5FF),
    onAccent: Color(0xFF0E1424),
    success: Color(0xFF7FD49A),
    warning: Color(0xFFF0C35A),
    danger: Color(0xFFFF8A7A),
    onDanger: Color(0xFF2A0905),
    info: Color(0xFF6FD2E6),
  );

  static final Map<String, (SketchColors, SketchColors)> _palettes = {
    'blue': (_day, _night),
    'graphite': (
      _day.copyWith(
        accent: const Color(0xFF2B2B2E),
        info: const Color(0xFF2A5DB0),
      ),
      _night.copyWith(
        accent: const Color(0xFFEEEDE8),
        onAccent: const Color(0xFF17181A),
        info: const Color(0xFF8AB4FF),
      ),
    ),
    'indigo': (
      _day.copyWith(accent: const Color(0xFF4136A8)),
      _night.copyWith(
        accent: const Color(0xFFB3ADFF),
        onAccent: const Color(0xFF15123A),
      ),
    ),
    'sepia': (
      _day.copyWith(
        accent: const Color(0xFF8A4916),
        warning: const Color(0xFF806A00),
      ),
      _night.copyWith(
        accent: const Color(0xFFE9B07F),
        onAccent: const Color(0xFF2A1606),
        warning: const Color(0xFFEFE06A),
      ),
    ),
    'forest': (
      _day.copyWith(
        accent: const Color(0xFF2B6A3B),
        success: const Color(0xFF5D7A12),
      ),
      _night.copyWith(
        accent: const Color(0xFF93D6A2),
        onAccent: const Color(0xFF0C2414),
        success: const Color(0xFFC7DC6A),
      ),
    ),
    'plum': (
      _day.copyWith(
        accent: const Color(0xFF8A2F73),
        danger: const Color(0xFFC2410C),
      ),
      _night.copyWith(
        accent: const Color(0xFFEDA2DD),
        onAccent: const Color(0xFF2C0B25),
        danger: const Color(0xFFFF9A6A),
      ),
    ),
  };

  /// This with the inks given.
  SketchColors copyWith({
    Brightness? brightness,
    Color? paper,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? hairline,
    Color? pencil,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? inkDisabled,
    Color? disabledFill,
    Color? scrim,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? info,
  }) => SketchColors(
    brightness: brightness ?? this.brightness,
    paper: paper ?? this.paper,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    sunk: sunk ?? this.sunk,
    hairline: hairline ?? this.hairline,
    pencil: pencil ?? this.pencil,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    inkDisabled: inkDisabled ?? this.inkDisabled,
    disabledFill: disabledFill ?? this.disabledFill,
    scrim: scrim ?? this.scrim,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    info: info ?? this.info,
  );

  /// Between [a] and [b] at [t].
  static SketchColors lerp(SketchColors a, SketchColors b, double t) {
    if (identical(a, b)) return a;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return SketchColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      paper: l(a.paper, b.paper),
      surface: l(a.surface, b.surface),
      raised: l(a.raised, b.raised),
      sunk: l(a.sunk, b.sunk),
      hairline: l(a.hairline, b.hairline),
      pencil: l(a.pencil, b.pencil),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkFaint: l(a.inkFaint, b.inkFaint),
      inkDisabled: l(a.inkDisabled, b.inkDisabled),
      disabledFill: l(a.disabledFill, b.disabledFill),
      scrim: l(a.scrim, b.scrim),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      info: l(a.info, b.info),
    );
  }

  List<Object> get _props => [
    brightness,
    paper,
    surface,
    raised,
    sunk,
    hairline,
    pencil,
    ink,
    inkMuted,
    inkFaint,
    inkDisabled,
    disabledFill,
    scrim,
    accent,
    onAccent,
    success,
    warning,
    danger,
    onDanger,
    info,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchColors && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('paper', paper))
      ..add(ColorProperty('pencil', pencil))
      ..add(ColorProperty('accent', accent));
  }
}

/// Sketch's type: two hands. [label], [title], [headline], [display],
/// [section] and [labelSmall] are the hand you scan (Caveat Bold); [body],
/// [bodySmall], [strong] and [figure] the calm hand you read (Shantell
/// Sans), [figure] with tabular numbers so columns align.
///
/// ```dart
/// Text('Shelf', style: SketchTheme.of(context).textTheme.headline)
/// ```
@immutable
class SketchTextTheme with Diagnosticable {
  /// Every style given.
  const SketchTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.section,
    required this.label,
    required this.labelSmall,
    required this.body,
    required this.bodySmall,
    required this.strong,
    required this.figure,
    this.handCapHeightFactor = sketchHandCapHeightFactor,
    this.textCapHeightFactor = sketchTextCapHeightFactor,
  });

  /// The look's two hands in [colors]: Caveat and Shantell Sans, or an
  /// app's own [fontFamily] for reading and [handFontFamily] for scanning
  /// (from [fontPackage] when bundled by a package). A label is set
  /// [handSizeAdjust] times its nominal size: 1.325 for Caveat, whose
  /// x-height is small, 1 for another face.
  factory SketchTextTheme.from(
    SketchColors colors, {
    String? fontFamily,
    String? handFontFamily,
    String? fontPackage,
    double? handSizeAdjust,
    double? handCapHeightFactor,
    double? textCapHeightFactor,
  }) {
    final ownText = fontFamily != null;
    final ownHand = handFontFamily != null;
    final textFamily = fontFamily ?? sketchTextFamily;
    final handFamily =
        handFontFamily ?? (ownText ? fontFamily : sketchHandFamily);
    final textPackage = ownText ? fontPackage : sketchFontPackage;
    final handPackage = ownHand || ownText ? fontPackage : sketchFontPackage;
    final adjust =
        handSizeAdjust ?? (ownHand || ownText ? 1.0 : sketchHandSizeAdjust);
    // A glyph Caveat lacks (Vietnamese's stacked marks) comes from the
    // reading hand; an Arabic letter, which neither hand draws, from Noto
    // Sans Arabic; anything else from the platform's face.
    final fallback = ownHand || ownText
        ? null
        : const [sketchTextFamily, sketchArabicFamily];
    final textFallback = ownText ? null : const [sketchArabicFamily];
    TextStyle hand(double size, double line, Color color) => TextStyle(
      fontFamily: handFamily,
      package: handPackage,
      fontFamilyFallback: fallback,
      fontSize: (size * adjust * 2).roundToDouble() / 2,
      height: line / (size * adjust),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    TextStyle text(
      double size,
      double line,
      Color color, [
      FontWeight w = FontWeight.w400,
    ]) => TextStyle(
      fontFamily: textFamily,
      package: textPackage,
      fontFamilyFallback: textFallback,
      fontSize: size,
      height: line / size,
      fontWeight: w,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
    return SketchTextTheme(
      display: hand(32, 48, colors.ink),
      headline: hand(24, 36, colors.ink),
      title: hand(20, 30, colors.ink),
      section: hand(17, 26, colors.inkMuted),
      label: hand(15, 24, colors.ink),
      labelSmall: hand(12.5, 20, colors.ink),
      body: text(16, 24, colors.ink),
      bodySmall: text(14, 20, colors.inkMuted),
      strong: text(16, 24, colors.ink, FontWeight.w700),
      figure: text(
        16,
        24,
        colors.ink,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      handCapHeightFactor:
          handCapHeightFactor ??
          (ownHand || ownText
              ? sketchTextCapHeightFactor
              : sketchHandCapHeightFactor),
      textCapHeightFactor: textCapHeightFactor ?? sketchTextCapHeightFactor,
    );
  }

  /// An overview's one big line.
  final TextStyle display;

  /// A page's name.
  final TextStyle headline;

  /// A card's, a dialog's or a top bar's name.
  final TextStyle title;

  /// A section's name over a group of rows, in the muted ink.
  final TextStyle section;

  /// A key's, a tab's, a place's or a field's words.
  final TextStyle label;

  /// A tag's or a phone bar's place's words.
  final TextStyle labelSmall;

  /// Words to read.
  final TextStyle body;

  /// A second line, help under a field, in the muted ink.
  final TextStyle bodySmall;

  /// Words to read, bold.
  final TextStyle strong;

  /// Numbers, tabular, so columns align.
  final TextStyle figure;

  /// The scanning hand's capitals over its size, for `RawCapCenter`.
  final double handCapHeightFactor;

  /// The reading hand's capitals over its size.
  final double textCapHeightFactor;

  /// Between [a] and [b] at [t].
  static SketchTextTheme lerp(SketchTextTheme a, SketchTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return SketchTextTheme(
      display: l(a.display, b.display),
      headline: l(a.headline, b.headline),
      title: l(a.title, b.title),
      section: l(a.section, b.section),
      label: l(a.label, b.label),
      labelSmall: l(a.labelSmall, b.labelSmall),
      body: l(a.body, b.body),
      bodySmall: l(a.bodySmall, b.bodySmall),
      strong: l(a.strong, b.strong),
      figure: l(a.figure, b.figure),
      handCapHeightFactor:
          a.handCapHeightFactor +
          (b.handCapHeightFactor - a.handCapHeightFactor) * t,
      textCapHeightFactor:
          a.textCapHeightFactor +
          (b.textCapHeightFactor - a.textCapHeightFactor) * t,
    );
  }

  List<Object> get _props => [
    display,
    headline,
    title,
    section,
    label,
    labelSmall,
    body,
    bodySmall,
    strong,
    figure,
    handCapHeightFactor,
    textCapHeightFactor,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchTextTheme && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}

/// Sketch's spacing, on a 4 px grid.
abstract final class SketchSpacing {
  /// 4.
  static const double tight = 4;

  /// 8.
  static const double small = 8;

  /// 12.
  static const double medium = 12;

  /// 16.
  static const double regular = 16;

  /// 24.
  static const double large = 24;

  /// 32.
  static const double huge = 32;

  /// 48.
  static const double section = 48;

  /// A page's margin for a window [width] wide: 16 on a phone, 24 on a
  /// tablet, 32 on a desk.
  static double pageMargin(double width) => width < 600
      ? regular
      : width < 1024
      ? large
      : huge;
}

/// Sketch's measures: its parts' heights and the pencil's.
abstract final class SketchMetrics {
  /// A key's height at the standard density.
  static const double buttonHeight = 44;

  /// A small key's.
  static const double smallButtonHeight = 36;

  /// A field's.
  static const double fieldHeight = 48;

  /// A tag's.
  static const double tagHeight = 24;

  /// A checkbox's and a radio's side.
  static const double checkSide = 20;

  /// A switch's track.
  static const Size switchSize = Size(50, 28);

  /// A switch's thumb.
  static const double switchThumb = 20;

  /// A slider's thumb.
  static const double sliderThumb = 18;

  /// A segmented row's height.
  static const double segmentedHeight = 40;

  /// The least room above and below a key's words inside its face (a key,
  /// a segment, a chip, a tab, a picker's box): at twice the text the face
  /// grows round the words instead of touching them.
  static const double labelInset = 6;

  /// A chip's height at the standard density (its touch target is 48).
  static const double chipHeight = 36;

  /// A tab's height, as Material's: room for the words, the focus scribble
  /// under them and the chosen tab's double rule, apart.
  static const double tabHeight = 48;

  /// The wash round a small control under a pointer or a finger, as
  /// Material's state layer: 40 across.
  static const double stateWash = 40;

  /// The most a line wobbles, in pixels.
  static const double maxWobble = 2.4;

  /// The most a line wobbles as a share of its part's short side: 4%, so a
  /// circle stays a circle and a small key a key.
  static const double wobbleShare = 0.04;

  /// How far a line runs past a square corner, at most.
  static const double overshoot = 3.4;

  /// The wobble for a part [size] at [share] of the look's
  /// ([SketchEffects.line]): at most [maxWobble] and [wobbleShare] of its
  /// short side.
  static double wobble(Size size, [double share = 1]) =>
      math.min(maxWobble, wobbleShare * size.shortestSide) *
      share.clamp(0.0, 1.0);

  /// The overshoot for a part [size] at [share] of the look's
  /// ([SketchEffects.past]): 12% of its short side at most.
  static double overshootFor(Size size, [double share = 1]) =>
      math.min(overshoot, 0.12 * size.shortestSide) * share.clamp(0.0, 1.0);
}

/// Sketch's motion: critically damped springs, calm; nothing bounces.
abstract final class SketchMotion {
  /// A key going down under a finger.
  static const ({double dampingRatio, double stiffness}) press = (
    dampingRatio: 1,
    stiffness: 1800,
  );

  /// A key coming back.
  static const ({double dampingRatio, double stiffness}) release = (
    dampingRatio: 1,
    stiffness: 900,
  );

  /// A state changing: a wash, a fill, a line's colour, a thumb sliding.
  static const ({double dampingRatio, double stiffness}) state = (
    dampingRatio: 1,
    stiffness: 700,
  );

  /// The focus scribble drawn on from the words' start: about 150 ms.
  static const ({double dampingRatio, double stiffness}) scribble = (
    dampingRatio: 1,
    stiffness: 900,
  );

  /// A dialog, a menu, a toast.
  static const ({double dampingRatio, double stiffness}) panel = (
    dampingRatio: 1,
    stiffness: 600,
  );

  /// A sheet sliding up.
  static const ({double dampingRatio, double stiffness}) sheet = (
    dampingRatio: 1,
    stiffness: 480,
  );
}

/// Sketch's shapes on ui_core's scheme. The pencil draws round regular
/// shapes; the corner steps are square by default and open in a narrow
/// band (a radius above 0 draws the line as a loop round a rounded box).
///
/// | Constant | Default | Band | Why |
/// |---|---|---|---|
/// | corner style | round | round | a pencil rounds; a bevel or notch reads as a cut, not a hand |
/// | extraSmall (tags, checkboxes) | 0 | 0 to 6 | a small part stays a box under its wobble |
/// | small (keys, fields, chips) | 0 | 0 to 8 | square corners carry the overshoot, the look's mark |
/// | medium (cards, segmented rows) | 0 | 0 to 12 | |
/// | large (dialogs, menus) | 0 | 0 to 16 | |
/// | extraLarge (sheets) | 0 | 0 to 16 | |
/// | full | half the short side | fixed | radios, switches and thumbs stay circles and pills |
/// | stroke | 1.5 | 1.2 to 2 | thinner reads as a hairline, thicker as a marker |
/// | depth | 0 | fixed 0 | paper has no relief: no shadows, no lift |
/// | corner freedom | per corner | per corner | a line goes round any corner; defaults stay symmetric |
///
/// [SketchThemeData.effects] scales the wobble and the overshoot down from
/// the look's: at its fullest the wobble is the most the look allows (2.4
/// px, 4% of the short side), so no setting draws an irregular shape.
abstract final class SketchShapes {
  /// Sketch's scheme: square corners, a 1.5 px line, no depth.
  static const RawShapeScheme scheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
    stroke: 1.5,
    depth: 0,
  );

  /// What Sketch's laws allow ([scheme]'s table).
  static const RawShapeLimits limits = RawShapeLimits(
    extraSmall: RawBand(0, 6),
    small: RawBand(0, 8),
    medium: RawBand(0, 12),
    large: RawBand(0, 16),
    extraLarge: RawBand(0, 16),
    stroke: RawBand(1.2, 2),
    depth: RawBand.fixed(0),
    // A drawn line goes round any regular shape, square corners or round,
    // so nothing in Sketch's laws holds the four corners together: an app
    // may give each its own step. The parts' own stay symmetric.
    cornerFreedom: RawCornerFreedom.perCorner,
  );
}

/// Sketch's whole theme: the inks, the hands, the density, the pencil (the
/// shape scheme), the [effects] an app may turn down, and a style for each
/// part.
///
/// [SketchThemeData.light] and [SketchThemeData.dark] are the blue
/// palette; [SketchThemeData.preset] gives any of the six;
/// [SketchThemeData.from] recolours the accent and sets an app's own faces.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.light(), child: child)
/// ```
@immutable
class SketchThemeData with Diagnosticable {
  /// Every setting given. [shapes] is held to [SketchShapes.limits].
  SketchThemeData({
    required this.colors,
    SketchTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme shapes = SketchShapes.scheme,
    this.effects = SketchEffects.full,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.toggleStyle,
    this.segmentedStyle,
    this.chipStyle,
    this.tabStyle,
    this.listTileStyle,
    this.cardStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.tagStyle,
    this.sliderStyle,
    this.progressStyle,
  }) : textTheme = textTheme ?? SketchTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapes = SketchShapes.limits.clamp(shapes, look: 'Sketch');

  /// The blue palette by day.
  factory SketchThemeData.light({RawDensity? density}) => SketchThemeData(
    colors: SketchColors.preset('blue', Brightness.light),
    density: density,
  );

  /// The blue palette by night.
  factory SketchThemeData.dark({RawDensity? density}) => SketchThemeData(
    colors: SketchColors.preset('blue', Brightness.dark),
    density: density,
  );

  /// [brightness]'s theme in the blue palette.
  factory SketchThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.light
      ? SketchThemeData.light(density: density)
      : SketchThemeData.dark(density: density);

  /// The palettes by name: `blue` (the default), `graphite`, `indigo`,
  /// `sepia`, `forest` and `plum`.
  static const List<String> presets = [
    'blue',
    'graphite',
    'indigo',
    'sepia',
    'forest',
    'plum',
  ];

  static const Map<String, String> _labels = {
    'blue': 'Blue',
    'graphite': 'Graphite',
    'indigo': 'Indigo ink',
    'sepia': 'Sepia',
    'forest': 'Forest',
    'plum': 'Plum',
  };

  /// The six palettes as ui_core's [RawNamedPalette]s, for an app's palette
  /// picker: each one's id is its preset's, its swatches its ink, its
  /// pencil and its paper, by day and by night. [SketchThemeData.preset]
  /// with the id gives its theme, and `SketchHost` takes one as its
  /// `palette`.
  ///
  /// ```dart
  /// SketchThemeData.preset(SketchThemeData.palettes[3].id, Brightness.dark)
  /// ```
  static final List<RawNamedPalette> palettes = [
    for (final id in presets)
      RawNamedPalette(
        id: id,
        label: _labels[id]!,
        swatches: _swatches(SketchColors.preset(id, Brightness.light)),
        darkSwatches: _swatches(SketchColors.preset(id, Brightness.dark)),
      ),
  ];

  static List<Color> _swatches(SketchColors c) => [c.accent, c.pencil, c.paper];

  /// The palette [name], one of [presets], for [brightness].
  ///
  /// ```dart
  /// SketchThemeData.preset('forest', Brightness.dark)
  /// ```
  factory SketchThemeData.preset(
    String name,
    Brightness brightness, {
    RawDensity? density,
  }) {
    assert(
      presets.contains(name),
      'Sketch has no preset $name; it offers ${presets.join(', ')}.',
    );
    return SketchThemeData(
      colors: SketchColors.preset(name, brightness),
      density: density,
    );
  }

  /// A brand's Sketch: its main ink in [accent], set in the app's own
  /// [fontFamily] (for reading) and [handFontFamily] (for scanning) when
  /// given. The drawn lines, the second pass and the hatching stay the
  /// look's whatever the faces.
  ///
  /// ```dart
  /// SketchThemeData.from(brightness: Brightness.light, accent: const Color(0xFF0F766E), fontFamily: 'Inter')
  /// ```
  factory SketchThemeData.from({
    required Brightness brightness,
    Color? accent,
    Color? onAccent,
    String? fontFamily,
    String? handFontFamily,
    String? fontPackage,
    RawDensity? density,
  }) {
    final colors = SketchColors.from(
      brightness: brightness,
      accent: accent,
      onAccent: onAccent,
    );
    return SketchThemeData(
      colors: colors,
      textTheme: fontFamily == null && handFontFamily == null
          ? null
          : SketchTextTheme.from(
              colors,
              fontFamily: fontFamily,
              handFontFamily: handFontFamily,
              fontPackage: fontPackage,
            ),
      density: density,
    );
  }

  /// The inks.
  final SketchColors colors;

  /// The hands.
  final SketchTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// The corner steps, the line's width and depth, held to
  /// [SketchShapes.limits].
  final RawShapeScheme shapes;

  /// The decorative layers, [SketchEffects.full] (the look as drawn) by
  /// default: [SketchEffects.quiet] and [SketchEffects.plain] turn them
  /// down, and each knob moves alone. No setting breaks a law.
  final SketchEffects effects;

  /// [SketchButton]: a drawn key on the paper.
  final SketchStyle? buttonStyle;

  /// [SketchButton.primary]: the main action, filled with the ink.
  final SketchStyle? primaryButtonStyle;

  /// [SketchButton.text]: words alone.
  final SketchStyle? textButtonStyle;

  /// [SketchIconButton].
  final SketchStyle? iconButtonStyle;

  /// [SketchTextField] and [SketchSelect]'s box.
  final SketchStyle? textFieldStyle;

  /// [SketchCheckbox], [SketchRadioGroup] and [SketchSwitch].
  final SketchStyle? toggleStyle;

  /// [SketchSegmentedButton].
  final SketchStyle? segmentedStyle;

  /// [SketchChip].
  final SketchStyle? chipStyle;

  /// [SketchTabBar].
  final SketchStyle? tabStyle;

  /// [SketchListTile].
  final SketchStyle? listTileStyle;

  /// [SketchCard].
  final SketchStyle? cardStyle;

  /// [SketchAppBar].
  final SketchStyle? appBarStyle;

  /// The bar, rail and side column of places.
  final SketchStyle? navigationStyle;

  /// [SketchDialog] and [SketchSheet].
  final SketchStyle? dialogStyle;

  /// A toast.
  final SketchStyle? toastStyle;

  /// [SketchTag].
  final SketchStyle? tagStyle;

  /// [SketchSlider].
  final SketchStyle? sliderStyle;

  /// [SketchProgressBar].
  final SketchStyle? progressStyle;

  /// The line's width.
  double get stroke => shapes.stroke ?? 1.5;

  /// A key's height at [density].
  double get controlHeight =>
      density.height(SketchMetrics.buttonHeight, least: 36);

  /// A field's height at [density].
  double get fieldHeight =>
      density.height(SketchMetrics.fieldHeight, least: 40);

  /// The radii a part [size] draws round: a style's corners ([override],
  /// [RawStyle.corners]) over the part's own ([base]), held to
  /// [SketchShapes.limits]
  /// (Sketch takes a step for each corner), each step drawn through
  /// [shapes]' scale ([RawCornerScale.borderOf]); a `full` corner is half
  /// the shorter side. Start and end mirror in RTL, in the painter.
  BorderRadiusDirectional radiiFor(
    RawCorners base,
    Size size, {
    RawCorners? override,
  }) {
    final corners = SketchShapes.limits.clampCorners(
      override,
      base: base,
      look: 'Sketch',
    );
    final border = shapes.corners.borderOf(corners);
    final half = size.shortestSide / 2;
    final full = math.min(half, border.maxRadius ?? half);
    // borderOf's radii, start as left: a uniform border is symmetric.
    final at = border.borderRadius.resolve(TextDirection.ltr);
    Radius of(RawCorner? step, Radius given) => Radius.circular(
      step == RawCorner.full ? full : math.min(given.x, half),
    );
    return BorderRadiusDirectional.only(
      topStart: of(corners.topStart, at.topLeft),
      topEnd: of(corners.topEnd, at.topRight),
      bottomStart: of(corners.bottomStart, at.bottomLeft),
      bottomEnd: of(corners.bottomEnd, at.bottomRight),
    );
  }

  /// This with the settings given; [shapes] held to [SketchShapes.limits].
  SketchThemeData copyWith({
    SketchColors? colors,
    SketchTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapes,
    SketchEffects? effects,
    SketchStyle? buttonStyle,
    SketchStyle? primaryButtonStyle,
    SketchStyle? textButtonStyle,
    SketchStyle? iconButtonStyle,
    SketchStyle? textFieldStyle,
    SketchStyle? toggleStyle,
    SketchStyle? segmentedStyle,
    SketchStyle? chipStyle,
    SketchStyle? tabStyle,
    SketchStyle? listTileStyle,
    SketchStyle? cardStyle,
    SketchStyle? appBarStyle,
    SketchStyle? navigationStyle,
    SketchStyle? dialogStyle,
    SketchStyle? toastStyle,
    SketchStyle? tagStyle,
    SketchStyle? sliderStyle,
    SketchStyle? progressStyle,
  }) => SketchThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? (colors == null ? this.textTheme : null),
    density: density ?? this.density,
    shapes: shapes ?? this.shapes,
    effects: effects ?? this.effects,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
  );

  /// Between [a] and [b] at [t]: the inks, the hands, the density, the
  /// pencil, the effects; each part's style is [a]'s to the middle, then
  /// [b]'s.
  static SketchThemeData lerp(SketchThemeData a, SketchThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    return near.copyWith(
      colors: SketchColors.lerp(a.colors, b.colors, t),
      textTheme: SketchTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: RawDensity.lerp(a.density, b.density, t),
      shapes: RawShapeScheme.lerp(a.shapes, b.shapes, t),
      effects: SketchEffects.lerp(a.effects, b.effects, t),
    );
  }

  List<Object?> get _props => [
    colors,
    textTheme,
    density,
    shapes,
    effects,
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    toggleStyle,
    segmentedStyle,
    chipStyle,
    tabStyle,
    listTileStyle,
    cardStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    tagStyle,
    sliderStyle,
    progressStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is SketchThemeData && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<SketchColors>('colors', colors))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapes', shapes))
      ..add(
        DiagnosticsProperty<SketchEffects>(
          'effects',
          effects,
          defaultValue: SketchEffects.full,
        ),
      );
  }
}

/// Installs [data] for [child], as Material's `Theme` does, with ui_core's
/// spacing and tap floors, the default words and icons, and a Material
/// theme under it (no splash, Sketch's page change) for any Material part
/// an app keeps.
///
/// ```dart
/// SketchTheme(data: SketchThemeData.dark(), child: page)
/// ```
class SketchTheme extends StatelessWidget {
  /// Sketch in [data] for [child].
  const SketchTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SketchThemeData data;

  /// What wears it.
  final Widget child;

  /// Sketch's tap floors: 40 by 40 for a finger, 24 by 24 for a pointer, as
  /// ui_core's defaults.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SketchThemeData _fallback = SketchThemeData.light();

  /// The theme above [context], or the look by day when there is none.
  static SketchThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static SketchThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedSketchTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedSketchTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.accent,
              selectionColor: colors.accent.withValues(alpha: 0.26),
              child: IconTheme(
                data: IconThemeData(color: colors.ink, size: 20),
                child: DefaultTextStyle(
                  style: data.textTheme.body,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              const _MaterialWords(),
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              const _CupertinoWords(),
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

  static final Expando<ThemeData> _bridges = Expando('SketchTheme bridges');

  static ThemeData _materialUnder(SketchThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: sketchPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.paper,
      canvasColor: colors.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: colors.brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        surface: colors.surface,
        onSurface: colors.ink,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accent.withValues(alpha: 0.26),
        selectionHandleColor: colors.accent,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('data', data));
  }
}

class _InheritedSketchTheme extends InheritedTheme {
  const _InheritedSketchTheme({required this.theme, required super.child});

  final SketchTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SketchTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedSketchTheme old) =>
      theme.data != old.theme.data;
}

/// [SketchTheme] that moves to a new [data] (one palette to another, a new
/// density or effects) on a calm spring, the page and every part on it on
/// the one timing; at once under Reduce Motion. Day to night, and night to
/// day, change on one frame: paper and ink cross on the way, and no frame
/// shows words on a paper of their own grey.
///
/// ```dart
/// AnimatedSketchTheme(data: night ? SketchThemeData.dark() : SketchThemeData.light(), child: page)
/// ```
class AnimatedSketchTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedSketchTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final SketchThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedSketchTheme> createState() => _AnimatedSketchThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SketchThemeData>('data', data));
  }
}

class _AnimatedSketchThemeState extends State<AnimatedSketchTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late SketchThemeData _from = widget.data;
  late SketchThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedSketchTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = SketchThemeData.lerp(_from, _to, _t.value);
    final turns = widget.data.colors.brightness != _from.colors.brightness;
    _to = widget.data;
    // Day to night turns on one frame: a lerp of the paper and the ink
    // passes through frames where the words are the paper's own grey.
    if (turns || rawReduceMotionOf(context)) {
      _t
        ..stop()
        ..value = 1;
      _from = _to;
      return;
    }
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(dampingRatio: 1, stiffness: SketchMotion.state.stiffness / 4),
      );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => SketchTheme(
      data: _t.value >= 1 ? _to : SketchThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Sketch's theme from a [BuildContext].
extension SketchThemeContext on BuildContext {
  /// [SketchTheme.of] this context.
  SketchThemeData get sketchTheme => SketchTheme.of(this);
}

class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}
