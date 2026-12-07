/// Gloss's theme: its glazes and text colours, its type, its spacing, its depths and
/// corners, its motion, its density, the part themes, and the [GlossTheme]
/// every app installs once in its `builder:`.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
export 'finish.dart';
import 'fonts.dart';
import 'parts/platform_words.dart';
import 'page_transitions.dart';

export 'package:ui_core/ui_core.dart' show RawNamedPalette;

/// How one part of Gloss looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// part theme on [GlossThemeData], then from the look's own default.
///
/// A part reads `fill` as its glaze's middle colour, `foreground` as its
/// words and glyphs, `edge` as the border round its glaze, `shape` as its
/// outline, `padding`, `minimumSize`, `textStyle` and `iconSize` as Material's
/// buttons do.
///
/// ```dart
/// final roomy = GlossStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef GlossStyle = RawStyle;

/// Creates the normal, disabled and interactive styles for a moulded part.
GlossStyle glossStyleFrom({
  Color? fill,
  Color? foreground,
  Color? iconColor,
  Color? edge,
  BorderSide? side,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
  RawCorners? corners,
  EdgeInsetsGeometry? padding,
  Size? fixedSize,
  Size? minimumSize,
  Size? maximumSize,
  AlignmentGeometry? alignment,
  TextStyle? textStyle,
  double? iconSize,
  MouseCursor? enabledMouseCursor,
  MouseCursor? disabledMouseCursor,
  double? depth,
  List<BoxShadow>? shadows,
  Size? tapTargetSize,
  RawMotion? motion,
}) => RawStyle.from(
  backgroundColor: fill,
  foregroundColor: foreground,
  iconColor: iconColor,
  sideColor: edge,
  side: side,
  shape: shape,
  borderRadius: borderRadius,
  corners: corners,
  padding: padding,
  fixedSize: fixedSize,
  minimumSize: minimumSize,
  maximumSize: maximumSize,
  alignment: alignment,
  textStyle: textStyle,
  iconSize: iconSize,
  enabledMouseCursor: enabledMouseCursor,
  disabledMouseCursor: disabledMouseCursor,
  depth: depth,
  shadows: shadows,
  tapTargetSize: tapTargetSize,
  motion: motion,
  tones: const RawStateTones.tone(),
);

/// How tight Gloss's controls stand: [RawDensity.standard] (a 48 px
/// control), [RawDensity.comfortable] (44) or [RawDensity.compact] (40).
/// The default adapts: compact on a desktop, standard on touch. A control's
/// tap target stays at the minimum for the input whatever the density.
typedef GlossDensity = RawDensity;

/// The look's constants: its sizes, its depths and its light. They are not
/// settings: one light from the top and parts moulded at these depths are
/// what Gloss is. Its corners are on the theme
/// ([GlossThemeData.shapeScheme]), using the app's scale.
abstract final class GlossMetrics {
  /// A control's height at [RawDensity.standard], before density.
  static const double controlHeight = 48;

  /// A list row's least height at [RawDensity.standard].
  static const double rowHeight = 52;

  /// How far a key sinks when pressed home.
  static const double keyTravel = 1.5;

  /// How much of a raised part's height its specular lens covers, from the
  /// top: it ends above the capitals of a centred label at every size, so a
  /// label never sits on the shine.
  static const double lensFraction = 0.34;

  /// The space needed outside a focused part.
  static const double focusReach = 0;

  /// The space a bead, a fill, a picture or a ring keeps from the border round
  /// it: enough for the border's light and shade to show between them.
  static const double borderPadding = 2;

  /// The same as [borderPadding].
  @Deprecated('Use borderPadding. This was deprecated in gloss_ui 4.1.0.')
  static const double rimRoom = borderPadding;

  /// A sunken frame's border (a carousel's, a picture's, a colour area's, the
  /// menu bar's strip): what the frame shows of itself round what it holds.
  static const double frameBorderWidth = 3;

  /// The same as [frameBorderWidth].
  @Deprecated('Use frameBorderWidth. This was deprecated in gloss_ui 4.1.0.')
  static const double frameRim = frameBorderWidth;

  /// The seam between two halves of one moulding (a split key's): a key's
  /// travel wide, so the halves read as one part with a cut in it.
  static const double seam = 1.5;

  /// Between a line of words and the line under it that belongs to it (a
  /// term and its value, a title and its message): a breath, not a gap.
  static const double lineGap = 2;

  /// A border's hairline: how far a fill stands in from the socket it fills.
  static const double hairline = 1;

  /// The widest a form, a dialog's words or a reading column stands.
  static const double readingWidth = 640;

  /// Where the navigation turns from the bottom bar to the rail.
  static const double railBreakpoint = 600;

  /// Where the navigation turns from the rail to the sidebar.
  static const double sidebarBreakpoint = 1024;
}

/// Gloss's spacing, on a 4 px grid ([RawSpacingScope] declares it).
abstract final class GlossSpacing {
  /// The grid every gap, inset and offset stands on.
  static const double grid = 4;

  /// Inside a control: an icon and its text.
  static const double tight = 4;

  /// Between a label and its field, between lines of one item.
  static const double small = 8;

  /// A short gap in a row; a key's space round its text, vertically.
  static const double medium = 12;

  /// A row's inset in its well, and the page margin on a phone.
  static const double regular = 16;

  /// Between groups, and the page margin on a tablet.
  static const double large = 24;

  /// Between sections, and the page margin on a desktop.
  static const double extraLarge = 32;

  /// Above a page's first heading on a wide screen.
  static const double huge = 48;

  /// The page margin for a window [width] wide: 16 on a phone, 24 on a
  /// tablet, 32 on a desktop.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;

  /// The widest a page's words stand on a wide screen: a [GlossScreen]'s
  /// column, inside its margins.
  static const double pageMeasure = 1080;

  /// How far in from its sides a page's words start in a space [extent]
  /// wide, in a window [width] wide: the page margin, or on a wide screen
  /// the space either side of [pageMeasure], whichever is more. A bar or a
  /// footer over a page keeps to it, so its title and its keys line up with
  /// the page's words.
  static double pageInset(double width, double extent) =>
      math.max(pageMargin(width), (extent - pageMeasure) / 2);
}

/// Gloss's motion: springs, run through `RawMotionPolicy`, which honours
/// Reduce Motion. Moulded parts settle: a key returns with a small give, a
/// bead snaps through and settles, a panel rises and stops.
@immutable
class GlossMotion {
  /// Springs for the key, the bead, colour changes and panel arrivals.
  const GlossMotion({
    this.press = const RawMotion.spring(dampingRatio: .78, stiffness: 2200),
    this.snap = const RawMotion.spring(dampingRatio: .72, stiffness: 700),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: .9, stiffness: 520),
  });

  /// Published springs.
  static const standard = GlossMotion();

  /// Land every part immediately.
  static const none = GlossMotion(
    press: RawMotion.none,
    snap: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
  );

  /// Press and return.
  final RawMotion press;

  /// Bead movement.
  final RawMotion snap;

  /// A light or a word changing colour.
  final RawMotion colour;

  /// Panel arrival and departure.
  final RawMotion panel;

  /// Spring parameters for ui_core panels that expose a physics controller.
  /// A timed panel settles over its requested duration; a spring retains both coefficients.
  RawSpringMotion get panelSpring {
    final value = panel;
    if (value is RawSpringMotion) return value;
    final millis = RawMotion.durationOf(value).inMicroseconds / 1000;
    final seconds = math.max(1.0, millis) / 1000;
    return RawSpringMotion(
      dampingRatio: 1,
      stiffness: math.pow(9 / seconds, 2).toDouble(),
    );
  }

  /// Copies the selected motions.
  GlossMotion copyWith({
    RawMotion? press,
    RawMotion? snap,
    RawMotion? colour,
    RawMotion? panel,
  }) => GlossMotion(
    press: press ?? this.press,
    snap: snap ?? this.snap,
    colour: colour ?? this.colour,
    panel: panel ?? this.panel,
  );

  @override
  bool operator ==(Object other) =>
      other is GlossMotion &&
      other.press == press &&
      other.snap == snap &&
      other.colour == colour &&
      other.panel == panel;
  @override
  int get hashCode => Object.hash(press, snap, colour, panel);

  /// Interpolate between two sets of springs.
  static GlossMotion lerp(GlossMotion a, GlossMotion b, double t) =>
      identical(a, b)
      ? a
      : GlossMotion(
          press: RawMotion.lerp(a.press, b.press, t)!,
          snap: RawMotion.lerp(a.snap, b.snap, t)!,
          colour: RawMotion.lerp(a.colour, b.colour, t)!,
          panel: RawMotion.lerp(a.panel, b.panel, t)!,
        );
}

/// Gloss's colours, by role: the glazes its parts are moulded in, and the
/// text colours on them.
///
/// The page is [page] porcelain; chrome bars run [barTop] to [barBottom];
/// wells are [well]; neutral parts are pearl ([pearlTop] to [pearlBottom]);
/// the one action and what is on are jade ([jadeTop], [jade], [jadeBottom]),
/// with [onJade] words. [text] and [textSecondary] are the text.
@immutable
class GlossColors with Diagnosticable {
  /// Colours given one by one; [GlossColors.light] and [GlossColors.dark] are
  /// the look's own.
  const GlossColors({
    required this.brightness,
    required this.page,
    required this.barTop,
    required this.barMiddle,
    required this.barBottom,
    required this.barEdge,
    required this.well,
    required this.wellShade,
    required this.hairline,
    required this.lip,
    required this.pearlTop,
    required this.pearlBottom,
    required this.pearlEdge,
    required this.jadeTop,
    required this.jade,
    required this.jadeBottom,
    required this.jadeEdge,
    required this.jadeGlow,
    required this.onJade,
    required this.jadeText,
    required this.text,
    required this.textSecondary,
    required this.textDisabled,
    required this.danger,
    required this.dangerTop,
    required this.dangerFill,
    required this.dangerBottom,
    required this.dangerEdge,
    required this.onDanger,
    required this.focus,
    required this.shadow,
    required this.scrim,
    required this.letterpress,
  });

