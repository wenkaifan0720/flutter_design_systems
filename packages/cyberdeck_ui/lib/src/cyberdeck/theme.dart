/// The theme of Cyberpunk: its colours, its text styles, its shapes and its motion. Read it with [CyberdeckTheme.of] or
/// `context.cyberdeckTheme`.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'device.dart';
import 'fonts.dart';

/// The style of a component: Cyberpunk's name for ui_core's [RawStyle]. A component's `style` comes before that of the
/// theme.
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`. Where it uses others, its `style` says so.
///
/// ```dart
/// CyberdeckStyle(corners: const WidgetStatePropertyAll(RawCorners(bottomStart: RawCorner.none, bottomEnd: RawCorner.none)))
/// ```
typedef CyberdeckStyle = RawStyle;

/// How compact the controls are. It changes their height, and never the area that can be pressed.
typedef CyberdeckDensity = RawDensity;

/// The colours of Cyberpunk in light or dark mode.
///
/// ```dart
/// CyberdeckThemeData.dark().colors.fill
/// ```
@immutable
class CyberdeckColors with Diagnosticable {
  /// Colours from single values.
  const CyberdeckColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.raised,
    required this.well,
    required this.rule,
    required this.edge,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.disabled,
    required this.scrim,
    required this.fill,
    required this.onFill,
    required this.fillEdge,
    required this.line,
    required this.lineText,
    required this.mark,
    required this.focus,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    Color? focusMark,
    Color? focusOnFill,
    Color? onFocus,
  }) : focusMark = focusMark ?? (brightness == Brightness.dark ? text : focus),
       focusOnFill =
           focusOnFill ??
           (brightness == Brightness.dark ? onFill : (focusMark ?? focus)),
       onFocus =
           onFocus ?? (brightness == Brightness.dark ? background : raised);

  /// Whether they are for light or dark mode.
  final Brightness brightness;

  /// The background of a page.
  final Color background;

  /// The background of a card.
  final Color surface;

  /// The background of what is above a page, such as a dialog, a menu or a toast.
  final Color raised;

  /// The background of a text field and of a switch.
  final Color well;

  /// Lines between rows, and the outline of a card.
  final Color rule;

  /// The outline of a control, such as a text field.
  final Color edge;

  /// Text.
  final Color text;

  /// Less important text, such as the second line of a row.
  final Color textMuted;

  /// Hints and disabled text.
  final Color textFaint;

  /// The background of a disabled control.
  final Color disabled;

  /// What covers the page behind a dialog.
  final Color scrim;

  /// The main colour, for the most important button and for what is chosen.
  final Color fill;

  /// Text and icons on [fill].
  final Color onFill;

  /// The outline of something in [fill]: the same colour in dark mode, and one that can be seen on a light page in
  /// light mode.
  final Color fillEdge;

  /// The second colour, for the outline of a button.
  final Color line;

  /// The second colour for text, such as a link.
  final Color lineText;

  /// The third colour, for the second series of a chart.
  final Color mark;

  /// The background of a button while it is pressed.
  final Color focus;

  /// The keyboard focus. If it isn't given, it is [text] in dark mode and [focus] in light mode.
  final Color focusMark;

  /// The keyboard focus on [fill]. If it isn't given, it is [onFill] in dark mode and [focusMark] in light mode.
  final Color focusOnFill;

  /// Text and icons on [focus]. If it isn't given, it is [background] in dark mode and [raised] in light mode.
  final Color onFocus;

  /// Information.
  final Color info;

  /// Done, or good.
  final Color success;

  /// Needs attention.
  final Color warning;

  /// Failed, or deletes something.
  final Color danger;

  /// Text and icons on [danger].
  final Color onDanger;

  /// The dark colours of the default palette, acid.
  static final CyberdeckColors dark = _palettes['acid']!.build(Brightness.dark);

  /// The light colours of the default palette, acid.
  static final CyberdeckColors light = _palettes['acid']!.build(
    Brightness.light,
  );

  /// The old name of [CyberdeckColors.dark].
  @Deprecated(
    'Use CyberdeckColors.dark. This was deprecated after cyberdeck_ui 5.5.0.',
  )
  static CyberdeckColors get night => dark;

  /// The old name of [CyberdeckColors.light].
  @Deprecated(
    'Use CyberdeckColors.light. This was deprecated after cyberdeck_ui 5.5.0.',
  )
  static CyberdeckColors get day => light;

  /// Colours made from two of your own: [fill] for the main colour, and [line] for outlines and the keyboard focus.
  /// Change others with [copyWith].
  ///
  /// The text on [fill] is chosen so that it can be read. In light mode [fill] has an outline in the text colour.
  ///
  /// ```dart
  /// CyberdeckColors.from(brightness: Brightness.dark, fill: const Color(0xFF7CFFB2))
  /// ```
  factory CyberdeckColors.from({
    required Brightness brightness,
    Color? fill,
    Color? line,
  }) {
    final base = brightness == Brightness.dark
        ? CyberdeckColors.dark
        : CyberdeckColors.light;
    final f = fill ?? base.fill;
    final l = line ?? base.line;
    final onFill =
        RawPalette.contrastRatio(base.text, f) >=
            RawPalette.contrastRatio(base.background, f)
        ? base.text
        : base.background;
    final night = brightness == Brightness.dark;
    final fillEdge = night || RawHct.fromColor(f).tone < 60 ? f : base.text;
    final lineHct = RawHct.fromColor(l);
    final lineText = night
        ? (lineHct.tone >= 70 ? l : lineHct.withTone(70).toColor())
        : (lineHct.tone <= 40 ? l : lineHct.withTone(40).toColor());
    final focus = night ? l : Color.lerp(base.background, fillEdge, 0.88)!;
    final focusMark = night ? base.text : focus;
    return base.copyWith(
      fill: f,
      onFill: onFill,
      fillEdge: fillEdge,
      line: l,
      lineText: lineText,
      focus: focus,
      focusMark: focusMark,
      focusOnFill: night ? onFill : focusMark,
    );
  }

  /// A copy with the given values replaced.
  CyberdeckColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? raised,
    Color? well,
    Color? rule,
    Color? edge,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? disabled,
    Color? scrim,
    Color? fill,
    Color? onFill,
    Color? fillEdge,
    Color? line,
    Color? lineText,
    Color? mark,
    Color? focus,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? focusMark,
    Color? focusOnFill,
    Color? onFocus,
  }) => CyberdeckColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    well: well ?? this.well,
    rule: rule ?? this.rule,
    edge: edge ?? this.edge,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textFaint: textFaint ?? this.textFaint,
    disabled: disabled ?? this.disabled,
    scrim: scrim ?? this.scrim,
    fill: fill ?? this.fill,
    onFill: onFill ?? this.onFill,
    fillEdge: fillEdge ?? this.fillEdge,
    line: line ?? this.line,
    lineText: lineText ?? this.lineText,
    mark: mark ?? this.mark,
    focus: focus ?? this.focus,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    focusMark: focusMark ?? this.focusMark,
    focusOnFill: focusOnFill ?? this.focusOnFill,
    onFocus: onFocus ?? this.onFocus,
  );

  List<Color> get _inks => [
    background,
    surface,
    raised,
    well,
    rule,
    edge,
    text,
    textMuted,
    textFaint,
    disabled,
    scrim,
    fill,
    onFill,
    fillEdge,
    line,
    lineText,
    mark,
    focus,
    info,
    success,
    warning,
    danger,
    onDanger,
    focusMark,
    focusOnFill,
    onFocus,
  ];

  /// Between [a] and [b] at [t].
  static CyberdeckColors lerp(CyberdeckColors a, CyberdeckColors b, double t) {
    if (identical(a, b)) return a;
    final x = a._inks;
    final y = b._inks;
    Color at(int i) => Color.lerp(x[i], y[i], t)!;
    return CyberdeckColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: at(0),
      surface: at(1),
      raised: at(2),
      well: at(3),
      rule: at(4),
      edge: at(5),
      text: at(6),
      textMuted: at(7),
      textFaint: at(8),
      disabled: at(9),
      scrim: at(10),
      fill: at(11),
      onFill: at(12),
      fillEdge: at(13),
      line: at(14),
      lineText: at(15),
      mark: at(16),
      focus: at(17),
      info: at(18),
      success: at(19),
      warning: at(20),
      danger: at(21),
      onDanger: at(22),
      focusMark: at(23),
      focusOnFill: at(24),
      onFocus: at(25),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckColors &&
      other.brightness == brightness &&
      listEquals(other._inks, _inks);

  @override
  int get hashCode => Object.hash(brightness, Object.hashAll(_inks));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('line', line))
      ..add(ColorProperty('mark', mark))
      ..add(ColorProperty('focus', focus))
      ..add(ColorProperty('danger', danger));
  }
}

// One palette's inks in dark and light mode, and its status inks where they
// differ from the shared ones.
class _Palette {
  const _Palette({
    required this.night,
    required this.day,
    this.nightStatus = _nightStatus,
    this.dayStatus = _dayStatus,
  });

  // fill, onFill, fillEdge, line, lineInk, mark, and the focus (null: the
  // line in dark mode, the fill's edge over the paper in light mode).
  final (int, int, int, int, int, int, int?) night;
  final (int, int, int, int, int, int, int?) day;
  // info, success, warning, danger, onDanger.
  final (int, int, int, int, int) nightStatus;
  final (int, int, int, int, int) dayStatus;

  CyberdeckColors build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final (fill, onFill, fillEdge, line, lineInk, mark, focus) = dark
        ? night
        : day;
    final (info, success, warning, danger, onDanger) = dark
        ? nightStatus
        : dayStatus;
    final ground = dark ? const Color(0xFF0B0912) : const Color(0xFFECEBE4);
    final edge = Color(fillEdge);
    return CyberdeckColors(
      brightness: brightness,
      background: ground,
      surface: dark ? const Color(0xFF13101D) : const Color(0xFFF8F7F2),
      raised: dark ? const Color(0xFF191526) : const Color(0xFFFFFFFF),
      well: dark ? const Color(0xFF0E0B17) : const Color(0xFFF4F3EE),
      rule: dark ? const Color(0xFF2C2640) : const Color(0xFFCFCDC3),
      edge: dark ? const Color(0xFF8B84A6) : const Color(0xFF5F5B70),
      text: dark ? const Color(0xFFF4F2FB) : const Color(0xFF0B0912),
      textMuted: dark ? const Color(0xFFB3ADC8) : const Color(0xFF45415A),
      textFaint: dark ? const Color(0xFF8A84A2) : const Color(0xFF605C73),
      disabled: dark ? const Color(0xFF1F1A2E) : const Color(0xFFDEDCD3),
      scrim: dark ? const Color(0xCC030208) : const Color(0x800B0912),
      fill: Color(fill),
      onFill: Color(onFill),
      fillEdge: edge,
      line: Color(line),
      lineText: Color(lineInk),
      mark: Color(mark),
      focus: focus != null
          ? Color(focus)
          : dark
          ? Color(line)
          : Color.lerp(ground, edge, 0.88)!,
      info: Color(info),
      success: Color(success),
      warning: Color(warning),
      danger: Color(danger),
      onDanger: Color(onDanger),
    );
  }
}

