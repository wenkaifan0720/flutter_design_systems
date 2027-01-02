/// The theme: [ApplianceTheme], [ApplianceThemeData] and its colours, text
/// styles and sizes.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'device.dart';
import 'finish.dart';
import 'fonts.dart';
import 'merge.dart';
import 'shared/glyphs.dart';

/// The style of one component, as Material's `ButtonStyle`: each property can
/// differ by state. A component reads it from its `style` first, then from
/// [ApplianceThemeData], then uses Appliance's default.
///
/// Every component uses `backgroundColor`, `foregroundColor`, `sideColor`,
/// `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
/// `maximumSize`, `fixedSize`, `textStyle`, `depth` and `shadows`, unless its
/// `style` says otherwise.
///
/// ```dart
/// final wide = ApplianceStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef ApplianceStyle = RawStyle;

/// How close the controls are: a button is 48 high with [RawDensity.standard],
/// 44 with [RawDensity.comfortable] and 40 with [RawDensity.compact]. The
/// default for [ApplianceThemeData.density] is compact on a desktop and
/// standard on a phone.
typedef ApplianceDensity = RawDensity;

/// Whether a surface is lower than what is round it, level with it or higher.
enum ApplianceDepth {
  /// Lower, as a text field or a display, with a shadow inside at its top.
  sunken,

  /// Level, as a panel or the page.
  level,

  /// Higher, as a button, with a light edge at its top and a shadow below.
  raised,
}

/// Sizes that don't change with the theme.
abstract final class ApplianceMetrics {
  /// The space between a lower group and the button inside, as in a segmented
  /// button.
  static const double troughInset = 4;

  /// The height of a button with [RawDensity.standard].
  static const double controlHeight = 48;

  /// How far the light of a button stands from its top and its start.
  static const double lampInset = 8;

  /// The space between a switch and its knob.
  static const double capInset = 3;

  /// The space round the text on a display.
  static const double windowInset = 4;

  /// The largest width of a form, a dialog or a text to read.
  static const double readingWidth = 560;
}

/// The distances between things, in steps of 4.
abstract final class ApplianceSpacing {
  /// The step that all distances are made of.
  static const double grid = 4;

  /// Inside a control, as between a light and its label.
  static const double tight = 4;

  /// The smallest distance, as between the rows of a tree.
  static const double hair = 1;

  /// A very small distance, as between the keys of a shortcut.
  static const double nudge = 2;

  /// Between a label and its field, or the lines of one item.
  static const double small = 8;

  /// Between buttons side by side.
  static const double medium = 12;

  /// Inside a panel, and at the sides of a page on a phone.
  static const double regular = 16;

  /// Between groups, and at the sides of a page on a tablet.
  static const double large = 24;

  /// Between sections, and at the sides of a page on a desktop.
  static const double extraLarge = 32;

  /// Above the first heading of a page in a wide window.
  static const double huge = 48;

  /// The space at the sides of a page in a window of [width]: 16 on a phone, 24
  /// on a tablet and 32 on a desktop.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// The colours, by what they are for. [ApplianceColors.light] and
/// [ApplianceColors.dark] are Appliance's own, and [ApplianceColors.from] makes
/// them from a colour for the plastic and an accent colour.
@immutable
class ApplianceColors with Diagnosticable {
  /// Colours for everything.
  const ApplianceColors({
    required this.brightness,
    required this.housingTop,
    required this.housingBottom,
    required this.surface,
    required this.well,
    required this.trough,
    required this.slot,
    required this.keyTop,
    required this.keyBottom,
    required this.keyDownTop,
    required this.keyDownBottom,
    required this.text,
    required this.textMuted,
    required this.textDisabled,
    required this.hairline,
    required this.seamShade,
    required this.seamLight,
    required this.shade,
    required this.highlight,
    required this.signal,
    required this.signalTop,
    required this.signalBottom,
    required this.onSignal,
    required this.signalText,
    required this.focus,
    required this.lampOff,
    required this.danger,
    required this.onDanger,
    required this.display,
    required this.onDisplay,
    required this.metalLight,
    required this.metalDark,
    required this.scrim,
    required this.ready,
    Color? textQuiet,
    Color? displaySignal,
  }) : textQuiet = textQuiet ?? textMuted,
       displaySignal = displaySignal ?? signal;

  /// The colours of light mode: warm white with an orange accent colour.
  static const ApplianceColors light = ApplianceColors(
    brightness: Brightness.light,
    housingTop: Color(0xFFC7BFB2),
    housingBottom: Color(0xFFBCB3A5),
    surface: Color(0xFFF7F6F2),
    well: Color(0xFFFDFCFA),
    trough: Color(0xFFE1DDD5),
    slot: Color(0xFF3D3B37),
    keyTop: Color(0xFFFBFAF7),
    keyBottom: Color(0xFFEBE8E2),
    keyDownTop: Color(0xFFD8D3CA),
    keyDownBottom: Color(0xFFDEDAD2),
    text: Color(0xFF262523),
    textMuted: Color(0xFF423E39),
    textDisabled: Color(0xFF8F8A82),
    hairline: Color(0x17281E18),
    seamShade: Color(0x4D463A2E),
    seamLight: Color(0xE6FFFFFF),
    shade: Color(0xFF3C3024),
    highlight: Color(0xF2FFFFFF),
    signal: Color(0xFFEE6A26),
    signalTop: Color(0xFFF78A4C),
    signalBottom: Color(0xFFE05E1E),
    onSignal: Color(0xFF1D1A17),
    signalText: Color(0xFF802A00),
    focus: Color(0xFFAC3A02),
    lampOff: Color(0xFFC9C4BB),
    // Crimson, a step from Material's error red, so the orange signal's words
    // stay apart, as in dark mode.
    danger: Color(0xFFB51A36),
    onDanger: Color(0xFFFFFFFF),
    display: Color(0xFFD9DCCB),
    onDisplay: Color(0xFF1F221C),
    metalLight: Color(0xFFE9EAEB),
    metalDark: Color(0xFFB9BBBE),
    scrim: Color(0x6626201A),
    ready: Color(0xFF2E8540),
    textQuiet: Color(0xFF67625B),
    displaySignal: Color(0xFFD0550E),
  );

