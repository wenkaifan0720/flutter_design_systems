/// Appliance's theme: its colours (the plastic, the print, the signal), its
/// type, its measures, its motion, its density, and the [ApplianceTheme]
/// every app installs once in its `builder:`.
library;

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'fonts.dart';
import 'page_transitions.dart';
import 'shared/glyphs.dart';
import 'shared/platform_words.dart';

/// How one part of Appliance looks, as Material's `ButtonStyle` is: every
/// slot a `WidgetStateProperty`, read from a part's `style:` first, then from
/// its component theme on [ApplianceThemeData], then from the look's own
/// default.
///
/// ```dart
/// final wide = ApplianceStyle(padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef ApplianceStyle = RawStyle;

/// How tight Appliance's controls stand: [RawDensity.standard] (a 48 px
/// key), [RawDensity.comfortable] (44) or [RawDensity.compact] (40).
/// A control's tap target stays at the minimum for the input whatever the
/// density. [ApplianceThemeData.density] defaults to
/// [RawDensity.adaptivePlatformDensity]: compact on a desktop, standard
/// on a phone.
typedef ApplianceDensity = RawDensity;

/// The depth a part stands at, lit from the top: every part uses one, and a
/// change of state moves it between them (a press sinks a raised key).
enum ApplianceDepth {
  /// Below the panel: a field's well, a display, a selector's trough, a
  /// switch's slot. Shaded along its top inside edge.
  sunken,

  /// Flush with the housing: a faceplate seated at a parting line, the
  /// housing itself.
  level,

  /// Above the panel: a key, a cap, a knob, a selector's block. A highlight
  /// on its top edge and a soft shade under it.
  raised,
}

/// The look's fixed measures. A key's travel, a parting line's width and a
/// focus border's are the theme's [ApplianceThemeData.moulding]; a lamp's size
/// is its [ApplianceThemeData.lamp].
abstract final class ApplianceMetrics {
  /// The space between a trough's wall and its block, on every side.
  static const double troughInset = 4;

  /// A key's height at [RawDensity.standard], before density.
  static const double controlHeight = 48;

  /// How far a key's lamp stands in from its top and start corner.
  static const double lampInset = 8;

  /// The space between a slide switch's slot and its cap, each side.
  static const double capInset = 3;

  /// The space round a display window's words, each side.
  static const double windowInset = 4;

  /// The widest a form, a dialog or a reading column stands.
  static const double readingWidth = 560;
}

/// Appliance's spacing, on a 4 px grid ([RawSpacingScope] declares it).
abstract final class ApplianceSpacing {
  /// The grid every gap, inset and offset stands on.
  static const double grid = 4;

  /// Inside a control: a lamp and its text.
  static const double tight = 4;

  /// A hairline, under the grid: a tree's rows apart, a scroll thumb in its
  /// track, a small picture in its ring, a tag's key off its neighbours.
  static const double hair = 1;

  /// Two hairlines, under the grid: the caps of one shortcut, a picture in
  /// its ring, a term over its value on a phone.
  static const double nudge = 2;

  /// Between a label and its field, between lines of one item.
  static const double small = 8;

  /// Between keys in a row, a short gap.
  static const double medium = 12;

  /// A faceplate's inset, and the page margin on a phone.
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
}

