/// Cyberdeck's theme: the text colours, the type, the cut and the motion every part
/// reads. [CyberdeckTheme] installs a [CyberdeckThemeData]; parts read it with
/// [CyberdeckTheme.of] (or `context.cyberdeckTheme`).
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'page_transitions.dart';

/// How one Cyberdeck part looks in each of its states: ui_core's
/// [RawStyle] under Cyberdeck's name. Every part takes one as `style:`, over
/// its component theme on [CyberdeckThemeData].
///
/// Its `corners` slot gives a part a step per corner ([RawCorners]), over
/// the part's own: [RawCorner.none] leaves a corner square, any other step
/// cuts it in the theme's scale, [RawCorner.full] to the middle. Every corner
/// is drawn as given, even or not. Its `shape` slot is any [OutlinedBorder],
/// drawn as given and winning over the corners: a [CyberdeckCutBorder], a
/// [RawCornerBorder], a `StadiumBorder` or an app's own. The focus pips
/// follow the corners a cut border has, and stand at the box's corners on
/// any other shape.
///
/// ```dart
/// CyberdeckStyle(corners: const WidgetStatePropertyAll(RawCorners(bottomStart: RawCorner.none, bottomEnd: RawCorner.none)))
/// ```
typedef CyberdeckStyle = RawStyle;

/// How tight Cyberdeck's controls stand: ui_core's [RawDensity]. A step takes
/// height off a control's surface, never its tap target.
typedef CyberdeckDensity = RawDensity;