const _nightStatus = (
  0xFF8FA6FF,
  0xFF44F0A2,
  0xFFFF8F40,
  0xFFFF4F6E,
  0xFF12000A,
);
const _dayStatus = (0xFF2443C4, 0xFF0B7442, 0xFF9A4700, 0xFFB51034, 0xFFFFFFFF);

const Map<String, _Palette> _palettes = {
  // Acid yellow fills, cyan lines, magenta marks: the default.
  'acid': _Palette(
    night: (
      0xFFF3E600,
      0xFF0B0912,
      0xFFF3E600,
      0xFF2FE3FF,
      0xFF2FE3FF,
      0xFFFF3FC2,
      null,
    ),
    day: (
      0xFFF3E600,
      0xFF0B0912,
      0xFF0B0912,
      0xFF0A6E85,
      0xFF0A6A80,
      0xFFB8127F,
      null,
    ),
    nightStatus: _nightStatus,
    dayStatus: _dayStatus,
  ),
};

/// How titles, labels and buttons are written: in capitals or not, how narrow, and with how much space between the
/// letters.
///
/// ```dart
/// CyberdeckTextTheme.from(CyberdeckColors.dark, lettering: const CyberdeckLettering(capitals: false, condensed: 0.5))
/// ```
@immutable
class CyberdeckLettering with Diagnosticable {
  /// Lettering from single values; the defaults are those of Cyberpunk.
  const CyberdeckLettering({
    this.capitals = true,
    this.condensed = 1,
    this.tracking = 1,
  });

  /// The lettering of Cyberpunk: narrow capitals.
  static const CyberdeckLettering standard = CyberdeckLettering();

  /// Whether labels are in capitals. A screen reader reads the text as it was given.
  final bool capitals;

  /// How narrow the letters are: 1 by default, 0 for the normal width. It needs a font with a width axis.
  final double condensed;

  /// The space between the letters: 1 by default, 0 for none, 2 for twice as much.
  final double tracking;

  /// A copy with the given values replaced.
  CyberdeckLettering copyWith({
    bool? capitals,
    double? condensed,
    double? tracking,
  }) => CyberdeckLettering(
    capitals: capitals ?? this.capitals,
    condensed: condensed ?? this.condensed,
    tracking: tracking ?? this.tracking,
  );

  /// Between [a] and [b] at [t].
  static CyberdeckLettering lerp(
    CyberdeckLettering a,
    CyberdeckLettering b,
    double t,
  ) => CyberdeckLettering(
    capitals: t < 0.5 ? a.capitals : b.capitals,
    condensed: lerpDouble(a.condensed, b.condensed, t)!,
    tracking: lerpDouble(a.tracking, b.tracking, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is CyberdeckLettering &&
      other.capitals == capitals &&
      other.condensed == condensed &&
      other.tracking == tracking;

  @override
  int get hashCode => Object.hash(capitals, condensed, tracking);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('capitals', value: capitals, ifFalse: 'as written'))
      ..add(DoubleProperty('condensed', condensed, defaultValue: 1))
      ..add(DoubleProperty('tracking', tracking, defaultValue: 1));
  }
}

/// The text styles of Cyberpunk.
///
/// ```dart
/// Text('Total balance', style: context.cyberdeckTheme.textTheme.caption)
/// ```
@immutable
class CyberdeckTextTheme with Diagnosticable {
  /// Text styles from single values.
  const CyberdeckTextTheme({
    required this.display,
    required this.title,
    required this.headline,
    required this.figure,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.secondary,
    required this.label,
    required this.labelSmall,
    required this.tab,
    required this.caption,
    required this.tag,
    required this.nav,
    required this.mono,
    this.typeface = saira,
    this.lettering = CyberdeckLettering.standard,
  });

  /// The font of Cyberpunk: Saira, with its font for Arabic.
  static const RawTypeface saira = RawTypeface(
    family: cyberdeckFontFamily,
    package: cyberdeckFontPackage,
    fallback: [cyberdeckArabicFontFamily],
    capHeight: 0.688,
  );

  /// Text styles in the colours of [colors] and in the font [typeface]; null is [saira].
  ///
  /// A font of your own needs its `capHeight`, so that labels are in the middle of a button, and a width axis if the
  /// capitals should be narrow. [lettering] says how the capitals are written.
  ///
  /// ```dart
  /// CyberdeckTextTheme.from(CyberdeckColors.dark, typeface: const RawTypeface(family: 'Jost', capHeight: 0.7))
  /// ```
  factory CyberdeckTextTheme.from(
    CyberdeckColors colors, {
    RawTypeface? typeface,
    CyberdeckLettering lettering = CyberdeckLettering.standard,
  }) {
    final type = typeface ?? saira;
    final own = type == saira;
    // Every face goes by its registered name and no style by a `package:`: a
    // style keeps its package under another (TextStyle.merge), which would put
    // it before an app's own family.
    final fam = type.fontFamily;
    final fallback = [
      if (!own) ...type.fallback,
      cyberdeckRegisteredFamily(cyberdeckArabicFontFamily),
    ];
    TextStyle face(
      double size,
      double height, {
      double weight = 400,
      double width = 100,
      double tracking = 0,
      Color? color,
      List<FontFeature>? features,
    }) => TextStyle(
      inherit: false,
      fontFamily: fam,
      fontFamilyFallback: rawWithKeySigns(fallback),
      fontSize: size,
      height: height / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation(
          'wdth',
          width >= 100 ? width : 100 - (100 - width) * lettering.condensed,
        ),
      ],
      letterSpacing: tracking * lettering.tracking * size,
      color: color ?? colors.text,
      fontFeatures: features,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    const figures = [FontFeature.tabularFigures()];
    return CyberdeckTextTheme(
      display: face(34, 38, weight: 800, width: 62, tracking: 0.015),
      title: face(28, 32, weight: 800, width: 62, tracking: 0.015),
      headline: face(24, 28, weight: 800, width: 62, tracking: 0.015),
      figure: face(40, 44, weight: 800, width: 68, features: figures),
      heading: face(17, 24, weight: 700),
      body: face(15, 22),
      bodyStrong: face(15, 22, weight: 600),
      secondary: face(13.5, 19, color: colors.textMuted),
      label: face(15, 20, weight: 700, width: 78, tracking: 0.08),
      labelSmall: face(13.5, 18, weight: 700, width: 78, tracking: 0.08),
      tab: face(14, 18, weight: 700, width: 78, tracking: 0.07),
      caption: face(
        12,
        16,
        weight: 700,
        width: 78,
        tracking: 0.12,
        color: colors.textMuted,
      ),
      tag: face(12, 16, weight: 700, width: 78, tracking: 0.08),
      nav: face(
        11.5,
        14,
        weight: 700,
        width: 78,
        tracking: 0.1,
        color: colors.textMuted,
      ),
      mono: TextStyle(
        inherit: false,
        fontFamily: own
            ? cyberdeckRegisteredFamily(cyberdeckMonoFontFamily)
            : fam,
        fontFamilyFallback: rawWithKeySigns(fallback),
        fontSize: 13.5,
        height: 19 / 13.5,
        color: colors.textMuted,
        fontFeatures: figures,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      ),
      typeface: type,
      lettering: lettering,
    );
  }

  /// How titles, labels and buttons are written.
  final CyberdeckLettering lettering;

  /// The font of all styles.
  final RawTypeface typeface;

  /// The title of a page on a tablet or a desktop.
  final TextStyle display;

  /// The title of a page on a phone.
  final TextStyle title;

  /// The title of a dialog or a sheet.
  final TextStyle headline;

  /// The most important number of a page.
  final TextStyle figure;

  /// The title of a card.
  final TextStyle heading;

  /// Text.
  final TextStyle body;

  /// The first line of a row.
  final TextStyle bodyStrong;

  /// The second line of a row, and less important text.
  final TextStyle secondary;

  /// The label of a button.
  final TextStyle label;

  /// The label of a small button or a chip.
  final TextStyle labelSmall;

  /// The label of a tab.
  final TextStyle tab;

  /// The label of a field, the title of a section, and the titles of a table's columns.
  final TextStyle caption;

  /// The text of a tag.
  final TextStyle tag;

  /// The labels of the navigation.
  final TextStyle nav;

  /// Codes, times and numbers, with all digits equally wide.
  final TextStyle mono;

  List<TextStyle> get _styles => [
    display,
    title,
    headline,
    figure,
    heading,
    body,
    bodyStrong,
    secondary,
    label,
    labelSmall,
    tab,
    caption,
    tag,
    nav,
    mono,
  ];

  /// Between [a] and [b] at [t].
  static CyberdeckTextTheme lerp(
    CyberdeckTextTheme a,
    CyberdeckTextTheme b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    TextStyle at(int i) => TextStyle.lerp(x[i], y[i], t)!;
    return CyberdeckTextTheme(
      display: at(0),
      title: at(1),
      headline: at(2),
      figure: at(3),
      heading: at(4),
      body: at(5),
      bodyStrong: at(6),
      secondary: at(7),
      label: at(8),
      labelSmall: at(9),
      tab: at(10),
      caption: at(11),
      tag: at(12),
      nav: at(13),
      mono: at(14),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      lettering: CyberdeckLettering.lerp(a.lettering, b.lettering, t),
    );
  }

