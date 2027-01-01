/// Gloss's theme: colours, text styles, spacing, corners, motion, density and a
/// style for each component.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'finish.dart';
export 'finish.dart';
import 'fonts.dart';
import 'page_transitions.dart';

export 'package:ui_core/ui_core.dart' show RawNamedPalette;

/// How one component looks, as `ButtonStyle` is in Material. A value comes from
/// the component's `style:`, then from its style in [GlossThemeData], then from
/// Gloss's default.
///
/// `backgroundColor` is the middle colour of the glossy surface,
/// `foregroundColor` the text and icons, `sideColor` the border. Components use
/// `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
/// `shadows` and `tapTargetSize`; where one uses others, its `style` says so.
///
/// ```dart
/// final roomy = GlossStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef GlossStyle = RawStyle;

/// A [GlossStyle] from plain values, as `ButtonStyle.styleFrom`.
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

/// How tall controls are: [RawDensity.standard] (48), [RawDensity.comfortable]
/// (44) or [RawDensity.compact] (40). By default compact on a desktop and
/// standard on touch. The tap target keeps its minimum size at any density.
typedef GlossDensity = RawDensity;

/// Gloss's fixed sizes. Corners belong to the theme:
/// [GlossThemeData.shapeScheme].
abstract final class GlossMetrics {
  /// The height of a control at [RawDensity.standard].
  static const double controlHeight = 48;

  /// The least height of a list row at [RawDensity.standard].
  static const double rowHeight = 52;

  /// How far a button moves down when pressed.
  static const double keyTravel = 1.5;

  /// How much of a raised surface its highlight covers, from the top. It ends
  /// above the capitals of a centred label.
  static const double lensFraction = 0.34;

  /// The room a focused control needs round it.
  static const double focusReach = 0;

  /// The gap between a border and what it holds: a thumb, a fill or a picture.
  static const double borderPadding = 2;

  /// The width of the frame round a carousel, a picture, a colour area and the
  /// menu bar.
  static const double frameBorderWidth = 3;

  /// The gap between the two halves of a split button.
  static const double seam = 1.5;

  /// The gap between a line of text and the line that belongs to it: a title
  /// and its message.
  static const double lineGap = 2;

  /// The width of a thin border.
  static const double hairline = 1;

  /// The widest a form, a dialog's text or a reading column gets.
  static const double readingWidth = 640;

  /// The window width where the bottom bar becomes the rail.
  static const double railBreakpoint = 600;

  /// The window width where the rail becomes the sidebar.
  static const double sidebarBreakpoint = 1024;
}

/// Gloss's spacing, on a 4 px grid.
abstract final class GlossSpacing {
  /// The grid that every gap and margin follows.
  static const double grid = 4;

  /// Inside a control: between an icon and its text.
  static const double tight = 4;

  /// Between a label and its field, or the lines of one item.
  static const double small = 8;

  /// A short gap in a row, and a button's padding above and below its text.
  static const double medium = 12;

  /// A row's inset, and the page margin on a phone.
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

  /// The widest a [GlossScreen]'s content gets, inside its margins.
  static const double pageMeasure = 1080;

  /// How far from the sides a page's content starts, in a space [extent] wide
  /// of a window [width] wide: the page margin, or more where [pageMeasure]
  /// leaves room. Bars use it to line up with the page.
  static double pageInset(double width, double extent) =>
      math.max(pageMargin(width), (extent - pageMeasure) / 2);
}

/// Gloss's motion: springs that settle quickly. With Reduce Motion on, changes
/// happen at once.
@immutable
class GlossMotion {
  /// Springs for buttons, thumbs, colours and panels.
  const GlossMotion({
    this.press = const RawMotion.spring(dampingRatio: .78, stiffness: 2200),
    this.snap = const RawMotion.spring(dampingRatio: .72, stiffness: 700),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 2200),
    this.panel = const RawMotion.spring(dampingRatio: .9, stiffness: 520),
  });

  /// Gloss's own springs.
  static const standard = GlossMotion();

  /// No motion: every change happens at once.
  static const none = GlossMotion(
    press: RawMotion.none,
    snap: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
  );

  /// A button pressed and released.
  final RawMotion press;

  /// A thumb moving to its place, as in a switch.
  final RawMotion snap;

  /// A change of colour.
  final RawMotion colour;

  /// A panel opening and closing.
  final RawMotion panel;

  /// [panel] as spring parameters, for a physics controller. With a set
  /// duration the panel settles within it.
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

  /// A copy with the given motions replaced.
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

  /// Between [a] and [b] at [t].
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