/// Appliance's colours, by role: the plastic (the grained housing, the
/// smooth faceplates, the keys and wells), the print (the legends), the
/// signal (the main key, the lamps, the focus backlight) and the display (in
/// light mode a pale LCD with dark figures, as on a clock radio; in dark mode smoked
/// glass with lit ones).
///
/// [ApplianceColors.light] is warm-white plastic in a highlighted space;
/// [ApplianceColors.dark] the same plastic in a dim one, its legends
/// backlit, its lamps blooming. [ApplianceColors.from] recolours the finish
/// and the signal, each part at its own tone.
@immutable
class ApplianceColors with Diagnosticable {
  /// Every role given.
  const ApplianceColors({
    required this.brightness,
    required this.housingTop,
    required this.housingBottom,
    Color? surface,
    @Deprecated('Use surface. This was deprecated in appliance_ui 4.1.0.')
    Color? face,
    required this.well,
    required this.trough,
    required this.slot,
    required this.keyTop,
    required this.keyBottom,
    required this.keyDownTop,
    required this.keyDownBottom,
    Color? text,
    @Deprecated('Use text. This was deprecated in appliance_ui 4.1.0.')
    Color? print,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in appliance_ui 4.1.0.')
    Color? printMuted,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in appliance_ui 4.1.0.')
    Color? printDisabled,
    required this.hairline,
    required this.seamShade,
    required this.seamLight,
    required this.shade,
    required this.highlight,
    required this.signal,
    required this.signalTop,
    required this.signalBottom,
    required this.onSignal,
    Color? signalText,
    @Deprecated('Use signalText. This was deprecated in appliance_ui 4.1.0.')
    Color? signalInk,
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
    @Deprecated('Use textQuiet. This was deprecated in appliance_ui 4.1.0.')
    Color? printQuiet,
    Color? displaySignal,
  }) : assert(
         (signalText ?? signalInk) != null,
         'ApplianceColors needs signalText.',
       ),
       signalText = signalText ?? signalInk ?? const Color(0x00000000),
       assert(
         (textDisabled ?? printDisabled) != null,
         'ApplianceColors needs textDisabled.',
       ),
       textDisabled = textDisabled ?? printDisabled ?? const Color(0x00000000),
       assert(
         (textMuted ?? printMuted) != null,
         'ApplianceColors needs textMuted.',
       ),
       textMuted = textMuted ?? printMuted ?? const Color(0x00000000),
       assert((text ?? print) != null, 'ApplianceColors needs text.'),
       text = text ?? print ?? const Color(0x00000000),
       assert((surface ?? face) != null, 'ApplianceColors needs surface.'),
       surface = surface ?? face ?? const Color(0x00000000),
       textQuiet =
           textQuiet ??
           printQuiet ??
           textMuted ??
           printMuted ??
           const Color(0x00000000),
       displaySignal = displaySignal ?? signal;

  /// Warm-white moulded plastic in a highlighted space, signal orange.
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
    // stay apart, as by night.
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

  /// The same plastic in a dim space: the housing warm grey, the legends
  /// backlit, the lamps blooming.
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

  /// Appliance by [brightness] with the plastic moulded toward [finish] (its
  /// hue at each part's own tone, a little of its chroma: the tones stay the
  /// look's, so the print keeps its contrast; in dark mode the plastic holds
  /// little chroma, so a cream finish is a warm graphite, never brown) and
  /// [signal] for the main key, the lamps and the focus backlight, drawn as
  /// given: its legend the print or white, whichever reads better on it; its
  /// words, its focus backlight and its trace on a display its hue at the
  /// tones of Appliance's own, so they sit on the plastic as the orange's do.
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

  /// Day or night.
  final Brightness brightness;

  /// The housing's grained plastic at the top of a bar or a page.
  final Color housingTop;

  /// The housing's grained plastic at the bottom.
  final Color housingBottom;

  /// A faceplate: the smooth plastic every reading surface is.
  final Color surface;

  /// The same as [surface].
  @Deprecated('Use surface. This was deprecated in appliance_ui 4.1.0.')
  Color get face => surface;

  /// A field's sunken well.
  final Color well;

  /// A selector's or a switch's sunken trough.
  final Color trough;

  /// A slider's dark slot.
  final Color slot;

  /// A key's plastic at its top.
  final Color keyTop;

  /// A key's plastic at its bottom.
  final Color keyBottom;

  /// A latched key's plastic at its top (it sits low, in shade).
  final Color keyDownTop;

  /// A latched key's plastic at its bottom.
  final Color keyDownBottom;

  /// The printed legends: titles, words, glyphs.
  final Color text;

  /// The same as [text].
  @Deprecated('Use text. This was deprecated in appliance_ui 4.1.0.')
  Color get print => text;

  /// Secondary legends: a row's supporting line, a caption, a field's hint.
  final Color textMuted;

  /// The same as [textMuted].
  @Deprecated('Use textMuted. This was deprecated in appliance_ui 4.1.0.')
  Color get printMuted => textMuted;

  /// A disabled part's legend.
  final Color textDisabled;

  /// The same as [textDisabled].
  @Deprecated('Use textDisabled. This was deprecated in appliance_ui 4.1.0.')
  Color get printDisabled => textDisabled;

  /// A hairline seam between rows of one faceplate.
  final Color hairline;

  /// The parting line's shaded side.
  final Color seamShade;

  /// The parting line's lit side, just below it.
  final Color seamLight;