  /// The colours of dark mode: warm grey with an orange accent colour.
  static const ApplianceColors dark = ApplianceColors(
    brightness: Brightness.dark,
    housingTop: Color(0xFF1E1D1B),
    housingBottom: Color(0xFF191817),
    surface: Color(0xFF383733),
    well: Color(0xFF1F1E1C),
    trough: Color(0xFF252421),
    slot: Color(0xFF161513),
    keyTop: Color(0xFF4A4944),
    keyBottom: Color(0xFF3E3D39),
    keyDownTop: Color(0xFF2A2926),
    keyDownBottom: Color(0xFF302F2C),
    text: Color(0xFFF1EBE1),
    textMuted: Color(0xFFBEB7AB),
    textDisabled: Color(0xFF8A857C),
    hairline: Color(0x12FFF0DC),
    seamShade: Color(0x73000000),
    seamLight: Color(0x0FFFFFFF),
    shade: Color(0xFF000000),
    highlight: Color(0x1AFFFFFF),
    signal: Color(0xFFEE6A26),
    signalTop: Color(0xFFF78A4C),
    signalBottom: Color(0xFFE05E1E),
    onSignal: Color(0xFF1D1A17),
    signalText: Color(0xFFFEA168),
    focus: Color(0xFFF2803F),
    lampOff: Color(0xFF4E4C47),
    // Rose, a step from salmon, so the orange signal's words stay apart.
    danger: Color(0xFFFF8A8A),
    onDanger: Color(0xFF2A0A06),
    display: Color(0xFF171614),
    onDisplay: Color(0xFFF1EBE1),
    metalLight: Color(0xFF8D8F92),
    metalDark: Color(0xFF5D5F62),
    scrim: Color(0x99000000),
    ready: Color(0xFF63C77A),
    textQuiet: Color(0xFF8A857C),
    displaySignal: Color(0xFFEE6A26),
  );

  /// Colours for [brightness] from a colour for the plastic ([finish]) and an
  /// accent colour ([signal]).
  ///
  /// The plastic takes only a little of [finish] and keeps its lightness, so
  /// text stays easy to read. The accent colour is used as given, with text on
  /// it that can be read.
  ///
  /// ```dart
  /// final mint = ApplianceColors.from(brightness: Brightness.light, finish: const Color(0xFFD9EDE4), signal: const Color(0xFF1F8A70));
  /// ```
  factory ApplianceColors.from({
    required Brightness brightness,
    Color? finish,
    Color? signal,
  }) {
    var colors = brightness == Brightness.light ? light : dark;
    if (finish != null) colors = _moulded(colors, finish);
    if (signal != null) colors = _signalled(colors, signal);
    return colors;
  }

  /// Light or dark.
  final Brightness brightness;

  /// The page's background at the top.
  final Color housingTop;

  /// The page's background at the bottom.
  final Color housingBottom;

  /// Panels, dialogs and lists.
  final Color surface;

  /// The background of a text field.
  final Color well;

  /// The background of a segmented button and a switch.
  final Color trough;

  /// The dark slot of a slider.
  final Color slot;

  /// A button at the top.
  final Color keyTop;

  /// A button at the bottom.
  final Color keyBottom;

  /// A button that stays down, at the top.
  final Color keyDownTop;

  /// A button that stays down, at the bottom.
  final Color keyDownBottom;

  /// Text and icons.
  final Color text;

  /// Secondary text, as a caption or a hint.
  final Color textMuted;

  /// The text of a disabled component.
  final Color textDisabled;

  /// The line between the rows of a list.
  final Color hairline;

  /// The dark half of the line between two surfaces.
  final Color seamShade;

  /// The light half of the line between two surfaces.
  final Color seamLight;

  /// The colour of all shadows.
  final Color shade;

  /// The light at the top edge of a button.
  final Color highlight;

  /// The accent colour: the main button and the lights.
  final Color signal;

  /// The main button at the top.
  final Color signalTop;

  /// The main button at the bottom.
  final Color signalBottom;

  /// Text and icons on the accent colour.
  final Color onSignal;

  /// Text in the accent colour, as a link.
  final Color signalText;

  /// The light round what has the keyboard focus.
  final Color focus;

  /// A light that is off.
  final Color lampOff;

  /// Text for errors and for actions that destroy something.
  final Color danger;

  /// Text and icons on the danger colour.
  final Color onDanger;

  /// The background of a display, as of a chart or a toast.
  final Color display;

  /// Text and numbers on a display.
  final Color onDisplay;

  /// Metal, where light falls on it.
  final Color metalLight;

  /// Metal in the shade.
  final Color metalDark;

  /// What darkens the page behind a dialog or a sheet.
  final Color scrim;

  /// A light for something that is done.
  final Color ready;

  /// Fainter text that isn't disabled, as a day of another month; [textMuted]
  /// by default.
  final Color textQuiet;

  /// The accent colour on a display, as the first line of a chart; [signal] by
  /// default.
  final Color displaySignal;

  /// The colour for text on [background]: [text] or [surface], whichever is
  /// easier to read.
  Color onColor(Color background) =>
      RawPalette.mostReadable([text, surface], on: [background]);

  /// A copy with the given values replaced.
  ApplianceColors copyWith({
    Brightness? brightness,
    Color? housingTop,
    Color? housingBottom,
    Color? surface,
    Color? well,
    Color? trough,
    Color? slot,
    Color? keyTop,
    Color? keyBottom,
    Color? keyDownTop,
    Color? keyDownBottom,
    Color? text,
    Color? textMuted,
    Color? textDisabled,
    Color? hairline,
    Color? seamShade,
    Color? seamLight,
    Color? shade,
    Color? highlight,
    Color? signal,
    Color? signalTop,
    Color? signalBottom,
    Color? onSignal,
    Color? signalText,
    Color? focus,
    Color? lampOff,
    Color? danger,
    Color? onDanger,
    Color? display,
    Color? onDisplay,
    Color? metalLight,
    Color? metalDark,
    Color? scrim,
    Color? ready,
    Color? textQuiet,
    Color? displaySignal,
  }) => ApplianceColors(
    brightness: brightness ?? this.brightness,
    housingTop: housingTop ?? this.housingTop,
    housingBottom: housingBottom ?? this.housingBottom,
    surface: surface ?? this.surface,
    well: well ?? this.well,
    trough: trough ?? this.trough,
    slot: slot ?? this.slot,
    keyTop: keyTop ?? this.keyTop,
    keyBottom: keyBottom ?? this.keyBottom,
    keyDownTop: keyDownTop ?? this.keyDownTop,
    keyDownBottom: keyDownBottom ?? this.keyDownBottom,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    hairline: hairline ?? this.hairline,
    seamShade: seamShade ?? this.seamShade,
    seamLight: seamLight ?? this.seamLight,
    shade: shade ?? this.shade,
    highlight: highlight ?? this.highlight,
    signal: signal ?? this.signal,
    signalTop: signalTop ?? this.signalTop,
    signalBottom: signalBottom ?? this.signalBottom,
    onSignal: onSignal ?? this.onSignal,
    signalText: signalText ?? this.signalText,
    focus: focus ?? this.focus,
    lampOff: lampOff ?? this.lampOff,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    display: display ?? this.display,
    onDisplay: onDisplay ?? this.onDisplay,
    metalLight: metalLight ?? this.metalLight,
    metalDark: metalDark ?? this.metalDark,
    scrim: scrim ?? this.scrim,
    ready: ready ?? this.ready,
    textQuiet: textQuiet ?? this.textQuiet,
    displaySignal: displaySignal ?? this.displaySignal,
  );