  /// The look in light mode: a cool porcelain page, white wells, pearl and jade.
  const GlossColors.light()
    : brightness = Brightness.light,
      page = const Color(0xFFE6E9ED),
      barTop = const Color(0xFFF1F3F5),
      barMiddle = const Color(0xFFEBEEF1),
      barBottom = const Color(0xFFE3E7EB),
      barEdge = const Color(0xFFAAB4BE),
      well = const Color(0xFFE0E4E9),
      wellShade = const Color(0x40142A3C),
      // Dark enough to read as a cut in a light well's floor, the light
      // caught under it.
      hairline = const Color(0xFFD3D9DF),
      lip = const Color(0xF2FFFFFF),
      pearlTop = const Color(0xFFFFFFFF),
      pearlBottom = const Color(0xFFDDE3E9),
      pearlEdge = const Color(0x57283C50),
      jadeTop = const Color(0xFF1C9A72),
      jade = const Color(0xFF0E7652),
      jadeBottom = const Color(0xFF075B3E),
      jadeEdge = const Color(0xFF054B33),
      jadeGlow = const Color(0x8070F0C3),
      onJade = const Color(0xFFFFFFFF),
      jadeText = const Color(0xFF0A6A48),
      text = const Color(0xFF1F2830),
      textSecondary = const Color(0xFF505B66),
      textDisabled = const Color(0xFF8C96A0),
      danger = const Color(0xFFB4232D),
      dangerTop = const Color(0xFFCF4A52),
      dangerFill = const Color(0xFFAA2C35),
      dangerBottom = const Color(0xFF8A1E27),
      dangerEdge = const Color(0xFF6F1720),
      onDanger = const Color(0xFFFFFFFF),
      focus = const Color(0xFF0C7A54),
      shadow = const Color(0xFF14283C),
      // A dimming, not a grey wash: a deep cool shade over the porcelain.
      scrim = const Color(0x6610181F),
      letterpress = const Color(0xE6FFFFFF);

  /// The same objects in low light: a graphite glaze, deeper wells, dark
  /// pearl; the jade keeps its colour.
  const GlossColors.dark()
    : brightness = Brightness.dark,
      page = const Color(0xFF1B1E22),
      barTop = const Color(0xFF2D3238),
      barMiddle = const Color(0xFF262A2F),
      barBottom = const Color(0xFF202428),
      barEdge = const Color(0xFF0B0D0F),
      well = const Color(0xFF14171A),
      wellShade = const Color(0x99000000),
      hairline = const Color(0xFF343A40),
      // Enough light on a socket's lower rim that an empty one (a box not
      // ticked, a dot not current) still reads in the dark.
      lip = const Color(0x1FFFFFFF),
      // A moonlit pearl, not grey plastic and never bronze: cool slate from
      // its crown to its foot, on the page's own cool cast; its rim a soft
      // shadow rather than an outline.
      pearlTop = const Color(0xFF636B74),
      pearlBottom = const Color(0xFF454B53),
      pearlEdge = const Color(0x80000000),
      jadeTop = const Color(0xFF1FA077),
      jade = const Color(0xFF0F7A55),
      jadeBottom = const Color(0xFF085E40),
      jadeEdge = const Color(0xFF02301F),
      jadeGlow = const Color(0x7360E0B0),
      onJade = const Color(0xFFFFFFFF),
      jadeText = const Color(0xFF5DD7A9),
      text = const Color(0xFFE7EBEF),
      textSecondary = const Color(0xFFBAC2CC),
      textDisabled = const Color(0xFF6C747D),
      danger = const Color(0xFFFF7D84),
      dangerTop = const Color(0xFFCF4A52),
      dangerFill = const Color(0xFFAA2C35),
      dangerBottom = const Color(0xFF8A1E27),
      dangerEdge = const Color(0xFF3E0A10),
      onDanger = const Color(0xFFFFFFFF),
      focus = const Color(0xFF54D8A6),
      shadow = const Color(0xFF000000),
      scrim = const Color(0x8C000000),
      letterpress = const Color(0xB3000000);

  /// Light or dark.
  final Brightness brightness;

  /// The porcelain page: level, smooth, the background everything sits on.
  final Color page;

  /// A chrome bar's glaze at its top edge.
  final Color barTop;

  /// A chrome bar's glaze at its middle.
  final Color barMiddle;

  /// A chrome bar's glaze at its foot.
  final Color barBottom;

  /// The line under a chrome bar where it meets the page.
  final Color barEdge;

  /// A well's base: where rows, fields and readings sit.
  final Color well;

  /// The shade a well's border casts on its base, from the light above.
  final Color wellShade;

  /// The engraved line between a well's rows.
  final Color hairline;

  /// The light caught along a sunken part's lower border, and under an engraved
  /// line.
  final Color lip;

  /// A pearl part's glaze at its top.
  final Color pearlTop;

  /// A pearl part's glaze at its foot.
  final Color pearlBottom;

  /// The border round a pearl part.
  final Color pearlEdge;

  /// The jade gel at its top.
  final Color jadeTop;

  /// The jade gel at its middle, where a label sits: words on it are
  /// [onJade], at 4.5:1 or more.
  final Color jade;

  /// The jade gel at its foot.
  final Color jadeBottom;

  /// The border round a jade part.
  final Color jadeEdge;

  /// The light inside the jade gel, glowing up from its foot.
  final Color jadeGlow;

  /// Words and glyphs on jade.
  final Color onJade;

  /// Jade for text and icons on a well or the page: a selected row's icon, a
  /// link, the current destination.
  final Color jadeText;

  /// The colour of text and icons on the page and on wells.
  final Color text;

  /// The colour of supporting text: a row's second line, a value, a caption.
  final Color textSecondary;

  /// The colour of text and icons on a disabled part.
  final Color textDisabled;

  /// Words of what destroys or is wrong.
  final Color danger;

  /// The ruby gel of a destructive confirm, at its top.
  final Color dangerTop;

  /// The ruby gel at its middle, where its label sits.
  final Color dangerFill;

  /// The ruby gel at its foot.
  final Color dangerBottom;

  /// The border round the ruby gel.
  final Color dangerEdge;

  /// Words on the ruby gel.
  final Color onDanger;

  /// The tint used when a glazed part catches the light.
  final Color focus;

  /// The colour of every drop shadow (its strength is the part's).
  final Color shadow;

  /// The page behind a dialog or a sheet.
  final Color scrim;

  /// The letterpress line: light under pressed words in light mode, dark over them
  /// in dark mode.
  final Color letterpress;

  /// Whether pressed words carry their line below (day) or above (night).
  bool get letterpressBelow => brightness == Brightness.light;