  /// The colour every shade is cast in, at its own strength.
  final Color shade;

  /// The highlight the light leaves on a raised part's top edge.
  final Color highlight;

  /// The signal: the main key's plastic, a lamp's light.
  final Color signal;

  /// The signal key's plastic at its top.
  final Color signalTop;

  /// The signal key's plastic at its bottom.
  final Color signalBottom;

  /// Legends on the signal key.
  final Color onSignal;

  /// The signal as words (a link, a price you can act on), on the housing, a
  /// faceplate, a well and a key.
  final Color signalText;

  /// The same as [signalText].
  @Deprecated('Use signalText. This was deprecated in appliance_ui 4.1.0.')
  Color get signalInk => signalText;

  /// The focus backlight round a focused key's foot, on the housing and on a
  /// faceplate.
  final Color focus;

  /// A lamp that is out.
  final Color lampOff;

  /// A destructive action's legend, and an error's.
  final Color danger;

  /// Legends on a danger key.
  final Color onDanger;

  /// A display window's glass (a chart's, a readout's, a toast's): in light mode a
  /// pale LCD, in dark mode smoked glass.
  final Color display;

  /// A display's figures: dark segments on the day's LCD, a highlighted legend on
  /// the night's glass.
  final Color onDisplay;

  /// Brushed aluminium in the light.
  final Color metalLight;

  /// Brushed aluminium in shade.
  final Color metalDark;

  /// What dims the housing under a lid.
  final Color scrim;

  /// The ready lamp: a job done, a success.
  final Color ready;

  /// Quiet legends that still read apart from a disabled one
  /// ([textDisabled]): a day outside the month. [textMuted] unless given.
  final Color textQuiet;

  /// The same as [textQuiet].
  @Deprecated('Use textQuiet. This was deprecated in appliance_ui 4.1.0.')
  Color get printQuiet => textQuiet;

  /// The signal on a display's glass: a chart's first trace. [signal]
  /// unless given.
  final Color displaySignal;

  /// The print or the faceplate's white, whichever reads better on
  /// [background].
  Color onColor(Color background) =>
      RawPalette.mostReadable([text, surface], on: [background]);