  List<Color> get _all => [
    housingTop,
    housingBottom,
    surface,
    well,
    trough,
    slot,
    keyTop,
    keyBottom,
    keyDownTop,
    keyDownBottom,
    text,
    textMuted,
    textDisabled,
    hairline,
    seamShade,
    seamLight,
    shade,
    highlight,
    signal,
    signalTop,
    signalBottom,
    onSignal,
    signalText,
    focus,
    lampOff,
    danger,
    onDanger,
    display,
    onDisplay,
    metalLight,
    metalDark,
    scrim,
    ready,
    textQuiet,
    displaySignal,
  ];

  /// The step between [a] and [b] at [t].
  static ApplianceColors lerp(ApplianceColors a, ApplianceColors b, double t) {
    if (identical(a, b)) return a;
    final x = a._all;
    final y = b._all;
    Color at(int i) => Color.lerp(x[i], y[i], t)!;
    return ApplianceColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      housingTop: at(0),
      housingBottom: at(1),
      surface: at(2),
      well: at(3),
      trough: at(4),
      slot: at(5),
      keyTop: at(6),
      keyBottom: at(7),
      keyDownTop: at(8),
      keyDownBottom: at(9),
      text: at(10),
      textMuted: at(11),
      textDisabled: at(12),
      hairline: at(13),
      seamShade: at(14),
      seamLight: at(15),
      shade: at(16),
      highlight: at(17),
      signal: at(18),
      signalTop: at(19),
      signalBottom: at(20),
      onSignal: at(21),
      signalText: at(22),
      focus: at(23),
      lampOff: at(24),
      danger: at(25),
      onDanger: at(26),
      display: at(27),
      onDisplay: at(28),
      metalLight: at(29),
      metalDark: at(30),
      scrim: at(31),
      ready: at(32),
      textQuiet: at(33),
      displaySignal: at(34),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceColors &&
      other.brightness == brightness &&
      listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_all));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('signal', signal));
  }
}

// The most chroma a finish ([ApplianceColors.from]'s `finish`) gives the
// plastic: a pale tint, so a strong colour tints it and never paints it.
const double _finishTint = 14;

// [base]'s plastic moulded in [finish]'s hue, each part at its own tone.
ApplianceColors _moulded(ApplianceColors base, Color finish) {
  final hct = RawHct.fromColor(finish);
  final tones = RawNeutralTones.of(
    hct.withChroma(math.min(hct.chroma, _finishTint)).toColor(),
  );
  Color at(Color c) => c.a == 0
      ? c
      : tones.tone(RawHct.fromColor(c).tone).withValues(alpha: c.a);
  return base.copyWith(
    housingTop: at(base.housingTop),
    housingBottom: at(base.housingBottom),
    surface: at(base.surface),
    well: at(base.well),
    trough: at(base.trough),
    keyTop: at(base.keyTop),
    keyBottom: at(base.keyBottom),
    keyDownTop: at(base.keyDownTop),
    keyDownBottom: at(base.keyDownBottom),
    lampOff: at(base.lampOff),
  );
}

// [base] with its signal key moulded in [signal], drawn as given: its legend
// the print or white, whichever reads better on it; its light and shade a
// step lighter and darker; its words, its focus backlight and its trace on a
// display [signal]'s hue at the tones of [base]'s own, so they sit on the
// plastic as warm's do.
ApplianceColors _signalled(ApplianceColors base, Color signal) {
  final hsl = HSLColor.fromColor(signal);
  Color shift(double by) =>
      hsl.withLightness((hsl.lightness + by).clamp(0.0, 1.0)).toColor();
  final hue = RawHct.fromColor(signal);
  Color toneOf(Color own) => hue.withTone(RawHct.fromColor(own).tone).toColor();
  // A signal in a lamp's own hue (a green brand, a red one) would read as the
  // ready lamp or the danger lamp: that lamp turns to 40° from the signal, the
  // side it already stood, at its own tone. Measured on the signal as given
  // against light mode's lamps, so light and dark mode agree; warm's orange stands
  // 31° from red, so 30° is the least apart.
  final asked = hsl.hue;
  Color apart(Color lamp, Color dayLamp) {
    final d = (HSLColor.fromColor(dayLamp).hue - asked + 540) % 360 - 180;
    if (d.abs() >= 30) return lamp;
    final turned = HSLColor.fromColor(lamp)
        .withHue((asked + (d < 0 ? -40 : 40) + 360) % 360)
        .toColor();
    return RawHct.fromColor(turned)
        .withTone(RawHct.fromColor(lamp).tone)
        .toColor();
  }

  return base.copyWith(
    signal: signal,
    danger: apart(base.danger, ApplianceColors.light.danger),
    ready: apart(base.ready, ApplianceColors.light.ready),
    signalTop: shift(0.08),
    signalBottom: shift(-0.05),
    onSignal: RawPalette.mostReadable(
      [ApplianceColors.light.onSignal, const Color(0xFFFFFFFF)],
      on: [signal],
    ),
    signalText: toneOf(base.signalText),
    focus: toneOf(base.focus),
    displaySignal: toneOf(base.displaySignal),
  );
}

