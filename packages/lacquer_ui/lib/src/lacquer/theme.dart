/// Lacquer's theme: Laque noire in dark mode and in light mode and lacquers of an app's
/// own built from three colours, its type,
/// its shapes on ui_core's scheme, its springs and the [LacquerTheme] every
/// app installs once in its `builder:`.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'merge.dart';
import 'ornaments.dart';

/// How a [LacquerDecoBorder] cuts each corner: Lacquer's corners are cut,
/// never rounded (a style's `shape` gives any other outline).
enum LacquerStep {
  /// Stepped twice, the Deco setback (Lacquer's own).
  setback,

  /// One square step.
  notch,

  /// One straight cut across the corner, a chamfer.
  clip,
}

/// How one part of Lacquer looks, as Material's `ButtonStyle` is: every slot
/// a `WidgetStateProperty`, read from a part's `style:` first, then from
/// its component theme on [LacquerThemeData], then from the look's own.
///
/// ```dart
/// const LacquerStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)))
/// ```
typedef LacquerStyle = RawStyle;

/// What a part says about its subject: a [LacquerTag]'s tone, a
/// [LacquerBanner]'s.
enum LacquerTone {
  /// Plain, in the page's quieter text colour.
  neutral,

  /// News, in progress.
  info,

  /// Done.
  success,

  /// Take care.
  warning,

  /// Wrong, late.
  danger,
}

/// How tight the parts sit: ui_core's density.
typedef LacquerDensity = RawDensity;

/// One lacquer's colours in dark mode or in light mode: the lacquer itself (the
/// background, the surfaces, the sunk field), the brass inlaid in it as line,
/// the lacquer fill that marks a choice, and the text colours that sit on plain
/// lacquer. Eggshell, shagreen and ebony are the same materials in every
/// lacquer ([eggshell], [shagreen], [ebony]).
///
/// Brass is the line; red lacquer, eggshell and shagreen are fills, never
/// lines. Text always sits on plain lacquer or on a flat fill; no ornament
/// or pattern stands behind them.
@immutable
class LacquerColors with Diagnosticable {
  /// Every colour given.
  const LacquerColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.textMuted,
    required this.textDisabled,
    required this.disabled,
    required this.accent,
    required this.metal,
    required this.lacquer,
    required this.onLacquer,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    Color? eggshell,
    Color? ebony,
    Color? onMetal,
    Color? lineOnLacquer,
    Color? textOutsideMonth,
  }) : _eggshellOverride = eggshell,
       _ebonyOverride = ebony,
       _onMetalOverride = onMetal,
       _lineOnLacquerOverride = lineOnLacquer,
       _textOutsideMonthOverride = textOutsideMonth;

  /// Laque noire, black lacquer, in dark mode: the look's default.
  static const LacquerColors dark = LacquerColors(
    brightness: Brightness.dark,
    background: Color(0xFF0C0B0A),
    surface: Color(0xFF15120F),
    raised: Color(0xFF1F1A15),
    sunk: Color(0xFF080707),
    line: Color(0xFF2C251D),
    lineStrong: Color(0xFF8C6A2E),
    text: Color(0xFFEFE7D7),
    textMuted: Color(0xFFB9AB94),
    textDisabled: Color(0xFF5F574D),
    disabled: Color(0xFF241F1A),
    accent: Color(0xFFE0C084),
    metal: Color(0xFFC9A35B),
    lacquer: Color(0xFFB23A24),
    onLacquer: Color(0xFFF6ECDB),
    info: Color(0xFF9DBDF0),
    success: Color(0xFF9CC2A8),
    warning: Color(0xFFE8B866),
    danger: Color(0xFFF2848A),
    onDanger: Color(0xFF1C0607),
    textOutsideMonth: Color(0xFF6D655A),
  );

  /// Laque noire in light mode: sycamore and ivory veneer, ebony and brass
  /// stringing, the main action in red lacquer.
  static const LacquerColors light = LacquerColors(
    brightness: Brightness.light,
    background: Color(0xFFEFE5D1),
    surface: Color(0xFFF8F2E5),
    raised: Color(0xFFFCF8EF),
    sunk: Color(0xFFFBF7EE),
    line: Color(0xFFD9CBB0),
    lineStrong: Color(0xFF866529),
    text: Color(0xFF1C1510),
    textMuted: Color(0xFF5A4B3B),
    textDisabled: Color(0xFF9A8F80),
    disabled: Color(0xFFE2D9C6),
    accent: Color(0xFF6A4F1E),
    metal: Color(0xFF866529),
    lacquer: Color(0xFF982C1C),
    onLacquer: Color(0xFFFFF4E6),
    info: Color(0xFF2D5C9E),
    success: Color(0xFF3B6A4E),
    warning: Color(0xFF9A4D0E),
    danger: Color(0xFF982C1C),
    onDanger: Color(0xFFFFFFFF),
    textOutsideMonth: Color(0xFF8D8274),
  );

  /// A lacquer of the app's own, built on Laque noire's by [brightness]:
  /// [background] the page's lacquer, [metal] the brass and [lacquer] the main
  /// action's fill, each used as given. A colour left out stays Laque
  /// noire's.
  ///
  /// The background's hue and tone carry the card's, the dialog's and the well's
  /// lacquer and the hairlines, each its own step from the page as in Laque
  /// noire (on a white or black page the lacquers lighter or darker than it
  /// stay at white or black, the hairlines still showing). The text, the
  /// brass text and the status text colours keep their hues and stand as far in
  /// tone from the page as Laque noire's stand from its own. The text on the
  /// lacquer ([onLacquer]) and on the brass ([onMetal]) are Laque noire's
  /// light or dark text colour, whichever stands further from the fill.
  ///
  /// ```dart
  /// LacquerColors.from(brightness: Brightness.dark, background: const Color(0xFF14213D), metal: const Color(0xFFB0A080))
  /// ```
  factory LacquerColors.from({
    required Brightness brightness,
    Color? background,
    Color? metal,
    Color? lacquer,
  }) {
    var c = brightness == Brightness.dark ? dark : light;
    if (background != null) c = _onGround(c, background);
    if (lacquer != null) {
      c = c.copyWith(
        lacquer: lacquer,
        onLacquer: RawPalette.mostReadable(
          [c.onLacquer, LacquerColors.light.text],
          on: [lacquer],
        ),
      );
    }
    if (metal != null) {
      c = c.copyWith(
        metal: metal,
        accent: metal,
        onMetal: RawPalette.mostReadable(
          [
            c.onMetal,
            brightness == Brightness.dark
                ? LacquerColors.light.onMetal
                : LacquerColors.dark.onMetal,
          ],
          on: [metal],
        ),
      );
    }
    return c;
  }

  // [own] moved onto [ground]: each lacquer and hairline its own step of tone
  // from the page in the ground's hue and chroma; each ink in its own hue,
  // as far in tone from the page as it stands from [own]'s.
  static LacquerColors _onGround(LacquerColors own, Color ground) {
    final page = ground.withValues(alpha: 1);
    final tones = RawNeutralTones.of(page, darkChroma: double.infinity);
    final from = RawNeutralTones.of(own.background).ownTone;
    Color step(Color c) =>
        tones.tone(tones.ownTone + RawNeutralTones.of(c).ownTone - from);
    final shift = tones.ownTone - from;
    Color ink(Color c) {
      final hct = RawHct.fromColor(c);
      return hct.withTone((hct.tone + shift).clamp(0.0, 100.0)).toColor();
    }

    final danger = ink(own.danger);
    return own.copyWith(
      background: page,
      surface: step(own.surface),
      raised: step(own.raised),
      sunk: step(own.sunk),
      line: step(own.line),
      lineStrong: ink(own.lineStrong),
      disabled: step(own.disabled),
      text: ink(own.text),
      textMuted: ink(own.textMuted),
      textDisabled: step(own.textDisabled),
      textOutsideMonth: step(own.textOutsideMonth),
      accent: ink(own.accent),
      info: ink(own.info),
      success: ink(own.success),
      warning: ink(own.warning),
      danger: danger,
      onDanger: RawPalette.mostReadable([own.onDanger, own.text], on: [danger]),
    );
  }

  /// Dark or light.
  final Brightness brightness;

  /// The page: the lacquer itself.
  final Color background;

  /// A card's, a list's and a bar's lacquer.
  final Color surface;

  /// A dialog's, a sheet's, a menu's and a toast's lacquer, a step up.
  final Color raised;

  /// The sunk well of a field, a checkbox and a switch's track.
  final Color sunk;

  /// A hairline between rows.
  final Color line;

  /// An empty control's border, clear on its lacquer.
  final Color lineStrong;

  /// The colour of text.
  final Color text;

  /// The colour of secondary text: a row's detail, a field's hint.
  final Color textMuted;

  /// The text colour of a part that is off.
  final Color textDisabled;

  /// The surface of a part that is off.
  final Color disabled;

  /// Brass as text and marks on [background] (a text button, a current tab).
  final Color accent;

  /// The brass inlaid in the lacquer: lines, stringing, knobs and rules,
  /// and in dark mode the main action's fill. A warm brass in every lacquer.
  final Color metal;

  /// The lacquer that marks a choice: the selected tab's plaque, the
  /// chosen radio's cabochon, and in light mode the main action's fill. A red in
  /// every lacquer, cut to its background (vermilion, crimson, cinnabar, a
  /// rose red, brick, Chinese red), its text light or dark as the red
  /// needs. A fill, never a line, set apart from [surface].
  final Color lacquer;

  /// Text on [lacquer].
  final Color onLacquer;

  /// News.
  final Color info;

  /// Done.
  final Color success;

  /// Take care.
  final Color warning;

  /// A loss and an error's text.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// Text on a brass fill (the primary button, a chosen chip): a deep
  /// brown in dark mode and an ivory in light mode unless one is given.
  Color get onMetal =>
      _onMetalOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFF1A120A)
          : const Color(0xFFFFF7E8));
  final Color? _onMetalOverride;

  /// The line on [lacquer] (a chosen tab's arch, a chosen segment's pins):
  /// the one given, else the light brass in dark mode and the text's colour on
  /// lacquer in light mode.
  Color get lineOnLacquer =>
      _lineOnLacquerOverride ??
      (brightness == Brightness.dark ? metalLight : onLacquer);
  final Color? _lineOnLacquerOverride;

  /// A neighbouring month's day in a calendar: a quiet text colour of its
  /// own, [textDisabled] unless one is given.
  Color get textOutsideMonth => _textOutsideMonthOverride ?? textDisabled;
  final Color? _textOutsideMonthOverride;

  /// The brass fill's lit top.
  Color get metalLight => Color.lerp(
    const Color(0xFFFFFFFF),
    metal,
    brightness == Brightness.dark ? 0.55 : 0.78,
  )!;

  /// The brass fill's shaded foot.
  Color get metalDark => Color.lerp(
    const Color(0xFF000000),
    metal,
    brightness == Brightness.dark ? 0.8 : 0.82,
  )!;

  /// The slim brass line inlaid 3 px inside a lacquer part.
  Color get inlay => metal.withValues(alpha: 0.5);

  /// The slim line inlaid 3 px inside a brass part: deep lacquer in dark mode;
  /// in light mode, where the brass is deep, the light text's colour, so it reads
  /// across the fill as the text does.
  Color get inlayOnMetal => brightness == Brightness.dark
      ? const Color(0xFF120C08).withValues(alpha: 0.55)
      : onMetal.withValues(alpha: 0.85);

  /// The polish a focused field lays in its well: a quiet state layer, faint
  /// by design (the field's inlaid trim carries the contrast).
  Color get focusOverlay => brightness == Brightness.dark
      ? metal
      : Color.lerp(metal, const Color(0xFFF0B93C), 0.55)!;

  /// The fill a chosen row stands on: a step up from the lacquer in dark mode,
  /// a step down from it in light mode, so an eggshell monogram on it always reads
  /// against it.
  Color get chosen => brightness == Brightness.dark
      ? raised
      : Color.lerp(background, text, 0.08)!;

  /// Eggshell ivory: the mosaic band at a card's foot and a chosen row's
  /// monogram tile. A flat fill under a glyph at most; its mosaic is never
  /// behind text.
  Color get eggshell =>
      _eggshellOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFFECE3CF)
          : const Color(0xFFF6F0E2));

  // The palette's own eggshell and ebony; null, Laque noire's.
  final Color? _eggshellOverride;
  final Color? _ebonyOverride;

  /// The eggshell mosaic's darker pieces and the dark joints between them.
  (Color, Color, Color) get eggshellMosaic => _eggshellOverride != null
      ? (
          Color.lerp(eggshell, ebony, 0.04)!,
          Color.lerp(eggshell, ebony, 0.08)!,
          ebony,
        )
      : brightness == Brightness.dark
      ? (
          const Color(0xFFE3D8C0),
          const Color(0xFFD9CCB0),
          const Color(0xFF0A0908),
        )
      : (
          const Color(0xFFEDE3CE),
          const Color(0xFFE3D6BA),
          const Color(0xFF1C1510),
        );

  /// Shagreen (galuchat): a switch that is on, its dots a shade lighter.
  Color get shagreen => brightness == Brightness.dark
      ? const Color(0xFF7FA08A)
      : const Color(0xFF4B6C58);

  /// Macassar ebony: a switch that is off, the band under the app bar.
  Color get ebony =>
      _ebonyOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFF1B130D)
          : const Color(0xFF1C1510));

  /// The ebony's grain, a shade lighter than [ebony].
  Color get ebonyGrain => _ebonyOverride != null
      ? Color.lerp(_ebonyOverride, metal, 0.16)!
      : brightness == Brightness.dark
      ? const Color(0xFF3A2718)
      : const Color(0xFF3D2A1B);

  /// The vermilion seal set at a field's end on an error.
  Color get seal => brightness == Brightness.dark
      ? const Color(0xFFB8402C)
      : const Color(0xFFA8321F);

  /// The chosen radio's cabochon, cut from [lacquer]: its light and dark.
  (Color, Color) get stone => (
    Color.lerp(lacquer, const Color(0xFFFFFFFF), 0.38)!,
    Color.lerp(lacquer, const Color(0xFF000000), 0.42)!,
  );

  /// A destructive button's fill and text: oxblood, in light mode deeper than
  /// the lacquer a main action wears, so Remove never reads as Save.
  (Color, Color) get dangerFill => brightness == Brightness.dark
      ? (const Color(0xFF8F2A1C), const Color(0xFFFFF4EE))
      : (Color.lerp(danger, const Color(0xFF000000), 0.38)!, onDanger);

  /// The veil under a dialog or a sheet.
  Color get scrim => brightness == Brightness.dark
      ? const Color(0xA8000000)
      : text.withValues(alpha: 0.42);

  /// The glint across a large surface's top.
  Color get sheen => brightness == Brightness.dark
      ? const Color(0x0BFFF5E6)
      : const Color(0x8CFFFFFF);

  /// A copy with the given colours.
  LacquerColors copyWith({
    Color? background,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? line,
    Color? lineStrong,
    Color? text,
    Color? textMuted,
    Color? textDisabled,
    Color? disabled,
    Color? accent,
    Color? metal,
    Color? lacquer,
    Color? onLacquer,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? eggshell,
    Color? ebony,
    Color? onMetal,
    Color? lineOnLacquer,
    Color? textOutsideMonth,
  }) => LacquerColors(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    sunk: sunk ?? this.sunk,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    disabled: disabled ?? this.disabled,
    accent: accent ?? this.accent,
    metal: metal ?? this.metal,
    lacquer: lacquer ?? this.lacquer,
    onLacquer: onLacquer ?? this.onLacquer,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    eggshell: eggshell ?? _eggshellOverride,
    ebony: ebony ?? _ebonyOverride,
    onMetal: onMetal ?? _onMetalOverride,
    lineOnLacquer: lineOnLacquer ?? _lineOnLacquerOverride,
    textOutsideMonth: textOutsideMonth ?? _textOutsideMonthOverride,
  );

  /// Between [a] and [b] at [t].
  static LacquerColors lerp(LacquerColors a, LacquerColors b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return LacquerColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: l(a.background, b.background),
      surface: l(a.surface, b.surface),
      raised: l(a.raised, b.raised),
      sunk: l(a.sunk, b.sunk),
      line: l(a.line, b.line),
      lineStrong: l(a.lineStrong, b.lineStrong),
      text: l(a.text, b.text),
      textMuted: l(a.textMuted, b.textMuted),
      textDisabled: l(a.textDisabled, b.textDisabled),
      disabled: l(a.disabled, b.disabled),
      accent: l(a.accent, b.accent),
      metal: l(a.metal, b.metal),
      lacquer: l(a.lacquer, b.lacquer),
      onLacquer: l(a.onLacquer, b.onLacquer),
      info: l(a.info, b.info),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      eggshell: a._eggshellOverride == null && b._eggshellOverride == null
          ? null
          : l(a.eggshell, b.eggshell),
      ebony: a._ebonyOverride == null && b._ebonyOverride == null
          ? null
          : l(a.ebony, b.ebony),
      onMetal: a._onMetalOverride == null && b._onMetalOverride == null
          ? null
          : l(a.onMetal, b.onMetal),
      lineOnLacquer:
          a._lineOnLacquerOverride == null && b._lineOnLacquerOverride == null
          ? null
          : l(a.lineOnLacquer, b.lineOnLacquer),
      textOutsideMonth:
          a._textOutsideMonthOverride == null &&
              b._textOutsideMonthOverride == null
          ? null
          : l(a.textOutsideMonth, b.textOutsideMonth),
    );
  }

  List<Object?> get _all => [
    brightness,
    background,
    surface,
    raised,
    sunk,
    line,
    lineStrong,
    text,
    textMuted,
    textDisabled,
    disabled,
    accent,
    metal,
    lacquer,
    onLacquer,
    info,
    success,
    warning,
    danger,
    onDanger,
    _eggshellOverride,
    _ebonyOverride,
    _onMetalOverride,
    _lineOnLacquerOverride,
    _textOutsideMonthOverride,
  ];

  @override
  bool operator ==(Object other) =>
      other is LacquerColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('metal', metal))
      ..add(ColorProperty('text', text));
  }
}