  /// A copy with the given colours replaced.
  GlossColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? barTop,
    Color? barMiddle,
    Color? barBottom,
    Color? barEdge,
    Color? well,
    Color? wellShade,
    Color? hairline,
    Color? lip,
    Color? pearlTop,
    Color? pearlBottom,
    Color? pearlEdge,
    Color? jadeTop,
    Color? jade,
    Color? jadeBottom,
    Color? jadeEdge,
    Color? jadeGlow,
    Color? onJade,
    Color? jadeText,
    Color? text,
    Color? textSecondary,
    Color? textDisabled,
    Color? danger,
    Color? dangerTop,
    Color? dangerFill,
    Color? dangerBottom,
    Color? dangerEdge,
    Color? onDanger,
    Color? focus,
    Color? shadow,
    Color? scrim,
    Color? letterpress,
  }) => GlossColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    barTop: barTop ?? this.barTop,
    barMiddle: barMiddle ?? this.barMiddle,
    barBottom: barBottom ?? this.barBottom,
    barEdge: barEdge ?? this.barEdge,
    well: well ?? this.well,
    wellShade: wellShade ?? this.wellShade,
    hairline: hairline ?? this.hairline,
    lip: lip ?? this.lip,
    pearlTop: pearlTop ?? this.pearlTop,
    pearlBottom: pearlBottom ?? this.pearlBottom,
    pearlEdge: pearlEdge ?? this.pearlEdge,
    jadeTop: jadeTop ?? this.jadeTop,
    jade: jade ?? this.jade,
    jadeBottom: jadeBottom ?? this.jadeBottom,
    jadeEdge: jadeEdge ?? this.jadeEdge,
    jadeGlow: jadeGlow ?? this.jadeGlow,
    onJade: onJade ?? this.onJade,
    jadeText: jadeText ?? this.jadeText,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textDisabled: textDisabled ?? this.textDisabled,
    danger: danger ?? this.danger,
    dangerTop: dangerTop ?? this.dangerTop,
    dangerFill: dangerFill ?? this.dangerFill,
    dangerBottom: dangerBottom ?? this.dangerBottom,
    dangerEdge: dangerEdge ?? this.dangerEdge,
    onDanger: onDanger ?? this.onDanger,
    focus: focus ?? this.focus,
    shadow: shadow ?? this.shadow,
    scrim: scrim ?? this.scrim,
    letterpress: letterpress ?? this.letterpress,
  );

  List<Color> get _all => [
    page,
    barTop,
    barMiddle,
    barBottom,
    barEdge,
    well,
    wellShade,
    hairline,
    lip,
    pearlTop,
    pearlBottom,
    pearlEdge,
    jadeTop,
    jade,
    jadeBottom,
    jadeEdge,
    jadeGlow,
    onJade,
    jadeText,
    text,
    textSecondary,
    textDisabled,
    danger,
    dangerTop,
    dangerFill,
    dangerBottom,
    dangerEdge,
    onDanger,
    focus,
    shadow,
    scrim,
    letterpress,
  ];

  static const List<String> _names = [
    'page',
    'barTop',
    'barMiddle',
    'barBottom',
    'barEdge',
    'well',
    'wellShade',
    'hairline',
    'lip',
    'pearlTop',
    'pearlBottom',
    'pearlEdge',
    'jadeTop',
    'jade',
    'jadeBottom',
    'jadeEdge',
    'jadeGlow',
    'onJade',
    'jadeText',
    'text',
    'textSecondary',
    'textDisabled',
    'danger',
    'dangerTop',
    'dangerFill',
    'dangerBottom',
    'dangerEdge',
    'onDanger',
    'focus',
    'shadow',
    'scrim',
    'letterpress',
  ];

  /// Between [a] and [b] at [t].
  static GlossColors lerp(GlossColors a, GlossColors b, double t) {
    if (identical(a, b)) return a;
    final x = a._all;
    final y = b._all;
    Color c(int i) => Color.lerp(x[i], y[i], t)!;
    return GlossColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: c(0),
      barTop: c(1),
      barMiddle: c(2),
      barBottom: c(3),
      barEdge: c(4),
      well: c(5),
      wellShade: c(6),
      hairline: c(7),
      lip: c(8),
      pearlTop: c(9),
      pearlBottom: c(10),
      pearlEdge: c(11),
      jadeTop: c(12),
      jade: c(13),
      jadeBottom: c(14),
      jadeEdge: c(15),
      jadeGlow: c(16),
      onJade: c(17),
      jadeText: c(18),
      text: c(19),
      textSecondary: c(20),
      textDisabled: c(21),
      danger: c(22),
      dangerTop: c(23),
      dangerFill: c(24),
      dangerBottom: c(25),
      dangerEdge: c(26),
      onDanger: c(27),
      focus: c(28),
      shadow: c(29),
      scrim: c(30),
      letterpress: c(31),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlossColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(ColorProperty(_names[i], all[i]));
    }
  }
}

/// The `wght` axis of Gloss's variable typeface set to [weight]: pass it with
/// every `fontWeight` a style changes, so the typeface draws that weight.
///
/// ```dart
/// style.copyWith(fontWeight: FontWeight.w700, fontVariations: glossWeightAxis(FontWeight.w700))
/// ```
List<FontVariation> glossWeightAxis(FontWeight weight) => [
  FontVariation.weight(weight.value.toDouble()),
];

/// Gloss's type: one typeface, Plus Jakarta Sans, in seven roles. A screen uses
/// four at most.
@immutable
class GlossTextTheme with Diagnosticable {
  /// Styles given one by one; [GlossTextTheme.from] is the look's own.
  const GlossTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// The look's type in [colors]' text colours, set in [fontFamily] (from
  /// [fontPackage]) when given: a brand's typeface, or one for a script Plus
  /// Jakarta Sans does not carry.
  factory GlossTextTheme.from(
    GlossColors colors, {
    String? fontFamily,
    String? fontPackage,
    RawTypeface? typeface,
  }) {
    final family = typeface?.family ?? fontFamily ?? glossFontFamily;
    final package = typeface?.family != null
        ? typeface!.package
        : fontFamily == null
        ? glossFontPackage
        : fontPackage;
    TextStyle face(
      double size,
      double height,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: family,
      fontFamilyFallback: typeface?.fallback.isEmpty == false
          ? typeface!.fallback
          : null,
      package: package,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: tracking,
      fontVariations: glossWeightAxis(weight),
      color: color ?? colors.text,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
      textBaseline: TextBaseline.alphabetic,
    );
    return GlossTextTheme(
      display: face(32, 40, FontWeight.w700, tracking: -0.6),
      headline: face(24, 32, FontWeight.w700, tracking: -0.3),
      title: face(18, 24, FontWeight.w600, tracking: -0.1),
      body: face(16, 24, FontWeight.w400),
      label: face(16, 20, FontWeight.w600),
      secondary: face(14, 20, FontWeight.w400, color: colors.textSecondary),
      caption: face(13, 16, FontWeight.w600, tracking: 0.2),
    );
  }

  /// The one big thing on a screen: a recipe's name on its page.
  final TextStyle display;

  /// A page's object, a section's lead.
  final TextStyle headline;

  /// Bars, dialogs, cards' names.
  final TextStyle title;

  /// Reading: steps, notes, a row's words.
  final TextStyle body;

  /// Controls' words: keys, tabs, rows' names.
  final TextStyle label;

  /// Supporting lines: a row's second line, a value, help under a field.
  final TextStyle secondary;

  /// Section heads letterpressed on the page, tags, small counts.
  final TextStyle caption;

  /// A copy with the given styles replaced.
  GlossTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? secondary,
    TextStyle? caption,
  }) => GlossTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    secondary: secondary ?? this.secondary,
    caption: caption ?? this.caption,
  );

  /// Between [a] and [b] at [t].
  static GlossTextTheme lerp(GlossTextTheme a, GlossTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return GlossTextTheme(
      display: s(a.display, b.display),
      headline: s(a.headline, b.headline),
      title: s(a.title, b.title),
      body: s(a.body, b.body),
      label: s(a.label, b.label),
      secondary: s(a.secondary, b.secondary),
      caption: s(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlossTextTheme &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.secondary == secondary &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, headline, title, body, label, secondary, caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, style) in [
      ('display', display),
      ('headline', headline),
      ('title', title),
      ('body', body),
      ('label', label),
      ('secondary', secondary),
      ('caption', caption),
    ]) {
      properties.add(DiagnosticsProperty<TextStyle>(name, style));
    }
  }
}

/// Everything Gloss's parts read: [colors], [textTheme], [density], and one
/// part theme ([GlossStyle]) per part, each applied under a part's own
/// `style:`.
/// Gloss's own is jade ([GlossThemeData.light] and
/// [GlossThemeData.dark]); a brand's own is [GlossThemeData.from].
@immutable
class GlossThemeData with Diagnosticable {
  /// A theme of [colors] (and [textTheme], set from them when null) at
  /// [density] (the platform's when null: compact on a desktop).
  GlossThemeData({
    required this.colors,
    GlossTextTheme? textTheme,
    GlossDensity? density,
    RawShapeScheme? shapeScheme,
    this.glaze = GlossGlaze.glossy,
    this.wellDepth = 1,
    this.pageTexture = GlossPageTexture.plain,
    this.motion = GlossMotion.standard,
    this.glyphs = RawGlyphs.empty,
    this.tapTargets = RawTapTargets.fallback,
    this.typeface = const RawTypeface(
      family: glossFontFamily,
      package: glossFontPackage,
      capHeight: glossCapHeightFactor,
    ),
    Iterable<RawThemeExtension<dynamic>> extensions = const [],
    this._controlHeight,
    this.buttonStyle,
    this.filledButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.sliderThumbStyle,
    this.sliderTrackStyle,
    this.progressBarStyle,
    this.radioGroupStyle,
    this.lineChartStyle,
    this.barChartStyle,
    this.rangeSliderStyle,
    this.menuRowStyle,
    this.menuListStyle,
    this.hoverCardStyle,
    this.paletteSwatchStyle,
    this.navigationBarStyle,
    this.navigationRailStyle,
    this.sidebarStyle,
    this.textAreaStyle,
    this.passwordFieldStyle,
    this.inputGroupStyle,
    this.textFormFieldStyle,
    this.switchStyle,
    this.segmentedButtonStyle,
    this.sliderStyle,
    this.stepperStyle,
    this.chipStyle,
    this.listTileStyle,
    this.cardStyle,
    this.tabBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.searchFieldStyle,
    this.otpFieldStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.tagStyle,
    this.meterStyle,
    this.bannerStyle,
    this.progressStyle,
    this.chartStyle,
    this.calendarStyle,
    this.dataTableStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.treeStyle,
    this.topBarStyle,
    this.sliverTopBarStyle,
    this.wellStyle,
    this.sectionHeaderStyle,
    this.timelineStyle,
    this.skeletonStyle,
    this.ratingStyle,
    this.fileDropStyle,
    this.datePickerStyle,
    this.dateRangePickerStyle,
    this.timePickerStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.dividerStyle,
    this.descriptionListStyle,
    this.avatarGroupStyle,
    this.carouselStyle,
    this.swipeRowStyle,
    this.stateViewStyle,
    this.spinnerStyle,
    this.reorderableListStyle,
    this.pullToRefreshStyle,
    this.appShellStyle,
    this.screenStyle,
    this.formFieldStyle,
    this.pieChartStyle,
    this.sparklineStyle,
    this.mediaStyle,
    this.disclosureGroupStyle,
    this.brandStyle,
    this.actKeyStyle,
    this.menuPanelStyle,
    this.fieldLabelStyle,
    this.fieldMessageStyle,
    this.barStyle,
    this.engravedLineStyle,
  }) : textTheme = textTheme ?? GlossTextTheme.from(colors, typeface: typeface),
       extensions = RawThemeExtensions(extensions),
       density = density ?? GlossDensity.adaptivePlatformDensity,
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Gloss's own, jade, in light mode.
  factory GlossThemeData.light({GlossDensity? density}) =>
      GlossThemeData(colors: const GlossColors.light(), density: density);