/// The text styles.
@immutable
class ApplianceTextTheme with Diagnosticable {
  /// Styles for all texts.
  const ApplianceTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.secondary,
    required this.label,
    required this.legend,
    required this.figure,
  });

  /// Appliance's text styles in [colors] and with the font of [typeface].
  factory ApplianceTextTheme.from(
    ApplianceColors colors, {
    RawTypeface typeface = ApplianceThemeData.barlow,
  }) {
    // The family and its fallbacks as Flutter registers them, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final names = TextStyle(
      fontFamily: typeface.family,
      package: typeface.package,
      fontFamilyFallback: typeface.fallback.isEmpty ? null : typeface.fallback,
    );
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      Color color, {
      double tracking = 0,
    }) => TextStyle(
      inherit: false,
      fontFamily: names.fontFamily,
      fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
      fontSize: size,
      height: height / size,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: weight,
      letterSpacing: tracking,
      color: color,
      textBaseline: TextBaseline.alphabetic,
      decoration: TextDecoration.none,
    );
    return ApplianceTextTheme(
      display: style(30, 36, FontWeight.w600, colors.text, tracking: -0.3),
      title: style(22, 28, FontWeight.w600, colors.text, tracking: -0.1),
      heading: style(17, 22, FontWeight.w500, colors.text),
      body: style(16, 22, FontWeight.w400, colors.text),
      secondary: style(14, 20, FontWeight.w400, colors.textMuted),
      label: style(16, 20, FontWeight.w500, colors.text),
      legend: style(12, 16, FontWeight.w500, colors.textMuted, tracking: 1.4),
      figure: style(
        16,
        22,
        FontWeight.w500,
        colors.text,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }

  /// The largest number or name on a page: 30.
  final TextStyle display;

  /// The title of a page: 22.
  final TextStyle title;

  /// The title in an app bar or on a panel: 17.
  final TextStyle heading;

  /// Text to read: 16.
  final TextStyle body;

  /// Secondary text: 14.
  final TextStyle secondary;

  /// The label of a button: 16.
  final TextStyle label;

  /// The small heading over a group: 12. Write it in capitals.
  final TextStyle legend;

  /// Numbers that line up, all of equal width: 16.
  final TextStyle figure;

  List<TextStyle> get _all => [
    display,
    title,
    heading,
    body,
    secondary,
    label,
    legend,
    figure,
  ];

  /// A copy with the given values replaced.
  ApplianceTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? legend,
    TextStyle? figure,
  }) => ApplianceTextTheme(
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    legend: legend ?? this.legend,
    figure: figure ?? this.figure,
  );

  /// These styles with the text colours of [to] where they had those of [from].
  ApplianceTextTheme _recoloured(ApplianceColors from, ApplianceColors to) {
    TextStyle on(TextStyle style) => style.color == from.text
        ? style.copyWith(color: to.text)
        : style.color == from.textMuted
        ? style.copyWith(color: to.textMuted)
        : style;
    return ApplianceTextTheme(
      display: on(display),
      title: on(title),
      heading: on(heading),
      body: on(body),
      secondary: on(secondary),
      label: on(label),
      legend: on(legend),
      figure: on(figure),
    );
  }

  /// The step between [a] and [b] at [t].
  static ApplianceTextTheme lerp(
    ApplianceTextTheme a,
    ApplianceTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    TextStyle at(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return ApplianceTextTheme(
      display: at(a.display, b.display),
      title: at(a.title, b.title),
      heading: at(a.heading, b.heading),
      body: at(a.body, b.body),
      secondary: at(a.secondary, b.secondary),
      label: at(a.label, b.label),
      legend: at(a.legend, b.legend),
      figure: at(a.figure, b.figure),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceTextTheme && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('title', title));
  }
}

/// Everything that sets how Appliance looks: its [colors], [textTheme],
/// [density], corners and movements, and a style for each component.
///
/// Use [ApplianceThemeData.light] and [ApplianceThemeData.dark], or
/// [ApplianceThemeData.from] and [ApplianceThemeData.fromPalette] for the
/// colours of a brand.
///
/// ```dart
/// ApplianceTheme(data: ApplianceThemeData.light(), child: child)
/// ```
@immutable
class ApplianceThemeData with Diagnosticable {
  /// A theme with [colors].
  ApplianceThemeData({
    required this.colors,
    ApplianceTextTheme? textTheme,
    this._density,
    this.device,
    this.typeface = barlow,
    this.texture = ApplianceTexture.grain,
    this.moulding = ApplianceMoulding.standard,
    this.lamp = ApplianceLampStyle.dot,
    this.knob = ApplianceKnobStyle.knurled,
    this.display = ApplianceDisplayKind.lcd,
    this.glyphs = ownGlyphs,
    this.motion = ApplianceMotion.standard,
    this.tapTargets = RawTapTargets.fallback,
    this.extensions = RawThemeExtensions.empty,
    this.merges = const ApplianceMerges(),
    RawShapeScheme? shapeScheme,
    this.buttonStyle,
    this.filledButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.menuStyle,
    this.toggleStyle,
    this.selectorStyle,
    this.sliderStyle,
    this.stepperStyle,
    this.panelStyle,
    this.listTileStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.linkStyle,
    this.chipStyle,
    this.tagStyle,
    this.displayStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.tableStyle,
    this.bannerStyle,
    this.progressStyle,
    this.chartStyle,
    this.avatarStyle,
    this.calendarStyle,
    this.appBarStyle,
    this.tabBarStyle,
    this.sheetStyle,
    this.paginationStyle,
    this.treeStyle,
    this.sectionHeaderStyle,
    this.fieldLabelStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.swipeActionsStyle,
    this.refreshStyle,
    this.reorderableListStyle,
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
    this.imageViewerStyle,
    this.boardStyle,
  }) : textTheme =
           textTheme ?? ApplianceTextTheme.from(colors, typeface: typeface),
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// The theme in light mode.
  factory ApplianceThemeData.light({
    RawDensity? density,
    ApplianceDevice? device,
  }) => ApplianceThemeData(
    colors: ApplianceColors.light,
    density: density,
    device: device,
  );

  /// The theme in dark mode.
  factory ApplianceThemeData.dark({
    RawDensity? density,
    ApplianceDevice? device,
  }) => ApplianceThemeData(
    colors: ApplianceColors.dark,
    density: density,
    device: device,
  );