/// Lacquer's type: Marcellus, an inscriptional capital, for titles and
/// amounts; Jost, a geometric sans, for text; tracked capitals for labels
/// and buttons; Amiri for Arabic.
@immutable
class LacquerTextTheme with Diagnosticable {
  /// Every style given.
  const LacquerTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.secondary,
    required this.label,
    required this.button,
    required this.figure,
    this.typeface = jost,
    this.displayTypeface = marcellus,
  });

  /// Lacquer's text: Jost, bundled, with Amiri for Arabic; its capitals 0.7
  /// of its size.
  static const RawTypeface jost = RawTypeface(
    family: lacquerTextFamily,
    package: lacquerFontPackage,
    fallback: [lacquerArabicFamily],
    capHeight: lacquerCapHeightFactor,
  );

  /// Lacquer's titles and amounts: Marcellus, bundled, with Amiri for
  /// Arabic; its capitals 0.7 of its size.
  static const RawTypeface marcellus = RawTypeface(
    family: lacquerDisplayFamily,
    package: lacquerFontPackage,
    fallback: [lacquerArabicFamily],
    capHeight: lacquerCapHeightFactor,
  );

  /// The look's type in [colors]' text colours: text in [text] (Jost when null),
  /// titles and amounts in [display] ([text] when only it is given, else
  /// Marcellus). Any typeface reads as Lacquer through its tracking, its
  /// capitals and its brass. Each typeface goes by its family from its package,
  /// with its fallback for the scripts it lacks; its `capHeight` centres
  /// labels on their capitals ([LacquerTheme] puts both typefaces in a
  /// `RawTypefaceScope`).
  ///
  /// ```dart
  /// LacquerTextTheme.from(LacquerColors.dark, text: const RawTypeface(family: 'Inter', capHeight: 0.727), display: LacquerTextTheme.marcellus)
  /// ```
  factory LacquerTextTheme.from(
    LacquerColors colors, {
    RawTypeface? text,
    RawTypeface? display,
  }) {
    final words = text ?? jost;
    final titles = display ?? text ?? marcellus;
    TextStyle s(
      RawTypeface face,
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
      double spacing = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: face.family,
      package: face.package,
      fontFamilyFallback: face.fallback.isEmpty ? null : face.fallback,
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: spacing,
      color: color ?? colors.text,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    return LacquerTextTheme(
      display: s(titles, 30, 1.2, spacing: 0.6),
      title: s(titles, 22, 1.25, spacing: 0.44),
      heading: s(titles, 18, 1.3, spacing: 0.36),
      body: s(words, 15, 1.45),
      secondary: s(words, 13.5, 1.4, color: colors.textMuted),
      label: s(
        words,
        11.5,
        1.3,
        weight: FontWeight.w600,
        spacing: 1.84,
        color: colors.textMuted,
      ),
      button: s(words, 13.5, 1.2, weight: FontWeight.w500, spacing: 1.35),
      figure: s(
        titles,
        38,
        1.1,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      typeface: words,
      displayTypeface: titles,
    );
  }

  /// The text's typeface ([body], [secondary], [label], [button]) and its
  /// capitals' height, which [LacquerTheme] gives the parts through a
  /// `RawTypefaceScope`.
  final RawTypeface typeface;

  /// The titles' and the amounts' typeface ([display], [title], [heading],
  /// [figure]).
  final RawTypeface displayTypeface;

  /// A screen's name over its content.
  final TextStyle display;

  /// A bar's title, a dialog's title.
  final TextStyle title;

  /// A card's heading.
  final TextStyle heading;

  /// Body text.
  final TextStyle body;

  /// Second text.
  final TextStyle secondary;

  /// Tracked capitals over a section, a field and a table (set upper case
  /// by the part).
  final TextStyle label;

  /// A button's and a chip's tracked capitals (set upper case by the part).
  final TextStyle button;

  /// An amount.
  final TextStyle figure;

  /// These styles with the ones given in their place.
  ///
  /// ```dart
  /// LacquerThemeData.dark().textTheme.copyWith(body: const TextStyle(fontSize: 16))
  /// ```
  LacquerTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? button,
    TextStyle? figure,
    RawTypeface? typeface,
    RawTypeface? displayTypeface,
  }) => LacquerTextTheme(
    typeface: typeface ?? this.typeface,
    displayTypeface: displayTypeface ?? this.displayTypeface,
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    button: button ?? this.button,
    figure: figure ?? this.figure,
  );

  /// These styles with [other]'s laid over each ([TextStyle.merge]); null
  /// keeps these.
  LacquerTextTheme merge(LacquerTextTheme? other) => other == null
      ? this
      : LacquerTextTheme(
          typeface: other.typeface,
          displayTypeface: other.displayTypeface,
          display: display.merge(other.display),
          title: title.merge(other.title),
          heading: heading.merge(other.heading),
          body: body.merge(other.body),
          secondary: secondary.merge(other.secondary),
          label: label.merge(other.label),
          button: button.merge(other.button),
          figure: figure.merge(other.figure),
        );

  /// These styles with no tracking: how Lacquer sets text right to left,
  /// where a script's letters (Arabic's) join. [LacquerTheme.of] gives it
  /// under a right-to-left [Directionality].
  LacquerTextTheme get untracked {
    TextStyle u(TextStyle s) => s.copyWith(letterSpacing: 0);
    return LacquerTextTheme(
      typeface: typeface,
      displayTypeface: displayTypeface,
      display: u(display),
      title: u(title),
      heading: u(heading),
      body: u(body),
      secondary: u(secondary),
      label: u(label),
      button: u(button),
      figure: u(figure),
    );
  }

  /// Between [a] and [b] at [t].
  static LacquerTextTheme lerp(
    LacquerTextTheme a,
    LacquerTextTheme b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return LacquerTextTheme(
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      displayTypeface: RawTypeface.lerp(
        a.displayTypeface,
        b.displayTypeface,
        t,
      ),
      display: l(a.display, b.display),
      title: l(a.title, b.title),
      heading: l(a.heading, b.heading),
      body: l(a.body, b.body),
      secondary: l(a.secondary, b.secondary),
      label: l(a.label, b.label),
      button: l(a.button, b.button),
      figure: l(a.figure, b.figure),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerTextTheme &&
      other.typeface == typeface &&
      other.displayTypeface == displayTypeface &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.secondary == secondary &&
      other.label == label &&
      other.button == button &&
      other.figure == figure;

  @override
  int get hashCode => Object.hash(
    display,
    title,
    heading,
    body,
    secondary,
    label,
    button,
    figure,
    typeface,
    displayTypeface,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: jost,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'displayTypeface',
          displayTypeface,
          defaultValue: marcellus,
        ),
      )
      ..add(DiagnosticsProperty<TextStyle>('body', body));
  }
}