  /// Gloss's own, jade, in dark mode.
  factory GlossThemeData.dark({GlossDensity? density}) =>
      GlossThemeData(colors: const GlossColors.dark(), density: density);

  /// Gloss's own, jade, by [brightness].
  factory GlossThemeData.jade(Brightness brightness, {GlossDensity? density}) =>
      brightness == Brightness.dark
      ? GlossThemeData.dark(density: density)
      : GlossThemeData.light(density: density);

  /// Moulds the gel in the colour given and tints the porcelain with [finish].
  /// [bodyTone] shifts the porcelain's lightness in HCT tone units.
  ///
  /// ```dart
  /// final plum = GlossThemeData.from(gel: const Color(0xFF7A3E8E));
  /// ```
  factory GlossThemeData.from({
    required Color gel,
    Color? finish,
    double bodyTone = 0,
    RawTypeface? typeface,
    Brightness brightness = Brightness.light,
    GlossDensity? density,
  }) => GlossThemeData(
    colors: _moulded(
      gel: gel,
      finish: finish,
      brightness: brightness,
      bodyTone: bodyTone,
    ),
    typeface:
        typeface ??
        const RawTypeface(
          family: glossFontFamily,
          package: glossFontPackage,
          capHeight: glossCapHeightFactor,
        ),
    density: density,
  );

  static GlossColors _moulded({
    required Color gel,
    required Color? finish,
    required double bodyTone,
    required Brightness brightness,
  }) {
    final base = brightness == Brightness.dark
        ? const GlossColors.dark()
        : const GlossColors.light();
    // The finish's hue at each glaze's own tone: a dark finish by day still
    // gives a light porcelain, a light one by night a dark one.
    final neutral = finish == null ? null : RawNeutralTones.of(finish);
    Color tint(Color c) {
      if (neutral == null && bodyTone == 0) return c;
      final original = RawHct.fromColor(c);
      final tone = (original.tone + bodyTone).clamp(0.0, 100.0);
      return (neutral?.tone(tone) ?? original.withTone(tone).toColor())
          .withValues(alpha: c.a);
    }

    final colors = base.copyWith(
      page: tint(base.page),
      barTop: tint(base.barTop),
      barMiddle: tint(base.barMiddle),
      barBottom: tint(base.barBottom),
      pearlTop: tint(base.pearlTop),
      pearlBottom: tint(base.pearlBottom),
    );
    final middle = RawHct.fromColor(gel);
    Color shade(double delta) =>
        middle.withTone((middle.tone + delta).clamp(0, 100)).toColor();
    return colors.copyWith(
      jadeTop: shade(12),
      jade: gel,
      jadeBottom: shade(-9),
      jadeEdge: shade(-15),
      jadeGlow: middle.withTone(80).toColor().withValues(alpha: .5),
      onJade: RawPalette.mostReadable(
        [const Color(0xffffffff), colors.text],
        on: [gel],
      ),
      jadeText: middle
          .withTone(brightness == Brightness.light ? 37 : 85)
          .toColor(),
      focus: gel,
    );
  }

  /// The glazes and text colours.
  final GlossColors colors;

  /// The type.
  final GlossTextTheme textTheme;

  /// How tight the controls stand.
  final GlossDensity density;