  /// Appliance's own colours: warm white plastic and an orange accent colour.
  /// In a palette of your own, the first colour is the accent colour and the
  /// second the plastic.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'warm',
    label: 'Warm',
    swatches: [Color(0xFFEE6A26), Color(0xFFF7F6F2)],
    darkSwatches: [Color(0xFFEE6A26), Color(0xFF383733)],
  );

  /// A theme in the colours of [palette], for [brightness]. The first colour is
  /// the accent colour and the second the plastic.
  ///
  /// ```dart
  /// ApplianceThemeData.fromPalette(const RawNamedPalette(id: 'sea', label: 'Sea', swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)], darkSwatches: [Color(0xFF5AA7E0), Color(0xFF14212B)]), Brightness.light)
  /// ```
  factory ApplianceThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
    ApplianceDevice? device,
  }) {
    if (palette == defaultPalette) {
      return ApplianceThemeData(
        colors: brightness == Brightness.dark
            ? ApplianceColors.dark
            : ApplianceColors.light,
        density: density,
        device: device,
      );
    }
    final swatches = palette.swatches;
    return ApplianceThemeData.from(
      brightness: brightness,
      signal: swatches.isEmpty ? null : swatches.first,
      finish: swatches.length < 2 ? null : swatches[1],
      density: density,
      device: device,
    );
  }

  /// A theme for [brightness] in the colours of a brand: [finish] for the
  /// plastic and [signal] as the accent colour, with the font of [typeface].
  ///
  /// When the accent colour is close to the green for "done" or the red for
  /// "danger", that colour moves away from it.
  ///
  /// ```dart
  /// ApplianceThemeData.from(brightness: Brightness.light, signal: const Color(0xFF2F7D5B))
  /// ```
  factory ApplianceThemeData.from({
    required Brightness brightness,
    Color? finish,
    Color? signal,
    RawTypeface typeface = barlow,
    RawDensity? density,
    ApplianceDevice? device,
  }) => ApplianceThemeData(
    colors: ApplianceColors.from(
      brightness: brightness,
      finish: finish,
      signal: signal,
    ),
    typeface: typeface,
    density: density,
    device: device,
  );

  /// The colours.
  final ApplianceColors colors;

  /// The text styles.
  final ApplianceTextTheme textTheme;

  /// How close the controls are.
  RawDensity get density =>
      _density ?? device?.density ?? RawDensity.adaptivePlatformDensity;
  final RawDensity? _density;

  /// The device that the components are made for: [ApplianceDevice.desktop] or
  /// [ApplianceDevice.mobile]. When null, it is the one that the app runs on.
  final ApplianceDevice? device;

  /// The font, with the height of its capitals, by which labels are centred.
  /// Give your font's `capHeight`, or let `RawTypeface.fromAsset` read it;
  /// without one, that of Barlow is used.
  ///
  /// ```dart
  /// ApplianceThemeData.from(brightness: Brightness.light, typeface: const RawTypeface(family: 'Inter', capHeight: 0.727))
  /// ```
  final RawTypeface typeface;

  /// Appliance's own font, Barlow.
  static const RawTypeface barlow = RawTypeface(
    family: applianceFontFamily,
    package: applianceFontPackage,
    capHeight: applianceCapHeightFactor,
  );

  /// The height of the font's capitals, as a part of its size.
  double get capHeightFactor => typeface.capHeight ?? applianceCapHeightFactor;

  /// The texture of the plastic, a fine grain by default. With high contrast
  /// there is none.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(texture: const ApplianceTexture(kind: ApplianceTextureKind.ribbed, strength: 0.7))
  /// ```
  final ApplianceTexture texture;

  /// How far a button goes down, how wide the lines between surfaces are and
  /// how strong the light on them is.
  final ApplianceMoulding moulding;

  /// How the small lights look.
  final ApplianceLampStyle lamp;

  /// How the turning knobs look.
  final ApplianceKnobStyle knob;

  /// How the numbers on a display look.
  final ApplianceDisplayKind display;

  /// The icons that the components use, by what they are for. Use `merge` to
  /// replace some of them.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(glyphs: ApplianceThemeData.ownGlyphs.merge(const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX})))
  /// ```
  final RawGlyphs glyphs;

  /// How the components move; [ApplianceMotion.off] for no movement.
  final ApplianceMotion motion;

  /// The least size that a finger or the pointer can press: 40 by 40 and 24 by
  /// 24 by default.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(tapTargets: const RawTapTargets(touch: Size(48, 48)))
  /// ```
  final RawTapTargets tapTargets;

  /// Your own values in the theme, found by their type with [extension].
  final RawThemeExtensions extensions;

  /// Whether components stand in a recess of the surface below them
  /// ([ApplianceMerge]), by their kind. An [ApplianceMergeScope] and a
  /// component's own `merge` come before it.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(
  ///   merges: const ApplianceMerges(byKind: {ApplianceSurface: ApplianceMerge.separate}),
  /// )
  /// ```
  final ApplianceMerges merges;

  /// Your own value of the type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// Appliance's own icons, with some of Lucide.
  static const RawGlyphs ownGlyphs = RawGlyphs({
    RawGlyph.close: applianceCloseGlyph,
    RawGlyph.clear: applianceCrossGlyph,
    RawGlyph.search: applianceLensGlyph,
    RawGlyph.chevronEnd: applianceChevronGlyph,
    RawGlyph.chevronStart: applianceChevronStartGlyph,
    RawGlyph.forward: applianceChevronGlyph,
    RawGlyph.sortable: applianceUpDownGlyph,
    RawGlyph.dropdown: applianceUpDownGlyph,
    RawGlyph.back: applianceBackGlyph,
    RawGlyph.menu: applianceMenuGlyph,
    RawGlyph.more: applianceMoreGlyph,
    RawGlyph.expand: applianceExpandGlyph,
    RawGlyph.collapse: applianceCollapseGlyph,
    RawGlyph.check: applianceCheckGlyph,
    RawGlyph.indeterminate: applianceMinusGlyph,
    RawGlyph.calendar: applianceCalendarGlyph,
    RawGlyph.clock: applianceClockGlyph,
    RawGlyph.reveal: applianceEyeGlyph,
    RawGlyph.conceal: applianceStruckEyeGlyph,
    RawGlyph.sortAscending: applianceSortUpGlyph,
    RawGlyph.sortDescending: applianceSortDownGlyph,
    RawGlyph.dragHandle: applianceGripGlyph,
    RawGlyph.add: appliancePlusGlyph,
    RawGlyph.remove: applianceMinusGlyph,
    RawGlyph.upload: applianceUploadGlyph,
    RawGlyph.busy: applianceBusyGlyph,
    RawGlyph.info: applianceInfoGlyph,
    RawGlyph.success: applianceSuccessGlyph,
    RawGlyph.warning: applianceWarningGlyph,
    RawGlyph.error: applianceErrorGlyph,
  });

  /// The corners of all components, [defaultShapeScheme] by default.
  ///
  /// ```dart
  /// final softer = ApplianceThemeData.light().copyWith(
  ///   shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
  ///     corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.25),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Appliance's own corners: round, with radii of 6, 10, 12, 14 and 16.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 6,
      small: 10,
      medium: 12,
      large: 14,
      extraLarge: 16,
    ),
  );

  /// The corner radii that suit Appliance, as a help for tests and editors. A
  /// [shapeScheme] outside of them is still drawn as given.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(4, 8),
    small: RawBand(6, 14),
    medium: RawBand(8, 16),
    large: RawBand(10, 20),
    extraLarge: RawBand(12, 24),
  );

  /// The corners of a small control, as a checkbox; 6 by default.
  double get radiusSmallKey => shapeScheme.corners.extraSmall;

  /// The corners of a button; 10 by default.
  double get radiusKey => shapeScheme.corners.small;

  /// The corners of a text field, the same as [radiusKey].
  double get radiusWell => shapeScheme.corners.small;

  /// The corners of a segmented button; 12 by default.
  double get radiusTrough => shapeScheme.corners.medium;

  /// The corners of a panel; 14 by default.
  double get radiusPanel => shapeScheme.corners.large;

  /// The corners of a dialog, a sheet or a menu; 16 by default.
  double get radiusLid => shapeScheme.corners.extraLarge;

  /// The style of [ApplianceButton] and of the buttons in an
  /// [ApplianceToggleGroup].
  final ApplianceStyle? buttonStyle;

  /// The style of [ApplianceButton.filled].
  final ApplianceStyle? filledButtonStyle;

  /// The style of [ApplianceButton.text].
  final ApplianceStyle? textButtonStyle;

  /// The style of [ApplianceIconButton].
  final ApplianceStyle? iconButtonStyle;

  /// The style of [ApplianceTextField] and the other text fields, as
  /// [ApplianceCombobox], [ApplianceTagInput] and [ApplianceDateField].
  final ApplianceStyle? textFieldStyle;

  /// The style of [ApplianceSelect], and of the buttons [ApplianceDatePicker]
  /// and [ApplianceDateRangePicker].
  final ApplianceStyle? selectStyle;

  /// The style of every open list, as of a select or a menu.
  final ApplianceStyle? menuStyle;

  /// The style of [ApplianceCheckbox], [ApplianceRadio], [ApplianceSwitch] and
  /// [ApplianceToolbar].
  final ApplianceStyle? toggleStyle;

  /// The style of [ApplianceSegmentedButton] and [ApplianceTabBar].
  final ApplianceStyle? selectorStyle;

  /// The style of [ApplianceSlider], [ApplianceRangeSlider], [ApplianceKnob],
  /// [ApplianceDialPicker] and [ApplianceRating].
  final ApplianceStyle? sliderStyle;

  /// The style of [ApplianceStepper].
  final ApplianceStyle? stepperStyle;

  /// The style of [AppliancePanel], [ApplianceListGroup], [ApplianceMedia] and
  /// [ApplianceDropZone].
  final ApplianceStyle? panelStyle;

  /// The style of [ApplianceListTile], [ApplianceDisclosure],
  /// [ApplianceTimeline], [ApplianceDescriptionList] and [ApplianceDivider].
  final ApplianceStyle? listTileStyle;

  /// The style of [ApplianceNavigationBar], [ApplianceNavigationRail] and
  /// [ApplianceSideNavigation].
  final ApplianceStyle? navigationStyle;

  /// The style of [ApplianceDialog] and the sheets.
  final ApplianceStyle? dialogStyle;

  /// The style of toasts.
  final ApplianceStyle? toastStyle;

  /// The style of [ApplianceLink] and [ApplianceBreadcrumb].
  final ApplianceStyle? linkStyle;

  /// The style of [ApplianceChip].
  final ApplianceStyle? chipStyle;

  /// The style of [ApplianceTag], [ApplianceBadge] and [ApplianceKbd].
  final ApplianceStyle? tagStyle;

  /// The style of the displays, as in [ApplianceOtpField],
  /// [ApplianceTimePicker], [ApplianceMeter], [ApplianceStatusView],
  /// [ApplianceEmptyState], [ApplianceCarousel] and [ApplianceColorPicker].
  final ApplianceStyle? displayStyle;

  /// The style of [ApplianceTooltip].
  final ApplianceStyle? tooltipStyle;

  /// The style of [AppliancePopover] and [ApplianceHoverCard].
  final ApplianceStyle? popoverStyle;

  /// The style of [ApplianceTable] and [ApplianceDataTable].
  final ApplianceStyle? tableStyle;

  /// The style of [ApplianceBanner].
  final ApplianceStyle? bannerStyle;

  /// The style of [ApplianceProgressBar], [ApplianceProgressRing],
  /// [ApplianceSkeleton], [ApplianceStepProgress] and [AppliancePageDots].
  final ApplianceStyle? progressStyle;

  /// The style of [ApplianceLineChart], [ApplianceBarChart],
  /// [ApplianceAreaChart], [ApplianceDonutChart] and [ApplianceSparkline].
  final ApplianceStyle? chartStyle;

  /// The style of [ApplianceAvatar].
  final ApplianceStyle? avatarStyle;

  /// The style of [ApplianceCalendar] and of the calendar in the date pickers.
  final ApplianceStyle? calendarStyle;

  /// The style of [ApplianceAppBar].
  final ApplianceStyle? appBarStyle;

  /// The style of [ApplianceTabBar], over [selectorStyle].
  final ApplianceStyle? tabBarStyle;

  /// The style of [ApplianceSheet], [ApplianceSideSheet] and
  /// [ApplianceActionSheet], over [dialogStyle].
  final ApplianceStyle? sheetStyle;

  /// The style of [AppliancePagination], over [navigationStyle] for the buttons
  /// and [buttonStyle] for the text style of the numbers.
  final ApplianceStyle? paginationStyle;

  /// The style of [ApplianceTree], over [tableStyle].
  final ApplianceStyle? treeStyle;

  /// The style of [ApplianceSectionHeader].
  final ApplianceStyle? sectionHeaderStyle;

  /// The style of [ApplianceFieldLabel].
  final ApplianceStyle? fieldLabelStyle;

  /// The style of [ApplianceScrollArea].
  final ApplianceStyle? scrollAreaStyle;

  /// The style of [ApplianceSplitView].
  final ApplianceStyle? splitViewStyle;

  /// The style of [ApplianceSwipeActions].
  final ApplianceStyle? swipeActionsStyle;

  /// The style of [ApplianceRefresh].
  final ApplianceStyle? refreshStyle;

  /// The style of [ApplianceReorderableList].
  final ApplianceStyle? reorderableListStyle;

  /// The style of `ApplianceAnimatedRows`.
  final ApplianceStyle? animatedRowsStyle;

  /// The style of `ApplianceArrivingText`.
  final ApplianceStyle? arrivingTextStyle;

  /// The style of `ApplianceCodeBlock`.
  final ApplianceStyle? codeBlockStyle;

  /// The style of `ApplianceCounter`.
  final ApplianceStyle? counterStyle;

  /// The style of `ApplianceFollowEnd`.
  final ApplianceStyle? followEndStyle;

  /// The style of `ApplianceSoundBars`.
  final ApplianceStyle? soundBarsStyle;

  /// The style of `ApplianceSwap`.
  final ApplianceStyle? swapStyle;

  /// The style of `ApplianceWorkMark`.
  final ApplianceStyle? workMarkStyle;

  /// The style of `ApplianceSlideToConfirm` and `ApplianceHoldToConfirm`.
  final ApplianceStyle? confirmStyle;

  /// The style of the list of `ApplianceMentions`, over [menuStyle].
  final ApplianceStyle? mentionsStyle;

  /// The style of the image viewer: `backgroundColor` is for the area behind
  /// the image, `foregroundColor` and `textStyle` for the title.
  final ApplianceStyle? imageViewerStyle;

  /// The style of `ApplianceBoard`.
  final ApplianceStyle? boardStyle;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// The height of a button with this [density].
  double get controlHeight =>
      ApplianceMetrics.controlHeight + density.heightDelta;

  /// A copy with the given values replaced. New [colors] also reach the text
  /// styles, and a new [typeface] sets them in its font, unless you give a
  /// [textTheme].
  ApplianceThemeData copyWith({
    ApplianceColors? colors,
    ApplianceTextTheme? textTheme,
    RawDensity? density,
    ApplianceDevice? device,
    RawTypeface? typeface,
    ApplianceTexture? texture,
    ApplianceMoulding? moulding,
    ApplianceLampStyle? lamp,
    ApplianceKnobStyle? knob,
    ApplianceDisplayKind? display,
    RawGlyphs? glyphs,
    ApplianceMotion? motion,
    RawTapTargets? tapTargets,
    RawThemeExtensions? extensions,
    ApplianceMerges? merges,
    RawShapeScheme? shapeScheme,
    ApplianceStyle? buttonStyle,
    ApplianceStyle? filledButtonStyle,
    ApplianceStyle? textButtonStyle,
    ApplianceStyle? iconButtonStyle,
    ApplianceStyle? textFieldStyle,
    ApplianceStyle? selectStyle,
    ApplianceStyle? menuStyle,
    ApplianceStyle? toggleStyle,
    ApplianceStyle? selectorStyle,
    ApplianceStyle? sliderStyle,
    ApplianceStyle? stepperStyle,
    ApplianceStyle? panelStyle,
    ApplianceStyle? listTileStyle,
    ApplianceStyle? navigationStyle,
    ApplianceStyle? dialogStyle,
    ApplianceStyle? toastStyle,
    ApplianceStyle? linkStyle,
    ApplianceStyle? chipStyle,
    ApplianceStyle? tagStyle,
    ApplianceStyle? displayStyle,
    ApplianceStyle? tooltipStyle,
    ApplianceStyle? popoverStyle,
    ApplianceStyle? tableStyle,
    ApplianceStyle? bannerStyle,
    ApplianceStyle? progressStyle,
    ApplianceStyle? chartStyle,
    ApplianceStyle? avatarStyle,
    ApplianceStyle? calendarStyle,
    ApplianceStyle? appBarStyle,
    ApplianceStyle? tabBarStyle,
    ApplianceStyle? sheetStyle,
    ApplianceStyle? paginationStyle,
    ApplianceStyle? treeStyle,
    ApplianceStyle? sectionHeaderStyle,
    ApplianceStyle? fieldLabelStyle,
    ApplianceStyle? scrollAreaStyle,
    ApplianceStyle? splitViewStyle,
    ApplianceStyle? swipeActionsStyle,
    ApplianceStyle? refreshStyle,
    ApplianceStyle? reorderableListStyle,
    ApplianceStyle? animatedRowsStyle,
    ApplianceStyle? arrivingTextStyle,
    ApplianceStyle? codeBlockStyle,
    ApplianceStyle? counterStyle,
    ApplianceStyle? followEndStyle,
    ApplianceStyle? soundBarsStyle,
    ApplianceStyle? swapStyle,
    ApplianceStyle? workMarkStyle,
    ApplianceStyle? confirmStyle,
    ApplianceStyle? mentionsStyle,
    ApplianceStyle? imageViewerStyle,
    ApplianceStyle? boardStyle,
  }) => ApplianceThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (typeface != null
            ? ApplianceTextTheme.from(colors ?? this.colors, typeface: typeface)
            : colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? _density,
    device: device ?? this.device,
    typeface: typeface ?? this.typeface,
    texture: texture ?? this.texture,
    moulding: moulding ?? this.moulding,
    lamp: lamp ?? this.lamp,
    knob: knob ?? this.knob,
    display: display ?? this.display,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    tapTargets: tapTargets ?? this.tapTargets,
    extensions: extensions ?? this.extensions,
    merges: merges ?? this.merges,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    selectorStyle: selectorStyle ?? this.selectorStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    panelStyle: panelStyle ?? this.panelStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    displayStyle: displayStyle ?? this.displayStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    fieldLabelStyle: fieldLabelStyle ?? this.fieldLabelStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    refreshStyle: refreshStyle ?? this.refreshStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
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
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
  );

  List<ApplianceStyle?> get _styles => [
    buttonStyle,
    filledButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    menuStyle,
    toggleStyle,
    selectorStyle,
    sliderStyle,
    stepperStyle,
    panelStyle,
    listTileStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    linkStyle,
    chipStyle,
    tagStyle,
    displayStyle,
    tooltipStyle,
    popoverStyle,
    tableStyle,
    bannerStyle,
    progressStyle,
    chartStyle,
    avatarStyle,
    calendarStyle,
    appBarStyle,
    tabBarStyle,
    sheetStyle,
    paginationStyle,
    treeStyle,
    sectionHeaderStyle,
    fieldLabelStyle,
    scrollAreaStyle,
    splitViewStyle,
    swipeActionsStyle,
    refreshStyle,
    reorderableListStyle,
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
    imageViewerStyle,
    boardStyle,
  ];

  /// The step between [a] and [b] at [t].
  static ApplianceThemeData lerp(
    ApplianceThemeData a,
    ApplianceThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    ApplianceStyle? at(int i) => RawStyle.lerp(x[i], y[i], t);
    return ApplianceThemeData(
      colors: ApplianceColors.lerp(a.colors, b.colors, t),
      textTheme: ApplianceTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      texture: ApplianceTexture.lerp(a.texture, b.texture, t),
      moulding: ApplianceMoulding.lerp(a.moulding, b.moulding, t),
      lamp: ApplianceLampStyle.lerp(a.lamp, b.lamp, t),
      knob: t < 0.5 ? a.knob : b.knob,
      display: t < 0.5 ? a.display : b.display,
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: ApplianceMotion.lerp(a.motion, b.motion, t),
      tapTargets: RawTapTargets.lerp(a.tapTargets, b.tapTargets, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      merges: t < 0.5 ? a.merges : b.merges,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      buttonStyle: at(0),
      filledButtonStyle: at(1),
      textButtonStyle: at(2),
      iconButtonStyle: at(3),
      textFieldStyle: at(4),
      selectStyle: at(5),
      menuStyle: at(6),
      toggleStyle: at(7),
      selectorStyle: at(8),
      sliderStyle: at(9),
      stepperStyle: at(10),
      panelStyle: at(11),
      listTileStyle: at(12),
      navigationStyle: at(13),
      dialogStyle: at(14),
      toastStyle: at(15),
      linkStyle: at(16),
      chipStyle: at(17),
      tagStyle: at(18),
      displayStyle: at(19),
      tooltipStyle: at(20),
      popoverStyle: at(21),
      tableStyle: at(22),
      bannerStyle: at(23),
      progressStyle: at(24),
      chartStyle: at(25),
      avatarStyle: at(26),
      calendarStyle: at(27),
      appBarStyle: at(28),
      tabBarStyle: at(29),
      sheetStyle: at(30),
      paginationStyle: at(31),
      treeStyle: at(32),
      sectionHeaderStyle: at(33),
      fieldLabelStyle: at(34),
      scrollAreaStyle: at(35),
      splitViewStyle: at(36),
      swipeActionsStyle: at(37),
      refreshStyle: at(38),
      reorderableListStyle: at(39),
      animatedRowsStyle: at(40),
      arrivingTextStyle: at(41),
      codeBlockStyle: at(42),
      counterStyle: at(43),
      followEndStyle: at(44),
      soundBarsStyle: at(45),
      swapStyle: at(46),
      workMarkStyle: at(47),
      confirmStyle: at(48),
      mentionsStyle: at(49),
      imageViewerStyle: at(50),
      boardStyle: at(51),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other._density == _density &&
      other.device == device &&
      other.typeface == typeface &&
      other.texture == texture &&
      other.moulding == moulding &&
      other.lamp == lamp &&
      other.knob == knob &&
      other.display == display &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.tapTargets == tapTargets &&
      other.extensions == extensions &&
      other.shapeScheme == shapeScheme &&
      other.merges == merges &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    _density,
    device,
    typeface,
    texture,
    moulding,
    lamp,
    knob,
    display,
    glyphs,
    motion,
    tapTargets,
    extensions,
    shapeScheme,
    merges,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ApplianceColors>('colors', colors))
      ..add(DiagnosticsProperty<ApplianceTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<ApplianceDevice>('device', device, defaultValue: null))
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<ApplianceTexture>('texture', texture))
      ..add(DiagnosticsProperty<ApplianceMoulding>('moulding', moulding))
      ..add(DiagnosticsProperty<ApplianceLampStyle>('lamp', lamp))
      ..add(DiagnosticsProperty<ApplianceKnobStyle>('knob', knob))
      ..add(EnumProperty<ApplianceDisplayKind>('display', display))
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<ApplianceMotion>('motion', motion))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(
        DiagnosticsProperty<ApplianceMerges>(
          'merges',
          merges,
          defaultValue: const ApplianceMerges(),
        ),
      );
  }
}