/// Lacquer's measures: a control's height, a chip's, the toggles' plates and
/// the inlay's inset. [LacquerThemeData.metrics] carries them and every part
/// reads them there; [standard] is the look's own.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(metrics: LacquerMetrics.standard.copyWith(controlHeight: 48))
/// ```
@immutable
class LacquerMetrics with Diagnosticable {
  /// Lacquer's measures, each replaceable.
  const LacquerMetrics({
    this.controlHeight = 44,
    this.chipHeight = 32,
    this.inlayInset = 3,
    this.checkbox = 22,
    this.radio = 22,
    this.switchTrack = const Size(50, 28),
    this.knob = 22,
    this.knobStop = 3,
    this.readingWidth = 680,
  });

  /// Lacquer's own measures.
  static const LacquerMetrics standard = LacquerMetrics();

  /// A button's, a field's and a select's height (44).
  final double controlHeight;

  /// A chip's and a segment's height (32; its target grows to 40 with the
  /// run spacing round it).
  final double chipHeight;

  /// How far inside a part its inlaid line runs (3).
  final double inlayInset;

  /// The checkbox's plate (22).
  final double checkbox;

  /// The radio's bezel (22).
  final double radio;

  /// The switch's track (50 × 28).
  final Size switchTrack;

  /// The turned knob of a switch and a slider (22).
  final double knob;

  /// How far the switch's knob stops from the track's ends (3).
  final double knobStop;

  /// The widest a page of text reads (680): a measure for an app's own
  /// pages; no part reads it.
  final double readingWidth;

  /// A copy with the given measures replaced.
  LacquerMetrics copyWith({
    double? controlHeight,
    double? chipHeight,
    double? inlayInset,
    double? checkbox,
    double? radio,
    Size? switchTrack,
    double? knob,
    double? knobStop,
    double? readingWidth,
  }) => LacquerMetrics(
    controlHeight: controlHeight ?? this.controlHeight,
    chipHeight: chipHeight ?? this.chipHeight,
    inlayInset: inlayInset ?? this.inlayInset,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTrack: switchTrack ?? this.switchTrack,
    knob: knob ?? this.knob,
    knobStop: knobStop ?? this.knobStop,
    readingWidth: readingWidth ?? this.readingWidth,
  );

  /// Between [a] and [b] at [t].
  static LacquerMetrics lerp(LacquerMetrics a, LacquerMetrics b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return LacquerMetrics(
      controlHeight: l(a.controlHeight, b.controlHeight),
      chipHeight: l(a.chipHeight, b.chipHeight),
      inlayInset: l(a.inlayInset, b.inlayInset),
      checkbox: l(a.checkbox, b.checkbox),
      radio: l(a.radio, b.radio),
      switchTrack: Size.lerp(a.switchTrack, b.switchTrack, t)!,
      knob: l(a.knob, b.knob),
      knobStop: l(a.knobStop, b.knobStop),
      readingWidth: l(a.readingWidth, b.readingWidth),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerMetrics &&
      other.controlHeight == controlHeight &&
      other.chipHeight == chipHeight &&
      other.inlayInset == inlayInset &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.switchTrack == switchTrack &&
      other.knob == knob &&
      other.knobStop == knobStop &&
      other.readingWidth == readingWidth;

  @override
  int get hashCode => Object.hash(
    controlHeight,
    chipHeight,
    inlayInset,
    checkbox,
    radio,
    switchTrack,
    knob,
    knobStop,
    readingWidth,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(
        DoubleProperty(
          'controlHeight',
          controlHeight,
          defaultValue: d.controlHeight,
        ),
      )
      ..add(
        DoubleProperty('chipHeight', chipHeight, defaultValue: d.chipHeight),
      )
      ..add(
        DoubleProperty('inlayInset', inlayInset, defaultValue: d.inlayInset),
      )
      ..add(DoubleProperty('checkbox', checkbox, defaultValue: d.checkbox))
      ..add(DoubleProperty('radio', radio, defaultValue: d.radio))
      ..add(
        DiagnosticsProperty<Size>(
          'switchTrack',
          switchTrack,
          defaultValue: d.switchTrack,
        ),
      )
      ..add(DoubleProperty('knob', knob, defaultValue: d.knob))
      ..add(DoubleProperty('knobStop', knobStop, defaultValue: d.knobStop))
      ..add(
        DoubleProperty(
          'readingWidth',
          readingWidth,
          defaultValue: d.readingWidth,
        ),
      );
  }
}

/// Lacquer's spacing, on a 4 px grid.
abstract final class LacquerSpacing {
  /// 2 px: the finest step.
  static const double hairline = 2;

  /// 4 px: between the places in a side column.
  static const double tight = 4;

  /// 8 px: between buttons in a row.
  static const double small = 8;

  /// 12 px: between a mark and its text.
  static const double medium = 12;

  /// 16 px: a phone's page margin.
  static const double regular = 16;

  /// 24 px: a tablet's page margin; a page's top, under its app bar or
  /// none; between fields in a form.
  static const double large = 24;

  /// 32 px: between groups on a page; a desk's page margin.
  static const double extraLarge = 32;

  /// 48 px: under a scrolling page's last part.
  static const double huge = 48;

  /// A page's margin at [width]: 16 on a phone, 24 on a tablet, 32 on a
  /// desktop.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// Lacquer's motion: the sheen answers slowly, the plate sinks quickly.
/// Every state change moves on one of these springs; nothing snaps. A press
/// and its release settle within about 150 ms, so a quick run of taps never
/// lags. [LacquerThemeData.motion] carries them; under Reduce Motion each
/// runs critically damped (`RawMotionPolicy`), and [off] lands every part
/// where it goes at once.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(motion: LacquerMotion.off)
/// ```
@immutable
class LacquerMotion with Diagnosticable {
  /// Lacquer's springs, each replaceable by any `RawMotion` (a spring, a
  /// timed curve, or none).
  const LacquerMotion({
    this.hover = const RawMotion.spring(dampingRatio: 1, stiffness: 380),
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 1600),
    this.release = const RawMotion.spring(dampingRatio: 1, stiffness: 1500),
    this.toggle = const RawMotion.spring(dampingRatio: 0.9, stiffness: 520),
    this.baton = const RawMotion.spring(dampingRatio: 0.86, stiffness: 280),
    this.focus = const RawMotion.spring(dampingRatio: 1, stiffness: 330),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 320),
    this.theme = const RawMotion.spring(dampingRatio: 1, stiffness: 125),
  });

  /// Lacquer's own motion.
  static const LacquerMotion standard = LacquerMotion();

  /// No motion: every part lands where it goes at once.
  static const LacquerMotion off = LacquerMotion(
    hover: RawMotion.none,
    press: RawMotion.none,
    release: RawMotion.none,
    toggle: RawMotion.none,
    baton: RawMotion.none,
    focus: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
    theme: RawMotion.none,
  );

  /// The motion of the theme above [context].
  static LacquerMotion of(BuildContext context) =>
      LacquerTheme.of(context).motion;

  /// A hover's lift.
  final RawMotion hover;

  /// A press sinking the plate: by default it settles within about 150 ms.
  final RawMotion press;

  /// The plate coming back up, a shade slower than it sank.
  final RawMotion release;

  /// A switch's knob travelling its groove, a check engraving.
  final RawMotion toggle;

  /// A tab's baton sliding to the chosen tab.
  final RawMotion baton;

  /// Focus lines rising from their middle, an overlay growing.
  final RawMotion focus;

  /// A colour changing.
  final RawMotion colour;

  /// A dialog, a sheet or a panel arriving.
  final RawMotion panel;

  /// The theme changing (another lacquer, light to dark), as [AnimatedLacquerTheme] runs it.
  final RawMotion theme;

  /// [motion] as a spring: a spring as it is, a timed token as a critically
  /// damped spring that settles (to 1%) in its time, [RawMotion.none] as one
  /// stiff enough to land within a frame.
  static ({double dampingRatio, double stiffness}) springOf(RawMotion motion) =>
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

  /// [hover] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get hoverSpring => springOf(hover);

  /// [press] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get pressSpring => springOf(press);

  /// [release] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get releaseSpring =>
      springOf(release);

  /// [toggle] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get toggleSpring =>
      springOf(toggle);

  /// [baton] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get batonSpring => springOf(baton);

  /// [focus] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get focusSpring => springOf(focus);

  /// [colour] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get colourSpring =>
      springOf(colour);

  /// [panel] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [theme] as a spring ([springOf]).
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given springs replaced.
  LacquerMotion copyWith({
    RawMotion? hover,
    RawMotion? press,
    RawMotion? release,
    RawMotion? toggle,
    RawMotion? baton,
    RawMotion? focus,
    RawMotion? colour,
    RawMotion? panel,
    RawMotion? theme,
  }) => LacquerMotion(
    hover: hover ?? this.hover,
    press: press ?? this.press,
    release: release ?? this.release,
    toggle: toggle ?? this.toggle,
    baton: baton ?? this.baton,
    focus: focus ?? this.focus,
    colour: colour ?? this.colour,
    panel: panel ?? this.panel,
    theme: theme ?? this.theme,
  );

  /// Between [a] and [b] at [t]: like tokens blend, unlike ones step at half
  /// way.
  static LacquerMotion lerp(LacquerMotion a, LacquerMotion b, double t) {
    if (identical(a, b)) return a;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return LacquerMotion(
      hover: l(a.hover, b.hover),
      press: l(a.press, b.press),
      release: l(a.release, b.release),
      toggle: l(a.toggle, b.toggle),
      baton: l(a.baton, b.baton),
      focus: l(a.focus, b.focus),
      colour: l(a.colour, b.colour),
      panel: l(a.panel, b.panel),
      theme: l(a.theme, b.theme),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerMotion &&
      other.hover == hover &&
      other.press == press &&
      other.release == release &&
      other.toggle == toggle &&
      other.baton == baton &&
      other.focus == focus &&
      other.colour == colour &&
      other.panel == panel &&
      other.theme == theme;

  @override
  int get hashCode => Object.hash(
    hover,
    press,
    release,
    toggle,
    baton,
    focus,
    colour,
    panel,
    theme,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('hover', hover))
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('release', release))
      ..add(DiagnosticsProperty<RawMotion>('toggle', toggle))
      ..add(DiagnosticsProperty<RawMotion>('baton', baton))
      ..add(DiagnosticsProperty<RawMotion>('focus', focus))
      ..add(DiagnosticsProperty<RawMotion>('colour', colour))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel))
      ..add(DiagnosticsProperty<RawMotion>('theme', theme));
  }
}