  /// A copy with the given roles replaced.
  ApplianceColors copyWith({
    Brightness? brightness,
    Color? housingTop,
    Color? housingBottom,
    Color? surface,
    @Deprecated('Use surface. This was deprecated in appliance_ui 4.1.0.')
    Color? face,
    Color? well,
    Color? trough,
    Color? slot,
    Color? keyTop,
    Color? keyBottom,
    Color? keyDownTop,
    Color? keyDownBottom,
    Color? text,
    @Deprecated('Use text. This was deprecated in appliance_ui 4.1.0.')
    Color? print,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in appliance_ui 4.1.0.')
    Color? printMuted,
    Color? textDisabled,
    @Deprecated('Use textDisabled. This was deprecated in appliance_ui 4.1.0.')
    Color? printDisabled,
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
    @Deprecated('Use signalText. This was deprecated in appliance_ui 4.1.0.')
    Color? signalInk,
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
    @Deprecated('Use textQuiet. This was deprecated in appliance_ui 4.1.0.')
    Color? printQuiet,
    Color? displaySignal,
  }) => ApplianceColors(
    brightness: brightness ?? this.brightness,
    housingTop: housingTop ?? this.housingTop,
    housingBottom: housingBottom ?? this.housingBottom,
    surface: surface ?? face ?? this.surface,
    well: well ?? this.well,
    trough: trough ?? this.trough,
    slot: slot ?? this.slot,
    keyTop: keyTop ?? this.keyTop,
    keyBottom: keyBottom ?? this.keyBottom,
    keyDownTop: keyDownTop ?? this.keyDownTop,
    keyDownBottom: keyDownBottom ?? this.keyDownBottom,
    text: text ?? print ?? this.text,
    textMuted: textMuted ?? printMuted ?? this.textMuted,
    textDisabled: textDisabled ?? printDisabled ?? this.textDisabled,
    hairline: hairline ?? this.hairline,
    seamShade: seamShade ?? this.seamShade,
    seamLight: seamLight ?? this.seamLight,
    shade: shade ?? this.shade,
    highlight: highlight ?? this.highlight,
    signal: signal ?? this.signal,
    signalTop: signalTop ?? this.signalTop,
    signalBottom: signalBottom ?? this.signalBottom,
    onSignal: onSignal ?? this.onSignal,
    signalText: signalText ?? signalInk ?? this.signalText,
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
    textQuiet: textQuiet ?? printQuiet ?? this.textQuiet,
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

  /// Between [a] and [b] by [t]: day turning to night.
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
  // A signal in a lamp's own hue (a green brand, a red one) would read as
  // the ready lamp or the danger lamp: that lamp turns to 40° from the
  // signal, the side it already stood, at its own tone. Measured on the
  // signal as given against the day's lamps, so day and night agree; warm's
  // orange stands 31° from red, so 30° is the least apart.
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

/// Appliance's text styles: four a screen reads in (a title, the body, a
/// secondary line and a key's label), the caps legend printed over a group,
/// a display for the one figure a screen leads with, and a heading for a top
/// bar or a panel.
@immutable
class ApplianceTextTheme with Diagnosticable {
  /// Every style given.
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

  /// Appliance's styles in [colors], set in [typeface] (Barlow by default).
  factory ApplianceTextTheme.from(
    ApplianceColors colors, {
    RawTypeface typeface = ApplianceThemeData.barlow,
  }) {
    final family = typeface.family;
    final package = typeface.package;
    final fallback = typeface.fallback;
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      Color color, {
      double tracking = 0,
    }) => TextStyle(
      inherit: false,
      fontFamily: family,
      package: package,
      fontFamilyFallback: fallback.isEmpty ? null : fallback,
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

  /// The one figure or name a screen leads with: 30 px.
  final TextStyle display;

  /// A page's title: 22 px.
  final TextStyle title;

  /// A top bar's title, a faceplate's heading: 17 px.
  final TextStyle heading;

  /// What people read: 16 px.
  final TextStyle body;

  /// A supporting line: 14 px, muted.
  final TextStyle secondary;

  /// A key's legend: 16 px medium.
  final TextStyle label;

  /// The caps legend printed over a group: 12 px, tracked; set it in
  /// capitals.
  final TextStyle legend;

  /// Figures that line up (a price, a count): tabular, 16 px medium.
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

  /// A copy with the given styles replaced.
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

  /// These styles moved from [from] to [to]: a style in [from]'s print or
  /// muted print takes [to]'s; its surface, sizes and any other colour stay.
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

  /// Between [a] and [b] by [t].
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

/// Appliance's theme: its [colors], its [textTheme], its [density], whether
/// its housing carries its moulded grain ([texture]), and a component style
/// per part, as Flutter's `ThemeData` holds a `ButtonStyle` per button.
///
/// [ApplianceThemeData.light] and [ApplianceThemeData.dark] are warm, the
/// look's own palette ([defaultPalette]); [ApplianceThemeData.fromPalette]
/// builds an app's own palette, and [ApplianceThemeData.from] recolours the
/// finish and the signal for a brand.
///
/// ```dart
/// ApplianceTheme(data: ApplianceThemeData.light(), child: child)
/// ```
@immutable
class ApplianceThemeData with Diagnosticable {
  /// Every setting given.
  ApplianceThemeData({
    required this.colors,
    ApplianceTextTheme? textTheme,
    RawDensity? density,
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
  }) : textTheme =
           textTheme ?? ApplianceTextTheme.from(colors, typeface: typeface),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Warm-white plastic in light mode.
  factory ApplianceThemeData.light({RawDensity? density}) =>
      ApplianceThemeData(colors: ApplianceColors.light, density: density);

  /// The same plastic in a dim space.
  factory ApplianceThemeData.dark({RawDensity? density}) =>
      ApplianceThemeData(colors: ApplianceColors.dark, density: density);

  /// Appliance's own palette, warm: warm-white plastic and an orange
  /// signal, in light and dark mode. [ApplianceHost] and [ApplianceApp] take it
  /// when they are given no palette. An app's own is a [RawNamedPalette] whose
  /// first swatch is its signal and second its plastic
  /// ([ApplianceThemeData.fromPalette]).
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'warm',
    label: 'Warm',
    swatches: [Color(0xFFEE6A26), Color(0xFFF7F6F2)],
    darkSwatches: [Color(0xFFEE6A26), Color(0xFF383733)],
  );

  /// [palette] for [brightness]: Appliance's own ([ApplianceThemeData.light]
  /// or [ApplianceThemeData.dark]) for [defaultPalette]; an app's own
  /// [RawNamedPalette] lights the signal in its first swatch and moulds the
  /// plastic toward its second ([ApplianceThemeData.from]), its text and
  /// focus at the tones that read.
  ///
  /// ```dart
  /// ApplianceThemeData.fromPalette(const RawNamedPalette(id: 'sea', label: 'Sea', swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)], darkSwatches: [Color(0xFF5AA7E0), Color(0xFF14212B)]), Brightness.light)
  /// ```
  factory ApplianceThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
  }) {
    if (palette == defaultPalette) {
      return ApplianceThemeData(
        colors: brightness == Brightness.dark
            ? ApplianceColors.dark
            : ApplianceColors.light,
        density: density,
      );
    }
    final swatches = palette.swatches;
    return ApplianceThemeData.from(
      brightness: brightness,
      signal: swatches.isEmpty ? null : swatches.first,
      finish: swatches.length < 2 ? null : swatches[1],
      density: density,
    );
  }

  /// [brightness]'s Appliance, or a brand's: the plastic tinted toward
  /// [finish] and the signal in [signal] ([ApplianceColors.from]), set in
  /// [typeface] when given (its legends centred by its cap height). Given
  /// none of the three, it is [ApplianceThemeData.light] or
  /// [ApplianceThemeData.dark]. A signal within 30° of the ready lamp's
  /// green or the danger lamp's red turns that lamp 40° away from it, so a
  /// green or red brand never reads as a status.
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
  }) => ApplianceThemeData(
    colors: ApplianceColors.from(
      brightness: brightness,
      finish: finish,
      signal: signal,
    ),
    typeface: typeface,
    density: density,
  );

  /// The colours.
  final ApplianceColors colors;

  /// The text styles.
  final ApplianceTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// The surface every word is set in, with its cap height: Barlow ([barlow])
  /// unless given. Every key's legend, field's words and bar's title is
  /// centred by its capitals (`RawCapCenter`); a surface of the app's own gives
  /// its `capHeight` (or `RawTypeface.fromAsset` reads it from the font),
  /// else Barlow's 0.7 stands.
  ///
  /// ```dart
  /// ApplianceThemeData.from(brightness: Brightness.light, typeface: const RawTypeface(family: 'Inter', capHeight: 0.727))
  /// ```
  final RawTypeface typeface;

  /// Appliance's surface: Barlow, its capitals 0.7 of its size.
  static const RawTypeface barlow = RawTypeface(
    family: applianceFontFamily,
    package: applianceFontPackage,
    capHeight: applianceCapHeightFactor,
  );

  /// The capitals of [typeface] as a fraction of its size: its own
  /// `capHeight`, else Barlow's.
  /// What centres a key's legend, a field's words and a bar's title on their
  /// capitals.
  double get capHeightFactor => typeface.capHeight ?? applianceCapHeightFactor;

  /// What the housing is moulded with: Appliance's fine grain
  /// ([ApplianceTexture.grain]) unless given; [ApplianceTexture.none] for
  /// smooth plastic. Gone under the platform's high contrast whatever this
  /// says.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(texture: const ApplianceTexture(kind: ApplianceTextureKind.ribbed, strength: 0.7))
  /// ```
  final ApplianceTexture texture;

  /// How the plastic is moulded: a key's travel, a parting line's width, a
  /// focus border's width and the light's strength
  /// ([ApplianceMoulding.standard] unless given).
  final ApplianceMoulding moulding;

  /// What every indicator lamp looks like: a round LED 8 across
  /// ([ApplianceLampStyle.dot]) unless given.
  final ApplianceLampStyle lamp;

  /// What every knob looks like: a knurled ring and a pointer line
  /// ([ApplianceKnobStyle.knurled]) unless given.
  final ApplianceKnobStyle knob;

  /// What every readout window is: an LCD ([ApplianceDisplayKind.lcd])
  /// unless given.
  final ApplianceDisplayKind display;

  /// The glyphs Appliance's parts draw by role (a close, the chevrons,
  /// search, a sort mark, back): its own line glyphs ([ownGlyphs]) unless
  /// given. `glyphs.merge` swaps a few, any widget a role.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(glyphs: ApplianceThemeData.ownGlyphs.merge(const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX})))
  /// ```
  final RawGlyphs glyphs;

  /// Appliance's motion tokens: a press, a release, a snap, a lamp, a lid and
  /// a slide ([ApplianceMotion.standard]; [ApplianceMotion.off] for none).
  final ApplianceMotion motion;

  /// The least a finger and a pointer can hit, in every part (ui_core's
  /// [RawTapTargetScope]): 40 by 40 for a finger, 24 by 24 for a pointer
  /// unless given, as ui_core's defaults. Smaller is the app's choice.
  ///
  /// ```dart
  /// ApplianceThemeData.light().copyWith(tapTargets: const RawTapTargets(touch: Size(48, 48)))
  /// ```
  final RawTapTargets tapTargets;

  /// An app's own tokens on Appliance's theme, found by type ([extension]),
  /// lerped with the theme.
  final RawThemeExtensions extensions;

  /// The app's extension of type [T] on this theme, or null.
  T? extension<T>() => extensions.get<T>();

  /// Appliance's glyphs: its own line glyphs (a cross, a lens, a chevron, an
  /// up-and-down mark, an eye), drawn with the stroke its legends use, and
  /// Lucide's for the rest, by role. A bar's or a dialog's close key is
  /// [RawGlyph.close]; a field's clear key, a chip's remove and a popover's
  /// dismiss are [RawGlyph.clear].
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

  /// The corners every part reads, through [radiusSmallKey] to [radiusLid]:
  /// Appliance's moulded radii by default ([defaultShapeScheme]), drawn as
  /// given ([shapeRanges] names the ranges Appliance's own design keeps to).
  /// A change of corners eases across with the theme ([lerp]).
  ///
  /// ```dart
  /// final softer = ApplianceThemeData.light().copyWith(
  ///   shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
  ///     corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.25),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Appliance's own corners: round, 6, 10, 12, 14 and 16.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 6,
      small: 10,
      medium: 12,
      large: 14,
      extraLarge: 16,
    ),
  );

  /// The ranges Appliance's own design keeps its corners to, so every end
  /// reads as moulded plastic: round corners; a key from 6 to 14 (under 6 it
  /// reads as machined metal, over 14 as a toy's); each other step in
  /// proportion. Nothing holds a [shapeScheme] to them: an app's scheme is
  /// drawn as given. A preset's test or an editor's hint reads them
  /// ([RawShapeRanges.contains], [RawShapeRanges.describe]).
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(4, 8),
    small: RawBand(6, 14),
    medium: RawBand(8, 16),
    large: RawBand(10, 20),
    extraLarge: RawBand(12, 24),
  );

  /// A small key's corner (a checkbox): 6 by default ([RawCorner.extraSmall]).
  double get radiusSmallKey => shapeScheme.corners.extraSmall;

  /// A key's corner: 10 by default ([RawCorner.small]).
  double get radiusKey => shapeScheme.corners.small;

  /// A well's corner (a field, a select's surface): a key's ([radiusKey]).
  double get radiusWell => shapeScheme.corners.small;

  /// A selector's trough: 12 by default ([RawCorner.medium]); its block
  /// stands [ApplianceMetrics.troughInset] inside, concentric.
  double get radiusTrough => shapeScheme.corners.medium;

  /// A faceplate's corner: 14 by default ([RawCorner.large]).
  double get radiusPanel => shapeScheme.corners.large;

  /// A lid's corner (a dialog, a sheet's top, a menu): 16 by default
  /// ([RawCorner.extraLarge]).
  double get radiusLid => shapeScheme.corners.extraLarge;

  /// [ApplianceButton]'s ordinary key.
  final ApplianceStyle? buttonStyle;

  /// [ApplianceButton.filled]: the signal key.
  final ApplianceStyle? filledButtonStyle;

  /// [ApplianceButton.text]: a printed legend with no key round it.
  final ApplianceStyle? textButtonStyle;

  /// [ApplianceIconButton].
  final ApplianceStyle? iconButtonStyle;

  /// [ApplianceTextField]'s well.
  final ApplianceStyle? textFieldStyle;

  /// [ApplianceSelect]'s key.
  final ApplianceStyle? selectStyle;

  /// Every open list: a select's, a menu's.
  final ApplianceStyle? menuStyle;

  /// [ApplianceCheckbox], [ApplianceRadio] and [ApplianceSwitch].
  final ApplianceStyle? toggleStyle;

  /// [ApplianceSegmentedButton] and [ApplianceTabBar]: the slide selector.
  final ApplianceStyle? selectorStyle;

  /// [ApplianceSlider]: the fader.
  final ApplianceStyle? sliderStyle;

  /// [ApplianceStepper].
  final ApplianceStyle? stepperStyle;

  /// [AppliancePanel]: a faceplate.
  final ApplianceStyle? panelStyle;

  /// [ApplianceListTile].
  final ApplianceStyle? listTileStyle;

  /// The navigation keys: [ApplianceNavigationBar],
  /// [ApplianceNavigationRail], [ApplianceSideNavigation].
  final ApplianceStyle? navigationStyle;

  /// [ApplianceDialog] and the sheet's lid.
  final ApplianceStyle? dialogStyle;

  /// A toast's display window.
  final ApplianceStyle? toastStyle;

  /// [ApplianceLink]: words printed in the signal's text colour.
  final ApplianceStyle? linkStyle;

  /// [ApplianceChip]: the small keys of a filter or a choice.
  final ApplianceStyle? chipStyle;

  /// [ApplianceTag]: a label printed on a small plate.
  final ApplianceStyle? tagStyle;

  /// The display windows: [ApplianceOtpField]'s cells, [ApplianceTimePicker]'s figures.
  final ApplianceStyle? displayStyle;

  /// [ApplianceTooltip]: a small display window by its anchor.
  final ApplianceStyle? tooltipStyle;

  /// [AppliancePopover] and [ApplianceHoverCard]: a lid over the page.
  final ApplianceStyle? popoverStyle;

  /// [ApplianceTable] and [ApplianceDataTable].
  final ApplianceStyle? tableStyle;

  /// [ApplianceBanner] and [ApplianceStatusView]'s notice.
  final ApplianceStyle? bannerStyle;

  /// [ApplianceProgressBar], [ApplianceProgressRing] and [ApplianceMeter].
  final ApplianceStyle? progressStyle;

  /// The charts: [ApplianceLineChart], [ApplianceBarChart], [ApplianceAreaChart], [ApplianceDonutChart], [ApplianceSparkline].
  final ApplianceStyle? chartStyle;

  /// [ApplianceAvatar]: a picture or initials in a round window.
  final ApplianceStyle? avatarStyle;

  /// [ApplianceCalendar] and the date pickers' month.
  final ApplianceStyle? calendarStyle;

  /// [ApplianceAppBar], over [navigationStyle]: its bar's foreground, padding and title's textStyle.
  final ApplianceStyle? appBarStyle;

  /// [ApplianceTabBar], over [selectorStyle].
  final ApplianceStyle? tabBarStyle;

  /// [ApplianceSheet], [ApplianceSideSheet] and [ApplianceActionSheet], over [dialogStyle].
  final ApplianceStyle? sheetStyle;

  /// [AppliancePagination]'s keys, over [buttonStyle].
  final ApplianceStyle? paginationStyle;

  /// [ApplianceTree], over [tableStyle].
  final ApplianceStyle? treeStyle;

  /// [ApplianceSectionHeader]'s legend.
  final ApplianceStyle? sectionHeaderStyle;

  /// [ApplianceFieldLabel], the text over a field.
  final ApplianceStyle? fieldLabelStyle;

  /// [ApplianceScrollArea]'s thumb.
  final ApplianceStyle? scrollAreaStyle;

  /// [ApplianceSplitView]'s divider.
  final ApplianceStyle? splitViewStyle;

  /// [ApplianceSwipeActions]' keys behind a row.
  final ApplianceStyle? swipeActionsStyle;

  /// [ApplianceRefresh]'s lamp ring.
  final ApplianceStyle? refreshStyle;

  /// [ApplianceReorderableList]'s rows.
  final ApplianceStyle? reorderableListStyle;

  /// Day or night.
  Brightness get brightness => colors.brightness;

  /// A key's height at this density.
  double get controlHeight =>
      ApplianceMetrics.controlHeight + density.heightDelta;

  /// A copy with the given settings replaced. New [colors] with no
  /// [textTheme] recolour the text theme, keeping its surface and sizes; a new
  /// [typeface] with no [textTheme] sets Appliance's text theme in it.
  ApplianceThemeData copyWith({
    ApplianceColors? colors,
    ApplianceTextTheme? textTheme,
    RawDensity? density,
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
  }) => ApplianceThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (typeface != null
            ? ApplianceTextTheme.from(colors ?? this.colors, typeface: typeface)
            : colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? this.density,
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
  ];

  /// Between [a] and [b] by [t], as `ThemeData.lerp`.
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
      density: RawDensity.lerp(a.density, b.density, t),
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
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ApplianceThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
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
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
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
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ApplianceColors>('colors', colors))
      ..add(DiagnosticsProperty<ApplianceTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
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
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme));
  }
}