  /// The corners an app can change. Each part takes
  /// the step that fits its size. A part style can set its own outline and border.
  ///
  /// ```dart
  /// GlossThemeData.jade(Brightness.light).copyWith(shapeScheme: GlossThemeData.defaultShapeScheme.copyWith(corners: GlossThemeData.defaultShapeScheme.corners.scaled(1.25)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Gloss's own corners: round fillets of 7, 12, 16, 18 and 24.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 7,
      small: 12,
      medium: 16,
      large: 18,
      extraLarge: 24,
    ),
  );

  /// The published round mould's usual sizes, for design reference.
  static const shapeRanges = RawShapeRanges(
    extraSmall: RawBand(5, 9),
    small: RawBand(8, 16),
    medium: RawBand(12, 22),
    large: RawBand(14, 24),
    extraLarge: RawBand(18, 32),
  );

  /// The material highlight on moulded surfaces.
  final GlossGlaze glaze;

  /// Depth of recessed surfaces relative to the published wells.
  final double wellDepth;

  /// The texture over the porcelain background.
  final GlossPageTexture pageTexture;

  /// How keys, beads and panels move.
  final GlossMotion motion;

  /// App glyphs by role, over the moulded defaults.
  final RawGlyphs glyphs;

  /// Minimum interaction areas.
  final RawTapTargets tapTargets;

  /// The family and its cap-height metrics.
  final RawTypeface typeface;

  /// App tokens installed in this theme.
  final RawThemeExtensions extensions;

  /// The app token of type [T].
  T? extension<T>() => extensions.get<T>();
  final double? _controlHeight;

  /// The pearl key's part theme ([GlossButton]).
  final GlossStyle? buttonStyle;

  /// The gel key's part theme ([GlossButton.filled]).
  final GlossStyle? filledButtonStyle;

  /// The letterpressed words' part theme ([GlossButton.text]).
  final GlossStyle? textButtonStyle;

  /// The bead's part theme (`GlossIconButton`).
  final GlossStyle? iconButtonStyle;

  /// The field's part theme (`GlossTextField`).
  final GlossStyle? textFieldStyle;

  /// The select's part theme (`GlossSelect`).
  final GlossStyle? selectStyle;

  /// The checkbox's part theme (`GlossCheckbox`).
  final GlossStyle? checkboxStyle;

  /// The radio's part theme (`GlossRadio`).
  final GlossStyle? radioStyle;

  /// The thumb of a value or range slider.
  final GlossStyle? sliderThumbStyle;

  /// The track of a value or range slider.
  final GlossStyle? sliderTrackStyle;

  /// Style for the progress bar.
  final GlossStyle? progressBarStyle;

  /// Style for the radio group.
  final GlossStyle? radioGroupStyle;

  /// Style for the line chart.
  final GlossStyle? lineChartStyle;

  /// Style for the bar chart.
  final GlossStyle? barChartStyle;

  /// Style for the range slider.
  final GlossStyle? rangeSliderStyle;

  /// Style for the menu row.
  final GlossStyle? menuRowStyle;

  /// Style for the menu list.
  final GlossStyle? menuListStyle;

  /// Style for the hover card.
  final GlossStyle? hoverCardStyle;

  /// Style for the palette swatch.
  final GlossStyle? paletteSwatchStyle;

  /// Style for the navigation bar.
  final GlossStyle? navigationBarStyle;

  /// Style for the navigation rail.
  final GlossStyle? navigationRailStyle;

  /// Style for the sidebar.
  final GlossStyle? sidebarStyle;

  /// Style for the text area.
  final GlossStyle? textAreaStyle;

  /// Style for the password field.
  final GlossStyle? passwordFieldStyle;

  /// Style for the input group.
  final GlossStyle? inputGroupStyle;

  /// Style for the text form field.
  final GlossStyle? textFormFieldStyle;

  /// The switch's part theme (`GlossSwitch`).
  final GlossStyle? switchStyle;

  /// The segmented control's part theme (`GlossSegmentedButton`).
  final GlossStyle? segmentedButtonStyle;

  /// The slider's part theme (`GlossSlider`).
  final GlossStyle? sliderStyle;

  /// The stepper's part theme (`GlossStepper`).
  final GlossStyle? stepperStyle;

  /// The chip's part theme (`GlossChip`).
  final GlossStyle? chipStyle;

  /// The list row's part theme (`GlossListTile`).
  final GlossStyle? listTileStyle;

  /// The card's part theme (`GlossCard`).
  final GlossStyle? cardStyle;

  /// The tab bar's part theme (`GlossTabBar`).
  final GlossStyle? tabBarStyle;

  /// The navigation's part theme (bar, rail and sidebar).
  final GlossStyle? navigationStyle;

  /// The dialog's and the sheet's part theme: a glaze on the panel
  /// (`fill`) and its border (`edge`); on a [GlossDialog], its corners and
  /// padding too.
  final GlossStyle? dialogStyle;

  /// The toast's part theme: a glaze on the pearl (`fill`), its border
  /// (`edge`) and its padding.
  final GlossStyle? toastStyle;

  /// The button group's part theme (its keys).
  final GlossStyle? buttonGroupStyle;

  /// The toggle group's part theme (its toggles).
  final GlossStyle? toggleGroupStyle;

  /// The split key's part theme (both halves).
  final GlossStyle? splitButtonStyle;

  /// The link's part theme.
  final GlossStyle? linkStyle;

  /// The keycap's part theme.
  final GlossStyle? kbdStyle;

  /// The search field's part theme.
  final GlossStyle? searchFieldStyle;

  /// The one-time code's part theme (each socket).
  final GlossStyle? otpFieldStyle;

  /// The combobox field's part theme.
  final GlossStyle? comboboxStyle;

  /// The tag input's part theme (its well).
  final GlossStyle? tagInputStyle;

  /// The menu rows' part theme (menus, the menubar, the split key's list).
  final GlossStyle? menuStyle;

  /// The popover's and hover card's part theme (the panel).
  final GlossStyle? popoverStyle;

  /// The tooltip's part theme (the capsule).
  final GlossStyle? tooltipStyle;

  /// The breadcrumb's part theme (its links).
  final GlossStyle? breadcrumbStyle;

  /// The pagination's part theme (its keys).
  final GlossStyle? paginationStyle;

  /// The step progress's part theme (fill: the gel).
  final GlossStyle? stepProgressStyle;

  /// The page dots' part theme (fill: the gel).
  final GlossStyle? pageDotsStyle;

  /// The menubar's part theme (the strip and its top items).
  final GlossStyle? menuBarStyle;

  /// The command palette's part theme (its panel).
  final GlossStyle? commandPaletteStyle;

  /// The disclosure's part theme (its title row).
  final GlossStyle? disclosureStyle;

  /// The table's part theme (fill: the card).
  final GlossStyle? tableStyle;

  /// The avatar's part theme (fill: the bead).
  final GlossStyle? avatarStyle;

  /// The badge's part theme (fill: the gel).
  final GlossStyle? badgeStyle;

  /// The tag's part theme (fill: the glaze).
  final GlossStyle? tagStyle;

  /// The meter's part theme (fill: the gel).
  final GlossStyle? meterStyle;

  /// The banner's part theme (fill: the plate).
  final GlossStyle? bannerStyle;

  /// The progress bar's part theme (fill: the gel).
  final GlossStyle? progressStyle;

  /// The charts' part theme (fill: the tray).
  final GlossStyle? chartStyle;

  /// The calendar's part theme (its days; fill: the chosen bead).
  final GlossStyle? calendarStyle;

  /// The data table: fill glazes the card and a chosen row; foreground its text.
  final GlossStyle? dataTableStyle;

  /// The scroll area: fill glazes the thumb bead.
  final GlossStyle? scrollAreaStyle;

  /// The split view: fill glazes the grip.
  final GlossStyle? splitViewStyle;

  /// The tree: fill glazes a chosen row; foreground its text.
  final GlossStyle? treeStyle;

  /// Style for [GlossTopBar].
  final GlossStyle? topBarStyle;

  /// Style for [GlossSliverTopBar].
  final GlossStyle? sliverTopBarStyle;

  /// Style for [GlossWell].
  final GlossStyle? wellStyle;

  /// Style for [GlossSectionHeader].
  final GlossStyle? sectionHeaderStyle;

  /// Style for [GlossTimeline].
  final GlossStyle? timelineStyle;

  /// Style for [GlossSkeleton].
  final GlossStyle? skeletonStyle;

  /// Style for [GlossRating].
  final GlossStyle? ratingStyle;

  /// Style for [GlossFileDrop].
  final GlossStyle? fileDropStyle;

  /// Style for [GlossDatePicker].
  final GlossStyle? datePickerStyle;

  /// Style for [GlossDateRangePicker].
  final GlossStyle? dateRangePickerStyle;

  /// Style for [GlossTimePicker].
  final GlossStyle? timePickerStyle;

  /// Style for [GlossWheelPicker].
  final GlossStyle? wheelPickerStyle;

  /// Style for [GlossColorPicker].
  final GlossStyle? colorPickerStyle;

  /// Style for [GlossDivider].
  final GlossStyle? dividerStyle;

  /// Style for [GlossDescriptionList].
  final GlossStyle? descriptionListStyle;

  /// Style for [GlossAvatarGroup].
  final GlossStyle? avatarGroupStyle;

  /// Style for [GlossCarousel].
  final GlossStyle? carouselStyle;

  /// Style for [GlossSwipeRow].
  final GlossStyle? swipeRowStyle;

  /// Style for [GlossStateView].
  final GlossStyle? stateViewStyle;

  /// Style for [GlossSpinner].
  final GlossStyle? spinnerStyle;

  /// Style for [GlossReorderableList].
  final GlossStyle? reorderableListStyle;

  /// Style for [GlossPullToRefresh].
  final GlossStyle? pullToRefreshStyle;

  /// Style for [GlossAppShell].
  final GlossStyle? appShellStyle;

  /// Style for [GlossScreen].
  final GlossStyle? screenStyle;

  /// Style for [GlossFormField].
  final GlossStyle? formFieldStyle;

  /// Style for [GlossPieChart].
  final GlossStyle? pieChartStyle;

  /// Style for [GlossSparkline].
  final GlossStyle? sparklineStyle;

  /// Style for [GlossMedia].
  final GlossStyle? mediaStyle;

  /// Style for [GlossDisclosureGroup].
  final GlossStyle? disclosureGroupStyle;

  /// Style for [GlossBrand].
  final GlossStyle? brandStyle;

  /// Style for [GlossActKey].
  final GlossStyle? actKeyStyle;

  /// Style for [GlossMenuPanel].
  final GlossStyle? menuPanelStyle;

  /// Style for [GlossFieldLabel].
  final GlossStyle? fieldLabelStyle;

  /// Style for [GlossFieldMessage].
  final GlossStyle? fieldMessageStyle;

  /// Style for [GlossBar].
  final GlossStyle? barStyle;

  /// Style for [GlossEngravedLine].
  final GlossStyle? engravedLineStyle;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// A control's height at this [density].
  double get controlHeight =>
      _controlHeight ?? density.height(GlossMetrics.controlHeight);

  /// A list row's least height at this [density].
  double get rowHeight => density.height(GlossMetrics.rowHeight);

  /// A copy with the given fields replaced. New [colors] reset the text
  /// theme's text colours unless a [textTheme] is given too.
  GlossThemeData copyWith({
    GlossColors? colors,
    GlossTextTheme? textTheme,
    GlossDensity? density,
    RawShapeScheme? shapeScheme,
    GlossGlaze? glaze,
    double? wellDepth,
    GlossPageTexture? pageTexture,
    GlossMotion? motion,
    RawGlyphs? glyphs,
    RawTapTargets? tapTargets,
    RawTypeface? typeface,
    Iterable<RawThemeExtension<dynamic>>? extensions,
    double? controlHeight,
    GlossStyle? buttonStyle,
    GlossStyle? filledButtonStyle,
    GlossStyle? textButtonStyle,
    GlossStyle? iconButtonStyle,
    GlossStyle? textFieldStyle,
    GlossStyle? selectStyle,
    GlossStyle? checkboxStyle,
    GlossStyle? radioStyle,
    GlossStyle? sliderThumbStyle,
    GlossStyle? sliderTrackStyle,
    GlossStyle? progressBarStyle,
    GlossStyle? radioGroupStyle,
    GlossStyle? lineChartStyle,
    GlossStyle? barChartStyle,
    GlossStyle? rangeSliderStyle,
    GlossStyle? menuRowStyle,
    GlossStyle? menuListStyle,
    GlossStyle? hoverCardStyle,
    GlossStyle? paletteSwatchStyle,
    GlossStyle? navigationBarStyle,
    GlossStyle? navigationRailStyle,
    GlossStyle? sidebarStyle,
    GlossStyle? textAreaStyle,
    GlossStyle? passwordFieldStyle,
    GlossStyle? inputGroupStyle,
    GlossStyle? textFormFieldStyle,
    GlossStyle? switchStyle,
    GlossStyle? segmentedButtonStyle,
    GlossStyle? sliderStyle,
    GlossStyle? stepperStyle,
    GlossStyle? chipStyle,
    GlossStyle? listTileStyle,
    GlossStyle? cardStyle,
    GlossStyle? tabBarStyle,
    GlossStyle? navigationStyle,
    GlossStyle? dialogStyle,
    GlossStyle? toastStyle,
    GlossStyle? buttonGroupStyle,
    GlossStyle? toggleGroupStyle,
    GlossStyle? splitButtonStyle,
    GlossStyle? linkStyle,
    GlossStyle? kbdStyle,
    GlossStyle? searchFieldStyle,
    GlossStyle? otpFieldStyle,
    GlossStyle? comboboxStyle,
    GlossStyle? tagInputStyle,
    GlossStyle? menuStyle,
    GlossStyle? popoverStyle,
    GlossStyle? tooltipStyle,
    GlossStyle? breadcrumbStyle,
    GlossStyle? paginationStyle,
    GlossStyle? stepProgressStyle,
    GlossStyle? pageDotsStyle,
    GlossStyle? menuBarStyle,
    GlossStyle? commandPaletteStyle,
    GlossStyle? disclosureStyle,
    GlossStyle? tableStyle,
    GlossStyle? avatarStyle,
    GlossStyle? badgeStyle,
    GlossStyle? tagStyle,
    GlossStyle? meterStyle,
    GlossStyle? bannerStyle,
    GlossStyle? progressStyle,
    GlossStyle? chartStyle,
    GlossStyle? calendarStyle,
    GlossStyle? dataTableStyle,
    GlossStyle? scrollAreaStyle,
    GlossStyle? splitViewStyle,
    GlossStyle? treeStyle,
    GlossStyle? topBarStyle,
    GlossStyle? sliverTopBarStyle,
    GlossStyle? wellStyle,
    GlossStyle? sectionHeaderStyle,
    GlossStyle? timelineStyle,
    GlossStyle? skeletonStyle,
    GlossStyle? ratingStyle,
    GlossStyle? fileDropStyle,
    GlossStyle? datePickerStyle,
    GlossStyle? dateRangePickerStyle,
    GlossStyle? timePickerStyle,
    GlossStyle? wheelPickerStyle,
    GlossStyle? colorPickerStyle,
    GlossStyle? dividerStyle,
    GlossStyle? descriptionListStyle,
    GlossStyle? avatarGroupStyle,
    GlossStyle? carouselStyle,
    GlossStyle? swipeRowStyle,
    GlossStyle? stateViewStyle,
    GlossStyle? spinnerStyle,
    GlossStyle? reorderableListStyle,
    GlossStyle? pullToRefreshStyle,
    GlossStyle? appShellStyle,
    GlossStyle? screenStyle,
    GlossStyle? formFieldStyle,
    GlossStyle? pieChartStyle,
    GlossStyle? sparklineStyle,
    GlossStyle? mediaStyle,
    GlossStyle? disclosureGroupStyle,
    GlossStyle? brandStyle,
    GlossStyle? actKeyStyle,
    GlossStyle? menuPanelStyle,
    GlossStyle? fieldLabelStyle,
    GlossStyle? fieldMessageStyle,
    GlossStyle? barStyle,
    GlossStyle? engravedLineStyle,
  }) => GlossThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null && typeface == null
            ? this.textTheme
            : GlossTextTheme.from(
                colors ?? this.colors,
                typeface: typeface ?? this.typeface,
              )),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    glaze: glaze ?? this.glaze,
    wellDepth: wellDepth ?? this.wellDepth,
    pageTexture: pageTexture ?? this.pageTexture,
    motion: motion ?? this.motion,
    glyphs: glyphs ?? this.glyphs,
    tapTargets: tapTargets ?? this.tapTargets,
    typeface: typeface ?? this.typeface,
    extensions: extensions ?? this.extensions.values,
    controlHeight: controlHeight ?? _controlHeight,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    sliderThumbStyle: sliderThumbStyle ?? this.sliderThumbStyle,
    sliderTrackStyle: sliderTrackStyle ?? this.sliderTrackStyle,
    progressBarStyle: progressBarStyle ?? this.progressBarStyle,
    radioGroupStyle: radioGroupStyle ?? this.radioGroupStyle,
    lineChartStyle: lineChartStyle ?? this.lineChartStyle,
    barChartStyle: barChartStyle ?? this.barChartStyle,
    rangeSliderStyle: rangeSliderStyle ?? this.rangeSliderStyle,
    menuRowStyle: menuRowStyle ?? this.menuRowStyle,
    menuListStyle: menuListStyle ?? this.menuListStyle,
    hoverCardStyle: hoverCardStyle ?? this.hoverCardStyle,
    paletteSwatchStyle: paletteSwatchStyle ?? this.paletteSwatchStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    sidebarStyle: sidebarStyle ?? this.sidebarStyle,
    textAreaStyle: textAreaStyle ?? this.textAreaStyle,
    passwordFieldStyle: passwordFieldStyle ?? this.passwordFieldStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    textFormFieldStyle: textFormFieldStyle ?? this.textFormFieldStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    searchFieldStyle: searchFieldStyle ?? this.searchFieldStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    topBarStyle: topBarStyle ?? this.topBarStyle,
    sliverTopBarStyle: sliverTopBarStyle ?? this.sliverTopBarStyle,
    wellStyle: wellStyle ?? this.wellStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileDropStyle: fileDropStyle ?? this.fileDropStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    dateRangePickerStyle: dateRangePickerStyle ?? this.dateRangePickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    avatarGroupStyle: avatarGroupStyle ?? this.avatarGroupStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    swipeRowStyle: swipeRowStyle ?? this.swipeRowStyle,
    stateViewStyle: stateViewStyle ?? this.stateViewStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
    appShellStyle: appShellStyle ?? this.appShellStyle,
    screenStyle: screenStyle ?? this.screenStyle,
    formFieldStyle: formFieldStyle ?? this.formFieldStyle,
    pieChartStyle: pieChartStyle ?? this.pieChartStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    disclosureGroupStyle: disclosureGroupStyle ?? this.disclosureGroupStyle,
    brandStyle: brandStyle ?? this.brandStyle,
    actKeyStyle: actKeyStyle ?? this.actKeyStyle,
    menuPanelStyle: menuPanelStyle ?? this.menuPanelStyle,
    fieldLabelStyle: fieldLabelStyle ?? this.fieldLabelStyle,
    fieldMessageStyle: fieldMessageStyle ?? this.fieldMessageStyle,
    barStyle: barStyle ?? this.barStyle,
    engravedLineStyle: engravedLineStyle ?? this.engravedLineStyle,
  );

  List<GlossStyle?> get _styles => [
    buttonStyle,
    filledButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    sliderThumbStyle,
    sliderTrackStyle,
    progressBarStyle,
    radioGroupStyle,
    lineChartStyle,
    barChartStyle,
    rangeSliderStyle,
    menuRowStyle,
    menuListStyle,
    hoverCardStyle,
    paletteSwatchStyle,
    navigationBarStyle,
    navigationRailStyle,
    sidebarStyle,
    textAreaStyle,
    passwordFieldStyle,
    inputGroupStyle,
    textFormFieldStyle,
    switchStyle,
    segmentedButtonStyle,
    sliderStyle,
    stepperStyle,
    chipStyle,
    listTileStyle,
    cardStyle,
    tabBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    searchFieldStyle,
    otpFieldStyle,
    comboboxStyle,
    tagInputStyle,
    menuStyle,
    popoverStyle,
    tooltipStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    disclosureStyle,
    tableStyle,
    avatarStyle,
    badgeStyle,
    tagStyle,
    meterStyle,
    bannerStyle,
    progressStyle,
    chartStyle,
    calendarStyle,
    dataTableStyle,
    scrollAreaStyle,
    splitViewStyle,
    treeStyle,
    topBarStyle,
    sliverTopBarStyle,
    wellStyle,
    sectionHeaderStyle,
    timelineStyle,
    skeletonStyle,
    ratingStyle,
    fileDropStyle,
    datePickerStyle,
    dateRangePickerStyle,
    timePickerStyle,
    wheelPickerStyle,
    colorPickerStyle,
    dividerStyle,
    descriptionListStyle,
    avatarGroupStyle,
    carouselStyle,
    swipeRowStyle,
    stateViewStyle,
    spinnerStyle,
    reorderableListStyle,
    pullToRefreshStyle,
    appShellStyle,
    screenStyle,
    formFieldStyle,
    pieChartStyle,
    sparklineStyle,
    mediaStyle,
    disclosureGroupStyle,
    brandStyle,
    actKeyStyle,
    menuPanelStyle,
    fieldLabelStyle,
    fieldMessageStyle,
    barStyle,
    engravedLineStyle,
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
    'sliderThumbStyle',
    'sliderTrackStyle',
    'progressBarStyle',
    'radioGroupStyle',
    'lineChartStyle',
    'barChartStyle',
    'rangeSliderStyle',
    'menuRowStyle',
    'menuListStyle',
    'hoverCardStyle',
    'paletteSwatchStyle',
    'navigationBarStyle',
    'navigationRailStyle',
    'sidebarStyle',
    'textAreaStyle',
    'passwordFieldStyle',
    'inputGroupStyle',
    'textFormFieldStyle',
    'switchStyle',
    'segmentedButtonStyle',
    'sliderStyle',
    'stepperStyle',
    'chipStyle',
    'listTileStyle',
    'cardStyle',
    'tabBarStyle',
    'navigationStyle',
    'dialogStyle',
    'toastStyle',
    'buttonGroupStyle',
    'toggleGroupStyle',
    'splitButtonStyle',
    'linkStyle',
    'kbdStyle',
    'searchFieldStyle',
    'otpFieldStyle',
    'comboboxStyle',
    'tagInputStyle',
    'menuStyle',
    'popoverStyle',
    'tooltipStyle',
    'breadcrumbStyle',
    'paginationStyle',
    'stepProgressStyle',
    'pageDotsStyle',
    'menuBarStyle',
    'commandPaletteStyle',
    'disclosureStyle',
    'tableStyle',
    'avatarStyle',
    'badgeStyle',
    'tagStyle',
    'meterStyle',
    'bannerStyle',
    'progressStyle',
    'chartStyle',
    'calendarStyle',
    'dataTableStyle',
    'scrollAreaStyle',
    'splitViewStyle',
    'treeStyle',
    'topBarStyle',
    'sliverTopBarStyle',
    'wellStyle',
    'sectionHeaderStyle',
    'timelineStyle',
    'skeletonStyle',
    'ratingStyle',
    'fileDropStyle',
    'datePickerStyle',
    'dateRangePickerStyle',
    'timePickerStyle',
    'wheelPickerStyle',
    'colorPickerStyle',
    'dividerStyle',
    'descriptionListStyle',
    'avatarGroupStyle',
    'carouselStyle',
    'swipeRowStyle',
    'stateViewStyle',
    'spinnerStyle',
    'reorderableListStyle',
    'pullToRefreshStyle',
    'appShellStyle',
    'screenStyle',
    'formFieldStyle',
    'pieChartStyle',
    'sparklineStyle',
    'mediaStyle',
    'disclosureGroupStyle',
    'brandStyle',
    'actKeyStyle',
    'menuPanelStyle',
    'fieldLabelStyle',
    'fieldMessageStyle',
    'barStyle',
    'engravedLineStyle',
  ];

  /// Between [a] and [b] at [t]. Part themes switch half way.
  static GlossThemeData lerp(GlossThemeData a, GlossThemeData b, double t) {
    if (identical(a, b)) return a;
    return GlossThemeData(
      colors: GlossColors.lerp(a.colors, b.colors, t),
      textTheme: GlossTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: GlossDensity.lerp(a.density, b.density, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      glaze: GlossGlaze.lerp(a.glaze, b.glaze, t),
      wellDepth: a.wellDepth + (b.wellDepth - a.wellDepth) * t,
      pageTexture: t < .5 ? a.pageTexture : b.pageTexture,
      motion: GlossMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      tapTargets: RawTapTargets.lerp(a.tapTargets, b.tapTargets, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t).values,
      controlHeight: a._controlHeight == b._controlHeight
          ? a._controlHeight
          : a.controlHeight + (b.controlHeight - a.controlHeight) * t,
      buttonStyle: RawStyle.lerp(a.buttonStyle, b.buttonStyle, t),
      filledButtonStyle: RawStyle.lerp(
        a.filledButtonStyle,
        b.filledButtonStyle,
        t,
      ),
      textButtonStyle: RawStyle.lerp(a.textButtonStyle, b.textButtonStyle, t),
      iconButtonStyle: RawStyle.lerp(a.iconButtonStyle, b.iconButtonStyle, t),
      textFieldStyle: RawStyle.lerp(a.textFieldStyle, b.textFieldStyle, t),
      selectStyle: RawStyle.lerp(a.selectStyle, b.selectStyle, t),
      checkboxStyle: RawStyle.lerp(a.checkboxStyle, b.checkboxStyle, t),
      radioStyle: RawStyle.lerp(a.radioStyle, b.radioStyle, t),
      sliderThumbStyle: RawStyle.lerp(
        a.sliderThumbStyle,
        b.sliderThumbStyle,
        t,
      ),
      sliderTrackStyle: RawStyle.lerp(
        a.sliderTrackStyle,
        b.sliderTrackStyle,
        t,
      ),
      progressBarStyle: RawStyle.lerp(
        a.progressBarStyle,
        b.progressBarStyle,
        t,
      ),
      radioGroupStyle: RawStyle.lerp(a.radioGroupStyle, b.radioGroupStyle, t),
      lineChartStyle: RawStyle.lerp(a.lineChartStyle, b.lineChartStyle, t),
      barChartStyle: RawStyle.lerp(a.barChartStyle, b.barChartStyle, t),
      rangeSliderStyle: RawStyle.lerp(
        a.rangeSliderStyle,
        b.rangeSliderStyle,
        t,
      ),
      menuRowStyle: RawStyle.lerp(a.menuRowStyle, b.menuRowStyle, t),
      menuListStyle: RawStyle.lerp(a.menuListStyle, b.menuListStyle, t),
      hoverCardStyle: RawStyle.lerp(a.hoverCardStyle, b.hoverCardStyle, t),
      paletteSwatchStyle: RawStyle.lerp(
        a.paletteSwatchStyle,
        b.paletteSwatchStyle,
        t,
      ),
      navigationBarStyle: RawStyle.lerp(
        a.navigationBarStyle,
        b.navigationBarStyle,
        t,
      ),
      navigationRailStyle: RawStyle.lerp(
        a.navigationRailStyle,
        b.navigationRailStyle,
        t,
      ),
      sidebarStyle: RawStyle.lerp(a.sidebarStyle, b.sidebarStyle, t),
      textAreaStyle: RawStyle.lerp(a.textAreaStyle, b.textAreaStyle, t),
      passwordFieldStyle: RawStyle.lerp(
        a.passwordFieldStyle,
        b.passwordFieldStyle,
        t,
      ),
      inputGroupStyle: RawStyle.lerp(a.inputGroupStyle, b.inputGroupStyle, t),
      textFormFieldStyle: RawStyle.lerp(
        a.textFormFieldStyle,
        b.textFormFieldStyle,
        t,
      ),
      switchStyle: RawStyle.lerp(a.switchStyle, b.switchStyle, t),
      segmentedButtonStyle: RawStyle.lerp(
        a.segmentedButtonStyle,
        b.segmentedButtonStyle,
        t,
      ),
      sliderStyle: RawStyle.lerp(a.sliderStyle, b.sliderStyle, t),
      stepperStyle: RawStyle.lerp(a.stepperStyle, b.stepperStyle, t),
      chipStyle: RawStyle.lerp(a.chipStyle, b.chipStyle, t),
      listTileStyle: RawStyle.lerp(a.listTileStyle, b.listTileStyle, t),
      cardStyle: RawStyle.lerp(a.cardStyle, b.cardStyle, t),
      tabBarStyle: RawStyle.lerp(a.tabBarStyle, b.tabBarStyle, t),
      navigationStyle: RawStyle.lerp(a.navigationStyle, b.navigationStyle, t),
      dialogStyle: RawStyle.lerp(a.dialogStyle, b.dialogStyle, t),
      toastStyle: RawStyle.lerp(a.toastStyle, b.toastStyle, t),
      buttonGroupStyle: RawStyle.lerp(
        a.buttonGroupStyle,
        b.buttonGroupStyle,
        t,
      ),
      toggleGroupStyle: RawStyle.lerp(
        a.toggleGroupStyle,
        b.toggleGroupStyle,
        t,
      ),
      splitButtonStyle: RawStyle.lerp(
        a.splitButtonStyle,
        b.splitButtonStyle,
        t,
      ),
      linkStyle: RawStyle.lerp(a.linkStyle, b.linkStyle, t),
      kbdStyle: RawStyle.lerp(a.kbdStyle, b.kbdStyle, t),
      searchFieldStyle: RawStyle.lerp(
        a.searchFieldStyle,
        b.searchFieldStyle,
        t,
      ),
      otpFieldStyle: RawStyle.lerp(a.otpFieldStyle, b.otpFieldStyle, t),
      comboboxStyle: RawStyle.lerp(a.comboboxStyle, b.comboboxStyle, t),
      tagInputStyle: RawStyle.lerp(a.tagInputStyle, b.tagInputStyle, t),
      menuStyle: RawStyle.lerp(a.menuStyle, b.menuStyle, t),
      popoverStyle: RawStyle.lerp(a.popoverStyle, b.popoverStyle, t),
      tooltipStyle: RawStyle.lerp(a.tooltipStyle, b.tooltipStyle, t),
      breadcrumbStyle: RawStyle.lerp(a.breadcrumbStyle, b.breadcrumbStyle, t),
      paginationStyle: RawStyle.lerp(a.paginationStyle, b.paginationStyle, t),
      stepProgressStyle: RawStyle.lerp(
        a.stepProgressStyle,
        b.stepProgressStyle,
        t,
      ),
      pageDotsStyle: RawStyle.lerp(a.pageDotsStyle, b.pageDotsStyle, t),
      menuBarStyle: RawStyle.lerp(a.menuBarStyle, b.menuBarStyle, t),
      commandPaletteStyle: RawStyle.lerp(
        a.commandPaletteStyle,
        b.commandPaletteStyle,
        t,
      ),
      disclosureStyle: RawStyle.lerp(a.disclosureStyle, b.disclosureStyle, t),
      tableStyle: RawStyle.lerp(a.tableStyle, b.tableStyle, t),
      avatarStyle: RawStyle.lerp(a.avatarStyle, b.avatarStyle, t),
      badgeStyle: RawStyle.lerp(a.badgeStyle, b.badgeStyle, t),
      tagStyle: RawStyle.lerp(a.tagStyle, b.tagStyle, t),
      meterStyle: RawStyle.lerp(a.meterStyle, b.meterStyle, t),
      bannerStyle: RawStyle.lerp(a.bannerStyle, b.bannerStyle, t),
      progressStyle: RawStyle.lerp(a.progressStyle, b.progressStyle, t),
      chartStyle: RawStyle.lerp(a.chartStyle, b.chartStyle, t),
      calendarStyle: RawStyle.lerp(a.calendarStyle, b.calendarStyle, t),
      dataTableStyle: RawStyle.lerp(a.dataTableStyle, b.dataTableStyle, t),
      scrollAreaStyle: RawStyle.lerp(a.scrollAreaStyle, b.scrollAreaStyle, t),
      splitViewStyle: RawStyle.lerp(a.splitViewStyle, b.splitViewStyle, t),
      treeStyle: RawStyle.lerp(a.treeStyle, b.treeStyle, t),
      topBarStyle: RawStyle.lerp(a.topBarStyle, b.topBarStyle, t),
      sliverTopBarStyle: RawStyle.lerp(
        a.sliverTopBarStyle,
        b.sliverTopBarStyle,
        t,
      ),
      wellStyle: RawStyle.lerp(a.wellStyle, b.wellStyle, t),
      sectionHeaderStyle: RawStyle.lerp(
        a.sectionHeaderStyle,
        b.sectionHeaderStyle,
        t,
      ),
      timelineStyle: RawStyle.lerp(a.timelineStyle, b.timelineStyle, t),
      skeletonStyle: RawStyle.lerp(a.skeletonStyle, b.skeletonStyle, t),
      ratingStyle: RawStyle.lerp(a.ratingStyle, b.ratingStyle, t),
      fileDropStyle: RawStyle.lerp(a.fileDropStyle, b.fileDropStyle, t),
      datePickerStyle: RawStyle.lerp(a.datePickerStyle, b.datePickerStyle, t),
      dateRangePickerStyle: RawStyle.lerp(
        a.dateRangePickerStyle,
        b.dateRangePickerStyle,
        t,
      ),
      timePickerStyle: RawStyle.lerp(a.timePickerStyle, b.timePickerStyle, t),
      wheelPickerStyle: RawStyle.lerp(
        a.wheelPickerStyle,
        b.wheelPickerStyle,
        t,
      ),
      colorPickerStyle: RawStyle.lerp(
        a.colorPickerStyle,
        b.colorPickerStyle,
        t,
      ),
      dividerStyle: RawStyle.lerp(a.dividerStyle, b.dividerStyle, t),
      descriptionListStyle: RawStyle.lerp(
        a.descriptionListStyle,
        b.descriptionListStyle,
        t,
      ),
      avatarGroupStyle: RawStyle.lerp(
        a.avatarGroupStyle,
        b.avatarGroupStyle,
        t,
      ),
      carouselStyle: RawStyle.lerp(a.carouselStyle, b.carouselStyle, t),
      swipeRowStyle: RawStyle.lerp(a.swipeRowStyle, b.swipeRowStyle, t),
      stateViewStyle: RawStyle.lerp(a.stateViewStyle, b.stateViewStyle, t),
      spinnerStyle: RawStyle.lerp(a.spinnerStyle, b.spinnerStyle, t),
      reorderableListStyle: RawStyle.lerp(
        a.reorderableListStyle,
        b.reorderableListStyle,
        t,
      ),
      pullToRefreshStyle: RawStyle.lerp(
        a.pullToRefreshStyle,
        b.pullToRefreshStyle,
        t,
      ),
      appShellStyle: RawStyle.lerp(a.appShellStyle, b.appShellStyle, t),
      screenStyle: RawStyle.lerp(a.screenStyle, b.screenStyle, t),
      formFieldStyle: RawStyle.lerp(a.formFieldStyle, b.formFieldStyle, t),
      pieChartStyle: RawStyle.lerp(a.pieChartStyle, b.pieChartStyle, t),
      sparklineStyle: RawStyle.lerp(a.sparklineStyle, b.sparklineStyle, t),
      mediaStyle: RawStyle.lerp(a.mediaStyle, b.mediaStyle, t),
      disclosureGroupStyle: RawStyle.lerp(
        a.disclosureGroupStyle,
        b.disclosureGroupStyle,
        t,
      ),
      brandStyle: RawStyle.lerp(a.brandStyle, b.brandStyle, t),
      actKeyStyle: RawStyle.lerp(a.actKeyStyle, b.actKeyStyle, t),
      menuPanelStyle: RawStyle.lerp(a.menuPanelStyle, b.menuPanelStyle, t),
      fieldLabelStyle: RawStyle.lerp(a.fieldLabelStyle, b.fieldLabelStyle, t),
      fieldMessageStyle: RawStyle.lerp(
        a.fieldMessageStyle,
        b.fieldMessageStyle,
        t,
      ),
      barStyle: RawStyle.lerp(a.barStyle, b.barStyle, t),
      engravedLineStyle: RawStyle.lerp(
        a.engravedLineStyle,
        b.engravedLineStyle,
        t,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlossThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.glaze == glaze &&
      other.wellDepth == wellDepth &&
      other.pageTexture == pageTexture &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.tapTargets == tapTargets &&
      other.typeface == typeface &&
      other.extensions == extensions &&
      other._controlHeight == _controlHeight &&
      other.shapeScheme == shapeScheme &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    Object.hashAll([
      glaze,
      wellDepth,
      pageTexture,
      motion,
      glyphs,
      tapTargets,
      typeface,
      extensions,
      _controlHeight,
    ]),
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<GlossColors>('colors', colors))
      ..add(DiagnosticsProperty<GlossTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<GlossDensity>('density', density))
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: defaultShapeScheme,
        ),
      )
      ..add(DoubleProperty('controlHeight', controlHeight));
    final styles = _styles;
    for (var i = 0; i < styles.length; i++) {
      properties.add(
        DiagnosticsProperty<GlossStyle>(
          _styleNames[i],
          styles[i],
          defaultValue: null,
        ),
      );
    }
  }
}