/// Gloss's colours by role. The page and panels are off-white ([page], [well]),
/// plain controls are pearl ([pearlTop] to [pearlBottom]), and the main action
/// and what is on are jade ([jadeTop], [jade], [jadeBottom]) with [onJade]
/// text. A theme made from another colour puts it in place of jade.
@immutable
class GlossColors with Diagnosticable {
  /// Colours given one by one; Gloss's own are [GlossColors.light] and
  /// [GlossColors.dark].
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

  /// Light mode: a cool off-white page with jade.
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

  /// Dark mode: graphite surfaces with the same jade.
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

  /// The page background.
  final Color page;

  /// The top of a navigation bar's surface.
  final Color barTop;

  /// The middle of a navigation bar's surface.
  final Color barMiddle;

  /// The bottom of a navigation bar's surface.
  final Color barBottom;

  /// The line between a bar and the page.
  final Color barEdge;

  /// The background of recessed surfaces: lists, fields and charts.
  final Color well;

  /// The shadow along the top of a recessed surface.
  final Color wellShade;

  /// The line between the rows of a list.
  final Color hairline;

  /// The light line along the bottom of a recessed surface and under a divider.
  final Color lip;

  /// The top of a plain (pearl) control.
  final Color pearlTop;

  /// The bottom of a plain (pearl) control.
  final Color pearlBottom;

  /// The border of a plain (pearl) control.
  final Color pearlEdge;

  /// The top of a surface in the accent colour, jade by default.
  final Color jadeTop;

  /// The accent colour, at the middle of a filled surface. [onJade] text can be
  /// read on it.
  final Color jade;

  /// The bottom of a surface in the accent colour.
  final Color jadeBottom;

  /// The border of a surface in the accent colour.
  final Color jadeEdge;

  /// The light at the bottom of a surface in the accent colour.
  final Color jadeGlow;

  /// Text and icons on the accent colour.
  final Color onJade;

  /// The accent colour for text and icons: a link, the selected row's icon, the
  /// current destination.
  final Color jadeText;

  /// Text and icons.
  final Color text;

  /// Supporting text: a row's second line, a value, a caption.
  final Color textSecondary;

  /// Text and icons of a disabled control.
  final Color textDisabled;

  /// Text and icons of a destructive action or an error.
  final Color danger;

  /// The top of a destructive button.
  final Color dangerTop;

  /// The middle of a destructive button, behind its label.
  final Color dangerFill;

  /// The bottom of a destructive button.
  final Color dangerBottom;

  /// The border of a destructive button.
  final Color dangerEdge;

  /// Text on a destructive button.
  final Color onDanger;

  /// The light on a focused control.
  final Color focus;

  /// The colour of shadows; each component sets how strong.
  final Color shadow;

  /// What covers the page behind a dialog or a sheet.
  final Color scrim;

  /// The thin line that makes text look pressed in: light in light mode, dark
  /// in dark mode.
  final Color letterpress;