/// Appliance for [child]: the one widget an app installs, in its `builder:`
/// (`MaterialApp(builder: (context, child) => ApplianceTheme(data: ..., child: child!))`).
///
/// It sets the text, the glyphs and the text selection in the look's
/// print, declares the look's 4 px grid ([RawSpacingScope]) and its tap
/// minimums ([ApplianceThemeData.tapTargets]), and lays a Material theme under the look (its
/// density pinned, its text colour off, its page change Appliance's) so the
/// Material parts it draws with never show.
///
/// ```dart
/// ApplianceTheme(data: ApplianceThemeData.dark(), child: const LarderHome())
/// ```
class ApplianceTheme extends StatelessWidget {
  /// Appliance in [data] for [child].
  const ApplianceTheme({super.key, required this.data, required this.child});

  /// The theme.
  final ApplianceThemeData data;

  /// What wears it.
  final Widget child;

  static final ApplianceThemeData _fallback = ApplianceThemeData.light();

  /// The theme above [context], or the look in light mode when there is none, as
  /// `Theme.of` falls back to its default.
  static ApplianceThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static ApplianceThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedApplianceTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    // Over the app's navigator, the routes change pages by this theme:
    // Appliance's, unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedApplianceTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: data.tapTargets,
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
      ),
    );
    // The text field's menu asks for the words of the Material library the
    // look is built on, and on iOS for Cupertino's: an app with none gets
    // English, never a throw; an app that has them keeps its own.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              applianceMaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              applianceCupertinoWords,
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

  static final Expando<ThemeData> _bridges = Expando('ApplianceTheme bridges');

  static ThemeData _materialUnder(ApplianceThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: appliancePageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.housingBottom,
      canvasColor: colors.surface,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.signal,
        brightness: colors.brightness,
        primary: colors.signal,
        onPrimary: colors.onSignal,
        surface: colors.surface,
        onSurface: colors.text,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.signal,
        selectionColor: colors.signal.withValues(alpha: 0.3),
        selectionHandleColor: colors.signal,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<ApplianceThemeData>('data', data));
  }
}