  /// These styles with the text colours of [from] changed to those of [to]. Other colours stay.
  CyberdeckTextTheme _recoloured(CyberdeckColors from, CyberdeckColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textMuted) =>
            style.copyWith(color: to.text),
          final c when c == from.textMuted => style.copyWith(
            color: to.textMuted,
          ),
          _ => style,
        };
    return CyberdeckTextTheme(
      display: on(display),
      title: on(title),
      headline: on(headline),
      figure: on(figure),
      heading: on(heading),
      body: on(body),
      bodyStrong: on(bodyStrong),
      secondary: on(secondary, quiet: true),
      label: on(label),
      labelSmall: on(labelSmall),
      tab: on(tab),
      caption: on(caption, quiet: true),
      tag: on(tag),
      nav: on(nav, quiet: true),
      mono: on(mono, quiet: true),
      typeface: typeface,
      lettering: lettering,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckTextTheme &&
      other.typeface == typeface &&
      other.lettering == lettering &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(typeface, lettering, Object.hashAll(_styles));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label));
  }
}

/// The sizes of Cyberpunk's components.
abstract final class CyberdeckMetrics {
  /// The height of a button, a text field and a select.
  static const double controlHeight = 44;

  /// The height of a chip.
  static const double chipHeight = 32;

  /// The height of a tag.
  static const double tagHeight = 22;

  /// The height of a tab.
  static const double tabHeight = 40;

  /// The least height of a list row.
  static const double rowHeight = 56;

  /// The width of a checkbox.
  static const double checkbox = 22;

  /// The width of a radio button.
  static const double radio = 24;

  /// The size of a switch.
  static const Size switchTrack = Size(54, 28);

  /// The space between a frame and what is in it, as in a switch.
  static const double inset = 3;

  /// The width of the bar at the start of a toast.
  static const double toastBar = 6;

  /// The size of a switch's handle.
  static const Size switchThumb = Size(24, 20);

  /// The size of a slider's handle. No component uses it.
  @Deprecated(
    'The handle of a slider has a size of its own. '
    'This was deprecated in cyberdeck_ui 5.13.0 and goes in 6.0.',
  )
  static const Size sliderThumb = Size(10, 26);

  /// The height of a progress bar.
  static const double progressHeight = 8;

  /// The distance from a component to the marks of the keyboard focus.
  static const double pipGap = 3;

  /// How much longer the marks of the keyboard focus are than the cut of a corner.
  static const double pipReach = 4;

  /// How thick the line below tabs or a section's title is.
  static const double ruleWidth = 2;

  /// The largest width of a text or a form. No component uses it: give it to
  /// [CyberdeckScreen.maxWidth].
  @Deprecated(
    'No component uses it. Give a width to CyberdeckScreen.maxWidth. '
    'This was deprecated in cyberdeck_ui 5.13.0 and goes in 6.0.',
  )
  static const double readingWidth = 720;

  /// The width from which a page is laid out for a tablet.
  static const double tabletWidth = 600;

  /// The width from which a page is laid out for a desktop.
  static const double desktopWidth = 1024;

  /// The width from which a page has two columns, for the layout of your own
  /// pages.
  static const double wideWidth = 1200;
}

/// The distances of Cyberpunk, in steps of 4.
abstract final class CyberdeckSpacing {
  /// The step.
  static const double grid = 4;

  /// The smallest distance.
  static const double tight = 4;

  /// Between a label and its control.
  static const double small = 8;

  /// In a small group.
  static const double medium = 12;

  /// Inside a card, and between the fields of a form.
  static const double regular = 16;

  /// Between groups.
  static const double large = 24;

  /// Between sections.
  static const double extraLarge = 32;

  /// Above the first section of a page on a desktop.
  static const double huge = 48;

  /// The margin of a page in a window that is [width] wide.
  static double pageMargin(double width) =>
      width >= CyberdeckMetrics.desktopWidth
      ? extraLarge
      : width >= CyberdeckMetrics.tabletWidth
      ? large
      : regular;
}

/// The motion of Cyberpunk: how long each kind of change takes.
///
/// When the system asks for reduced motion, everything changes at once. A component's `motion` in its style comes
/// before these.
///
/// ```dart
/// CyberdeckThemeData.dark().copyWith(motion: CyberdeckMotion.off)
/// ```
@immutable
class CyberdeckMotion with Diagnosticable {
  /// Motion from single values; the defaults are those of Cyberpunk.
  const CyberdeckMotion({
    this.state = const RawMotion.timed(
      duration: Duration(milliseconds: 70),
      curve: Curves.linear,
    ),
    this.toggle = const RawMotion.timed(
      duration: Duration(milliseconds: 90),
      curve: Curves.linear,
    ),
    this.strip = const RawMotion.timed(
      duration: Duration(milliseconds: 110),
      curve: Curves.linear,
    ),
    this.pips = const RawMotion.timed(
      duration: Duration(milliseconds: 90),
      curve: Curves.linear,
    ),
    this.travel = const RawMotion.timed(
      duration: Duration(milliseconds: 220),
      curve: Curves.linear,
    ),
  });

  /// The motion of Cyberpunk.
  static const CyberdeckMotion standard = CyberdeckMotion();

  /// No motion: everything changes at once.
  static const CyberdeckMotion off = CyberdeckMotion(
    state: RawMotion.none,
    toggle: RawMotion.none,
    strip: RawMotion.none,
    pips: RawMotion.none,
    travel: RawMotion.none,
  );

  /// When something is hovered or pressed.
  final RawMotion state;

  /// When a switch, a checkbox or a radio button changes.
  final RawMotion toggle;

  /// When another tab or segment is chosen.
  final RawMotion strip;

  /// When the keyboard focus appears.
  final RawMotion pips;

  /// When a page opens, a value moves or the theme changes.
  final RawMotion travel;

  /// The motion at [context]: [own], or that of the theme, or [off] when reduced motion is on.
  static CyberdeckMotion of(BuildContext context, {RawMotion? own}) =>
      rawReduceMotionOf(context)
      ? off
      : own == null
      ? CyberdeckTheme.of(context).motion
      : CyberdeckMotion(
          state: own,
          toggle: own,
          strip: own,
          pips: own,
          travel: own,
        );

  /// [token] at [context], or [RawMotion.none] when reduced motion is on.
  static RawMotion resolve(BuildContext context, RawMotion token) =>
      rawReduceMotionOf(context) ? RawMotion.none : token;

  /// A copy with the given values replaced.
  CyberdeckMotion copyWith({
    RawMotion? state,
    RawMotion? toggle,
    RawMotion? strip,
    RawMotion? pips,
    RawMotion? travel,
  }) => CyberdeckMotion(
    state: state ?? this.state,
    toggle: toggle ?? this.toggle,
    strip: strip ?? this.strip,
    pips: pips ?? this.pips,
    travel: travel ?? this.travel,
  );

  /// Between [a] and [b] at [t].
  static CyberdeckMotion lerp(CyberdeckMotion a, CyberdeckMotion b, double t) {
    if (identical(a, b)) return a;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return CyberdeckMotion(
      state: l(a.state, b.state),
      toggle: l(a.toggle, b.toggle),
      strip: l(a.strip, b.strip),
      pips: l(a.pips, b.pips),
      travel: l(a.travel, b.travel),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckMotion &&
      other.state == state &&
      other.toggle == toggle &&
      other.strip == strip &&
      other.pips == pips &&
      other.travel == travel;

  @override
  int get hashCode => Object.hash(state, toggle, strip, pips, travel);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('state', state))
      ..add(DiagnosticsProperty<RawMotion>('toggle', toggle))
      ..add(DiagnosticsProperty<RawMotion>('strip', strip))
      ..add(DiagnosticsProperty<RawMotion>('pips', pips))
      ..add(DiagnosticsProperty<RawMotion>('travel', travel));
  }
}

/// The icons Cyberpunk has besides those of [RawGlyph]. [CyberdeckThemeData.glyphs] draws them.
///
/// ```dart
/// CyberdeckThemeData.dark().copyWith(glyphs: CyberdeckThemeData.lucide.merge(RawGlyphs({CyberdeckGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class CyberdeckGlyph {
  /// Nothing to show.
  static const RawGlyph empty = RawGlyph('cyberdeck.empty');

  /// A picture that isn't there.
  static const RawGlyph image = RawGlyph('cyberdeck.image');

  /// A range of days.
  static const RawGlyph dateRange = RawGlyph('cyberdeck.dateRange');

  /// Something chosen or new, on a tag or a banner.
  static const RawGlyph signal = RawGlyph('cyberdeck.signal');
}

/// The icon [glyph] of [CyberdeckThemeData.glyphs] in [size] and [color].
///
/// ```dart
/// cyberdeckGlyph(context, RawGlyph.close, size: 16)
/// ```
Widget cyberdeckGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) =>
        CyberdeckTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

/// The corners of Cyberpunk, cut at 45 degrees.
///
/// | step | cut | for |
/// |---|---|---|
/// | extra small | 4 | checkbox |
/// | small | 6 | chip, tag, tab, small button; 7 for a switch and a segment |
/// | medium | 10 | button, field, select, menu, toast |
/// | large | 16 | card |
/// | extra large | 18 | dialog, sheet |
const RawShapeScheme cyberdeckShapeScheme = RawShapeScheme(
  corners: RawCornerScale(
    style: RawCornerStyle.bevel,
    extraSmall: 4,
    small: 6,
    medium: 10,
    large: 16,
    extraLarge: 18,
  ),
  stroke: 1,
);

/// What the grid behind a [CyberdeckScreen] is made of.
enum CyberdeckGridKind {
  /// Lines.
  lines,

  /// Dots.
  dots,

  /// Crosses.
  crosshairs,

  /// Hexagons.
  hex,

  /// Nothing.
  none,
}

/// The grid behind a [CyberdeckScreen].
///
/// ```dart
/// const CyberdeckEffects(grid: CyberdeckGrid(kind: CyberdeckGridKind.dots, pitch: 24))
/// ```
@immutable
class CyberdeckGrid with Diagnosticable {
  /// A grid from single values; the defaults are those of [on].
  const CyberdeckGrid({
    this.kind = CyberdeckGridKind.lines,
    this.pitch,
    this.strength = 1,
    this.nodes = true,
    this.bay = true,
    this.scanlines = false,
  });

  /// The whole grid, with crosses, and a stronger grid beside the content on a wide window.
  static const CyberdeckGrid on = CyberdeckGrid();

  /// Only faint lines.
  static const CyberdeckGrid faint = CyberdeckGrid(
    strength: 0.5,
    nodes: false,
    bay: false,
  );

  /// No grid.
  static const CyberdeckGrid off = CyberdeckGrid(
    kind: CyberdeckGridKind.none,
    nodes: false,
    bay: false,
  );