/// Gives the components in [child] the theme [data]. It also sets the text
/// style, the icons, the scroll behaviour and the colours of selected text.
/// Material widgets in it keep Material's theme.
///
/// [ApplianceApp] and [ApplianceHost] have one already.
///
/// ```dart
/// ApplianceTheme(data: ApplianceThemeData.dark(), child: const LarderHome())
/// ```
class ApplianceTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const ApplianceTheme({super.key, required this.data, required this.child});

  /// The theme.
  final ApplianceThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  static final ApplianceThemeData _fallback = ApplianceThemeData.light();

  /// The theme for [context], or the one in light mode when there is none.
  static ApplianceThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme for [context], or null when there is none.
  static ApplianceThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedApplianceTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return _InheritedApplianceTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // What is made for a finger is as large to press with a mouse.
          targets: data.device == ApplianceDevice.mobile
              ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
              : data.tapTargets,
          child: DefaultSelectionStyle(
            cursorColor: colors.signal,
            selectionColor: colors.signal.withValues(alpha: 0.3),
            child: IconTheme(
              data: IconThemeData(color: colors.text, size: 20),
              child: DefaultTextStyle(
                style: data.textTheme.body,
                // Appliance's bar on a desktop, never Material's.
                child: ScrollConfiguration(
                  behavior: ApplianceScrollBehavior(colors.textMuted),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ApplianceThemeData>('data', data));
  }
}

class _InheritedApplianceTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedApplianceTheme({required this.theme, required super.child});

  final ApplianceTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ApplianceTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedApplianceTheme old) =>
      theme.data != old.theme.data;
}