class _InheritedApplianceTheme extends InheritedTheme {
  const _InheritedApplianceTheme({required this.theme, required super.child});

  final ApplianceTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ApplianceTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedApplianceTheme old) =>
      theme.data != old.theme.data;
}

/// [ApplianceTheme] that moves to a new [data] as a space's light changes
/// (day to night), on the lamp's spring; at once under Reduce Motion.
///
/// ```dart
/// AnimatedApplianceTheme(data: night ? ApplianceThemeData.dark() : ApplianceThemeData.light(), child: page)
/// ```
class AnimatedApplianceTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedApplianceTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final ApplianceThemeData data;

  /// What wears it.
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
  // The whole panel's light changing (day to night): slower than a lamp, as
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
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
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

/// Reads Appliance's theme from a [BuildContext].
extension ApplianceThemeContext on BuildContext {
  /// [ApplianceTheme.of] this context.
  ApplianceThemeData get applianceTheme => ApplianceTheme.of(this);
}

/// How a scroll looks under Appliance: a thin bar in [thumb] on a desktop (macOS,
/// Windows, Linux, a browser on one), the stretch on Android, and nothing of
/// Material's. [ApplianceTheme] installs it, so an app's own scroll views
/// take it under [ApplianceApp] and under any other app widget's host; a part
/// that draws its own bar (`ApplianceScrollArea`) turns this one off for its
/// scroll view.
///
/// ```dart
/// ScrollConfiguration(behavior: ApplianceScrollBehavior(ApplianceTheme.of(context).colors.textMuted), child: ListView(children: const [Text('Kettle')]))
/// ```
@immutable
class ApplianceScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const ApplianceScrollBehavior(this.thumb);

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
  bool shouldNotify(ApplianceScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