  /// What it is made of.
  final CyberdeckGridKind kind;

  /// The size of a square; null is 40 on a phone and 48 on a wider window.
  final double? pitch;

  /// How strong it is: 1 by default, 0 for not at all.
  final double strength;

  /// Whether there are crosses on it.
  final bool nodes;

  /// Whether there is a stronger grid beside the content on a wide window.
  final bool bay;

  /// Whether there are fine horizontal lines on the page, as on an old screen.
  final bool scanlines;

  /// A copy with the given values replaced.
  CyberdeckGrid copyWith({
    CyberdeckGridKind? kind,
    double? pitch,
    double? strength,
    bool? nodes,
    bool? bay,
    bool? scanlines,
  }) => CyberdeckGrid(
    kind: kind ?? this.kind,
    pitch: pitch ?? this.pitch,
    strength: strength ?? this.strength,
    nodes: nodes ?? this.nodes,
    bay: bay ?? this.bay,
    scanlines: scanlines ?? this.scanlines,
  );

  /// Between [a] and [b] at [t].
  static CyberdeckGrid lerp(CyberdeckGrid a, CyberdeckGrid b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    return near.copyWith(
      strength: lerpDouble(a.strength, b.strength, t),
      pitch: a.pitch != null && b.pitch != null
          ? lerpDouble(a.pitch, b.pitch, t)
          : near.pitch,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckGrid &&
      other.kind == kind &&
      other.pitch == pitch &&
      other.strength == strength &&
      other.nodes == nodes &&
      other.bay == bay &&
      other.scanlines == scanlines;

  @override
  int get hashCode => Object.hash(kind, pitch, strength, nodes, bay, scanlines);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<CyberdeckGridKind>('kind', kind))
      ..add(DoubleProperty('pitch', pitch, defaultValue: null))
      ..add(DoubleProperty('strength', strength, defaultValue: 1))
      ..add(FlagProperty('nodes', value: nodes, ifFalse: 'no crosshairs'))
      ..add(FlagProperty('bay', value: bay, ifFalse: 'no bay'))
      ..add(FlagProperty('scanlines', value: scanlines, ifTrue: 'scanlines'));
  }
}

/// The pattern of the warning stripes.
///
/// ```dart
/// const CyberdeckStripes(angle: 30, color: Color(0xFFFFB000))
/// ```
@immutable
class CyberdeckStripes with Diagnosticable {
  /// Stripes from single values; the defaults are those of Cyberpunk.
  const CyberdeckStripes({
    this.angle = 45,
    this.width = 7,
    this.gap = 7,
    this.color,
    this.under,
  }) : assert(angle > 0 && angle < 180);

  /// The stripes of Cyberpunk.
  static const CyberdeckStripes standard = CyberdeckStripes();

  /// Their angle in degrees.
  final double angle;

  /// The width of a stripe.
  final double width;

  /// The space between two stripes.
  final double gap;

  /// Their colour; null takes the main colour.
  final Color? color;

  /// The colour between them; null chooses one in light mode, and has none in dark mode.
  final Color? under;

  /// A copy with the given values replaced.
  CyberdeckStripes copyWith({
    double? angle,
    double? width,
    double? gap,
    Color? color,
    Color? under,
  }) => CyberdeckStripes(
    angle: angle ?? this.angle,
    width: width ?? this.width,
    gap: gap ?? this.gap,
    color: color ?? this.color,
    under: under ?? this.under,
  );

  /// Between [a] and [b] at [t].
  static CyberdeckStripes lerp(
    CyberdeckStripes a,
    CyberdeckStripes b,
    double t,
  ) => CyberdeckStripes(
    angle: lerpDouble(a.angle, b.angle, t)!,
    width: lerpDouble(a.width, b.width, t)!,
    gap: lerpDouble(a.gap, b.gap, t)!,
    color: Color.lerp(a.color, b.color, t),
    under: Color.lerp(a.under, b.under, t),
  );

  @override
  bool operator ==(Object other) =>
      other is CyberdeckStripes &&
      other.angle == angle &&
      other.width == width &&
      other.gap == gap &&
      other.color == color &&
      other.under == under;

  @override
  int get hashCode => Object.hash(angle, width, gap, color, under);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('angle', angle, defaultValue: 45))
      ..add(DoubleProperty('width', width, defaultValue: 7))
      ..add(DoubleProperty('gap', gap, defaultValue: 7))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('under', under, defaultValue: null));
  }
}

/// How the keyboard focus is shown. It never appears for a finger or a mouse.
enum CyberdeckFocus {
  /// A mark at each cut corner.
  pips,

  /// A line around the component.
  outline,

  /// A bracket at each corner.
  bracket,

  /// Nothing, for an app that shows the focus in its own way.
  none,
}

/// How a chosen tab, segment, row or page is shown.
enum CyberdeckSelection {
  /// Filled with the main colour.
  invert,

  /// A line below it.
  underline,

  /// Brackets around it.
  bracket,
}

/// Which corners of a component are cut. A tab always has its top ones cut, and a component's style can cut others.
///
/// ```dart
/// CyberdeckThemeData.dark().copyWith(cuts: CyberdeckCuts.diagonal)
/// ```
enum CyberdeckCuts {
  /// All four.
  all,

  /// The two at the top.
  top,

  /// The two at the bottom.
  bottom,

  /// The top one at the start and the bottom one at the end.
  diagonal,

  /// The top one at the end.
  single,
}

/// How the border of a component is drawn.
///
/// ```dart
/// CyberdeckThemeData.dark().copyWith(lineStyle: CyberdeckLineStyle.dashed)
/// ```
enum CyberdeckLineStyle {
  /// A line.
  solid,

  /// A dashed line.
  dashed,

  /// Two lines. A small control, such as a checkbox, has one.
  doubled,

  /// Only the corners.
  brackets,

  /// A line that is thicker at the start.
  rail,

  /// A line that glows.
  glow,
}

/// The decorations of Cyberpunk: all of them with [full], fewer with [quiet], and none with [plain].
///
/// ```dart
/// CyberdeckThemeData.dark(effects: CyberdeckEffects.quiet)
/// ```
@immutable
class CyberdeckEffects with Diagnosticable {
  /// Decorations from single values; the defaults are those of [full].
  const CyberdeckEffects({
    this.grid = CyberdeckGrid.on,
    this.frameBrackets = true,
    this.connectors = true,
    this.hazardStripes = true,
    this.rulerTicks = true,
    this.sectionIndices = true,
    this.readoutCasing = true,
    this.stripes = CyberdeckStripes.standard,
  });

  /// All decorations. This is the default.
  ///
  /// ```dart
  /// CyberdeckThemeData.dark(effects: CyberdeckEffects.full)
  /// ```
  static const CyberdeckEffects full = CyberdeckEffects();

  /// A faint grid, warning stripes, the numbers of sections and boxes around values, and nothing else.
  ///
  /// ```dart
  /// CyberdeckThemeData.dark(effects: CyberdeckEffects.quiet)
  /// ```
  static const CyberdeckEffects quiet = CyberdeckEffects(
    grid: CyberdeckGrid.faint,
    frameBrackets: false,
    connectors: false,
    hazardStripes: true,
    rulerTicks: false,
    sectionIndices: true,
    readoutCasing: true,
  );

  /// No decorations.
  ///
  /// ```dart
  /// CyberdeckThemeData.dark(effects: CyberdeckEffects.plain)
  /// ```
  static const CyberdeckEffects plain = CyberdeckEffects(
    grid: CyberdeckGrid.off,
    frameBrackets: false,
    connectors: false,
    hazardStripes: false,
    rulerTicks: false,
    sectionIndices: false,
    readoutCasing: false,
  );

  /// The grid behind a [CyberdeckScreen].
  final CyberdeckGrid grid;

  /// The brackets at the corners of pages, cards, dialogs, fields and buttons with an outline.
  final bool frameBrackets;

  /// The line at the start of a [CyberdeckScreen] that connects its sections, and the diamonds on it.
  final bool connectors;

  /// The warning stripes on cards and dialogs.
  final bool hazardStripes;

  /// The marks of a ruler along bars, titles, tabs and sliders.
  final bool rulerTicks;

  /// The number of a [CyberdeckSectionHeader].
  final bool sectionIndices;

  /// The boxes around the values of a [CyberdeckStatusStrip].
  final bool readoutCasing;

  /// The pattern of the warning stripes.
  final CyberdeckStripes stripes;

  /// A copy with the given values replaced.
  ///
  /// ```dart
  /// CyberdeckEffects.full.copyWith(grid: CyberdeckGrid.off, hazardStripes: false)
  /// ```
  CyberdeckEffects copyWith({
    CyberdeckGrid? grid,
    bool? frameBrackets,
    bool? connectors,
    bool? hazardStripes,
    bool? rulerTicks,
    bool? sectionIndices,
    bool? readoutCasing,
    CyberdeckStripes? stripes,
  }) => CyberdeckEffects(
    grid: grid ?? this.grid,
    frameBrackets: frameBrackets ?? this.frameBrackets,
    connectors: connectors ?? this.connectors,
    hazardStripes: hazardStripes ?? this.hazardStripes,
    rulerTicks: rulerTicks ?? this.rulerTicks,
    sectionIndices: sectionIndices ?? this.sectionIndices,
    readoutCasing: readoutCasing ?? this.readoutCasing,
    stripes: stripes ?? this.stripes,
  );