/// An app's own fret for [LacquerFrame.custom]: the paths a frame lays
/// between its two brass strings, along the top and the bottom of a card, a
/// dialog or a sheet, and across the band under an app bar.
///
/// ```dart
/// class Beads extends LacquerFramePainter { const Beads(); @override Path run(double from, double to, double top, double bottom) { final p = Path(); for (var x = from; x <= to; x += 6) { p.addOval(Rect.fromCircle(center: Offset(x, (top + bottom) / 2), radius: 1)); } return p; } }
/// ```
abstract class LacquerFramePainter {
  /// A const painter.
  const LacquerFramePainter();

  /// The run along one edge from [from] out to [to], between [top] and
  /// [bottom]: stroked in the frame's brass at the theme's stroke. It is
  /// laid from the edge's middle to its end, and mirrored for the other
  /// half.
  Path run(double from, double to, double top, double bottom);

  /// The keystone at [x], the edge's middle, between [top] and [bottom]:
  /// filled in the frame's brass. Null (the default): none.
  Path? keystone(double x, double top, double bottom) => null;
}

/// Where a large surface's ornament lives: in its border. Cards, dialogs,
/// sheets and the band under the app bar wear one; nothing rises above
/// their top edge or stands at their foot.
///
/// Each frame is two brass strings with a pattern laid between them from a
/// keystone at each edge's middle; [LacquerFrame.custom] lays an app's own.
/// [LacquerOrnament.pitch], [LacquerOrnament.mount] and
/// [LacquerOrnament.structure] add to it, and a part's style can pick its
/// own ([LacquerFrameSlots]).
///
/// ```dart
/// LacquerOrnament.full.copyWith(frame: LacquerFrame.beading)
/// ```
@immutable
class LacquerFrame {
  const LacquerFrame._(this.name) : painter = null;

  /// An app's own fret, laid by [painter] between the two strings.
  const LacquerFrame.custom(LacquerFramePainter this.painter) : name = 'custom';

  /// The frame's name: `custom` for an app's own.
  final String name;

  /// What lays an app's own fret; null for the look's frames.
  final LacquerFramePainter? painter;

  /// Ribbed stringing: two brass strings 6 apart, joined by short crosscuts
  /// either side of each corner, the long runs left quiet (Ruhlmann's
  /// Fuseaux cabinet).
  static const LacquerFrame ribbed = LacquerFrame._('ribbed');

  /// A chevron fret rail: an open brass zigzag between the strings along
  /// the top and the bottom, laid out from a lozenge keystone at each
  /// edge's middle (Brandt's and Subes's wrought iron, 1925).
  static const LacquerFrame chevron = LacquerFrame._('chevron');

  /// Perle et bâton: brass pearls and batons between the strings along the
  /// top and the bottom, laid out from a brass tablet engraved with three
  /// speed lines at each edge's middle (a Cartier vanity case, 1925).
  static const LacquerFrame pearl = LacquerFrame._('pearl');

  /// A running key: a Greek meander of brass between the strings along the
  /// top and the bottom, laid out from a square key at each edge's middle
  /// (the Deco revival of the classical fret, Süe et Mare).
  static const LacquerFrame meander = LacquerFrame._('meander');

  /// A brass cable: short twists between the strings along the top and the
  /// bottom, leaning toward a ring knot at each edge's middle (the corded
  /// mouldings of Deco marquetry).
  static const LacquerFrame rope = LacquerFrame._('rope');

  /// A stepped fret: the line climbing two steps to a crown and down again
  /// between the strings along the top and the bottom, laid out from a
  /// ziggurat tablet at each edge's middle (the setbacks of a 1929 tower).
  static const LacquerFrame stepped = LacquerFrame._('stepped');

  /// Seigaiha's waves: a row of brass scallops between the strings along
  /// the top and the bottom, laid out from a fan at each edge's middle
  /// (Dunand's Japanese-taught lacquer).
  static const LacquerFrame scallop = LacquerFrame._('scallop');

  /// Beading: a close row of brass pearls alone between the strings, laid
  /// out from a larger pearl at each edge's middle (the beaded mouldings of
  /// a Ruhlmann cabinet).
  static const LacquerFrame beading = LacquerFrame._('beading');

  /// Dentils: square brass teeth hung from the upper string, laid out from
  /// a brass tablet at each edge's middle (a Deco cornice).
  static const LacquerFrame dentil = LacquerFrame._('dentil');

  /// A sunburst: the strings plain but for a rayonnant fan risen from the
  /// lower string at each edge's middle (the rising sun of a 1925 gate).
  static const LacquerFrame sunburst = LacquerFrame._('sunburst');

  /// The two brass strings alone, nothing laid between them: the
  /// quietest frame, for [LacquerOrnament.quiet] and
  /// [LacquerOrnament.plain].
  static const LacquerFrame plain = LacquerFrame._('plain');

  /// A diamond chain: open brass lozenges joined by solid spearheads
  /// between the strings along the top and the bottom, laid out from a long
  /// lozenge set with a stone of red lacquer at each edge's middle. The
  /// inner string runs 12.5 in, the band wider than the older frets';
  /// [LacquerPitch] sets how close the lozenges lie.
  static const LacquerFrame diamondChain = LacquerFrame._('diamondChain');

  /// A cloud scroll: pairs of brass curls returning inward on a shared stem
  /// between the strings along the top and the bottom, laid out from a
  /// cloud collar at each edge's middle (the ruyi scroll of East Asian
  /// lacquer). The inner string runs 12.5 in; [LacquerPitch] sets how close
  /// the curls lie.
  static const LacquerFrame cloudScroll = LacquerFrame._('cloudScroll');

  /// The look's frames, for a picker.
  static const List<LacquerFrame> all = [
    ribbed,
    chevron,
    pearl,
    meander,
    rope,
    stepped,
    scallop,
    beading,
    dentil,
    sunburst,
    plain,
    diamondChain,
    cloudScroll,
  ];

  @override
  bool operator ==(Object other) =>
      other is LacquerFrame && other.name == name && other.painter == painter;

  @override
  int get hashCode => Object.hash(name, painter);

  @override
  String toString() => 'LacquerFrame.$name';
}

/// How close a patterned band's motifs lie: [LacquerFrame.diamondChain]'s
/// lozenges and [LacquerFrame.cloudScroll]'s curls. Either way the band
/// holds whole motifs only, mirrored about its keystone, its lines 1 px.
enum LacquerPitch {
  /// Open: a lozenge every 28, a pair of curls every 40. For an everyday
  /// card or a long band.
  open,