/// Cyberdeck's text colours, in dark mode or in light mode. Each has one job.
///
/// The background and its surfaces are flat: [background] the page, [surface] a card,
/// [raised] what lies over the page (a dialog, a sheet, a menu, a toast),
/// [well] a field's or a track's minimum. [rule] divides, [edge] outlines a
/// control. Three text colours with fixed jobs: [fill] for the primary action, a
/// selection and a section's label tab, with [onFill] on it; [line] for an
/// outline that acts and for the focus; [mark] for a chart's second series.
///
/// ```dart
/// CyberdeckThemeData.night().colors.fill
/// ```
@immutable
class CyberdeckColors with Diagnosticable {
  /// Every text colour given.
  const CyberdeckColors({
    required this.brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? ground,
    required this.surface,
    required this.raised,
    required this.well,
    required this.rule,
    required this.edge,
    Color? text,
    @Deprecated('Use text. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? inkMuted,
    Color? textFaint,
    @Deprecated('Use textFaint. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? inkFaint,
    required this.disabled,
    required this.scrim,
    required this.fill,
    required this.onFill,
    required this.fillEdge,
    required this.line,
    Color? lineText,
    @Deprecated('Use lineText. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? lineInk,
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
  }) : assert((lineText ?? lineInk) != null, 'CyberdeckColors needs lineText.'),
       lineText = lineText ?? lineInk ?? const Color(0x00000000),
       assert((text ?? ink) != null, 'CyberdeckColors needs text.'),
       text = text ?? ink ?? const Color(0x00000000),
       assert(
         (textFaint ?? inkFaint) != null,
         'CyberdeckColors needs textFaint.',
       ),
       textFaint = textFaint ?? inkFaint ?? const Color(0x00000000),
       assert(
         (textMuted ?? inkMuted) != null,
         'CyberdeckColors needs textMuted.',
       ),
       textMuted = textMuted ?? inkMuted ?? const Color(0x00000000),
       assert(
         (background ?? ground) != null,
         'CyberdeckColors needs background.',
       ),
       background = background ?? ground ?? const Color(0x00000000),
       focusMark =
           focusMark ??
           (brightness == Brightness.dark
               ? (text ?? ink ?? const Color(0x00000000))
               : focus),
       focusOnFill =
           focusOnFill ??
           (brightness == Brightness.dark ? onFill : (focusMark ?? focus)),
       onFocus =
           onFocus ??
           (brightness == Brightness.dark
               ? (background ?? ground ?? const Color(0x00000000))
               : raised);

  /// Night or day.
  final Brightness brightness;

  /// The page.
  final Color background;

  /// The same as [background].
  @Deprecated('Use background. This was deprecated in cyberdeck_ui 4.1.0.')
  Color get ground => background;

  /// A card or a panel on the page.
  final Color surface;

  /// What lies over the page: a dialog, a sheet, a menu, a toast.
  final Color raised;

  /// A field's base, a switch's track.
  final Color well;

  /// A divider between rows, and round a quiet card.
  final Color rule;

  /// A control's outline: a field, a chip, a switch's track.
  final Color edge;

  /// The text.
  final Color text;

  /// The same as [text].
  @Deprecated('Use text. This was deprecated in cyberdeck_ui 4.1.0.')
  Color get ink => text;

  /// Supporting words: a row's second line, a field's label.
  final Color textMuted;

  /// The same as [textMuted].
  @Deprecated('Use textMuted. This was deprecated in cyberdeck_ui 4.1.0.')
  Color get inkMuted => textMuted;

  /// Words that step back: a hint, a disabled part's words.
  final Color textFaint;

  /// The same as [textFaint].
  @Deprecated('Use textFaint. This was deprecated in cyberdeck_ui 4.1.0.')
  Color get inkFaint => textFaint;

  /// A disabled part's surface.
  final Color disabled;

  /// The veil under a dialog or a sheet.
  final Color scrim;

  /// The fill text colour: the primary action, a selection, a label tab.
  final Color fill;

  /// Words and marks on [fill].
  final Color onFill;

  /// A filled part's edge, and the rule under a label tab or a tab bar: the
  /// fill text colour in dark mode; in light mode, where a light fill would vanish on paper,
  /// the text colour that holds it.
  final Color fillEdge;

  /// The line text colour: a secondary action's outline, a text field's caret.
  final Color line;

  /// The line text colour as words: a text button, a link.
  final Color lineText;

  /// The same as [lineText].
  @Deprecated('Use lineText. This was deprecated in cyberdeck_ui 4.1.0.')
  Color get lineInk => lineText;

  /// The mark text colour: a chart's second series.
  final Color mark;

  /// The keyboard's focus as a block: an outlined button or a chip while
  /// pressed. In light mode, the focus marks' text colour too.
  final Color focus;

  /// The keyboard focus's marks: the pips, the outline or the brackets
  /// ([CyberdeckThemeData.focusIndicator]). When not given: the text colour in
  /// dark mode (the line text colour is the one controls' corners carry at rest), [focus]
  /// in light mode.
  final Color focusMark;

  /// The focus marks where they fall on a block of the fill text colour (a chosen
  /// row, a part on one). When not given: [onFill] in dark mode, [focusMark] in
  /// light mode.
  final Color focusOnFill;

  /// Words and marks on a [focus] block. When not given: [background] in dark mode,
  /// [raised] in light mode.
  final Color onFocus;

  /// Information.
  final Color info;

  /// Done, paid, delivered.
  final Color success;

  /// Due, delayed, needs a look.
  final Color warning;

  /// Failed, overdue, a loss.
  final Color danger;

  /// Words on [danger].
  final Color onDanger;

  /// The night text colours of the default palette, acid.
  static final CyberdeckColors night = _palettes['acid']!.build(
    Brightness.dark,
  );

  /// The day text colours of the default palette, acid.
  static final CyberdeckColors day = _palettes['acid']!.build(Brightness.light);

  /// A brand's text colours over the default palette: its [fill] for the primary
  /// action and a selection, its [line] for outlines and the focus, both
  /// drawn as given. The text on the fill take the page's text colour or the
  /// background's, whichever stands further from it. In light mode a light fill's edge
  /// takes the page's text colour, so the block keeps its outline on paper; the
  /// line's words take the line's hue at a fixed tone (70 in dark mode, 40 in
  /// light mode, or the line's own where it is already there). Any text colour can be set
  /// afterwards with [copyWith].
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
        ? CyberdeckColors.night
        : CyberdeckColors.day;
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

  /// This with the given text colours changed.
  CyberdeckColors copyWith({
    Brightness? brightness,
    Color? background,
    @Deprecated('Use background. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? ground,
    Color? surface,
    Color? raised,
    Color? well,
    Color? rule,
    Color? edge,
    Color? text,
    @Deprecated('Use text. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? ink,
    Color? textMuted,
    @Deprecated('Use textMuted. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? inkMuted,
    Color? textFaint,
    @Deprecated('Use textFaint. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? inkFaint,
    Color? disabled,
    Color? scrim,
    Color? fill,
    Color? onFill,
    Color? fillEdge,
    Color? line,
    Color? lineText,
    @Deprecated('Use lineText. This was deprecated in cyberdeck_ui 4.1.0.')
    Color? lineInk,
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
    background: background ?? ground ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    well: well ?? this.well,
    rule: rule ?? this.rule,
    edge: edge ?? this.edge,
    text: text ?? ink ?? this.text,
    textMuted: textMuted ?? inkMuted ?? this.textMuted,
    textFaint: textFaint ?? inkFaint ?? this.textFaint,
    disabled: disabled ?? this.disabled,
    scrim: scrim ?? this.scrim,
    fill: fill ?? this.fill,
    onFill: onFill ?? this.onFill,
    fillEdge: fillEdge ?? this.fillEdge,
    line: line ?? this.line,
    lineText: lineText ?? lineInk ?? this.lineText,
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

  /// Between [a] and [b] by [t], text colour by text colour.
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

// One palette's inks by night and by day, and its status inks where they
// differ from the shared ones.
class _Palette {
  const _Palette({
    required this.night,
    required this.day,
    this.nightStatus = _nightStatus,
    this.dayStatus = _dayStatus,
  });

  // fill, onFill, fillEdge, line, lineInk, mark, and the focus (null: the
  // line by night, the fill's edge over the paper by day).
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

/// How Cyberdeck letters its labels, titles and keys
/// ([CyberdeckTextTheme.lettering]): in capitals or as written, how far the
/// width axis condenses them, and how widely they are tracked.
///
/// ```dart
/// CyberdeckTextTheme.from(CyberdeckColors.night, lettering: const CyberdeckLettering(capitals: false, condensed: 0.5))
/// ```
@immutable
class CyberdeckLettering with Diagnosticable {
  /// Lettering as given; the defaults are Cyberdeck's own.
  const CyberdeckLettering({
    this.capitals = true,
    this.condensed = 1,
    this.tracking = 1,
  });

  /// Cyberdeck's own: condensed, tracked capitals.
  static const CyberdeckLettering standard = CyberdeckLettering();

  /// Whether the parts set their labels in capitals. A screen reader hears
  /// the text as written either way, and a script without capitals keeps
  /// its letters.
  final bool capitals;

  /// How far the width axis condenses the capitals' styles: 1 is
  /// Cyberdeck's (labels at 78, titles at 62 on Saira's axis), 0 the surface's
  /// normal width, past 1 narrower still. A surface without the axis keeps its
  /// width.
  final double condensed;

  /// The capitals' tracking as a share of Cyberdeck's (0.07 to 0.12 of the
  /// size): 0 untracked, 2 twice as wide.
  final double tracking;

  /// This with the given settings changed.
  CyberdeckLettering copyWith({
    bool? capitals,
    double? condensed,
    double? tracking,
  }) => CyberdeckLettering(
    capitals: capitals ?? this.capitals,
    condensed: condensed ?? this.condensed,
    tracking: tracking ?? this.tracking,
  );

  /// Between [a] and [b] by [t]; the capitals switch halfway.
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

/// Cyberdeck's type: Saira, its width axis condensing the capitals of
/// titles, labels and keys, its normal width setting the body; Share Tech
/// Mono for read-outs. Nothing is set under 11 px.
///
/// The capitals are the parts' to set: a part that shows a label in
/// capitals (a button, a tab, a label tab) cases it, and drops the capitals
/// and their tracking right to left, where the scripts have none.
///
/// ```dart
/// Text('Total balance', style: context.cyberdeckTheme.textTheme.caption)
/// ```
@immutable
class CyberdeckTextTheme with Diagnosticable {
  /// Every style given.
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

  /// Cyberdeck's surface: Saira, bundled, its capitals 0.688 of its size (its
  /// OS/2 cap height, 688, over its 1000 units per em), falling back to
  /// Cyberdeck's Arabic surface.
  static const RawTypeface saira = RawTypeface(
    family: cyberdeckFontFamily,
    package: cyberdeckFontPackage,
    fallback: [cyberdeckArabicFontFamily],
    capHeight: 0.688,
  );

  /// Cyberdeck's type in [colors]' text colours, set in [typeface] (Saira when
  /// null).
  ///
  /// An app's typeface takes the width axis as Saira does, so a variable typeface
  /// with one condenses the capitals as far as its axis goes (a surface without
  /// one sets them at its own width); its `capHeight` (its OS/2 cap height
  /// over its units per em) centres labels on their capitals, and
  /// [CyberdeckTheme] puts it in a `RawTypefaceScope`. Its letters fall back
  /// to its `fallback` (names as Flutter registers them), then to
  /// Cyberdeck's Arabic surface.
  ///
  /// [lettering] sets the capitals' styles: in capitals or as written, how
  /// condensed, how tracked.
  ///
  /// ```dart
  /// CyberdeckTextTheme.from(CyberdeckColors.night, typeface: const RawTypeface(family: 'Jost', capHeight: 0.7))
  /// ```
  factory CyberdeckTextTheme.from(
    CyberdeckColors colors, {
    RawTypeface? typeface,
    CyberdeckLettering lettering = CyberdeckLettering.standard,
  }) {
    final type = typeface ?? saira;
    final own = type == saira;
    // An app's face goes by its registered name, so Cyberdeck's Arabic face
    // can follow it from Cyberdeck's own package.
    final fam = own ? cyberdeckFontFamily : type.fontFamily;
    final pkg = own ? cyberdeckFontPackage : null;
    final fallback = own
        ? const [cyberdeckArabicFontFamily]
        : [
            ...type.fallback,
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
      package: pkg,
      fontFamilyFallback: fallback,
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
        fontFamily: own ? cyberdeckMonoFontFamily : fam,
        package: pkg,
        fontFamilyFallback: fallback,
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

  /// How the capitals' styles are lettered: [CyberdeckLettering.capitals]
  /// tells the parts whether to case their labels.
  final CyberdeckLettering lettering;

  /// The surface the styles are set in ([saira] by default): its family, its
  /// fallbacks, and its capitals' height, which `RawCapCenter` centres a
  /// label by.
  final RawTypeface typeface;

  /// A screen's title on a tablet or a desktop: condensed capitals.
  final TextStyle display;

  /// A screen's title in a phone's top bar.
  final TextStyle title;

  /// A dialog's or a sheet's title; a pane's heading.
  final TextStyle headline;

  /// The one figure a screen leads with: a balance, a count.
  final TextStyle figure;

  /// A card's or an object's name, at the body's width.
  final TextStyle heading;

  /// Reading text.
  final TextStyle body;

  /// A row's first line.
  final TextStyle bodyStrong;

  /// A row's second line, a supporting sentence.
  final TextStyle secondary;

  /// A button's label: condensed, tracked capitals.
  final TextStyle label;

  /// A small button's or a chip's label.
  final TextStyle labelSmall;

  /// A tab's label.
  final TextStyle tab;

  /// A field's label, a label tab's words, a table's head.
  final TextStyle caption;

  /// A tag's word.
  final TextStyle tag;

  /// A navigation bar's labels.
  final TextStyle nav;

  /// A read-out: a code, a time, a count in a fixed width.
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

  /// Between [a] and [b] by [t].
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

/// The sizes Cyberdeck's parts stand at.
abstract final class CyberdeckMetrics {
  /// A button's, a field's and a select's surface.
  static const double controlHeight = 44;

  /// A chip's surface; its tap target is the base.
  static const double chipHeight = 32;

  /// A tag's surface.
  static const double tagHeight = 22;

  /// A tab's surface.
  static const double tabHeight = 40;

  /// A list row's least height.
  static const double rowHeight = 56;

  /// A checkbox's square.
  static const double checkbox = 22;

  /// A radio's diamond's box.
  static const double radio = 24;

  /// A switch's track.
  static const Size switchTrack = Size(54, 28);

  /// The gap between a frame and the block inside it: a switch's thumb in
  /// its track, a segment's block in its strip.
  static const double inset = 3;

  /// The fill-text colour bar at a toast's start.
  static const double toastBar = 6;

  /// A switch's thumb: a cut block with three grip ticks.
  static const Size switchThumb = Size(24, 20);

  /// A slider's bar thumb.
  static const Size sliderThumb = Size(10, 26);

  /// A segmented progress bar's height.
  static const double progressHeight = 8;

  /// How far a corner pip stands off the part's box.
  static const double pipGap = 3;

  /// How much longer a pip's legs are than its corner's cut.
  static const double pipReach = 4;

  /// The rule under a label tab or a tab bar, and over a navigation bar.
  static const double ruleWidth = 2;

  /// The widest a column of reading or of a form stands.
  static const double readingWidth = 720;

  /// The width from which a page lays out as a tablet's.
  static const double tabletWidth = 600;

  /// The width from which a page lays out as a desktop's.
  static const double desktopWidth = 1024;

  /// The width from which a page lays out in two columns or list-detail panes.
  static const double wideWidth = 1200;
}

/// Cyberdeck's spacing, on a 4 px grid.
abstract final class CyberdeckSpacing {
  /// The grid.
  static const double grid = 4;

  /// The least gap.
  static const double tight = 4;

  /// Between a label and its control; between parts in a row.
  static const double small = 8;

  /// Inside a compact group.
  static const double medium = 12;

  /// A card's padding; between the rows of a form.
  static const double regular = 16;

  /// Between groups.
  static const double large = 24;

  /// Between sections.
  static const double extraLarge = 32;

  /// Above a page's first section on a desktop.
  static const double huge = 48;

  /// A page's margin at [width]: 16 on a phone, 24 on a tablet, 32 on a
  /// desktop.
  static double pageMargin(double width) =>
      width >= CyberdeckMetrics.desktopWidth
      ? extraLarge
      : width >= CyberdeckMetrics.tabletWidth
      ? large
      : regular;
}

/// Cyberdeck's motion, as ui_core's motion tokens
/// ([CyberdeckThemeData.motion]): short and linear, with no easing and no
/// bounce, as a read-out changes. Every state still moves, so nothing snaps;
/// under Reduce Motion, or a `RawMotionScope` of reduced or off, each is a cut
/// ([of]).
///
/// A token may be any [RawMotion]. Cyberdeck's parts animate by time: a timed
/// token runs its duration on its curve, a spring the time it settles in on
/// an ease out ([RawMotion.durationOf], [RawMotion.curveOf]), and [RawMotion.none] lands at once.
/// A part's own style `motion` wins over its token here.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(motion: CyberdeckMotion.off)
/// ```
@immutable
class CyberdeckMotion with Diagnosticable {
  /// Cyberdeck's tokens, each replaceable.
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

  /// Cyberdeck's own motion.
  static const CyberdeckMotion standard = CyberdeckMotion();

  /// No motion: every part lands where it goes at once.
  static const CyberdeckMotion off = CyberdeckMotion(
    state: RawMotion.none,
    toggle: RawMotion.none,
    strip: RawMotion.none,
    pips: RawMotion.none,
    travel: RawMotion.none,
  );

  /// Hover and press: a state layer, a press's inversion (70 ms).
  final RawMotion state;

  /// A switch's thumb, a check, a radio's stone (90 ms).
  final RawMotion toggle;

  /// The inverted block sliding to a new tab or segment (110 ms).
  final RawMotion strip;

  /// The corner pips closing onto the cut (90 ms).
  final RawMotion pips;

  /// A page cut in, a value travelling along its track, the theme changing
  /// (220 ms).
  final RawMotion travel;

  /// The motion in force at [context]: the theme's, every token [own] when a
  /// part's style gives one (`RawStyle.motion`), or [off] under Reduce
  /// Motion or a `RawMotionScope` of reduced or off.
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

  /// [token] as it runs at [context]: [RawMotion.none] under Reduce Motion or
  /// a `RawMotionScope` of reduced or off.
  static RawMotion resolve(BuildContext context, RawMotion token) =>
      rawReduceMotionOf(context) ? RawMotion.none : token;

  /// A copy with the given tokens replaced.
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

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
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

/// Cyberdeck's own glyph roles, beside ui_core's shared ones ([RawGlyph]):
/// each drawn by [CyberdeckThemeData.glyphs] like the rest.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(glyphs: CyberdeckThemeData.lucide.merge(RawGlyphs({CyberdeckGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class CyberdeckGlyph {
  /// An empty state's mark: Lucide's inbox.
  static const RawGlyph empty = RawGlyph('cyberdeck.empty');

  /// A picture that has not come: Lucide's image.
  static const RawGlyph image = RawGlyph('cyberdeck.image');

  /// A date range field's mark: Lucide's calendar range.
  static const RawGlyph dateRange = RawGlyph('cyberdeck.dateRange');

  /// The fill tone's mark on a tag or a banner: Lucide's bolt.
  static const RawGlyph signal = RawGlyph('cyberdeck.signal');
}

/// [glyph] as the theme's [CyberdeckThemeData.glyphs] draw it, at [size] in
/// [color] when given, else in the `IconTheme` around it.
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

/// Cyberdeck's own shape scheme: every corner cut at 45 degrees (a bevel),
/// sized by step, and a 1 px line.
///
/// | step | cut | parts |
/// |---|---|---|
/// | extra small | 4 | checkbox |
/// | small | 6 | chip, tag, tab, small button; a switch and a segment take 7 |
/// | medium | 10 | button, field, select, menu, toast |
/// | large | 16 | card, panel |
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

/// What [CyberdeckScreen]'s background grid draws ([CyberdeckGrid.kind]).
enum CyberdeckGridKind {
  /// Lines across and down: Cyberdeck's own.
  lines,

  /// A dot at every crossing, no lines.
  dots,

  /// A `+` at every crossing, no lines.
  crosshairs,

  /// A mesh of hexagons a pitch across.
  hex,

  /// No grid: the page rests on [CyberdeckColors.background].
  none,
}

/// [CyberdeckScreen]'s background grid: its [kind], its [pitch], how
/// strongly it is drawn, its crosshairs and open desktop bay, and
/// scanlines over the page.
///
/// [on], [faint] and [off] are the three grids of 0.3.
///
/// ```dart
/// const CyberdeckEffects(grid: CyberdeckGrid(kind: CyberdeckGridKind.dots, pitch: 24))
/// ```
@immutable
class CyberdeckGrid with Diagnosticable {
  /// A grid as given; the defaults are [on].
  const CyberdeckGrid({
    this.kind = CyberdeckGridKind.lines,
    this.pitch,
    this.strength = 1,
    this.nodes = true,
    this.bay = true,
    this.scanlines = false,
  });

  /// The full coordinate grid: lines, a crosshair at every second crossing,
  /// and the open bay past a desktop page's column.
  static const CyberdeckGrid on = CyberdeckGrid();

  /// Lines at half strength, no crosshairs, no bay.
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

  /// What the grid draws.
  final CyberdeckGridKind kind;

  /// The grid's cell; null: 40 on a phone, 48 wider.
  final double? pitch;

  /// How strongly it is drawn: 1 full, 0.5 faint, 0 not at all.
  final double strength;

  /// Whether a crosshair marks every second crossing.
  final bool nodes;

  /// Whether the open bay past a desktop page's column draws its stronger
  /// grid, its rail and its ruler.
  final bool bay;

  /// Whether fine horizontal scanlines lie on the page's background, as on a
  /// display, under its parts.
  final bool scanlines;

  /// This with the given settings changed.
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

  /// Between [a] and [b] by [t]: the strength and pitch blend, the rest
  /// switch halfway.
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

/// The hazard stripes' pattern ([CyberdeckEffects.stripes]): bands [width]
/// wide and [gap] apart, rising at [angle] degrees, in [color] over
/// [under].
///
/// ```dart
/// const CyberdeckStripes(angle: 30, color: Color(0xFFFFB000))
/// ```
@immutable
class CyberdeckStripes with Diagnosticable {
  /// Stripes as given; the defaults are Cyberdeck's own.
  const CyberdeckStripes({
    this.angle = 45,
    this.width = 7,
    this.gap = 7,
    this.color,
    this.under,
  }) : assert(angle > 0 && angle < 180);

  /// Cyberdeck's own: 7 px bands 7 px apart at 45 degrees in the fill text colour.
  static const CyberdeckStripes standard = CyberdeckStripes();

  /// The bands' rise from the horizontal, in degrees.
  final double angle;

  /// A band's width, across it.
  final double width;

  /// The space between two bands, across them.
  final double gap;

  /// The bands' text colour; null: the fill text colour.
  final Color? color;

  /// What lies under the bands; null: nothing in dark mode, in light mode the text colour or
  /// the paper the fill text colour stands out on.
  final Color? under;

  /// This with the given settings changed.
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

  /// Between [a] and [b] by [t].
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

/// How the keyboard's focus shows on a part
/// ([CyberdeckThemeData.focusIndicator]). It shows for the keyboard only,
/// never for a tap.
enum CyberdeckFocus {
  /// The cut corners filled solid, a gap off the part: Cyberdeck's own.
  pips,

  /// A line round the part, a gap off it, following its shape.
  outline,

  /// Corner brackets round the part, a gap off it.
  bracket,

  /// Nothing drawn: an app that shows focus its own way.
  none,
}

/// How a chosen tab, segment, row or destination shows
/// ([CyberdeckThemeData.selection]).
enum CyberdeckSelection {
  /// The part inverts to a block of the fill text colour: Cyberdeck's own.
  invert,

  /// A bar of the fill text colour under the text, which keep their text colour.
  underline,

  /// Corner brackets in the fill text colour round the part.
  bracket,
}

/// Which corners Cyberdeck cuts, theme-wide ([CyberdeckThemeData.cuts]).
///
/// Start and end swap right to left. The pattern shapes every part cut on
/// all four corners; a tab, cut on its top pair over its panel, keeps its
/// own. A part's style can cut any corners of its own.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(cuts: CyberdeckCuts.diagonal)
/// ```
enum CyberdeckCuts {
  /// All four corners: Cyberdeck's own.
  all,

  /// The top pair; the bottom corners square.
  top,

  /// The bottom pair; the top corners square.
  bottom,

  /// The top corner at the reading start and the bottom corner at the
  /// reading end: a pair symmetric about the middle.
  diagonal,

  /// The top corner at the reading end alone, as a folder's tab.
  single,
}

/// How Cyberdeck draws a part's edge ([CyberdeckThemeData.lineStyle],
/// [CyberdeckCutBorder.line]): at the side's width (the theme's stroke,
/// [CyberdeckThemeData.stroke], unless a style gives one), in the part's own
/// text colour, following its cut.
///
/// ```dart
/// CyberdeckThemeData.night().copyWith(lineStyle: CyberdeckLineStyle.dashed)
/// ```
enum CyberdeckLineStyle {
  /// One unbroken line: Cyberdeck's own.
  solid,

  /// Dashes six strokes long, four apart, spaced evenly round the outline
  /// so the pattern closes on itself.
  dashed,

  /// Two lines a stroke apart, the inner one following the cut. A part
  /// under 24 px across (a checkbox, a radio's stone) keeps one line: two
  /// would fill it.
  doubled,

  /// The corners alone: an L along each corner and a little past it, the
  /// sides open between.
  brackets,

  /// The outline, and a bar three strokes wide down the side at the reading
  /// start.
  rail,

  /// The outline with a bloom in its own text colour round it, as a highlighted tube.
  glow,
}

/// Decorative HUD layers on a [CyberdeckThemeData].
///
/// Tuning effects down lets an app dial Cyberdeck's chrome from the full
/// cockpit ([full], the default) to a calmer dashboard ([quiet]) or the bare
/// controls ([plain]). The cuts, the capitals, the selection and the focus
/// are the theme's own options ([CyberdeckThemeData.cuts],
/// [CyberdeckTextTheme.lettering], [CyberdeckThemeData.selection],
/// [CyberdeckThemeData.focusIndicator]).
///
/// ```dart
/// CyberdeckThemeData.night(effects: CyberdeckEffects.quiet)
/// ```
@immutable
class CyberdeckEffects with Diagnosticable {
  /// Every decorative layer given explicitly; defaults match [full].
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

  /// Every HUD layer active: Cyberdeck's default look.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.full)
  /// ```
  static const CyberdeckEffects full = CyberdeckEffects();

  /// A calmer dashboard: faint grid, no viewport brackets or corner clamps, no
  /// bus traces or ruler ticks, while keeping hazard tape, section indices, and
  /// boxed status readouts.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.quiet)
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

  /// The bare controls, with every decorative HUD layer turned off.
  ///
  /// ```dart
  /// CyberdeckThemeData.night(effects: CyberdeckEffects.plain)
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

  /// [CyberdeckScreen]'s background grid.
  final CyberdeckGrid grid;

  /// Armored corner L-brackets on the viewport frame, corner-lock clamps on
  /// cards, data frames, dialogs, fields, and outlined buttons, button plinth
  /// rails, and top-bar accent crowns.
  final bool frameBrackets;

  /// Connecting bus traces and junction nodes: [CyberdeckScreen]'s start-edge
  /// vertical bus spine, block tap lines, the selected sidebar plate's bridge
  /// trace into the page frame, and dialog rule end nodes.
  final bool connectors;

  /// Diagonal 45° hazard stripe bands on hero cards and dialogs.
  final bool hazardStripes;

  /// Graduated calibration ticks along app-bar, section, tab, sidebar, slider,
  /// progress-bar, and open-bay rails, plus section telemetry tail blocks.
  final bool rulerTicks;

  /// Inverted tabular index boxes (`01`, `02`, …) on [CyberdeckSectionHeader].
  final bool sectionIndices;

  /// Chamfered box casings, fills, and vertical accent bars around
  /// [CyberdeckStatusStrip] readouts; when false, readouts render inline.
  final bool readoutCasing;

  /// The hazard stripes' pattern, where [hazardStripes] draws them.
  final CyberdeckStripes stripes;

  /// This with the given layers changed.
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

  /// Between [a] and [b] by [t]: the grid and the stripes blend, the layers
  /// switch halfway.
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

/// Cyberdeck's theme: its text colours, type, density, shape scheme, [effects], its
/// options and the component themes of every part.
///
/// Nothing here is held to a range: a scheme, a corner, a stroke or a size
/// given is drawn as given. The look lives in the defaults:
///
/// | value | default | what it does |
/// |---|---|---|
/// | [cutStyle] | bevel | the corners' cut: a 45° chamfer; notch, step, concave or round as an app chooses |
/// | extra small | 4 | a checkbox's cut |
/// | small | 6 | a chip's, a tag's, a tab's |
/// | medium | 10 | a button's, a field's, a menu's |
/// | large | 16 | a card's |
/// | extra large | 18 | a dialog's and a sheet's |
/// | stroke | 1 | the line; an acting outline's is half as much again, a rule's twice |
/// | [cuts] | all | which corners every part cuts |
/// | [lineStyle] | solid | how an edge is drawn |
/// | [focusIndicator] | pips | how the keyboard's focus shows |
/// | [selection] | invert | how a chosen tab, segment or row shows |
///
/// A part's own corners come from its style's `corners` ([CyberdeckStyle]),
/// a step per corner, and its `shape` is any [OutlinedBorder].
///
/// The cuts' size is [shapeScheme]'s: `shapeScheme:
/// RawShapeScheme(corners: cyberdeckShapeScheme.corners.scaled(1.25))` cuts
/// a quarter deeper everywhere.
///
/// ```dart
/// CyberdeckThemeData.of(Brightness.dark)
/// ```
@immutable
class CyberdeckThemeData with Diagnosticable {
  /// Every setting given. [cutStyle], when given, sets [shapeScheme]'s
  /// corner style.
  CyberdeckThemeData({
    required this.colors,
    CyberdeckTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    RawCornerStyle? cutStyle,
    this.effects = CyberdeckEffects.full,
    this.cuts = CyberdeckCuts.all,
    this.lineStyle = CyberdeckLineStyle.solid,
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
  }) : textTheme = textTheme ?? CyberdeckTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = cutStyle == null
           ? shapeScheme
           : shapeScheme.copyWith(
               corners: shapeScheme.corners.copyWith(style: cutStyle),
             );

  const CyberdeckThemeData._raw({
    required this.colors,
    required this.textTheme,
    required this.density,
    required this.shapeScheme,
    required this.effects,
    required this.cuts,
    required this.lineStyle,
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
  });

  /// The default palette, acid, in dark mode: Cyberdeck's first theme.
  factory CyberdeckThemeData.night({
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.night,
    density: density,
    effects: effects,
  );

  /// The default palette, acid, in light mode.
  factory CyberdeckThemeData.day({
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => CyberdeckThemeData(
    colors: CyberdeckColors.day,
    density: density,
    effects: effects,
  );

  /// [brightness]'s theme: [CyberdeckThemeData.night] or
  /// [CyberdeckThemeData.day].
  factory CyberdeckThemeData.of(
    Brightness brightness, {
    RawDensity? density,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) => brightness == Brightness.dark
      ? CyberdeckThemeData.night(density: density, effects: effects)
      : CyberdeckThemeData.day(density: density, effects: effects);

  /// Cyberdeck's own palette, acid, as ui_core's [RawNamedPalette], for an
  /// app's palette picker beside its own: its swatches are the fill, line
  /// and mark text colours, in light and dark mode. [CyberdeckThemeData.fromPalette]
  /// gives its theme, as [CyberdeckThemeData.of] does.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'acid',
    label: 'Acid',
    swatches: [Color(0xFFF3E600), Color(0xFF0A6E85), Color(0xFFB8127F)],
    darkSwatches: [Color(0xFFF3E600), Color(0xFF2FE3FF), Color(0xFFFF3FC2)],
  );

  /// [palette]'s theme for [brightness]. [defaultPalette] is Cyberdeck's
  /// own; an app's own palette gives its first swatch the fill's job (the
  /// primary action, a selection), its second the line's (outlines, the
  /// focus) and its third the mark's (a chart's second series), each in light
  /// and dark mode, its edges and words derived as [CyberdeckColors.from]
  /// derives a brand's.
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
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
  }) {
    final dark = brightness == Brightness.dark;
    if (palette == defaultPalette) {
      return CyberdeckThemeData(
        colors: dark ? CyberdeckColors.night : CyberdeckColors.day,
        density: density,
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
      shapeScheme: shapeScheme,
      effects: effects,
    );
  }

  /// A brand's Cyberdeck: its [fill] and [line] text colours ([CyberdeckColors.from]),
  /// set in [typeface] when given ([CyberdeckTextTheme.from] says how it is
  /// read), its corners cut in
  /// [cutStyle] on [cuts] and its edges drawn in [lineStyle].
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
    RawShapeScheme shapeScheme = cyberdeckShapeScheme,
    CyberdeckEffects effects = CyberdeckEffects.full,
    RawCornerStyle? cutStyle,
    CyberdeckCuts cuts = CyberdeckCuts.all,
    CyberdeckLineStyle lineStyle = CyberdeckLineStyle.solid,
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
      shapeScheme: shapeScheme,
      cutStyle: cutStyle,
      effects: effects,
      cuts: cuts,
      lineStyle: lineStyle,
      focusIndicator: focusIndicator,
      selection: selection,
    );
  }

  /// The text colours.
  final CyberdeckColors colors;

  /// The type.
  final CyberdeckTextTheme textTheme;

  /// How tight the controls stand.
  final RawDensity density;

  /// The corners' cuts and the line's weight.
  final RawShapeScheme shapeScheme;

  /// Which decorative HUD layers are painted; defaults to [CyberdeckEffects.full].
  final CyberdeckEffects effects;

  /// Which corners every part cuts; defaults to [CyberdeckCuts.all].
  final CyberdeckCuts cuts;

  /// How a part's edge is drawn; defaults to [CyberdeckLineStyle.solid].
  final CyberdeckLineStyle lineStyle;

  /// How the keyboard's focus shows; defaults to [CyberdeckFocus.pips].
  final CyberdeckFocus focusIndicator;

  /// How a chosen tab, segment, row or destination shows; defaults to
  /// [CyberdeckSelection.invert].
  final CyberdeckSelection selection;

  /// The least a part takes a tap over: 40 by 40 for a finger, 24 by 24 for
  /// a pointer. [CyberdeckTheme] puts them in a `RawTapTargetScope`; a
  /// part's style can still shrink its own.
  final RawTapTargets tapTargets;

  /// The glyphs the parts draw by role (a close, the chevrons, a check, a
  /// search, a calendar, a field's reveal, the tones' marks): Lucide's by
  /// default ([lucide]). `glyphs.merge` swaps a few; any widget can draw a
  /// role.
  final RawGlyphs glyphs;

  /// The motion tokens: a state, a toggle, a strip, the pips and a travel
  /// ([CyberdeckMotion.standard]; [CyberdeckMotion.off] for none).
  final CyberdeckMotion motion;

  /// An app's own tokens on Cyberdeck's theme, found by type ([extension]),
  /// lerped with the theme.
  final RawThemeExtensions extensions;

  /// The app's extension of type [T] on this theme, or null: for an app's
  /// `class Brand extends RawThemeExtension<Brand>` given in [extensions],
  /// `CyberdeckTheme.of(context).extension<Brand>()` finds it.
  T? extension<T>() => extensions.get<T>();

  /// Cyberdeck's glyphs: Lucide's, by role.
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

  /// `CyberdeckButton`: the outlined, secondary action.
  final CyberdeckStyle? buttonStyle;

  /// `CyberdeckButton.primary`, and a dialog's destructive confirm.
  final CyberdeckStyle? primaryButtonStyle;

  /// `CyberdeckButton.text`.
  final CyberdeckStyle? textButtonStyle;

  /// `CyberdeckIconButton`.
  final CyberdeckStyle? iconButtonStyle;

  /// `CyberdeckButtonGroup`'s frame.
  final CyberdeckStyle? buttonGroupStyle;

  /// `CyberdeckToggleGroup`.
  final CyberdeckStyle? toggleGroupStyle;

  /// `CyberdeckSplitButton`.
  final CyberdeckStyle? splitButtonStyle;

  /// `CyberdeckLink`.
  final CyberdeckStyle? linkStyle;

  /// `CyberdeckKbd`.
  final CyberdeckStyle? kbdStyle;

  /// `CyberdeckTextField`, and the search, password and form fields.
  final CyberdeckStyle? textFieldStyle;

  /// `CyberdeckSelect`'s and `CyberdeckCombobox`'s field.
  final CyberdeckStyle? selectStyle;

  /// An open list's panel and its rows: a select's, a menu's, a context menu's.
  final CyberdeckStyle? menuStyle;

  /// `CyberdeckInputGroup`.
  final CyberdeckStyle? inputGroupStyle;

  /// `CyberdeckOtpField`'s cells.
  final CyberdeckStyle? otpFieldStyle;

  /// `CyberdeckNumberField`.
  final CyberdeckStyle? numberFieldStyle;

  /// `CyberdeckTagInput`.
  final CyberdeckStyle? tagInputStyle;

  /// `CyberdeckFileUpload`'s drop zone.
  final CyberdeckStyle? fileUploadStyle;

  /// `CyberdeckCheckbox`.
  final CyberdeckStyle? checkboxStyle;

  /// `CyberdeckRadio` and `CyberdeckGroupRadio`.
  final CyberdeckStyle? radioStyle;

  /// `CyberdeckSwitch`.
  final CyberdeckStyle? switchStyle;

  /// `CyberdeckChip`.
  final CyberdeckStyle? chipStyle;

  /// `CyberdeckSegmentedButton`.
  final CyberdeckStyle? segmentedButtonStyle;

  /// `CyberdeckSlider` and `CyberdeckRangeSlider`.
  final CyberdeckStyle? sliderStyle;

  /// `CyberdeckProgressBar`.
  final CyberdeckStyle? progressStyle;

  /// `CyberdeckRating`.
  final CyberdeckStyle? ratingStyle;

  /// `CyberdeckMeter`.
  final CyberdeckStyle? meterStyle;

  /// `CyberdeckCalendar` and the date pickers.
  final CyberdeckStyle? calendarStyle;

  /// `CyberdeckTimePicker`.
  final CyberdeckStyle? timePickerStyle;

  /// `CyberdeckWheelPicker`.
  final CyberdeckStyle? wheelPickerStyle;

  /// `CyberdeckColorPicker`.
  final CyberdeckStyle? colorPickerStyle;

  /// `CyberdeckListTile`, and the switch and checkbox rows.
  final CyberdeckStyle? listTileStyle;

  /// `CyberdeckListHeader`.
  final CyberdeckStyle? listHeaderStyle;

  /// `CyberdeckCard`.
  final CyberdeckStyle? cardStyle;

  /// `CyberdeckDataFrame`.
  final CyberdeckStyle? dataFrameStyle;

  /// `CyberdeckSectionHeader`: the label tab.
  final CyberdeckStyle? sectionHeaderStyle;

  /// `CyberdeckTag`.
  final CyberdeckStyle? tagStyle;

  /// `CyberdeckBadge`.
  final CyberdeckStyle? badgeStyle;

  /// `CyberdeckAvatar` and `CyberdeckAvatarGroup`.
  final CyberdeckStyle? avatarStyle;

  /// `CyberdeckDivider`.
  final CyberdeckStyle? dividerStyle;

  /// `CyberdeckHazard`: its `fill` is the stripes' text colour.
  final CyberdeckStyle? hazardStyle;

  /// `CyberdeckDisclosure`.
  final CyberdeckStyle? disclosureStyle;

  /// `CyberdeckTable`.
  final CyberdeckStyle? tableStyle;

  /// `CyberdeckDataTable`.
  final CyberdeckStyle? dataTableStyle;

  /// `CyberdeckDescriptionList`.
  final CyberdeckStyle? descriptionListStyle;

  /// `CyberdeckTreeView`'s rows.
  final CyberdeckStyle? treeStyle;

  /// `CyberdeckTimeline`.
  final CyberdeckStyle? timelineStyle;

  /// `CyberdeckReorderableList`'s rows.
  final CyberdeckStyle? reorderableListStyle;

  /// `CyberdeckSwipeActions`' actions.
  final CyberdeckStyle? swipeActionsStyle;

  /// `CyberdeckCarousel`.
  final CyberdeckStyle? carouselStyle;

  /// `CyberdeckMedia`.
  final CyberdeckStyle? mediaStyle;

  /// `CyberdeckScrollArea`'s bar.
  final CyberdeckStyle? scrollAreaStyle;

  /// `CyberdeckSplitView`'s divider.
  final CyberdeckStyle? splitViewStyle;

  /// `CyberdeckRefreshIndicator`.
  final CyberdeckStyle? refreshIndicatorStyle;

  /// `CyberdeckTabBar`.
  final CyberdeckStyle? tabBarStyle;

  /// `CyberdeckAppBar`.
  final CyberdeckStyle? appBarStyle;

  /// `CyberdeckScaffold`'s bar, rail and side column.
  final CyberdeckStyle? navigationStyle;

  /// `CyberdeckScaffold`: the frame round its body.
  final CyberdeckStyle? scaffoldStyle;

  /// `CyberdeckScreen`: its background, margin and footer.
  final CyberdeckStyle? screenStyle;

  /// `CyberdeckStatusStrip`.
  final CyberdeckStyle? statusStripStyle;

  /// `CyberdeckBreadcrumb`.
  final CyberdeckStyle? breadcrumbStyle;

  /// `CyberdeckPagination`.
  final CyberdeckStyle? paginationStyle;

  /// `CyberdeckStepProgress`.
  final CyberdeckStyle? stepProgressStyle;

  /// `CyberdeckPageDots`.
  final CyberdeckStyle? pageDotsStyle;

  /// `CyberdeckMenuBar`.
  final CyberdeckStyle? menuBarStyle;

  /// `CyberdeckCommandPalette`.
  final CyberdeckStyle? commandPaletteStyle;

  /// `CyberdeckDialog`.
  final CyberdeckStyle? dialogStyle;

  /// A sheet from `showCyberdeckBottomSheet`, and `CyberdeckSideSheet`.
  final CyberdeckStyle? sheetStyle;

  /// `CyberdeckActionSheet`.
  final CyberdeckStyle? actionSheetStyle;

  /// `CyberdeckPopover` and `CyberdeckHoverCard`.
  final CyberdeckStyle? popoverStyle;

  /// `CyberdeckTooltip`.
  final CyberdeckStyle? tooltipStyle;

  /// A toast from `showCyberdeckToast`.
  final CyberdeckStyle? toastStyle;

  /// `CyberdeckBanner`.
  final CyberdeckStyle? bannerStyle;

  /// `CyberdeckEmptyState`.
  final CyberdeckStyle? emptyStateStyle;

  /// `CyberdeckStatusView`.
  final CyberdeckStyle? statusViewStyle;

  /// `CyberdeckSpinner`.
  final CyberdeckStyle? spinnerStyle;

  /// `CyberdeckSkeleton`.
  final CyberdeckStyle? skeletonStyle;

  /// The charts: line, bar, area, donut and sparkline.
  final CyberdeckStyle? chartStyle;

  /// How every corner is cut: [shapeScheme]'s corner style.
  RawCornerStyle get cutStyle => shapeScheme.corners.style;

  /// The line's weight: an outline's width (an acting outline's is half as
  /// much again, a rule's twice).
  double get stroke => shapeScheme.stroke ?? 1;

  /// A control's surface height at this theme's density.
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
  ];

  /// This with the given settings changed. New [colors] without a
  /// [textTheme] set the type again in them; a [cutStyle] sets
  /// [shapeScheme]'s corner style.
  CyberdeckThemeData copyWith({
    CyberdeckColors? colors,
    CyberdeckTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    RawCornerStyle? cutStyle,
    CyberdeckEffects? effects,
    CyberdeckCuts? cuts,
    CyberdeckLineStyle? lineStyle,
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
  }) => CyberdeckThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? (colors == null ? this.textTheme : null),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    cutStyle: cutStyle,
    effects: effects ?? this.effects,
    cuts: cuts ?? this.cuts,
    lineStyle: lineStyle ?? this.lineStyle,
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
  );

  /// Between [a] and [b] by [t], as `ThemeData.lerp`: text colours, type, density,
  /// scheme, effects and part styles blend; the options switch halfway.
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
      density: RawDensity.lerp(a.density, b.density, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      effects: CyberdeckEffects.lerp(a.effects, b.effects, t),
      cuts: t < 0.5 ? a.cuts : b.cuts,
      lineStyle: t < 0.5 ? a.lineStyle : b.lineStyle,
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
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CyberdeckThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.effects == effects &&
      other.cuts == cuts &&
      other.lineStyle == lineStyle &&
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
    density,
    shapeScheme,
    effects,
    cuts,
    lineStyle,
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

/// Cyberdeck for [child]: the one widget an app installs, in its
/// `builder:` (`MaterialApp(builder: (context, child) => CyberdeckTheme(data: ..., child: child!))`).
///
/// It sets the text, the glyphs and the text selection in the look's text colours,
/// declares the look's 4 px grid ([RawSpacingScope]) and its minimum tap targets
/// ([CyberdeckThemeData.tapTargets]), and lays a Material theme under the look (its text colour off,
/// its page change Cyberdeck's) so the Material parts it draws with never
/// show.
///
/// ```dart
/// CyberdeckTheme(data: CyberdeckThemeData.night(), child: const ShelfHome())
/// ```
class CyberdeckTheme extends StatelessWidget {
  /// Cyberdeck in [data] for [child].
  const CyberdeckTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CyberdeckThemeData data;

  /// What wears it.
  final Widget child;

  static final CyberdeckThemeData _fallback = CyberdeckThemeData.night();

  /// The theme above [context], or the look in dark mode when there is none, as
  /// `Theme.of` falls back to its default.
  static CyberdeckThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static CyberdeckThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedCyberdeckTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(data);
    // Over the app's navigator, the routes change pages by this theme:
    // Cyberdeck's, unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    Widget under = _InheritedCyberdeckTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: data.tapTargets,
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

  static final Expando<ThemeData> _bridges = Expando('CyberdeckTheme bridges');

  static ThemeData _materialUnder(CyberdeckThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: cyberdeckPageTransitionsOf(data.motion.travel),
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.raised,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.fill,
        brightness: colors.brightness,
        primary: colors.fill,
        onPrimary: colors.onFill,
        secondary: colors.line,
        surface: colors.surface,
        onSurface: colors.text,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.line,
        selectionColor: colors.line.withValues(alpha: 0.32),
        selectionHandleColor: colors.line,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CyberdeckThemeData>('data', data));
  }
}

class _InheritedCyberdeckTheme extends InheritedTheme {
  const _InheritedCyberdeckTheme({required this.theme, required super.child});

  final CyberdeckTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      CyberdeckTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedCyberdeckTheme old) =>
      theme.data != old.theme.data;
}

/// [CyberdeckTheme] that moves to a new [data] (night to day, one palette
/// to another) in a short linear blend; at once under Reduce Motion.
///
/// ```dart
/// AnimatedCyberdeckTheme(data: night ? CyberdeckThemeData.night() : CyberdeckThemeData.day(), child: page)
/// ```
class AnimatedCyberdeckTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedCyberdeckTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final CyberdeckThemeData data;

  /// What wears it.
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

/// Reads Cyberdeck's theme from a [BuildContext].
extension CyberdeckThemeContext on BuildContext {
  /// [CyberdeckTheme.of] this context.
  CyberdeckThemeData get cyberdeckTheme => CyberdeckTheme.of(this);
}

// The words of the Material and Cupertino libraries Cyberdeck is built on,
// which CyberdeckTheme gives its parts when the app gives none: English.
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