  /// Between [a] and [b] at [t].
  static CyberdeckEffects lerp(
    CyberdeckEffects a,
    CyberdeckEffects b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return (t < 0.5 ? a : b).copyWith(
      grid: CyberdeckGrid.lerp(a.grid, b.grid, t),
      stripes: CyberdeckStripes.lerp(a.stripes, b.stripes, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckEffects &&
      other.grid == grid &&
      other.frameBrackets == frameBrackets &&
      other.connectors == connectors &&
      other.hazardStripes == hazardStripes &&
      other.rulerTicks == rulerTicks &&
      other.sectionIndices == sectionIndices &&
      other.readoutCasing == readoutCasing &&
      other.stripes == stripes;

  @override
  int get hashCode => Object.hash(
    grid,
    frameBrackets,
    connectors,
    hazardStripes,
    rulerTicks,
    sectionIndices,
    readoutCasing,
    stripes,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<CyberdeckGrid>(
          'grid',
          grid,
          defaultValue: CyberdeckGrid.on,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckStripes>(
          'stripes',
          stripes,
          defaultValue: CyberdeckStripes.standard,
        ),
      )
      ..add(
        FlagProperty(
          'frameBrackets',
          value: frameBrackets,
          ifFalse: 'noFrameBrackets',
        ),
      )
      ..add(
        FlagProperty('connectors', value: connectors, ifFalse: 'noConnectors'),
      )
      ..add(
        FlagProperty(
          'hazardStripes',
          value: hazardStripes,
          ifFalse: 'noHazardStripes',
        ),
      )
      ..add(
        FlagProperty('rulerTicks', value: rulerTicks, ifFalse: 'noRulerTicks'),
      )
      ..add(
        FlagProperty(
          'sectionIndices',
          value: sectionIndices,
          ifFalse: 'noSectionIndices',
        ),
      )
      ..add(
        FlagProperty(
          'readoutCasing',
          value: readoutCasing,
          ifFalse: 'noReadoutCasing',
        ),
      );
  }
}

/// The theme of Cyberpunk: its colours, its text styles, its shapes, its decorations and a default style for every
/// component.
///
/// Make one with [CyberdeckThemeData.dark] or [CyberdeckThemeData.light], from your own colours with
/// [CyberdeckThemeData.from], or from a palette with [CyberdeckThemeData.fromPalette]. The size of the corners is in
/// [shapeScheme]: `cyberdeckShapeScheme.corners.scaled(1.25)` makes all of them a quarter larger.
///
/// ```dart
/// CyberdeckThemeData.of(Brightness.dark)
/// ```
@immutable
class CyberdeckThemeData with Diagnosticable {
  /// A theme from single values. A [cutStyle] changes that of [shapeScheme].
  CyberdeckThemeData({
    required this.colors,
    CyberdeckTextTheme? textTheme,
    this._density,
    this.device,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    RawCornerStyle? cutStyle,
    this.effects = CyberdeckEffects.full,
    this.cuts = CyberdeckCuts.all,
    this.lineStyle = CyberdeckLineStyle.solid,
    this.lineGlow = 1,
    this.focusIndicator = CyberdeckFocus.pips,
    this.selection = CyberdeckSelection.invert,
    this.tapTargets = RawTapTargets.fallback,
    this.glyphs = lucide,
    this.motion = CyberdeckMotion.standard,
    this.extensions = RawThemeExtensions.empty,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.menuStyle,
    this.inputGroupStyle,
    this.otpFieldStyle,
    this.numberFieldStyle,
    this.tagInputStyle,
    this.fileUploadStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.chipStyle,
    this.segmentedButtonStyle,
    this.sliderStyle,
    this.progressStyle,
    this.ratingStyle,
    this.meterStyle,
    this.calendarStyle,
    this.timePickerStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.listTileStyle,
    this.listHeaderStyle,
    this.cardStyle,
    this.dataFrameStyle,
    this.sectionHeaderStyle,
    this.tagStyle,
    this.badgeStyle,
    this.avatarStyle,
    this.dividerStyle,
    this.hazardStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.descriptionListStyle,
    this.treeStyle,
    this.timelineStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.carouselStyle,
    this.mediaStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.refreshIndicatorStyle,
    this.tabBarStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.scaffoldStyle,
    this.screenStyle,
    this.statusStripStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.dialogStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.toastStyle,
    this.bannerStyle,
    this.emptyStateStyle,
    this.statusViewStyle,
    this.spinnerStyle,
    this.skeletonStyle,
    this.chartStyle,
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
  }) : textTheme = textTheme ?? CyberdeckTextTheme.from(colors),
       shapeScheme = cutStyle == null
           ? shapeScheme
           : shapeScheme.copyWith(
               corners: shapeScheme.corners.copyWith(style: cutStyle),
             );

  const CyberdeckThemeData._raw({
    required this.colors,
    required this.textTheme,
    required this._density,
    required this.device,
    required this.shapeScheme,
    required this.effects,
    required this.cuts,
    required this.lineStyle,
    required this.lineGlow,
    required this.focusIndicator,
    required this.selection,
    required this.tapTargets,
    required this.glyphs,
    required this.motion,
    required this.extensions,
    required this.buttonStyle,
    required this.primaryButtonStyle,
    required this.textButtonStyle,
    required this.iconButtonStyle,
    required this.buttonGroupStyle,
    required this.toggleGroupStyle,
    required this.splitButtonStyle,
    required this.linkStyle,
    required this.kbdStyle,
    required this.textFieldStyle,
    required this.selectStyle,
    required this.menuStyle,
    required this.inputGroupStyle,
    required this.otpFieldStyle,
    required this.numberFieldStyle,
    required this.tagInputStyle,
    required this.fileUploadStyle,
    required this.checkboxStyle,
    required this.radioStyle,
    required this.switchStyle,
    required this.chipStyle,
    required this.segmentedButtonStyle,
    required this.sliderStyle,
    required this.progressStyle,
    required this.ratingStyle,
    required this.meterStyle,
    required this.calendarStyle,
    required this.timePickerStyle,
    required this.wheelPickerStyle,
    required this.colorPickerStyle,
    required this.listTileStyle,
    required this.listHeaderStyle,
    required this.cardStyle,
    required this.dataFrameStyle,
    required this.sectionHeaderStyle,
    required this.tagStyle,
    required this.badgeStyle,
    required this.avatarStyle,
    required this.dividerStyle,
    required this.hazardStyle,
    required this.disclosureStyle,
    required this.tableStyle,
    required this.dataTableStyle,
    required this.descriptionListStyle,
    required this.treeStyle,
    required this.timelineStyle,
    required this.reorderableListStyle,
    required this.swipeActionsStyle,
    required this.carouselStyle,
    required this.mediaStyle,
    required this.scrollAreaStyle,
    required this.splitViewStyle,
    required this.refreshIndicatorStyle,
    required this.tabBarStyle,
    required this.appBarStyle,
    required this.navigationStyle,
    required this.scaffoldStyle,
    required this.screenStyle,
    required this.statusStripStyle,
    required this.breadcrumbStyle,
    required this.paginationStyle,
    required this.stepProgressStyle,
    required this.pageDotsStyle,
    required this.menuBarStyle,
    required this.commandPaletteStyle,
    required this.dialogStyle,
    required this.sheetStyle,
    required this.actionSheetStyle,
    required this.popoverStyle,
    required this.tooltipStyle,
    required this.toastStyle,
    required this.bannerStyle,
    required this.emptyStateStyle,
    required this.statusViewStyle,
    required this.spinnerStyle,
    required this.skeletonStyle,
    required this.chartStyle,
    required this.animatedRowsStyle,
    required this.arrivingTextStyle,
    required this.codeBlockStyle,
    required this.counterStyle,
    required this.followEndStyle,
    required this.soundBarsStyle,
    required this.swapStyle,
    required this.workMarkStyle,
    required this.confirmStyle,
    required this.mentionsStyle,
    required this.imageViewerStyle,
    required this.boardStyle,
  });

  /// The dark theme with the default palette, acid.
  factory CyberdeckThemeData.dark({
    RawDensity? density,
    CyberdeckDevice? device,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.dark,
    density: density,
    device: device,
    effects: effects,
  );

  /// The light theme with the default palette, acid.
  factory CyberdeckThemeData.light({
    RawDensity? density,
    CyberdeckDevice? device,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.light,
    density: density,
    device: device,
    effects: effects,
  );

  /// The old name of [CyberdeckThemeData.dark].
  @Deprecated(
    'Use CyberdeckThemeData.dark. This was deprecated after cyberdeck_ui 5.5.0.',
  )
  factory CyberdeckThemeData.night({
    RawDensity? density,
    CyberdeckDevice? device,
    CyberdeckEffects effects,
  }) = CyberdeckThemeData.dark;

  /// The old name of [CyberdeckThemeData.light].
  @Deprecated(
    'Use CyberdeckThemeData.light. This was deprecated after cyberdeck_ui 5.5.0.',
  )
  factory CyberdeckThemeData.day({
    RawDensity? density,
    CyberdeckDevice? device,
    CyberdeckEffects effects,
  }) = CyberdeckThemeData.light;

  /// The light or the dark theme, for [brightness].
  factory CyberdeckThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    CyberdeckDevice? device,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => brightness == Brightness.dark
      ? CyberdeckThemeData.dark(
          density: density,
          device: device,
          effects: effects,
        )
      : CyberdeckThemeData.light(
          density: density,
          device: device,
          effects: effects,
        );

  /// The default palette, acid. [CyberdeckPaletteSwatch] shows it in a setting.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'acid',
    label: 'Acid',
    swatches: [Color(0xFFF3E600), Color(0xFF0A6E85), Color(0xFFB8127F)],
    darkSwatches: [Color(0xFFF3E600), Color(0xFF2FE3FF), Color(0xFFFF3FC2)],
  );

  /// The theme of [palette] in light or dark mode.
  ///
  /// The first colour of a palette of your own is the main colour, the second is for outlines and links, and the third
  /// for charts.
  ///
  /// ```dart
  /// const neon = RawNamedPalette(
  ///   id: 'neon',
  ///   label: 'Neon',
  ///   swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  ///   darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)],
  /// );
  /// final theme = CyberdeckThemeData.fromPalette(neon, Brightness.dark);
  /// ```
  factory CyberdeckThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
    CyberdeckDevice? device,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) {
    final dark = brightness == Brightness.dark;
    if (palette == defaultPalette) {
      return CyberdeckThemeData(
        colors: dark ? CyberdeckColors.dark : CyberdeckColors.light,
        density: density,
        device: device,
        shapeScheme: shapeScheme,
        effects: effects,
      );
    }
    final inks = palette.swatchesFor(brightness);
    final colors = CyberdeckColors.from(
      brightness: brightness,
      fill: inks.isEmpty ? null : inks[0],
      line: inks.length > 1 ? inks[1] : null,
    );
    return CyberdeckThemeData(
      colors: inks.length > 2 ? colors.copyWith(mark: inks[2]) : colors,
      density: density,
      device: device,
      shapeScheme: shapeScheme,
      effects: effects,
    );
  }

  /// A theme from your own colours, as [CyberdeckColors.from], and from your own font, as [CyberdeckTextTheme.from].
  ///
  /// ```dart
  /// CyberdeckThemeData.from(brightness: Brightness.dark, fill: const Color(0xFF7CFFB2))
  /// ```
  factory CyberdeckThemeData.from({
    required Brightness brightness,
    Color? fill,
    Color? line,
    RawTypeface? typeface,
    RawDensity? density,
    CyberdeckDevice? device,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
    RawCornerStyle? cutStyle,
    CyberdeckCuts cuts = CyberdeckCuts.all,
    CyberdeckLineStyle lineStyle = CyberdeckLineStyle.solid,
    double lineGlow = 1,
    CyberdeckFocus focusIndicator = CyberdeckFocus.pips,
    CyberdeckSelection selection = CyberdeckSelection.invert,
  }) {
    final colors = CyberdeckColors.from(
      brightness: brightness,
      fill: fill,
      line: line,
    );
    return CyberdeckThemeData(
      colors: colors,
      textTheme: typeface == null
          ? null
          : CyberdeckTextTheme.from(colors, typeface: typeface),
      density: density,
      device: device,
      shapeScheme: shapeScheme,
      cutStyle: cutStyle,
      effects: effects,
      cuts: cuts,
      lineStyle: lineStyle,
      lineGlow: lineGlow,
      focusIndicator: focusIndicator,
      selection: selection,
    );
  }

  /// The colours.
  final CyberdeckColors colors;

  /// The text styles.
  final CyberdeckTextTheme textTheme;

  /// How compact the controls are.
  RawDensity get density =>
      _density ?? device?.density ?? RawDensity.adaptivePlatformDensity;
  final RawDensity? _density;

  /// The device that the components are made for: [CyberdeckDevice.desktop] or
  /// [CyberdeckDevice.mobile]. When null, it is the one that the app runs on.
  final CyberdeckDevice? device;

  /// The size of the corners and the width of lines.
  final RawShapeScheme shapeScheme;

  /// The decorations.
  final CyberdeckEffects effects;

  /// Which corners are cut.
  final CyberdeckCuts cuts;

  /// How borders are drawn.
  final CyberdeckLineStyle lineStyle;

  /// How strongly borders glow with [CyberdeckLineStyle.glow]: 1 by default, 0 for not at all.
  final double lineGlow;

  /// How the keyboard focus is shown.
  final CyberdeckFocus focusIndicator;

  /// How a chosen tab, segment, row or page is shown.
  final CyberdeckSelection selection;

  /// The smallest area that can be pressed: 40 by 40 for a finger, and 24 by 24 for a mouse. A component's style can
  /// make its own smaller.
  final RawTapTargets tapTargets;

  /// The icons that the components draw themselves, such as a check or an arrow; [lucide] by default. Replace some with
  /// `glyphs.merge`.
  final RawGlyphs glyphs;

  /// How long changes take.
  final CyberdeckMotion motion;

  /// Values of your own in the theme, to be read with [extension].
  final RawThemeExtensions extensions;

  /// The value of the type [T] in [extensions], or null.
  T? extension<T>() => extensions.get<T>();

  /// The icons of Lucide, which are the default.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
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
    RawGlyph.sortAscending: LucideIcons.chevronUp,
    RawGlyph.sortDescending: LucideIcons.chevronDown,
    RawGlyph.sortable: LucideIcons.chevronsUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    CyberdeckGlyph.empty: LucideIcons.inbox,
    CyberdeckGlyph.image: LucideIcons.image,
    CyberdeckGlyph.dateRange: LucideIcons.calendarRange,
    CyberdeckGlyph.signal: LucideIcons.zap,
  });

  /// The default style of every `CyberdeckButton`.
  final CyberdeckStyle? buttonStyle;

  /// The default style of every `CyberdeckButton.primary`, and of a red button in a dialog.
  final CyberdeckStyle? primaryButtonStyle;

  /// The default style of every `CyberdeckButton.text`.
  final CyberdeckStyle? textButtonStyle;

  /// The default style of every `CyberdeckIconButton`.
  final CyberdeckStyle? iconButtonStyle;

  /// The default style of every `CyberdeckButtonGroup`.
  final CyberdeckStyle? buttonGroupStyle;

  /// The default style of every `CyberdeckToggleGroup`.
  final CyberdeckStyle? toggleGroupStyle;

  /// The default style of every `CyberdeckSplitButton`.
  final CyberdeckStyle? splitButtonStyle;

  /// The default style of every `CyberdeckLink`.
  final CyberdeckStyle? linkStyle;

  /// The default style of every `CyberdeckKbd`.
  final CyberdeckStyle? kbdStyle;

  /// The default style of every `CyberdeckTextField`, and of the search, password and form fields.
  final CyberdeckStyle? textFieldStyle;

  /// The default style of every `CyberdeckSelect`, and of the field of a `CyberdeckCombobox`.
  final CyberdeckStyle? selectStyle;

  /// The default style of every menu and every list that a field opens.
  final CyberdeckStyle? menuStyle;

  /// The default style of every `CyberdeckInputGroup`.
  final CyberdeckStyle? inputGroupStyle;

  /// The default style of every `CyberdeckOtpField`.
  final CyberdeckStyle? otpFieldStyle;

  /// The default style of every `CyberdeckNumberField`.
  final CyberdeckStyle? numberFieldStyle;

  /// The default style of every `CyberdeckTagInput`.
  final CyberdeckStyle? tagInputStyle;

  /// The default style of every `CyberdeckFileUpload`.
  final CyberdeckStyle? fileUploadStyle;

  /// The default style of every `CyberdeckCheckbox`.
  final CyberdeckStyle? checkboxStyle;

  /// The default style of every `CyberdeckRadio` and `CyberdeckGroupRadio`.
  final CyberdeckStyle? radioStyle;

  /// The default style of every `CyberdeckSwitch`.
  final CyberdeckStyle? switchStyle;

  /// The default style of every `CyberdeckChip`.
  final CyberdeckStyle? chipStyle;

  /// The default style of every `CyberdeckSegmentedButton`.
  final CyberdeckStyle? segmentedButtonStyle;

  /// The default style of every `CyberdeckSlider` and `CyberdeckRangeSlider`.
  final CyberdeckStyle? sliderStyle;

  /// The default style of every `CyberdeckProgressBar`.
  final CyberdeckStyle? progressStyle;

  /// The default style of every `CyberdeckRating`.
  final CyberdeckStyle? ratingStyle;

  /// The default style of every `CyberdeckMeter`.
  final CyberdeckStyle? meterStyle;

  /// The default style of every `CyberdeckCalendar`, and of those of the date pickers.
  final CyberdeckStyle? calendarStyle;

  /// The default style of every `CyberdeckTimePicker`.
  final CyberdeckStyle? timePickerStyle;

  /// The default style of every `CyberdeckWheelPicker`.
  final CyberdeckStyle? wheelPickerStyle;

  /// The default style of every `CyberdeckColorPicker`.
  final CyberdeckStyle? colorPickerStyle;

  /// The default style of every `CyberdeckListTile`, and of the rows with a switch or a checkbox.
  final CyberdeckStyle? listTileStyle;

  /// The default style of every `CyberdeckListHeader`.
  final CyberdeckStyle? listHeaderStyle;

  /// The default style of every `CyberdeckCard`.
  final CyberdeckStyle? cardStyle;

  /// The default style of every `CyberdeckDataFrame`.
  final CyberdeckStyle? dataFrameStyle;

  /// The default style of every `CyberdeckSectionHeader`.
  final CyberdeckStyle? sectionHeaderStyle;

  /// The default style of every `CyberdeckTag`.
  final CyberdeckStyle? tagStyle;

  /// The default style of every `CyberdeckBadge`.
  final CyberdeckStyle? badgeStyle;

  /// The default style of every `CyberdeckAvatar` and `CyberdeckAvatarGroup`.
  final CyberdeckStyle? avatarStyle;

  /// The default style of every `CyberdeckDivider`.
  final CyberdeckStyle? dividerStyle;

  /// The default style of every `CyberdeckHazard`: `backgroundColor` is for the stripes.
  final CyberdeckStyle? hazardStyle;

  /// The default style of every `CyberdeckDisclosure`.
  final CyberdeckStyle? disclosureStyle;

  /// The default style of every `CyberdeckTable`.
  final CyberdeckStyle? tableStyle;

  /// The default style of every `CyberdeckDataTable`.
  final CyberdeckStyle? dataTableStyle;

  /// The default style of every `CyberdeckDescriptionList`.
  final CyberdeckStyle? descriptionListStyle;

  /// The default style of the rows in every `CyberdeckTreeView`.
  final CyberdeckStyle? treeStyle;

  /// The default style of every `CyberdeckTimeline`.
  final CyberdeckStyle? timelineStyle;

  /// The default style of the rows in every `CyberdeckReorderableList`.
  final CyberdeckStyle? reorderableListStyle;

  /// The default style of the actions in every `CyberdeckSwipeActions`.
  final CyberdeckStyle? swipeActionsStyle;

  /// The default style of every `CyberdeckCarousel`.
  final CyberdeckStyle? carouselStyle;

  /// The default style of every `CyberdeckMedia`.
  final CyberdeckStyle? mediaStyle;

  /// The default style of every `CyberdeckScrollArea`.
  final CyberdeckStyle? scrollAreaStyle;

  /// The default style of every `CyberdeckSplitView`.
  final CyberdeckStyle? splitViewStyle;

  /// The default style of every `CyberdeckRefreshIndicator`.
  final CyberdeckStyle? refreshIndicatorStyle;

  /// The default style of every `CyberdeckTabBar`.
  final CyberdeckStyle? tabBarStyle;

  /// The default style of every `CyberdeckAppBar`.
  final CyberdeckStyle? appBarStyle;

  /// The default style of the navigation in every `CyberdeckScaffold`.
  final CyberdeckStyle? navigationStyle;

  /// The default style of every `CyberdeckScaffold`. It comes before [navigationStyle].
  final CyberdeckStyle? scaffoldStyle;

  /// The default style of every `CyberdeckScreen`.
  final CyberdeckStyle? screenStyle;

  /// The default style of every `CyberdeckStatusStrip`.
  final CyberdeckStyle? statusStripStyle;

  /// The default style of every `CyberdeckBreadcrumb`.
  final CyberdeckStyle? breadcrumbStyle;

  /// The default style of every `CyberdeckPagination`.
  final CyberdeckStyle? paginationStyle;

  /// The default style of every `CyberdeckStepProgress`.
  final CyberdeckStyle? stepProgressStyle;

  /// The default style of every `CyberdeckPageDots`.
  final CyberdeckStyle? pageDotsStyle;

  /// The default style of every `CyberdeckMenuBar`.
  final CyberdeckStyle? menuBarStyle;

  /// The default style of every `CyberdeckCommandPalette`.
  final CyberdeckStyle? commandPaletteStyle;

  /// The default style of every `CyberdeckDialog`.
  final CyberdeckStyle? dialogStyle;

  /// The default style of every sheet of `showCyberdeckBottomSheet` and of every `CyberdeckSideSheet`.
  final CyberdeckStyle? sheetStyle;

  /// The default style of every `CyberdeckActionSheet`.
  final CyberdeckStyle? actionSheetStyle;

  /// The default style of every `CyberdeckPopover` and `CyberdeckHoverCard`.
  final CyberdeckStyle? popoverStyle;

  /// The default style of every `CyberdeckTooltip`.
  final CyberdeckStyle? tooltipStyle;

  /// The default style of every message of `showCyberdeckToast`.
  final CyberdeckStyle? toastStyle;

  /// The default style of every `CyberdeckBanner`.
  final CyberdeckStyle? bannerStyle;

  /// The default style of every `CyberdeckEmptyState`.
  final CyberdeckStyle? emptyStateStyle;

  /// The default style of every `CyberdeckStatusView`.
  final CyberdeckStyle? statusViewStyle;

  /// The default style of every `CyberdeckSpinner`.
  final CyberdeckStyle? spinnerStyle;

  /// The default style of every `CyberdeckSkeleton`.
  final CyberdeckStyle? skeletonStyle;

  /// The default style of every chart.
  final CyberdeckStyle? chartStyle;

  /// The default style of every `CyberdeckAnimatedRows`.
  final CyberdeckStyle? animatedRowsStyle;

  /// The default style of every `CyberdeckArrivingText`.
  final CyberdeckStyle? arrivingTextStyle;

  /// The default style of every `CyberdeckCodeBlock`.
  final CyberdeckStyle? codeBlockStyle;

  /// The default style of every `CyberdeckCounter`.
  final CyberdeckStyle? counterStyle;

  /// The default style of every `CyberdeckFollowEnd`.
  final CyberdeckStyle? followEndStyle;

  /// The default style of every `CyberdeckSoundBars`.
  final CyberdeckStyle? soundBarsStyle;

  /// The default style of every `CyberdeckSwap`.
  final CyberdeckStyle? swapStyle;

  /// The default style of every `CyberdeckWorkMark`.
  final CyberdeckStyle? workMarkStyle;

  /// The default style of every `CyberdeckSlideToConfirm` and `CyberdeckHoldToConfirm`.
  final CyberdeckStyle? confirmStyle;

  /// The default style of the list in every `CyberdeckMentions`, over [menuStyle].
  final CyberdeckStyle? mentionsStyle;

  /// The default style of `showCyberdeckImageViewer`: `backgroundColor` is behind the picture, `sideColor` is for the
  /// lines of the frame, `foregroundColor` and `textStyle` are for the title.
  final CyberdeckStyle? imageViewerStyle;

  /// The default style of the cards in every `CyberdeckBoard`, over [cardStyle].
  final CyberdeckStyle? boardStyle;

  /// How the corners are cut, from [shapeScheme].
  RawCornerStyle get cutStyle => shapeScheme.corners.style;

  /// The width of a border. The outline of a button is one and a half times as wide.
  double get stroke => shapeScheme.stroke ?? 1;

  /// The height of a control with this [density].
  double get controlHeight =>
      math.max(0, CyberdeckMetrics.controlHeight + density.heightDelta);

  List<CyberdeckStyle?> get _styles => [
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    textFieldStyle,
    selectStyle,
    menuStyle,
    inputGroupStyle,
    otpFieldStyle,
    numberFieldStyle,
    tagInputStyle,
    fileUploadStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    chipStyle,
    segmentedButtonStyle,
    sliderStyle,
    progressStyle,
    ratingStyle,
    meterStyle,
    calendarStyle,
    timePickerStyle,
    wheelPickerStyle,
    colorPickerStyle,
    listTileStyle,
    listHeaderStyle,
    cardStyle,
    dataFrameStyle,
    sectionHeaderStyle,
    tagStyle,
    badgeStyle,
    avatarStyle,
    dividerStyle,
    hazardStyle,
    disclosureStyle,
    tableStyle,
    dataTableStyle,
    descriptionListStyle,
    treeStyle,
    timelineStyle,
    reorderableListStyle,
    swipeActionsStyle,
    carouselStyle,
    mediaStyle,
    scrollAreaStyle,
    splitViewStyle,
    refreshIndicatorStyle,
    tabBarStyle,
    appBarStyle,
    navigationStyle,
    scaffoldStyle,
    screenStyle,
    statusStripStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    dialogStyle,
    sheetStyle,
    actionSheetStyle,
    popoverStyle,
    tooltipStyle,
    toastStyle,
    bannerStyle,
    emptyStateStyle,
    statusViewStyle,
    spinnerStyle,
    skeletonStyle,
    chartStyle,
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

  /// A copy with the given values replaced. New [colors] without a [textTheme] change the colours of the text styles
  /// too.
  CyberdeckThemeData copyWith({
    CyberdeckColors? colors,
    CyberdeckTextTheme? textTheme,
    RawDensity? density,
    CyberdeckDevice? device,
    RawShapeScheme? shapeScheme,
    RawCornerStyle? cutStyle,
    CyberdeckEffects? effects,
    CyberdeckCuts? cuts,
    CyberdeckLineStyle? lineStyle,
    double? lineGlow,
    CyberdeckFocus? focusIndicator,
    CyberdeckSelection? selection,
    RawTapTargets? tapTargets,
    RawGlyphs? glyphs,
    CyberdeckMotion? motion,
    RawThemeExtensions? extensions,
    CyberdeckStyle? buttonStyle,
    CyberdeckStyle? primaryButtonStyle,
    CyberdeckStyle? textButtonStyle,
    CyberdeckStyle? iconButtonStyle,
    CyberdeckStyle? buttonGroupStyle,
    CyberdeckStyle? toggleGroupStyle,
    CyberdeckStyle? splitButtonStyle,
    CyberdeckStyle? linkStyle,
    CyberdeckStyle? kbdStyle,
    CyberdeckStyle? textFieldStyle,
    CyberdeckStyle? selectStyle,
    CyberdeckStyle? menuStyle,
    CyberdeckStyle? inputGroupStyle,
    CyberdeckStyle? otpFieldStyle,
    CyberdeckStyle? numberFieldStyle,
    CyberdeckStyle? tagInputStyle,
    CyberdeckStyle? fileUploadStyle,
    CyberdeckStyle? checkboxStyle,
    CyberdeckStyle? radioStyle,
    CyberdeckStyle? switchStyle,
    CyberdeckStyle? chipStyle,
    CyberdeckStyle? segmentedButtonStyle,
    CyberdeckStyle? sliderStyle,
    CyberdeckStyle? progressStyle,
    CyberdeckStyle? ratingStyle,
    CyberdeckStyle? meterStyle,
    CyberdeckStyle? calendarStyle,
    CyberdeckStyle? timePickerStyle,
    CyberdeckStyle? wheelPickerStyle,
    CyberdeckStyle? colorPickerStyle,
    CyberdeckStyle? listTileStyle,
    CyberdeckStyle? listHeaderStyle,
    CyberdeckStyle? cardStyle,
    CyberdeckStyle? dataFrameStyle,
    CyberdeckStyle? sectionHeaderStyle,
    CyberdeckStyle? tagStyle,
    CyberdeckStyle? badgeStyle,
    CyberdeckStyle? avatarStyle,
    CyberdeckStyle? dividerStyle,
    CyberdeckStyle? hazardStyle,
    CyberdeckStyle? disclosureStyle,
    CyberdeckStyle? tableStyle,
    CyberdeckStyle? dataTableStyle,
    CyberdeckStyle? descriptionListStyle,
    CyberdeckStyle? treeStyle,
    CyberdeckStyle? timelineStyle,
    CyberdeckStyle? reorderableListStyle,
    CyberdeckStyle? swipeActionsStyle,
    CyberdeckStyle? carouselStyle,
    CyberdeckStyle? mediaStyle,
    CyberdeckStyle? scrollAreaStyle,
    CyberdeckStyle? splitViewStyle,
    CyberdeckStyle? refreshIndicatorStyle,
    CyberdeckStyle? tabBarStyle,
    CyberdeckStyle? appBarStyle,
    CyberdeckStyle? navigationStyle,
    CyberdeckStyle? scaffoldStyle,
    CyberdeckStyle? screenStyle,
    CyberdeckStyle? statusStripStyle,
    CyberdeckStyle? breadcrumbStyle,
    CyberdeckStyle? paginationStyle,
    CyberdeckStyle? stepProgressStyle,
    CyberdeckStyle? pageDotsStyle,
    CyberdeckStyle? menuBarStyle,
    CyberdeckStyle? commandPaletteStyle,
    CyberdeckStyle? dialogStyle,
    CyberdeckStyle? sheetStyle,
    CyberdeckStyle? actionSheetStyle,
    CyberdeckStyle? popoverStyle,
    CyberdeckStyle? tooltipStyle,
    CyberdeckStyle? toastStyle,
    CyberdeckStyle? bannerStyle,
    CyberdeckStyle? emptyStateStyle,
    CyberdeckStyle? statusViewStyle,
    CyberdeckStyle? spinnerStyle,
    CyberdeckStyle? skeletonStyle,
    CyberdeckStyle? chartStyle,
    CyberdeckStyle? animatedRowsStyle,
    CyberdeckStyle? arrivingTextStyle,
    CyberdeckStyle? codeBlockStyle,
    CyberdeckStyle? counterStyle,
    CyberdeckStyle? followEndStyle,
    CyberdeckStyle? soundBarsStyle,
    CyberdeckStyle? swapStyle,
    CyberdeckStyle? workMarkStyle,
    CyberdeckStyle? confirmStyle,
    CyberdeckStyle? mentionsStyle,
    CyberdeckStyle? imageViewerStyle,
    CyberdeckStyle? boardStyle,
  }) => CyberdeckThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? _density,
    device: device ?? this.device,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    cutStyle: cutStyle,
    effects: effects ?? this.effects,
    cuts: cuts ?? this.cuts,
    lineStyle: lineStyle ?? this.lineStyle,
    lineGlow: lineGlow ?? this.lineGlow,
    focusIndicator: focusIndicator ?? this.focusIndicator,
    selection: selection ?? this.selection,
    tapTargets: tapTargets ?? this.tapTargets,
    glyphs: glyphs ?? this.glyphs,
    motion: motion ?? this.motion,
    extensions: extensions ?? this.extensions,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    inputGroupStyle: inputGroupStyle ?? this.inputGroupStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    listHeaderStyle: listHeaderStyle ?? this.listHeaderStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    dataFrameStyle: dataFrameStyle ?? this.dataFrameStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    hazardStyle: hazardStyle ?? this.hazardStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    screenStyle: screenStyle ?? this.screenStyle,
    statusStripStyle: statusStripStyle ?? this.statusStripStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    chartStyle: chartStyle ?? this.chartStyle,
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

  /// Between [a] and [b] at [t].
  static CyberdeckThemeData lerp(
    CyberdeckThemeData a,
    CyberdeckThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._styles;
    final y = b._styles;
    CyberdeckStyle? at(int i) => RawStyle.lerp(x[i], y[i], t);
    return CyberdeckThemeData._raw(
      colors: CyberdeckColors.lerp(a.colors, b.colors, t),
      textTheme: CyberdeckTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: a._density == null && b._density == null
          ? null
          : RawDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      effects: CyberdeckEffects.lerp(a.effects, b.effects, t),
      cuts: t < 0.5 ? a.cuts : b.cuts,
      lineStyle: t < 0.5 ? a.lineStyle : b.lineStyle,
      lineGlow: lerpDouble(a.lineGlow, b.lineGlow, t)!,
      focusIndicator: t < 0.5 ? a.focusIndicator : b.focusIndicator,
      selection: t < 0.5 ? a.selection : b.selection,
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: CyberdeckMotion.lerp(a.motion, b.motion, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      buttonStyle: at(0),
      primaryButtonStyle: at(1),
      textButtonStyle: at(2),
      iconButtonStyle: at(3),
      buttonGroupStyle: at(4),
      toggleGroupStyle: at(5),
      splitButtonStyle: at(6),
      linkStyle: at(7),
      kbdStyle: at(8),
      textFieldStyle: at(9),
      selectStyle: at(10),
      menuStyle: at(11),
      inputGroupStyle: at(12),
      otpFieldStyle: at(13),
      numberFieldStyle: at(14),
      tagInputStyle: at(15),
      fileUploadStyle: at(16),
      checkboxStyle: at(17),
      radioStyle: at(18),
      switchStyle: at(19),
      chipStyle: at(20),
      segmentedButtonStyle: at(21),
      sliderStyle: at(22),
      progressStyle: at(23),
      ratingStyle: at(24),
      meterStyle: at(25),
      calendarStyle: at(26),
      timePickerStyle: at(27),
      wheelPickerStyle: at(28),
      colorPickerStyle: at(29),
      listTileStyle: at(30),
      listHeaderStyle: at(31),
      cardStyle: at(32),
      dataFrameStyle: at(33),
      sectionHeaderStyle: at(34),
      tagStyle: at(35),
      badgeStyle: at(36),
      avatarStyle: at(37),
      dividerStyle: at(38),
      hazardStyle: at(39),
      disclosureStyle: at(40),
      tableStyle: at(41),
      dataTableStyle: at(42),
      descriptionListStyle: at(43),
      treeStyle: at(44),
      timelineStyle: at(45),
      reorderableListStyle: at(46),
      swipeActionsStyle: at(47),
      carouselStyle: at(48),
      mediaStyle: at(49),
      scrollAreaStyle: at(50),
      splitViewStyle: at(51),
      refreshIndicatorStyle: at(52),
      tabBarStyle: at(53),
      appBarStyle: at(54),
      navigationStyle: at(55),
      scaffoldStyle: at(56),
      screenStyle: at(57),
      statusStripStyle: at(58),
      breadcrumbStyle: at(59),
      paginationStyle: at(60),
      stepProgressStyle: at(61),
      pageDotsStyle: at(62),
      menuBarStyle: at(63),
      commandPaletteStyle: at(64),
      dialogStyle: at(65),
      sheetStyle: at(66),
      actionSheetStyle: at(67),
      popoverStyle: at(68),
      tooltipStyle: at(69),
      toastStyle: at(70),
      bannerStyle: at(71),
      emptyStateStyle: at(72),
      statusViewStyle: at(73),
      spinnerStyle: at(74),
      skeletonStyle: at(75),
      chartStyle: at(76),
      animatedRowsStyle: at(77),
      arrivingTextStyle: at(78),
      codeBlockStyle: at(79),
      counterStyle: at(80),
      followEndStyle: at(81),
      soundBarsStyle: at(82),
      swapStyle: at(83),
      workMarkStyle: at(84),
      confirmStyle: at(85),
      mentionsStyle: at(86),
      imageViewerStyle: at(87),
      boardStyle: at(88),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other._density == _density &&
      other.device == device &&
      other.shapeScheme == shapeScheme &&
      other.effects == effects &&
      other.cuts == cuts &&
      other.lineStyle == lineStyle &&
      other.lineGlow == lineGlow &&
      other.focusIndicator == focusIndicator &&
      other.selection == selection &&
      other.tapTargets == tapTargets &&
      other.glyphs == glyphs &&
      other.motion == motion &&
      other.extensions == extensions &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    _density,
    device,
    shapeScheme,
    effects,
    cuts,
    lineStyle,
    lineGlow,
    focusIndicator,
    selection,
    tapTargets,
    glyphs,
    motion,
    extensions,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<CyberdeckColors>('colors', colors))
      ..add(DiagnosticsProperty<CyberdeckTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<CyberdeckDevice>('device', device, defaultValue: null))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(
        DiagnosticsProperty<CyberdeckEffects>(
          'effects',
          effects,
          defaultValue: CyberdeckEffects.full,
        ),
      )
      ..add(
        EnumProperty<CyberdeckCuts>(
          'cuts',
          cuts,
          defaultValue: CyberdeckCuts.all,
        ),
      )
      ..add(
        EnumProperty<CyberdeckLineStyle>(
          'lineStyle',
          lineStyle,
          defaultValue: CyberdeckLineStyle.solid,
        ),
      )
      ..add(DoubleProperty('lineGlow', lineGlow, defaultValue: 1))
      ..add(
        EnumProperty<CyberdeckFocus>(
          'focusIndicator',
          focusIndicator,
          defaultValue: CyberdeckFocus.pips,
        ),
      )
      ..add(
        EnumProperty<CyberdeckSelection>(
          'selection',
          selection,
          defaultValue: CyberdeckSelection.invert,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTapTargets>(
          'tapTargets',
          tapTargets,
          defaultValue: RawTapTargets.fallback,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>('glyphs', glyphs, defaultValue: lucide),
      )
      ..add(
        DiagnosticsProperty<CyberdeckMotion>(
          'motion',
          motion,
          defaultValue: CyberdeckMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      );
  }
}

/// Gives [child] the theme of Cyberpunk. A `CyberdeckApp` has one; in another app, put it into the `builder`.
///
/// It doesn't change the widgets of Material.
///
/// ```dart
/// CyberdeckTheme(data: CyberdeckThemeData.dark(), child: const ShelfHome())
/// ```
class CyberdeckTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const CyberdeckTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CyberdeckThemeData data;

  /// The widget that has the theme.
  final Widget child;

  static final CyberdeckThemeData _fallback = CyberdeckThemeData.dark();

  /// The nearest theme, or the dark one if there is none.
  static CyberdeckThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The nearest theme, or null.
  static CyberdeckThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedCyberdeckTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return _InheritedCyberdeckTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          // What is made for a finger is as large to press with a mouse.
          targets: data.device == CyberdeckDevice.mobile
              ? data.tapTargets.copyWith(pointer: data.tapTargets.touch)
              : data.tapTargets,
          child: DefaultSelectionStyle(
            cursorColor: colors.line,
            selectionColor: colors.line.withValues(alpha: 0.32),
            child: IconTheme(
              data: IconThemeData(color: colors.text, size: 20),
              child: DefaultTextStyle(
                style: data.textTheme.body,
                child: RawTypefaceScope.merge(
                  typefaces: [data.textTheme.typeface],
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
    properties.add(DiagnosticsProperty<CyberdeckThemeData>('data', data));
  }
}

class _InheritedCyberdeckTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedCyberdeckTheme({required this.theme, required super.child});

  final CyberdeckTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      CyberdeckTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedCyberdeckTheme old) =>
      theme.data != old.theme.data;
}

/// A [CyberdeckTheme] that fades to a new [data], such as from light to dark mode.
///
/// ```dart
/// AnimatedCyberdeckTheme(data: dark ? CyberdeckThemeData.dark() : CyberdeckThemeData.light(), child: page)
/// ```
class AnimatedCyberdeckTheme extends StatefulWidget {
  /// The theme [data] for [child], with an animation when it changes.
  const AnimatedCyberdeckTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme.
  final CyberdeckThemeData data;

  /// The widget that has the theme.
  final Widget child;

  @override
  State<AnimatedCyberdeckTheme> createState() => _AnimatedCyberdeckThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CyberdeckThemeData>('data', data));
  }
}

class _AnimatedCyberdeckThemeState extends State<AnimatedCyberdeckTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _t,
    curve: Curves.linear,
  );
  late CyberdeckThemeData _from = widget.data;
  late CyberdeckThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedCyberdeckTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = CyberdeckThemeData.lerp(_from, _to, _eased.value);
    _to = widget.data;
    // The new theme's travel, cut under Reduce Motion.
    final travel = CyberdeckMotion.resolve(context, widget.data.motion.travel);
    _t.duration = RawMotion.durationOf(travel);
    _eased.curve = RawMotion.curveOf(travel);
    if (_t.duration == Duration.zero) {
      _t.value = 1;
      return;
    }
    _t.forward(from: 0);
  }

  @override
  void dispose() {
    _eased.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => CyberdeckTheme(
      data: _t.value >= 1
          ? _to
          : CyberdeckThemeData.lerp(_from, _to, _eased.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads the theme from a [BuildContext].
extension CyberdeckThemeContext on BuildContext {
  /// The nearest theme, as [CyberdeckTheme.of].
  CyberdeckThemeData get cyberdeckTheme => CyberdeckTheme.of(this);
}