  /// Dense: a lozenge every 18, a pair of curls every 27. For a short
  /// panel that stands alone.
  dense,
}

/// The metal mount set at each corner of a large surface's frame, over
/// its strings where they turn the cut: the same at all four corners
/// (mirrored, and mirrored again right to left), lit from the top start.
/// Cards, dialogs and sheets wear one; a card in a list, a card inside
/// another and a small part never do.
///
/// ```dart
/// LacquerOrnament.full.copyWith(mount: LacquerMount.mitredCap)
/// ```
@immutable
class LacquerMount {
  const LacquerMount._(this.name);

  /// The mount's name.
  final String name;

  /// No mount: the strings turn the cut bare (the default).
  static const LacquerMount none = LacquerMount._('none');

  /// A palmette: five tapered brass leaves opening on the diagonal from a
  /// collar set in lacquer, short spurs along the two rails. A formal
  /// corner for a hero card or a dialog.
  static const LacquerMount palmette = LacquerMount._('palmette');

  /// A mitred cap: two fitted brass plates following the cut, a diagonal
  /// seam and a recessed pin in each, catching the light where they meet.
  static const LacquerMount mitredCap = LacquerMount._('mitredCap');

  /// The look's mounts, for a picker.
  static const List<LacquerMount> all = [none, palmette, mitredCap];

  @override
  bool operator ==(Object other) => other is LacquerMount && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'LacquerMount.$name';
}

/// How a large surface's two strings are built.
///
/// ```dart
/// LacquerOrnament.full.copyWith(structure: LacquerStructure.splitRail)
/// ```
@immutable
class LacquerStructure {
  const LacquerStructure._(this.name);

  /// The structure's name.
  final String name;

  /// The outer string at the edge and the inner one inside it, unbroken
  /// (the default).
  static const LacquerStructure standard = LacquerStructure._('standard');

  /// A split rail: the outer string unbroken, the inner one broken for 30
  /// at the middle of each side, stopped at brass diamond tips with a bar
  /// across the gap. More structure than one line for a table or a report,
  /// with no pattern beside its rows.
  static const LacquerStructure splitRail = LacquerStructure._('splitRail');

  /// The look's structures, for a picker.
  static const List<LacquerStructure> all = [standard, splitRail];

  @override
  bool operator ==(Object other) =>
      other is LacquerStructure && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'LacquerStructure.$name';
}

/// The keys of a large part's own frame on its style ([RawStyle.slots]):
/// a card's, a panel's, a dialog's, a sheet's and an app bar's band. Each
/// is read from the part's `style` first, then from its style on the theme,
/// then from [LacquerOrnament]; one left out follows the theme.
///
/// ```dart
/// LacquerCard(style: const LacquerStyle(slots: {LacquerFrameSlots.mount: WidgetStatePropertyAll(LacquerMount.palmette)}), child: content)
/// ```
abstract final class LacquerFrameSlots {
  /// The frame ([LacquerOrnament.frame]).
  static const RawStyleSlot<LacquerFrame> frame = RawStyleSlot<LacquerFrame>(
    'lacquer.frame',
  );

  /// The band's pitch ([LacquerOrnament.pitch]).
  static const RawStyleSlot<LacquerPitch> pitch = RawStyleSlot<LacquerPitch>(
    'lacquer.pitch',
  );

  /// The corner mount ([LacquerOrnament.mount]); an app bar's band has
  /// none.
  static const RawStyleSlot<LacquerMount> mount = RawStyleSlot<LacquerMount>(
    'lacquer.mount',
  );

  /// The strings' structure ([LacquerOrnament.structure]).
  static const RawStyleSlot<LacquerStructure> structure =
      RawStyleSlot<LacquerStructure>('lacquer.structure');

  /// The four keys.
  static const List<RawStyleSlot<Object?>> all = [
    frame,
    pitch,
    mount,
    structure,
  ];
}

/// The brass hardware a small part's trim carries: one family (corner
/// équerres, a bevelled filet, corner pins, cardinal ticks), each piece on
/// or off, and the second line that makes it rich.
///
/// ```dart
/// LacquerOrnament.full.copyWith(trim: const LacquerTrim(pins: false, secondLine: true))
/// ```
@immutable
class LacquerTrim with Diagnosticable {
  /// Each piece as given; the defaults are [restrained].
  const LacquerTrim({
    this.filet = true,
    this.equerres = true,
    this.pins = true,
    this.ticks = true,
    this.secondLine = false,
    this.inset = 3.5,
  });

  /// The hardware alone: a filet, four équerres, four pins, four ticks.
  static const LacquerTrim restrained = LacquerTrim();

  /// The hardware with its second line: studs on the filet, an open filet
  /// between the équerres, hairlines between the pins, an inner ring.
  static const LacquerTrim rich = LacquerTrim(secondLine: true);

  /// No hardware: each part keeps its brass border (the line) and nothing on
  /// it, for [LacquerOrnament.plain].
  static const LacquerTrim none = LacquerTrim(
    filet: false,
    equerres: false,
    pins: false,
    ticks: false,
  );

  /// The trims by name, for a settings screen or a URL.
  static const Map<String, LacquerTrim> presets = {
    'restrained': restrained,
    'rich': rich,
    'none': none,
  };

  /// The bevelled filet inside a plate's border (a button, the chosen tab's
  /// arch), a row's rules and the inlaid line along any other outline.
  final bool filet;

  /// The corner équerres of a field, a menu or a toast.
  final bool equerres;

  /// The corner pins of a chip, a segment or a checkbox, and a slider's
  /// end-stops.
  final bool pins;

  /// The ticks of a radio's bezel and of the switch's clasp, and the caps of
  /// a progress channel.
  final bool ticks;

  /// Whether each piece carries its second line (studs, an open filet,
  /// hairlines, an inner ring): the rich trim.
  final bool secondLine;

  /// How far in from a plate's border the filet runs; the équerres and pins
  /// sit half a pixel nearer the border.
  final double inset;

  /// Whether no piece is on.
  bool get isNone => !filet && !equerres && !pins && !ticks;

  /// A copy with the given pieces.
  LacquerTrim copyWith({
    bool? filet,
    bool? equerres,
    bool? pins,
    bool? ticks,
    bool? secondLine,
    double? inset,
  }) => LacquerTrim(
    filet: filet ?? this.filet,
    equerres: equerres ?? this.equerres,
    pins: pins ?? this.pins,
    ticks: ticks ?? this.ticks,
    secondLine: secondLine ?? this.secondLine,
    inset: inset ?? this.inset,
  );

  /// Between [a] and [b] at [t]: the inset moves; the pieces switch half
  /// way.
  static LacquerTrim lerp(LacquerTrim a, LacquerTrim b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return s.copyWith(inset: a.inset + (b.inset - a.inset) * t);
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerTrim &&
      other.filet == filet &&
      other.equerres == equerres &&
      other.pins == pins &&
      other.ticks == ticks &&
      other.secondLine == secondLine &&
      other.inset == inset;

  @override
  int get hashCode =>
      Object.hash(filet, equerres, pins, ticks, secondLine, inset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('filet', value: filet, ifFalse: 'no filet'))
      ..add(FlagProperty('equerres', value: equerres, ifFalse: 'no équerres'))
      ..add(FlagProperty('pins', value: pins, ifFalse: 'no pins'))
      ..add(FlagProperty('ticks', value: ticks, ifFalse: 'no ticks'))
      ..add(FlagProperty('secondLine', value: secondLine, ifTrue: 'rich'))
      ..add(DoubleProperty('inset', inset, defaultValue: 3.5));
  }
}

/// What follows a section's head along its line.
enum LacquerRule {
  /// Three brass speed lines, the top one longest (the look as drawn).
  speedLines,

  /// One brass hairline.
  single,

  /// Two brass hairlines, three apart.
  doubled,

  /// The theme's frame: its two strings and its pattern, as the band under
  /// an app bar.
  fret,

  /// Nothing: the head stands alone.
  none,
}

/// The figured material where Lacquer lays one: the switch's two fields,
/// the ebony it stands on while off and the one that comes up over it as it
/// turns on.
enum LacquerGrain {
  /// Macassar ebony with its slanting grain, then shagreen (galuchat) with
  /// its pale dots (the look as drawn).
  ebonyGaluchat,

  /// Coquille d'oeuf: Dunand's crushed eggshell set in the ebony, then
  /// shagreen.
  coquilleDOeuf,

  /// Amboyna: Ruhlmann's burl, its curled knots in the ebony, then
  /// shagreen.
  amboyna,

  /// Both fields flat: the ebony and the shagreen alone.
  none,
}

/// The metal Lacquer inlays: its strings, frames, trim and turned hardware,
/// and the metal as text and marks (a text button, a current tab).
enum LacquerInlay {
  /// The theme's own metal, [LacquerColors.metal], as given (the look as
  /// drawn: brass).
  brass,

  /// Yellow gold.
  gold,

  /// Silver.
  silver,

  /// Nacre: mother-of-pearl, a pale pearl in dark mode and a grey pearl in light mode.
  nacre;

  /// The metal by [brightness]: null for [brass], which keeps the theme's.
  Color? toneFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (this) {
      LacquerInlay.brass => null,
      LacquerInlay.gold =>
        dark ? const Color(0xFFD8B24A) : const Color(0xFF8A6914),
      LacquerInlay.silver =>
        dark ? const Color(0xFFC3C8CE) : const Color(0xFF6E747C),
      LacquerInlay.nacre =>
        dark ? const Color(0xFFE3DDD0) : const Color(0xFF878275),
    };
  }
}

/// How much of Lacquer's ornament a theme wears: one knob per decorative
/// layer, each turning its layer down, off or to another of its kind. The
/// identity is not a knob: the inlaid line, the lacquer fill, the turned
/// hardware (the switch's clasp, the slider's knob, the radio's well) and
/// focus as inlaid end lines stay in every setting.
///
/// [full] is the look as drawn, and the default; [quiet] keeps the
/// identity with the loud layers off; [plain] is the identity alone, for
/// an app that wants only Lacquer's controls.
///
/// ```dart
/// LacquerThemeData(colors: LacquerColors.dark, ornament: LacquerOrnament.quiet)
/// ```
///
/// ```dart
/// LacquerOrnament.full.copyWith(frame: LacquerFrame.pearl, polish: 0.5)
/// ```
@immutable
class LacquerOrnament with Diagnosticable {
  /// Each layer as given; the defaults are [full].
  const LacquerOrnament({
    this.frame = LacquerFrame.ribbed,
    this.trim = LacquerTrim.restrained,
    this.rule = LacquerRule.speedLines,
    this.polish = 1,
    this.grain = LacquerGrain.ebonyGaluchat,
    this.inlay = LacquerInlay.brass,
    this.step = LacquerStep.setback,
    this.pitch = LacquerPitch.open,
    this.mount = LacquerMount.none,
    this.structure = LacquerStructure.standard,
  });