/// An [ApplianceTheme] that moves to a new [data], as from light to dark. With
/// Reduce Motion it changes at once.
///
/// ```dart
/// AnimatedApplianceTheme(data: dark ? ApplianceThemeData.dark() : ApplianceThemeData.light(), child: page)
/// ```
class AnimatedApplianceTheme extends StatefulWidget {
  /// A theme that moves to [data] whenever it changes.
  const AnimatedApplianceTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to move to.
  final ApplianceThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  @override
  State<AnimatedApplianceTheme> createState() => _AnimatedApplianceThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ApplianceThemeData>('data', data));
  }
}

class _AnimatedApplianceThemeState extends State<AnimatedApplianceTheme>
    with SingleTickerProviderStateMixin {
  // The whole panel's light changing (light to dark): slower than a lamp, as
  // a room's light is, settled in about 380 ms.
  static const double _fadeStiffness = 300;

  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late ApplianceThemeData _from = widget.data;
  late ApplianceThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedApplianceTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = ApplianceThemeData.lerp(_from, _to, _t.value);
    _to = widget.data;
    if (rawReduceMotionOf(context)) {
      _t.value = 1;
      return;
    }
    _t
      ..value = 0
      ..springTo(1, rawSpring(dampingRatio: 1, stiffness: _fadeStiffness));
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => ApplianceTheme(
      data: _t.value >= 1 ? _to : ApplianceThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads the theme from a [BuildContext].
extension ApplianceThemeContext on BuildContext {
  /// The theme for this context, as [ApplianceTheme.of].
  ApplianceThemeData get applianceTheme => ApplianceTheme.of(this);
}

/// How pages scroll in Appliance: with a thin scroll bar on a desktop and a
/// stretch at the end on Android. [ApplianceTheme] sets it for the widgets in
/// it.
///
/// ```dart
/// ScrollConfiguration(behavior: ApplianceScrollBehavior(ApplianceTheme.of(context).colors.textMuted), child: ListView(children: const [Text('Kettle')]))
/// ```
@immutable
class ApplianceScrollBehavior extends ScrollBehavior {
  /// A behaviour with a scroll bar in the colour [thumb].
  const ApplianceScrollBehavior(this.thumb);

  /// The colour of the scroll bar, which is drawn lighter than given.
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
  bool shouldNotify(ApplianceScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