/// Gloss, installed: its theme, its minimum tap targets, its spacing grid and its
/// words for everything below. Put it once in an app's `builder:`, above the
/// navigator, with a `GlossToaster` inside it.
///
/// ```dart
/// MaterialApp(theme: ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: glossPageTransitions)), builder: (context, child) => GlossTheme(data: GlossThemeData.jade(Brightness.light), child: GlossToaster(child: child!)), home: const Placeholder())
/// ```
class GlossTheme extends StatelessWidget {
  /// [data] for [child] and everything below it.
  const GlossTheme({super.key, required this.data, required this.child});

  /// The theme.
  final GlossThemeData data;

  /// What the theme is for.
  final Widget child;

  static final GlossThemeData _fallback = GlossThemeData.light();

  /// The theme above [context], or Gloss's own, jade, in light mode when there is none.
  static GlossThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static GlossThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedGlossTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    // The Material parts Gloss draws with inside (an editable's selection,
    // its handles) take the look's colours and stand at the look's own
    // density, never the platform's; a push plays Gloss's own motion.
    final base = _bridges[data] ??= _materialUnder(data);
    // An app's own choice of page transitions stays; Flutter's default
    // becomes Gloss's.
    final host = Theme.of(context).pageTransitionsTheme;
    final material = host == const PageTransitionsTheme()
        ? base
        : base.copyWith(pageTransitionsTheme: host);
    Widget under = _InheritedGlossTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          // Gloss keeps ui_core's 4 px grid.
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: data.tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.jadeText,
              selectionColor: colors.jadeTop.withValues(alpha: 0.32),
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
    );
    under = RawTypefaceScope.merge(typefaces: [data.typeface], child: under);
    if (data.motion == GlossMotion.none) {
      under = RawMotionScope(mode: RawMotionMode.off, child: under);
    }
    // Gloss's text field asks for the words of the Material library it is
    // built on, and its menu on iOS for Cupertino's. An app with neither gets
    // Gloss's own (English), never a throw; an app that has them keeps its
    // own. A Localizations sets the direction from its locale, so the app's
    // own direction is kept.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              glossMaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              glossCupertinoWords,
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

  static final Expando<ThemeData> _bridges = Expando('GlossTheme bridges');

  static ThemeData _materialUnder(GlossThemeData data) {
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
      scaffoldBackgroundColor: colors.page,
      canvasColor: colors.page,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: glossPageTransitions,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.jade,
        brightness: colors.brightness,
        primary: colors.jadeText,
        onPrimary: colors.onJade,
        surface: colors.page,
        onSurface: colors.text,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.jadeText,
        selectionColor: colors.jadeTop.withValues(alpha: 0.32),
        selectionHandleColor: colors.jadeText,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<GlossThemeData>('data', data));
  }
}