  /// The look as drawn: ribbed stringing, restrained trim, speed lines
  /// after a section's head, a press polishing toward brass, the switch in
  /// grained ebony and shagreen, brass inlay.
  static const LacquerOrnament full = LacquerOrnament();

  /// The identity with the loud layers off: the frame's two strings alone,
  /// unbroken and with no corner mount, the restrained trim and the section
  /// rules kept, half the polish, the switch's ebony and shagreen flat.
  /// A part's own frame slots ([LacquerFrameSlots]) still apply.
  static const LacquerOrnament quiet = LacquerOrnament(
    frame: LacquerFrame.plain,
    polish: 0.5,
    grain: LacquerGrain.none,
  );

  /// The identity alone: the frame's two strings, unbroken and with no
  /// corner mount, no trim, no section rules, a press that shades without
  /// polishing, flat materials.
  static const LacquerOrnament plain = LacquerOrnament(
    frame: LacquerFrame.plain,
    trim: LacquerTrim.none,
    rule: LacquerRule.none,
    polish: 0,
    grain: LacquerGrain.none,
  );

  /// The presets by name, for a settings screen or a URL.
  static const Map<String, LacquerOrnament> presets = {
    'full': full,
    'quiet': quiet,
    'plain': plain,
  };

  /// A card's, a dialog's, a sheet's and the band's frame.
  final LacquerFrame frame;

  /// The hardware on a small part's border.
  final LacquerTrim trim;

  /// What follows a section's head.
  final LacquerRule rule;

  /// How far a press polishes toward brass, 0 or more: at 1 the look's own
  /// polish, above 1 a brighter sheen, at 0 a press shades toward black
  /// (and in dark mode brass toward black) and still shows.
  final double polish;

  /// The switch's figured materials.
  final LacquerGrain grain;

  /// The metal of the strings, frames, trim and hardware, and of the metal
  /// as text and marks.
  final LacquerInlay inlay;

  /// How a card's, a dialog's and a sheet's corners are cut (each part's
  /// `corners` or `borderRadius` sizes the cut): the Deco setback, a notch
  /// or a clip. A style's `shape` wins, its lines drawn inside it.
  final LacquerStep step;

  /// How close [frame]'s motifs lie, for the bands that have a pitch
  /// ([LacquerFrame.diamondChain], [LacquerFrame.cloudScroll]).
  final LacquerPitch pitch;

  /// The metal mount at each corner of a card, a dialog and a sheet: none
  /// as drawn. A card in a list, a card inside another and a surface too
  /// small for it go without; a card makes room for it inside.
  final LacquerMount mount;

  /// How a card's, a dialog's and a sheet's strings are built: unbroken as
  /// drawn, or a split rail; the band under an app bar breaks its lower
  /// string at the middle for a split rail.
  final LacquerStructure structure;

  /// A copy with the given layers.
  LacquerOrnament copyWith({
    LacquerFrame? frame,
    LacquerTrim? trim,
    LacquerRule? rule,
    double? polish,
    LacquerGrain? grain,
    LacquerInlay? inlay,
    LacquerStep? step,
    LacquerPitch? pitch,
    LacquerMount? mount,
    LacquerStructure? structure,
  }) => LacquerOrnament(
    frame: frame ?? this.frame,
    trim: trim ?? this.trim,
    rule: rule ?? this.rule,
    polish: polish ?? this.polish,
    grain: grain ?? this.grain,
    inlay: inlay ?? this.inlay,
    step: step ?? this.step,
    pitch: pitch ?? this.pitch,
    mount: mount ?? this.mount,
    structure: structure ?? this.structure,
  );