  /// Whether that line is below the text (light mode) or above it (dark mode).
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

/// The `wght` axis of Gloss's variable typeface at [weight]. Pass it with every
/// `fontWeight` you change, or the weight isn't drawn.
///
/// ```dart
/// style.copyWith(fontWeight: FontWeight.w700, fontVariations: glossWeightAxis(FontWeight.w700))
/// ```
List<FontVariation> glossWeightAxis(FontWeight weight) => [
  FontVariation.weight(weight.value.toDouble()),
];

/// Gloss's text styles: Plus Jakarta Sans in seven roles.
@immutable
class GlossTextTheme with Diagnosticable {
  /// Styles given one by one; Gloss's own come from [GlossTextTheme.from].
  const GlossTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.caption,
  });

  /// Gloss's styles in [colors]' text colours. [fontFamily] (from
  /// [fontPackage]) sets another typeface: a brand's, or one for a script that
  /// Plus Jakarta Sans lacks.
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
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final names = TextStyle(
      fontFamily: family,
      package: package,
      fontFamilyFallback: typeface == null || typeface.fallback.isEmpty
          ? null
          : typeface.fallback,
    );
    TextStyle face(
      double size,
      double height,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: names.fontFamily,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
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

  /// The largest text on a screen: a recipe's name on its page.
  final TextStyle display;

  /// A section's introduction or an object's name.
  final TextStyle headline;

  /// The title of a bar, a dialog or a card.
  final TextStyle title;

  /// Text to read, and the text of a row.
  final TextStyle body;

  /// The text of buttons, tabs and other controls.
  final TextStyle label;

  /// Supporting text: a row's second line, a value, help under a field.
  final TextStyle secondary;

  /// Section headers, tags and small counts.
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

  /// These styles with [from]'s two text colours replaced by [to]'s. Everything
  /// else stays.
  GlossTextTheme _recoloured(GlossColors from, GlossColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textSecondary) =>
            style.copyWith(color: to.text),
          final c when c == from.textSecondary => style.copyWith(
            color: to.textSecondary,
          ),
          _ => style,
        };
    return GlossTextTheme(
      display: on(display),
      headline: on(headline),
      title: on(title),
      body: on(body),
      label: on(label),
      secondary: on(secondary, quiet: true),
      caption: on(caption),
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

/// What Gloss's components read: [colors], [textTheme], [density] and a
/// [GlossStyle] for each component, which a component's own `style:` overrides.
/// Use [GlossThemeData.light] and [GlossThemeData.dark], or
/// [GlossThemeData.from] for your own colour.
@immutable
class GlossThemeData with Diagnosticable {
  /// A theme of [colors]. A null [textTheme] is made from them; a null
  /// [density] follows the platform.
  GlossThemeData({
    required this.colors,
    GlossTextTheme? textTheme,
    this._density,
    this.device,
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
    this.animatedRowsStyle,
    this.arrivingTextStyle,
    this.codeBlockStyle,
    this.counterStyle,
    this.followEndStyle,
    this.soundBarsStyle,
    this.swapStyle,
    this.workMarkStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.boardStyle,
    this.imageViewerStyle,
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
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Gloss's own theme, jade, in light mode.
  factory GlossThemeData.light({GlossDensity? density, GlossDevice? device}) =>
      GlossThemeData(
        colors: const GlossColors.light(),
        density: density,
        device: device,
      );

  /// Gloss's own theme, jade, in dark mode.
  factory GlossThemeData.dark({GlossDensity? density, GlossDevice? device}) =>
      GlossThemeData(
        colors: const GlossColors.dark(),
        density: density,
        device: device,
      );

  /// Gloss's own theme, jade, in [brightness].
  factory GlossThemeData.jade(
    Brightness brightness, {
    GlossDensity? density,
    GlossDevice? device,
  }) => brightness == Brightness.dark
      ? GlossThemeData.dark(density: density, device: device)
      : GlossThemeData.light(density: density, device: device);

  /// A theme from your own colour: [gel] is the accent colour, and [finish]
  /// tints the page and panels. [bodyTone] makes them lighter or darker, in
  /// steps of HCT tone.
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
    GlossDevice? device,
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
    device: device,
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
    // The finish's hue at each glaze's own tone: a dark finish in light mode
    // still gives a light porcelain, a light one in dark mode a dark one.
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
      well: tint(base.well),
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

  /// The colours.
  final GlossColors colors;

  /// The text styles.
  final GlossTextTheme textTheme;

  /// How tall the controls are.
  GlossDensity get density =>
      _density ?? device?.density ?? GlossDensity.adaptivePlatformDensity;
  final GlossDensity? _density;

  /// The device that the components are made for: [GlossDevice.desktop] or
  /// [GlossDevice.mobile]. When null, it is the one that the app runs on.
  final GlossDevice? device;

  /// The corners, in steps: each component uses the one for its size. A
  /// component's style can set its own.
  ///
  /// ```dart
  /// GlossThemeData.jade(Brightness.light).copyWith(shapeScheme: GlossThemeData.defaultShapeScheme.copyWith(corners: GlossThemeData.defaultShapeScheme.corners.scaled(1.25)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Gloss's own corners: 7, 12, 16, 18 and 24.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 7,
      small: 12,
      medium: 16,
      large: 18,
      extraLarge: 24,
    ),
  );

  /// The range each step was drawn for.
  static const shapeRanges = RawShapeRanges(
    extraSmall: RawBand(5, 9),
    small: RawBand(8, 16),
    medium: RawBand(12, 22),
    large: RawBand(14, 24),
    extraLarge: RawBand(18, 32),
  );

  /// The highlight on glossy surfaces.
  final GlossGlaze glaze;

  /// How deep recessed surfaces are, as a multiple of Gloss's own.
  final double wellDepth;

  /// A texture over the page background.
  final GlossPageTexture pageTexture;

  /// How buttons, thumbs and panels move.
  final GlossMotion motion;

  /// Your own icons, by role, in place of Gloss's.
  final RawGlyphs glyphs;

  /// The minimum tap targets.
  final RawTapTargets tapTargets;

  /// The typeface and how tall its capitals are.
  final RawTypeface typeface;

  /// Your app's own theme values.
  final RawThemeExtensions extensions;

  /// Your app's own theme value of type [T].
  T? extension<T>() => extensions.get<T>();
  final double? _controlHeight;

  /// Style for [GlossButton].
  final GlossStyle? buttonStyle;

  /// Style for [GlossButton.filled].
  final GlossStyle? filledButtonStyle;

  /// Style for [GlossButton.text].
  final GlossStyle? textButtonStyle;

  /// Style for `GlossIconButton`.
  final GlossStyle? iconButtonStyle;

  /// Style for `GlossTextField`.
  final GlossStyle? textFieldStyle;

  /// Style for `GlossSelect`.
  final GlossStyle? selectStyle;

  /// Style for `GlossCheckbox`.
  final GlossStyle? checkboxStyle;

  /// Style for `GlossRadio`.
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

  /// Style for `GlossSwitch`.
  final GlossStyle? switchStyle;

  /// Style for `GlossSegmentedButton`.
  final GlossStyle? segmentedButtonStyle;

  /// Style for `GlossSlider`.
  final GlossStyle? sliderStyle;

  /// Style for `GlossStepper`.
  final GlossStyle? stepperStyle;

  /// Style for `GlossChip`.
  final GlossStyle? chipStyle;

  /// Style for `GlossListTile`.
  final GlossStyle? listTileStyle;

  /// Style for `GlossCard`.
  final GlossStyle? cardStyle;

  /// Style for `GlossTabBar`.
  final GlossStyle? tabBarStyle;

  /// Style for `GlossNavigationBar`, `GlossNavigationRail` and `GlossSidebar`
  /// together; each has its own as well.
  final GlossStyle? navigationStyle;

  /// Style for `GlossDialog` and the sheets: `fill` is the background, `edge`
  /// the border. A dialog also takes corners and padding.
  final GlossStyle? dialogStyle;

  /// Style for toasts: `fill` is the background, `edge` the border.
  final GlossStyle? toastStyle;

  /// Style for `GlossButtonGroup`.
  final GlossStyle? buttonGroupStyle;

  /// Style for `GlossToggleGroup`.
  final GlossStyle? toggleGroupStyle;

  /// Style for `GlossSplitButton`.
  final GlossStyle? splitButtonStyle;

  /// Style for `GlossLink`.
  final GlossStyle? linkStyle;

  /// Style for `GlossKbd`.
  final GlossStyle? kbdStyle;

  /// Style for `GlossSearchField`.
  final GlossStyle? searchFieldStyle;

  /// Style for `GlossOtpField`.
  final GlossStyle? otpFieldStyle;

  /// Style for `GlossCombobox`.
  final GlossStyle? comboboxStyle;

  /// Style for `GlossTagInput`.
  final GlossStyle? tagInputStyle;

  /// Style for the rows of every menu: `GlossMenu`, `GlossMenuBar` and
  /// `GlossSplitButton`.
  final GlossStyle? menuStyle;

  /// Style for `GlossPopover` and `GlossHoverCard`.
  final GlossStyle? popoverStyle;

  /// Style for `GlossTooltip`.
  final GlossStyle? tooltipStyle;

  /// Style for `GlossBreadcrumb`.
  final GlossStyle? breadcrumbStyle;

  /// Style for `GlossPagination`.
  final GlossStyle? paginationStyle;

  /// Style for `GlossStepProgress`; `fill` is the completed steps.
  final GlossStyle? stepProgressStyle;

  /// Style for `GlossPageDots`; `fill` is the current dot.
  final GlossStyle? pageDotsStyle;

  /// Style for `GlossMenuBar`.
  final GlossStyle? menuBarStyle;

  /// Style for `GlossCommandPalette`.
  final GlossStyle? commandPaletteStyle;

  /// Style for `GlossDisclosure`.
  final GlossStyle? disclosureStyle;

  /// Style for `GlossTable`; `fill` is its background.
  final GlossStyle? tableStyle;

  /// Style for `GlossAvatar`; `fill` is its background.
  final GlossStyle? avatarStyle;

  /// Style for `GlossBadge`; `fill` is its background.
  final GlossStyle? badgeStyle;

  /// Style for `GlossTag`; `fill` is its background.
  final GlossStyle? tagStyle;

  /// Style for `GlossMeter`; `fill` is the filled part.
  final GlossStyle? meterStyle;

  /// Style for `GlossBanner`; `fill` is its background.
  final GlossStyle? bannerStyle;

  /// Style for `GlossProgressBar`, under [progressBarStyle].
  final GlossStyle? progressStyle;

  /// Style for all charts; `fill` is their background.
  final GlossStyle? chartStyle;

  /// Style for `GlossCalendar`; `fill` is the selected day.
  final GlossStyle? calendarStyle;

  /// Style for `GlossDataTable`: `fill` is its background and a selected row's.
  final GlossStyle? dataTableStyle;

  /// Style for `GlossScrollArea`: `fill` is the thumb.
  final GlossStyle? scrollAreaStyle;

  /// Style for `GlossSplitView`: `fill` is the handle.
  final GlossStyle? splitViewStyle;

  /// Style for `GlossTree`: `fill` is a selected row.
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

  /// Style for `GlossAnimatedRows`.
  final GlossStyle? animatedRowsStyle;

  /// Style for `GlossArrivingText`.
  final GlossStyle? arrivingTextStyle;

  /// Style for `GlossCodeBlock`.
  final GlossStyle? codeBlockStyle;

  /// Style for `GlossCounter`.
  final GlossStyle? counterStyle;

  /// Style for `GlossFollowEnd`.
  final GlossStyle? followEndStyle;

  /// Style for `GlossSoundBars`.
  final GlossStyle? soundBarsStyle;

  /// Style for `GlossSwap`.
  final GlossStyle? swapStyle;

  /// Style for `GlossWorkMark`.
  final GlossStyle? workMarkStyle;

  /// Style for `GlossSlideToConfirm` and `GlossHoldToConfirm`.
  final GlossStyle? confirmStyle;

  /// Style for the list of `GlossMentions`, over [menuStyle].
  final GlossStyle? mentionsStyle;

  /// Style for the cards of a `GlossBoard`.
  final GlossStyle? boardStyle;

  /// Style for `showGlossImageViewer`: `fill` is the background, `foreground`
  /// and `textStyle` the title.
  final GlossStyle? imageViewerStyle;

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

  /// The height of a control at this [density].
  double get controlHeight =>
      _controlHeight ?? density.height(GlossMetrics.controlHeight);

  /// The least height of a list row at this [density].
  double get rowHeight => density.height(GlossMetrics.rowHeight);

  /// A copy with the given fields replaced. New [colors] without a [textTheme]
  /// recolour the text; a new [typeface] sets all of it.
  GlossThemeData copyWith({
    GlossColors? colors,
    GlossTextTheme? textTheme,
    GlossDensity? density,
    GlossDevice? device,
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
    GlossStyle? animatedRowsStyle,
    GlossStyle? arrivingTextStyle,
    GlossStyle? codeBlockStyle,
    GlossStyle? counterStyle,
    GlossStyle? followEndStyle,
    GlossStyle? soundBarsStyle,
    GlossStyle? swapStyle,
    GlossStyle? workMarkStyle,
    GlossStyle? confirmStyle,
    GlossStyle? mentionsStyle,
    GlossStyle? boardStyle,
    GlossStyle? imageViewerStyle,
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
        (typeface != null
            ? GlossTextTheme.from(colors ?? this.colors, typeface: typeface)
            : colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? _density,
    device: device ?? this.device,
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
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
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
    animatedRowsStyle,
    arrivingTextStyle,
    codeBlockStyle,
    counterStyle,
    followEndStyle,
    soundBarsStyle,
    swapStyle,
    workMarkStyle,
    confirmStyle,
    mentionsStyle,
    boardStyle,
    imageViewerStyle,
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
    'animatedRowsStyle',
    'arrivingTextStyle',
    'codeBlockStyle',
    'counterStyle',
    'followEndStyle',
    'soundBarsStyle',
    'swapStyle',
    'workMarkStyle',
    'confirmStyle',
    'mentionsStyle',
    'boardStyle',
    'imageViewerStyle',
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

  /// Between [a] and [b] at [t]. Component styles change halfway.
  static GlossThemeData lerp(GlossThemeData a, GlossThemeData b, double t) {
    if (identical(a, b)) return a;
    return GlossThemeData(
      colors: GlossColors.lerp(a.colors, b.colors, t),
      textTheme: GlossTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : GlossDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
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
      animatedRowsStyle: RawStyle.lerp(
        a.animatedRowsStyle,
        b.animatedRowsStyle,
        t,
      ),
      arrivingTextStyle: RawStyle.lerp(
        a.arrivingTextStyle,
        b.arrivingTextStyle,
        t,
      ),
      codeBlockStyle: RawStyle.lerp(a.codeBlockStyle, b.codeBlockStyle, t),
      counterStyle: RawStyle.lerp(a.counterStyle, b.counterStyle, t),
      followEndStyle: RawStyle.lerp(a.followEndStyle, b.followEndStyle, t),
      soundBarsStyle: RawStyle.lerp(a.soundBarsStyle, b.soundBarsStyle, t),
      swapStyle: RawStyle.lerp(a.swapStyle, b.swapStyle, t),
      workMarkStyle: RawStyle.lerp(a.workMarkStyle, b.workMarkStyle, t),
      confirmStyle: RawStyle.lerp(a.confirmStyle, b.confirmStyle, t),
      mentionsStyle: RawStyle.lerp(a.mentionsStyle, b.mentionsStyle, t),
      boardStyle: RawStyle.lerp(a.boardStyle, b.boardStyle, t),
      imageViewerStyle: RawStyle.lerp(
        a.imageViewerStyle,
        b.imageViewerStyle,
        t,
      ),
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
      other._density == _density &&
      other.device == device &&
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
    _density,
    device,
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
      ..add(EnumProperty<GlossDevice>('device', device, defaultValue: null))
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

/// Provides [data] to every Gloss component below. [GlossApp] includes it; in
/// another app put it in the `builder:`, with a `GlossToaster` inside.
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

  /// The theme above [context], or [GlossThemeData.light] when there is none.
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
    Widget under = _InheritedGlossTheme(
      theme: this,
      child: RawSpacingScope(
        // Gloss keeps ui_core's 4 px grid.
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // What is made for a finger is as large to press with a mouse.
          targets: data.device == GlossDevice.mobile
              ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
              : data.tapTargets,
          child: DefaultSelectionStyle(
            cursorColor: colors.jadeText,
            selectionColor: colors.jadeTop.withValues(alpha: 0.32),
            child: IconTheme(
              data: IconThemeData(color: colors.text, size: 20),
              child: DefaultTextStyle(style: data.textTheme.body, child: child),
            ),
          ),
        ),
      ),
    );
    under = RawTypefaceScope.merge(typefaces: [data.typeface], child: under);
    if (data.motion == GlossMotion.none) {
      under = RawMotionScope(mode: RawMotionMode.off, child: under);
    }
    return under;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<GlossThemeData>('data', data));
  }
}

class _InheritedGlossTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedGlossTheme({required this.theme, required super.child});

  final GlossTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GlossTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedGlossTheme old) =>
      theme.data != old.theme.data;
}

/// A [GlossTheme] that changes to new [data] over [duration], as
/// `AnimatedTheme` does. With Reduce Motion on, it changes at once.
class AnimatedGlossTheme extends ImplicitlyAnimatedWidget {
  /// [child] in a theme that changes to [data].
  const AnimatedGlossTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to change to.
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
    data: rawReduceMotionOf(context) ? widget.data : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _GlossThemeTween extends Tween<GlossThemeData> {
  _GlossThemeTween({super.begin});

  @override
  GlossThemeData lerp(double t) => GlossThemeData.lerp(begin!, end!, t);
}

/// Reads the theme as `context.glossTheme`.
extension GlossThemeContext on BuildContext {
  /// The [GlossThemeData] above this context ([GlossTheme.of]).
  GlossThemeData get glossTheme => GlossTheme.of(this);
}

/// Gloss's page transition on every platform, for a `ThemeData`:
/// `PageTransitionsTheme(builders: glossPageTransitions)`. On iOS, swiping back
/// from the edge still works.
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