class _InheritedGlossTheme extends InheritedTheme {
  const _InheritedGlossTheme({required this.theme, required super.child});

  final GlossTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GlossTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedGlossTheme old) =>
      theme.data != old.theme.data;
}

/// [GlossTheme] that moves to each new [data] over [duration], as
/// `AnimatedTheme` does: day to night, one gel to another. Under Reduce
/// Motion it changes at once.
class AnimatedGlossTheme extends ImplicitlyAnimatedWidget {
  /// [child] under a theme that moves to [data].
  const AnimatedGlossTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to arrive at.
  final GlossThemeData data;

  /// What the theme is for.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedGlossTheme> createState() =>
      _AnimatedGlossThemeState();
}

class _AnimatedGlossThemeState
    extends AnimatedWidgetBaseState<AnimatedGlossTheme> {
  _GlossThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _GlossThemeTween(begin: value as GlossThemeData),
    ) as _GlossThemeTween?;
  }

  @override
  Widget build(BuildContext context) => GlossTheme(
    data: MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? widget.data
        : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _GlossThemeTween extends Tween<GlossThemeData> {
  _GlossThemeTween({super.begin});

  @override
  GlossThemeData lerp(double t) => GlossThemeData.lerp(begin!, end!, t);
}

/// Reads the [GlossThemeData] above a context as `context.glossTheme`.
extension GlossThemeContext on BuildContext {
  /// The [GlossThemeData] above this context ([GlossTheme.of]).
  GlossThemeData get glossTheme => GlossTheme.of(this);
}

/// Gloss's page change on every platform, for an app's own `ThemeData`:
/// `PageTransitionsTheme(builders: glossPageTransitions)`. On iOS the swipe
/// from the screen's edge still pops a page, round Gloss's own push.
const Map<TargetPlatform, PageTransitionsBuilder> glossPageTransitions = {
  TargetPlatform.android: GlossPageTransitionsBuilder(),
  TargetPlatform.fuchsia: GlossPageTransitionsBuilder(),
  TargetPlatform.iOS: SwipeBackPageTransitionsBuilder(
    GlossPageTransitionsBuilder(),
  ),
  TargetPlatform.linux: GlossPageTransitionsBuilder(),
  TargetPlatform.macOS: GlossPageTransitionsBuilder(),
  TargetPlatform.windows: GlossPageTransitionsBuilder(),
};