  /// Between [a] and [b] at [t]: the polish and the trim's inset move; the
  /// other layers switch half way.
  static LacquerOrnament lerp(LacquerOrnament a, LacquerOrnament b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return LacquerOrnament(
      frame: s.frame,
      trim: LacquerTrim.lerp(a.trim, b.trim, t),
      rule: s.rule,
      polish: a.polish + (b.polish - a.polish) * t,
      grain: s.grain,
      inlay: s.inlay,
      step: s.step,
      pitch: s.pitch,
      mount: s.mount,
      structure: s.structure,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerOrnament &&
      other.frame == frame &&
      other.trim == trim &&
      other.rule == rule &&
      other.polish == polish &&
      other.grain == grain &&
      other.inlay == inlay &&
      other.step == step &&
      other.pitch == pitch &&
      other.mount == mount &&
      other.structure == structure;

  @override
  int get hashCode => Object.hash(
    frame,
    trim,
    rule,
    polish,
    grain,
    inlay,
    step,
    pitch,
    mount,
    structure,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerFrame>('frame', frame))
      ..add(DiagnosticsProperty<LacquerTrim>('trim', trim))
      ..add(EnumProperty<LacquerRule>('rule', rule))
      ..add(DoubleProperty('polish', polish))
      ..add(EnumProperty<LacquerGrain>('grain', grain))
      ..add(
        EnumProperty<LacquerInlay>(
          'inlay',
          inlay,
          defaultValue: LacquerInlay.brass,
        ),
      )
      ..add(
        EnumProperty<LacquerStep>(
          'step',
          step,
          defaultValue: LacquerStep.setback,
        ),
      )
      ..add(
        EnumProperty<LacquerPitch>(
          'pitch',
          pitch,
          defaultValue: LacquerPitch.open,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMount>(
          'mount',
          mount,
          defaultValue: LacquerMount.none,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerStructure>(
          'structure',
          structure,
          defaultValue: LacquerStructure.standard,
        ),
      );
  }
}

/// Lacquer's theme: its colours, type, shapes and each part's style.
@immutable
class LacquerThemeData with Diagnosticable {
  /// Every setting given.
  LacquerThemeData({
    required this.colors,
    LacquerTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.toggleStyle,
    this.chipStyle,
    this.tagStyle,
    this.tabStyle,
    this.listTileStyle,
    this.cardStyle,
    this.sectionHeaderStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.sliderStyle,
    this.progressStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.menuStyle,
    this.commandPaletteStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.hoverCardStyle,
    this.sheetStyle,
    this.panelStyle,
    this.bannerStyle,
    this.statusViewStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.calendarStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.dividerStyle,
    this.disclosureStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.treeStyle,
    this.timelineStyle,
    this.chartStyle,
    this.ornament = LacquerOrnament.full,
    this.metrics = LacquerMetrics.standard,
    this.motion = LacquerMotion.standard,
    this.glyphs = lucide,
    this.extensions = RawThemeExtensions.empty,
    this.merges = const LacquerMerges(),
  }) : textTheme = textTheme ?? LacquerTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// Laque noire in light mode.
  factory LacquerThemeData.light({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.light, density: density);

  /// Laque noire in dark mode: the look's first theme.
  factory LacquerThemeData.dark({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.dark, density: density);

  /// [brightness]'s Laque noire.
  factory LacquerThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.dark
      ? LacquerThemeData.dark(density: density)
      : LacquerThemeData.light(density: density);

  /// Laque noire, Lacquer's own lacquer, as ui_core's [RawNamedPalette],
  /// for an app's palette picker beside its own: its swatches are its
  /// background, its brass and its red lacquer, in light and dark mode.
  /// [LacquerThemeData.fromPalette] gives its theme, as [LacquerThemeData.of]
  /// does.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'noire',
    label: 'Laque noire',
    swatches: [Color(0xFFEFE5D1), Color(0xFF866529), Color(0xFF982C1C)],
    darkSwatches: [Color(0xFF0C0B0A), Color(0xFFC9A35B), Color(0xFFB23A24)],
  );

  /// [palette]'s theme for [brightness]. [defaultPalette] is Laque noire; an
  /// app's own palette gives its first swatch the background's job (the page's
  /// lacquer, whose hue and tone carry the cards, the dialogs and the
  /// hairlines), its second the brass's and its third the red lacquer's
  /// (the main action's fill), each in light and dark mode, kept readable as
  /// [LacquerColors.from] keeps them.
  ///
  /// ```dart
  /// const indigo = RawNamedPalette(
  ///   id: 'indigo',
  ///   label: 'Indigo',
  ///   swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  ///   darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
  /// );
  /// final theme = LacquerThemeData.fromPalette(indigo, Brightness.dark);
  /// ```
  factory LacquerThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    if (palette == defaultPalette) {
      return LacquerThemeData(
        colors: brightness == Brightness.dark
            ? LacquerColors.dark
            : LacquerColors.light,
        density: density,
        shapeScheme: shapeScheme,
        ornament: ornament,
      );
    }
    final inks = palette.swatchesFor(brightness);
    return LacquerThemeData(
      colors: LacquerColors.from(
        brightness: brightness,
        background: inks.isEmpty ? null : inks[0],
        metal: inks.length > 1 ? inks[1] : null,
        lacquer: inks.length > 2 ? inks[2] : null,
      ),
      density: density,
      shapeScheme: shapeScheme,
      ornament: ornament,
    );
  }

  /// A brand's Lacquer: its page in [background], its brass in [metal] and its
  /// main action in [lacquer] ([LacquerColors.from]), its text in [text]
  /// when given, its titles and amounts in [display] when given
  /// ([LacquerTextTheme.from]). The inlay, the Deco cut, the overlays and the
  /// lacquer's roles stay the look's.
  ///
  /// ```dart
  /// LacquerThemeData.from(brightness: Brightness.dark, metal: const Color(0xFFB0A080), text: const RawTypeface(family: 'Georgia'))
  /// ```
  factory LacquerThemeData.from({
    required Brightness brightness,
    Color? background,
    Color? metal,
    Color? lacquer,
    RawTypeface? text,
    RawTypeface? display,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    final colors = LacquerColors.from(
      brightness: brightness,
      background: background,
      metal: metal,
      lacquer: lacquer,
    );
    return LacquerThemeData(
      colors: colors,
      textTheme: text == null && display == null
          ? null
          : LacquerTextTheme.from(colors, text: text, display: display),
      density: density,
      shapeScheme: shapeScheme,
      ornament: ornament,
    );
  }

  /// Lacquer's shapes: Deco corners step and never round, so small parts
  /// stay square to a hair (1 and 2) and are never stepped; cards, dialogs
  /// and sheets step twice at each corner, alike on all four, their cut the
  /// medium step (12: two steps of 6) and the large (16: two of 8). No
  /// depth is opened.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 1,
      small: 2,
      medium: 12,
      large: 16,
      extraLarge: 18,
    ),
    stroke: 1,
  );

  /// The ranges Lacquer's own schemes keep: one corner style (round, at a
  /// hair on small parts; the larger parts step), each step in a narrow
  /// band, the stroke between a hairline and a line and a half. Never
  /// applied: any scheme is drawn as given, and `shapeRanges.describe` lists
  /// what lies outside them.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    styles: {RawCornerStyle.round},
    extraSmall: RawBand(0, 4),
    small: RawBand(0, 6),
    medium: RawBand(6, 14),
    large: RawBand(8, 18),
    extraLarge: RawBand(10, 22),
    stroke: RawBand(1, 1.5),
  );

  /// The lacquer.
  final LacquerColors colors;

  /// The type.
  final LacquerTextTheme textTheme;

  /// How tight the parts sit.
  final RawDensity density;

  /// The shapes, as given.
  final RawShapeScheme shapeScheme;

  /// The lacquer button's style.
  final LacquerStyle? buttonStyle;

  /// The brass primary button's style.
  final LacquerStyle? primaryButtonStyle;

  /// The text button's style.
  final LacquerStyle? textButtonStyle;

  /// The icon button's style.
  final LacquerStyle? iconButtonStyle;

  /// The text field's style.
  final LacquerStyle? textFieldStyle;

  /// The select's style.
  final LacquerStyle? selectStyle;

  /// The checkbox's, radio's and switch's style ([LacquerSwitch.style]).
  final LacquerStyle? toggleStyle;

  /// The chip's style.
  final LacquerStyle? chipStyle;

  /// The cartouche tag's style ([LacquerTag.style]).
  final LacquerStyle? tagStyle;

  /// The tab's and segment's style ([LacquerTabBar.style],
  /// [LacquerSegmentedButton.style]).
  final LacquerStyle? tabStyle;

  /// The list row's style.
  final LacquerStyle? listTileStyle;

  /// The card's style.
  final LacquerStyle? cardStyle;

  /// The section header's style.
  final LacquerStyle? sectionHeaderStyle;

  /// The top bar's style.
  final LacquerStyle? appBarStyle;

  /// The navigation's style: `fill` the bar's, the rail's and the side
  /// column's background, `edge` the rule beside it, `foreground` a place's
  /// text and glyph at rest (the current one stays on its lacquer plaque),
  /// `textStyle` over its text.
  final LacquerStyle? navigationStyle;

  /// The dialog's and sheet's style.
  final LacquerStyle? dialogStyle;

  /// The toast's style.
  final LacquerStyle? toastStyle;

  /// The slider's and the range slider's style ([LacquerSlider.style]).
  final LacquerStyle? sliderStyle;

  /// The progress bar's style ([LacquerProgressBar.style]).
  final LacquerStyle? progressStyle;

  /// The checkbox's style ([LacquerCheckbox]).
  final LacquerStyle? checkboxStyle;

  /// The radio's style ([LacquerRadio]).
  final LacquerStyle? radioStyle;

  /// The switch's style ([LacquerSwitch]).
  final LacquerStyle? switchStyle;

  /// A menu's panel and rows ([LacquerMenu], the context menu, the menu bar's menus).
  final LacquerStyle? menuStyle;

  /// The command palette's style ([LacquerCommandPalette]).
  final LacquerStyle? commandPaletteStyle;

  /// The popover's style ([LacquerPopover]).
  final LacquerStyle? popoverStyle;

  /// The tooltip's style ([LacquerTooltip]).
  final LacquerStyle? tooltipStyle;

  /// The hover card's style ([LacquerHoverCard]).
  final LacquerStyle? hoverCardStyle;

  /// The bottom and the side sheet's style ([LacquerSheet]).
  final LacquerStyle? sheetStyle;

  /// The Deco panel a dialog and a sheet stand on ([LacquerPanel]).
  final LacquerStyle? panelStyle;

  /// The banner's style ([LacquerBanner]).
  final LacquerStyle? bannerStyle;

  /// The status view's style ([LacquerStatusView]).
  final LacquerStyle? statusViewStyle;

  /// The table's style ([LacquerTable]).
  final LacquerStyle? tableStyle;

  /// The data table's style ([LacquerDataTable]).
  final LacquerStyle? dataTableStyle;

  /// The calendar's style ([LacquerCalendar]).
  final LacquerStyle? calendarStyle;

  /// The avatar's style ([LacquerAvatar]).
  final LacquerStyle? avatarStyle;

  /// The badge's style ([LacquerBadge]).
  final LacquerStyle? badgeStyle;

  /// The divider's style ([LacquerDivider]).
  final LacquerStyle? dividerStyle;

  /// The disclosure's style ([LacquerDisclosure]).
  final LacquerStyle? disclosureStyle;

  /// The breadcrumb's style ([LacquerBreadcrumb]).
  final LacquerStyle? breadcrumbStyle;

  /// The pagination's style ([LacquerPagination]).
  final LacquerStyle? paginationStyle;

  /// The tree's style ([LacquerTree]).
  final LacquerStyle? treeStyle;

  /// The timeline's style ([LacquerTimeline]).
  final LacquerStyle? timelineStyle;

  /// The charts' style ([LacquerLineChart], [LacquerAreaChart], [LacquerBarChart], [LacquerPieChart]).
  final LacquerStyle? chartStyle;

  /// How much of the look's ornament it wears ([LacquerOrnament.full] by
  /// default; [LacquerOrnament.quiet] and [LacquerOrnament.plain] tune it
  /// down).
  final LacquerOrnament ornament;

  /// The measures the parts keep: a control's height, a chip's, the
  /// toggles' plates, the inlay's inset ([LacquerMetrics.standard] by
  /// default).
  final LacquerMetrics metrics;

  /// The springs every state change moves on ([LacquerMotion.standard] by
  /// default; [LacquerMotion.off] lands every part at once).
  final LacquerMotion motion;

  /// The glyphs the parts draw by role (a close, the chevrons, a check, a
  /// field's search mark): Lucide's by default ([lucide]). `glyphs.merge`
  /// swaps a few; any widget can draw a role.
  ///
  /// ```dart
  /// LacquerThemeData.dark().copyWith(glyphs: LacquerThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// An app's own values riding on the theme, read with [extension].
  final RawThemeExtensions extensions;

  /// How each kind of part relates to the frame it stands in
  /// ([LacquerMerge]): every part steps its ornament and outline down for
  /// the frame's unless given. A [LacquerMergeScope] stands over it.
  ///
  /// ```dart
  /// LacquerThemeData.light().copyWith(
  ///   merges: const LacquerMerges(byKind: {LacquerButton: LacquerMerge.separate}),
  /// )
  /// ```
  final LacquerMerges merges;

  /// The extension of type [T] given in [extensions], or null:
  /// `LacquerTheme.of(context).extension<Brand>()` finds an app's `Brand`.
  T? extension<T>() => extensions.get<T>();

  /// Lacquer's glyphs: Lucide's, by role.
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
    LacquerGlyph.invalid: LucideIcons.triangleAlert,
    LacquerGlyph.empty: LucideIcons.inbox,
    LacquerGlyph.image: LucideIcons.image,
    LacquerGlyph.dateRange: LucideIcons.calendarRange,
    LacquerGlyph.browse: LucideIcons.folderOpen,
    LacquerGlyph.file: LucideIcons.file,
    LacquerGlyph.pull: LucideIcons.arrowDown,
  });

  /// Where a card's, a dialog's and a sheet's ornament lives: its border
  /// ([ornament]'s frame).
  LacquerFrame get frame => ornament.frame;

  /// How much line work a small part's border carries ([ornament]'s trim).
  LacquerTrim get trim => ornament.trim;

  /// The stroke the inlay and the hairlines draw at.
  double get stroke => shapeScheme.stroke ?? 1;

  /// A copy with the given settings.
  LacquerThemeData copyWith({
    LacquerColors? colors,
    LacquerTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerStyle? buttonStyle,
    LacquerStyle? primaryButtonStyle,
    LacquerStyle? textButtonStyle,
    LacquerStyle? iconButtonStyle,
    LacquerStyle? textFieldStyle,
    LacquerStyle? selectStyle,
    LacquerStyle? toggleStyle,
    LacquerStyle? chipStyle,
    LacquerStyle? tagStyle,
    LacquerStyle? tabStyle,
    LacquerStyle? listTileStyle,
    LacquerStyle? cardStyle,
    LacquerStyle? sectionHeaderStyle,
    LacquerStyle? appBarStyle,
    LacquerStyle? navigationStyle,
    LacquerStyle? dialogStyle,
    LacquerStyle? toastStyle,
    LacquerStyle? sliderStyle,
    LacquerStyle? progressStyle,
    LacquerStyle? checkboxStyle,
    LacquerStyle? radioStyle,
    LacquerStyle? switchStyle,
    LacquerStyle? menuStyle,
    LacquerStyle? commandPaletteStyle,
    LacquerStyle? popoverStyle,
    LacquerStyle? tooltipStyle,
    LacquerStyle? hoverCardStyle,
    LacquerStyle? sheetStyle,
    LacquerStyle? panelStyle,
    LacquerStyle? bannerStyle,
    LacquerStyle? statusViewStyle,
    LacquerStyle? tableStyle,
    LacquerStyle? dataTableStyle,
    LacquerStyle? calendarStyle,
    LacquerStyle? avatarStyle,
    LacquerStyle? badgeStyle,
    LacquerStyle? dividerStyle,
    LacquerStyle? disclosureStyle,
    LacquerStyle? breadcrumbStyle,
    LacquerStyle? paginationStyle,
    LacquerStyle? treeStyle,
    LacquerStyle? timelineStyle,
    LacquerStyle? chartStyle,
    LacquerOrnament? ornament,
    LacquerMetrics? metrics,
    LacquerMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    LacquerMerges? merges,
  }) => LacquerThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : LacquerTextTheme.from(
                colors,
                text: this.textTheme.typeface,
                display: this.textTheme.displayTypeface,
              )),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    hoverCardStyle: hoverCardStyle ?? this.hoverCardStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    panelStyle: panelStyle ?? this.panelStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    ornament: ornament ?? this.ornament,
    metrics: metrics ?? this.metrics,
    motion: motion ?? this.motion,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    merges: merges ?? this.merges,
  );

  List<Object?> get _styles => [
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    toggleStyle,
    chipStyle,
    tagStyle,
    tabStyle,
    listTileStyle,
    cardStyle,
    sectionHeaderStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    sliderStyle,
    progressStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    menuStyle,
    commandPaletteStyle,
    popoverStyle,
    tooltipStyle,
    hoverCardStyle,
    sheetStyle,
    panelStyle,
    bannerStyle,
    statusViewStyle,
    tableStyle,
    dataTableStyle,
    calendarStyle,
    avatarStyle,
    badgeStyle,
    dividerStyle,
    disclosureStyle,
    breadcrumbStyle,
    paginationStyle,
    treeStyle,
    timelineStyle,
    chartStyle,
  ];

  /// Between [a] and [b] at [t]: colours, type and shapes move; each
  /// part's style switches half way.
  static LacquerThemeData lerp(
    LacquerThemeData a,
    LacquerThemeData b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return LacquerThemeData(
      colors: LacquerColors.lerp(a.colors, b.colors, t),
      textTheme: LacquerTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: s.density,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      buttonStyle: s.buttonStyle,
      primaryButtonStyle: s.primaryButtonStyle,
      textButtonStyle: s.textButtonStyle,
      iconButtonStyle: s.iconButtonStyle,
      textFieldStyle: s.textFieldStyle,
      selectStyle: s.selectStyle,
      toggleStyle: s.toggleStyle,
      chipStyle: s.chipStyle,
      tagStyle: s.tagStyle,
      tabStyle: s.tabStyle,
      listTileStyle: s.listTileStyle,
      cardStyle: s.cardStyle,
      sectionHeaderStyle: s.sectionHeaderStyle,
      appBarStyle: s.appBarStyle,
      navigationStyle: s.navigationStyle,
      dialogStyle: s.dialogStyle,
      toastStyle: s.toastStyle,
      sliderStyle: s.sliderStyle,
      progressStyle: s.progressStyle,
      checkboxStyle: s.checkboxStyle,
      radioStyle: s.radioStyle,
      switchStyle: s.switchStyle,
      menuStyle: s.menuStyle,
      commandPaletteStyle: s.commandPaletteStyle,
      popoverStyle: s.popoverStyle,
      tooltipStyle: s.tooltipStyle,
      hoverCardStyle: s.hoverCardStyle,
      sheetStyle: s.sheetStyle,
      panelStyle: s.panelStyle,
      bannerStyle: s.bannerStyle,
      statusViewStyle: s.statusViewStyle,
      tableStyle: s.tableStyle,
      dataTableStyle: s.dataTableStyle,
      calendarStyle: s.calendarStyle,
      avatarStyle: s.avatarStyle,
      badgeStyle: s.badgeStyle,
      dividerStyle: s.dividerStyle,
      disclosureStyle: s.disclosureStyle,
      breadcrumbStyle: s.breadcrumbStyle,
      paginationStyle: s.paginationStyle,
      treeStyle: s.treeStyle,
      timelineStyle: s.timelineStyle,
      chartStyle: s.chartStyle,
      ornament: LacquerOrnament.lerp(a.ornament, b.ornament, t),
      metrics: LacquerMetrics.lerp(a.metrics, b.metrics, t),
      motion: LacquerMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      merges: s.merges,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.ornament == ornament &&
      other.metrics == metrics &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.merges == merges &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    ornament,
    metrics,
    motion,
    glyphs,
    extensions,
    merges,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerColors>('colors', colors))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<LacquerOrnament>('ornament', ornament))
      ..add(
        DiagnosticsProperty<LacquerMetrics>(
          'metrics',
          metrics,
          defaultValue: LacquerMetrics.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMotion>(
          'motion',
          motion,
          defaultValue: LacquerMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>('glyphs', glyphs, defaultValue: lucide),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMerges>(
          'merges',
          merges,
          defaultValue: const LacquerMerges(),
        ),
      );
  }
}

/// Lacquer's own glyph roles, beside ui_core's shared ones ([RawGlyph]):
/// each drawn by [LacquerThemeData.glyphs] like the rest.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(glyphs: LacquerThemeData.lucide.merge(RawGlyphs({LacquerGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class LacquerGlyph {
  /// A field's mark beside its error: Lucide's triangle alert.
  static const RawGlyph invalid = RawGlyph('lacquer.invalid');

  /// An empty status view's mark: Lucide's inbox.
  static const RawGlyph empty = RawGlyph('lacquer.empty');

  /// An image's mark while it has none: Lucide's image.
  static const RawGlyph image = RawGlyph('lacquer.image');

  /// A date range field's mark: Lucide's calendar range.
  static const RawGlyph dateRange = RawGlyph('lacquer.dateRange');

  /// A file drop's choose button: Lucide's open folder.
  static const RawGlyph browse = RawGlyph('lacquer.browse');

  /// A chosen file's mark in a file drop: Lucide's file.
  static const RawGlyph file = RawGlyph('lacquer.file');

  /// A pull to refresh's arrow while it is pulled: Lucide's arrow down.
  static const RawGlyph pull = RawGlyph('lacquer.pull');
}

/// [glyph] as the theme's [LacquerThemeData.glyphs] draw it, at [size] in
/// [color] when given, else in the `IconTheme` around it.
///
/// ```dart
/// lacquerGlyph(context, RawGlyph.close, size: 18)
/// ```
Widget lacquerGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) => LacquerTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

/// Puts a [LacquerThemeData] over [child]: the lacquer, the type, the
/// spacing, the tap targets and the selection colours.
///
/// ```dart
/// LacquerTheme(data: LacquerThemeData.dark(), child: page)
/// ```
class LacquerTheme extends StatelessWidget {
  /// Installs [data] over [child].
  const LacquerTheme({super.key, required this.data, required this.child});

  /// The theme.
  final LacquerThemeData data;

  /// What wears it.
  final Widget child;

  /// Lacquer's tap targets: 40 on touch, 24 under a mouse.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final LacquerThemeData _fallback = LacquerThemeData.dark();

  /// The theme above [context], or Laque noire in dark mode when there is none.
  /// Right to left, its text is set without tracking
  /// ([LacquerTextTheme.untracked]).
  static LacquerThemeData of(BuildContext context) =>
      maybeOf(context) ?? _directed(context, _fallback);

  /// The theme above [context], or null. Right to left, its text is set
  /// without tracking ([LacquerTextTheme.untracked]).
  static LacquerThemeData? maybeOf(BuildContext context) {
    final data = context
        .dependOnInheritedWidgetOfExactType<_InheritedLacquerTheme>()
        ?.theme
        .data;
    return data == null ? null : _directed(context, _inlaid(data));
  }

  static final Expando<LacquerThemeData> _untracked = Expando();
  static final Expando<LacquerThemeData> _inlays = Expando();

  // [data] with its ornament's inlay as its metal: the given metal for
  // brass, the inlay's tone otherwise, as LacquerColors.from(metal:) takes
  // one: the inlaid lines, the metal as words and marks, and the words on a
  // metal fill one of the look's own.
  static LacquerThemeData _inlaid(LacquerThemeData data) {
    final c = data.colors;
    final tone = data.ornament.inlay.toneFor(c.brightness);
    if (tone == null) return data;
    return _inlays[data] ??= data.copyWith(
      colors: c.copyWith(
        metal: tone,
        accent: tone,
        onMetal: RawPalette.mostReadable(
          [
            c.onMetal,
            c.brightness == Brightness.dark
                ? LacquerColors.light.onMetal
                : LacquerColors.dark.onMetal,
          ],
          on: [tone],
        ),
      ),
    );
  }

  // [data] as the words read in [context]: right to left, untracked.
  static LacquerThemeData _directed(
    BuildContext context,
    LacquerThemeData data,
  ) => Directionality.maybeOf(context) == TextDirection.rtl
      ? _untracked[data] ??= data.copyWith(textTheme: data.textTheme.untracked)
      : data;

  @override
  Widget build(BuildContext context) {
    final colors = _inlaid(data).colors;
    Widget under = _InheritedLacquerTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          targets: tapTargets,
          child: DefaultSelectionStyle(
            cursorColor: colors.metal,
            selectionColor: colors.metal.withValues(alpha: 0.32),
            child: IconTheme(
              data: IconThemeData(color: colors.text, size: 20),
              child: DefaultTextStyle(
                style: data.textTheme.body,
                child: RawTypefaceScope.merge(
                  typefaces: [
                    data.textTheme.typeface,
                    data.textTheme.displayTypeface,
                  ],
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return under;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerThemeData>('data', data));
  }
}

class _InheritedLacquerTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedLacquerTheme({required this.theme, required super.child});

  final LacquerTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      LacquerTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedLacquerTheme old) =>
      theme.data != old.theme.data;
}

/// [LacquerTheme] that moves to a new [data] on a calm spring (dark to
/// light, one lacquer to another); at once under Reduce Motion.
///
/// ```dart
/// AnimatedLacquerTheme(data: LacquerThemeData.fromPalette(palette, Brightness.dark), child: page)
/// ```
class AnimatedLacquerTheme extends StatefulWidget {
  /// Moves to [data] whenever it changes.
  const AnimatedLacquerTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme to arrive at.
  final LacquerThemeData data;

  /// What wears it.
  final Widget child;

  @override
  State<AnimatedLacquerTheme> createState() => _AnimatedLacquerThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerThemeData>('data', data));
  }
}

class _AnimatedLacquerThemeState extends State<AnimatedLacquerTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late LacquerThemeData _from = widget.data;
  late LacquerThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedLacquerTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = LacquerThemeData.lerp(_from, _to, _t.value);
    _to = widget.data;
    if (rawReduceMotionOf(context)) {
      _t.value = 1;
      return;
    }
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(
          dampingRatio: _to.motion.themeSpring.dampingRatio,
          stiffness: _to.motion.themeSpring.stiffness,
        ),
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
    builder: (context, child) => LacquerTheme(
      data: _t.value >= 1 ? _to : LacquerThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads Lacquer's theme from a [BuildContext].
extension LacquerThemeContext on BuildContext {
  /// [LacquerTheme.of] this context.
  LacquerThemeData get lacquerTheme => LacquerTheme.of(this);
}
