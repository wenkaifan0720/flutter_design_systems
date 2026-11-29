/// Lacquer's theme: its six lacquers (each by night and by day), its type,
/// its shapes on ui_core's scheme, its springs and the [LacquerTheme] every
/// app installs once in its `builder:`.
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'page_transitions.dart';

/// How one part of Lacquer looks, as Material's `ButtonStyle` is: every slot
/// a `WidgetStateProperty`, read from a part's `style:` first, then from
/// its component theme on [LacquerThemeData], then from the look's own.
///
/// ```dart
/// const LacquerStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)))
/// ```
typedef LacquerStyle = RawStyle;

/// How tight the parts sit: ui_core's density.
typedef LacquerDensity = RawDensity;

/// The contrast between two colours, 1 to 21.
double lacquerContrast(Color a, Color b) => RawPalette.contrastRatio(a, b);

/// One lacquer's colours by night or by day: the lacquer itself (the
/// ground, the surfaces, the sunk field), the brass inlaid in it as line,
/// the lacquer fill that marks a choice, and the inks that sit on plain
/// lacquer. Eggshell, shagreen and ebony are the same materials in every
/// lacquer ([eggshell], [shagreen], [ebony]).
///
/// Brass is the line; red lacquer, eggshell and shagreen are fills, never
/// lines. Words always sit on plain lacquer or on a flat fill that reads
/// 4.5:1; no ornament or pattern stands behind them.
@immutable
class LacquerColors with Diagnosticable {
  /// Every colour given.
  const LacquerColors({
    required this.brightness,
    required this.ground,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkDisabled,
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
  }) : _eggshellOverride = eggshell,
       _ebonyOverride = ebony;

  /// Laque noire, black lacquer, by night: the look's default.
  static const LacquerColors dark = LacquerColors(
    brightness: Brightness.dark,
    ground: Color(0xFF0C0B0A),
    surface: Color(0xFF15120F),
    raised: Color(0xFF1F1A15),
    sunk: Color(0xFF080707),
    line: Color(0xFF2C251D),
    lineStrong: Color(0xFF8C6A2E),
    ink: Color(0xFFEFE7D7),
    inkMuted: Color(0xFFB9AB94),
    inkDisabled: Color(0xFF5F574D),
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
  );

  /// Laque noire by day: sycamore and ivory veneer, ebony and brass
  /// stringing, the main action in red lacquer.
  static const LacquerColors light = LacquerColors(
    brightness: Brightness.light,
    ground: Color(0xFFEFE5D1),
    surface: Color(0xFFF8F2E5),
    raised: Color(0xFFFCF8EF),
    sunk: Color(0xFFFBF7EE),
    line: Color(0xFFD9CBB0),
    lineStrong: Color(0xFF866529),
    ink: Color(0xFF1C1510),
    inkMuted: Color(0xFF5A4B3B),
    inkDisabled: Color(0xFF9A8F80),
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
  );

  /// The lacquer [name] (one of [LacquerThemeData.presets]) by
  /// [brightness].
  ///
  /// ```dart
  /// LacquerColors.preset('galuchat', Brightness.dark)
  /// ```
  factory LacquerColors.preset(String name, Brightness brightness) {
    final pair = _lacquers[name] ?? _lacquers['noire']!;
    return brightness == Brightness.dark ? pair.$1 : pair.$2;
  }

  /// A brand's lacquer: Laque noire's (or [base]'s) with its brass in [metal]
  /// and its readable brass ink derived from it for the ground. The brass is
  /// toned only where it must be to hold 3:1 on the lacquer and 4.5:1 under
  /// its words ([onMetal]): a navy brand's brass is lighter by night.
  ///
  /// ```dart
  /// LacquerColors.from(brightness: Brightness.dark, metal: const Color(0xFFB0A080))
  /// ```
  factory LacquerColors.from({
    required Brightness brightness,
    Color? metal,
    String base = 'noire',
  }) {
    final c = LacquerColors.preset(base, brightness);
    if (metal == null) return c;
    final grounds = [c.ground, c.surface, c.raised];
    // The brand's brass, toned only as far as brass must hold: 3:1 as a
    // mark on the lacquer (a line, a knob, a disclosure's chevron) and 4.5:1
    // under its own words as a fill ([onMetal]).
    final brass = RawPalette.readableTone(
      RawPalette.readableTone(metal, on: grounds, ratio: 3),
      on: [c.onMetal],
    );
    final accent = RawPalette.readableTone(metal, on: grounds);
    return c.copyWith(metal: brass, accent: accent);
  }

  /// Night or day.
  final Brightness brightness;

  /// The page: the lacquer itself.
  final Color ground;

  /// A card's, a list's and a bar's lacquer.
  final Color surface;

  /// A dialog's, a sheet's, a menu's and a toast's lacquer, a step up.
  final Color raised;

  /// The sunk well of a field, a checkbox and a switch's track.
  final Color sunk;

  /// A hairline between rows.
  final Color line;

  /// An empty control's rim: 3:1 or more on its lacquer.
  final Color lineStrong;

  /// Words.
  final Color ink;

  /// Second words: a row's detail, a field's hint.
  final Color inkMuted;

  /// Words of a part that is off.
  final Color inkDisabled;

  /// The face of a part that is off.
  final Color disabled;

  /// Brass as words and marks on the lacquer (a text button, a current
  /// tab): 4.5:1 or more on [ground].
  final Color accent;

  /// The brass inlaid in the lacquer: lines, stringing, knobs and rules,
  /// and by night the main action's fill. A warm brass in every lacquer.
  final Color metal;

  /// The lacquer that marks a choice: the selected tab's plaque, the
  /// chosen radio's cabochon, and by day the main action's fill. A red in
  /// every lacquer, cut to its ground (vermilion, crimson, cinnabar, a
  /// rose red, brick, Chinese red), its words light or dark as the red
  /// needs. A fill, never a line: 3:1 or more on [surface].
  final Color lacquer;

  /// Words on [lacquer]: 4.5:1 or more.
  final Color onLacquer;

  /// News.
  final Color info;

  /// Done.
  final Color success;

  /// Take care.
  final Color warning;

  /// A loss and an error's words.
  final Color danger;

  /// Words on [danger].
  final Color onDanger;

  /// Whether this is the night lacquer.
  bool get isNight => brightness == Brightness.dark;

  /// Words on a brass fill (the primary button, a chosen chip): 4.5:1 or
  /// more over the fill's middle.
  Color get onMetal =>
      isNight ? const Color(0xFF1A120A) : const Color(0xFFFFF7E8);

  /// The line on [lacquer] (a chosen tab's arch, a chosen segment's pins):
  /// the light brass, or the words' colour on lacquer where the light brass
  /// stands too close to it (lapis by day). 3:1 or more.
  Color get lineOnLacquer =>
      _ratio(metalLight, lacquer) >= 3 ? metalLight : onLacquer;

  static double _ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
  }

  /// The brass fill's lit top.
  Color get metalLight =>
      Color.lerp(const Color(0xFFFFFFFF), metal, isNight ? 0.55 : 0.78)!;

  /// The brass fill's shaded foot.
  Color get metalDark =>
      Color.lerp(const Color(0xFF000000), metal, isNight ? 0.8 : 0.82)!;

  /// The slim brass line inlaid 3 px inside a lacquer part.
  Color get inlay => metal.withValues(alpha: 0.5);

  /// The slim line inlaid 3 px inside a brass part: deep lacquer by night;
  /// by day, where the brass is deep, the light words' colour, so it holds
  /// 3:1 across the fill as the words do.
  Color get inlayOnMetal => isNight
      ? const Color(0xFF120C08).withValues(alpha: 0.55)
      : onMetal.withValues(alpha: 0.85);

  /// The polish a focused field lays in its well: a quiet state layer,
  /// under 3:1 by design (the field's inlaid trim carries the contrast).
  Color get wash =>
      isNight ? metal : Color.lerp(metal, const Color(0xFFF0B93C), 0.55)!;

  /// The fill a chosen row stands on: a step up from the lacquer by night,
  /// a step down from it by day, so an eggshell monogram on it always reads
  /// against it.
  Color get chosen => isNight ? raised : Color.lerp(ground, ink, 0.08)!;

  /// Eggshell ivory: the mosaic band at a card's foot and a chosen row's
  /// monogram tile. A flat fill under a glyph at most; its mosaic is never
  /// behind words.
  Color get eggshell =>
      _eggshellOverride ??
      (isNight ? const Color(0xFFECE3CF) : const Color(0xFFF6F0E2));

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
      : isNight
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
  Color get shagreen =>
      isNight ? const Color(0xFF7FA08A) : const Color(0xFF4B6C58);

  /// Macassar ebony: a switch that is off, the band under the app bar.
  Color get ebony =>
      _ebonyOverride ??
      (isNight ? const Color(0xFF1B130D) : const Color(0xFF1C1510));

  /// The ebony's grain, a shade lighter than [ebony].
  Color get ebonyGrain => _ebonyOverride != null
      ? Color.lerp(_ebonyOverride, metal, 0.16)!
      : isNight
      ? const Color(0xFF3A2718)
      : const Color(0xFF3D2A1B);

  /// The vermilion seal set at a field's end on an error.
  Color get seal => isNight ? const Color(0xFFB8402C) : const Color(0xFFA8321F);

  /// The chosen radio's cabochon, cut from [lacquer]: its light and dark.
  (Color, Color) get stone => (
    Color.lerp(lacquer, const Color(0xFFFFFFFF), 0.38)!,
    Color.lerp(lacquer, const Color(0xFF000000), 0.42)!,
  );

  /// A destructive button's fill and words: oxblood, by day deeper than
  /// the lacquer a main action wears, so Remove never reads as Save.
  (Color, Color) get dangerFill => isNight
      ? (const Color(0xFF8F2A1C), const Color(0xFFFFF4EE))
      : (Color.lerp(danger, const Color(0xFF000000), 0.38)!, onDanger);

  /// The veil under a dialog or a sheet.
  Color get scrim =>
      isNight ? const Color(0xA8000000) : ink.withValues(alpha: 0.42);

  /// The glint across a large surface's top.
  Color get sheen =>
      isNight ? const Color(0x0BFFF5E6) : const Color(0x8CFFFFFF);

  /// A copy with the given colours.
  LacquerColors copyWith({
    Color? ground,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? line,
    Color? lineStrong,
    Color? ink,
    Color? inkMuted,
    Color? inkDisabled,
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
  }) => LacquerColors(
    brightness: brightness,
    ground: ground ?? this.ground,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    sunk: sunk ?? this.sunk,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkDisabled: inkDisabled ?? this.inkDisabled,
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
  );

  /// Between [a] and [b] at [t].
  static LacquerColors lerp(LacquerColors a, LacquerColors b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return LacquerColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      ground: l(a.ground, b.ground),
      surface: l(a.surface, b.surface),
      raised: l(a.raised, b.raised),
      sunk: l(a.sunk, b.sunk),
      line: l(a.line, b.line),
      lineStrong: l(a.lineStrong, b.lineStrong),
      ink: l(a.ink, b.ink),
      inkMuted: l(a.inkMuted, b.inkMuted),
      inkDisabled: l(a.inkDisabled, b.inkDisabled),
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
    );
  }

  List<Object?> get _all => [
    brightness,
    ground,
    surface,
    raised,
    sunk,
    line,
    lineStrong,
    ink,
    inkMuted,
    inkDisabled,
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
      ..add(ColorProperty('ground', ground))
      ..add(ColorProperty('metal', metal))
      ..add(ColorProperty('ink', ink));
  }
}

const Map<String, (LacquerColors, LacquerColors)> _lacquers = {
  'noire': (LacquerColors.dark, LacquerColors.light),
  'rouge': (
    LacquerColors(
      brightness: Brightness.dark,
      ground: Color(0xFF360E09),
      surface: Color(0xFF44130D),
      raised: Color(0xFF521911),
      sunk: Color(0xFF2A0A06),
      line: Color(0xFF6A2A1E),
      lineStrong: Color(0xFFC79F5C),
      ink: Color(0xFFF7ECDE),
      inkMuted: Color(0xFFDCC2AD),
      inkDisabled: Color(0xFF8E6356),
      disabled: Color(0xFF4F1D16),
      accent: Color(0xFFE8CC92),
      metal: Color(0xFFD4B06A),
      lacquer: Color(0xFFE0653F),
      onLacquer: Color(0xFF2A0D08),
      info: Color(0xFFA9C6F2),
      success: Color(0xFFA8D0B0),
      warning: Color(0xFFF0C272),
      danger: Color(0xFFFFB3A3),
      onDanger: Color(0xFF2A0A06),
      eggshell: Color(0xFFEEDDD3),
      ebony: Color(0xFF24100E),
    ),
    LacquerColors(
      brightness: Brightness.light,
      ground: Color(0xFFEFD3CB),
      surface: Color(0xFFF7E6E1),
      raised: Color(0xFFFCF3F0),
      sunk: Color(0xFFFDF6F4),
      line: Color(0xFFE0BDB3),
      lineStrong: Color(0xFF85562A),
      ink: Color(0xFF2B0F12),
      inkMuted: Color(0xFF5E3236),
      inkDisabled: Color(0xFFA2847F),
      disabled: Color(0xFFE9CFC8),
      accent: Color(0xFF683F1C),
      metal: Color(0xFF85562A),
      lacquer: Color(0xFF9B1B30),
      onLacquer: Color(0xFFFFF1F0),
      info: Color(0xFF2D5C9E),
      success: Color(0xFF2C5A3F),
      warning: Color(0xFF863F0B),
      danger: Color(0xFF8E1A1A),
      onDanger: Color(0xFFFFFFFF),
      eggshell: Color(0xFFF5E4DD),
      ebony: Color(0xFF1F0C0B),
    ),
  ),
  'coquille': (
    LacquerColors(
      brightness: Brightness.dark,
      ground: Color(0xFF2C2823),
      surface: Color(0xFF36312B),
      raised: Color(0xFF403A33),
      sunk: Color(0xFF231F1B),
      line: Color(0xFF4B443B),
      lineStrong: Color(0xFFB39668),
      ink: Color(0xFFF4EEE2),
      inkMuted: Color(0xFFCEC3B0),
      inkDisabled: Color(0xFF7A7165),
      disabled: Color(0xFF3A352F),
      accent: Color(0xFFEAD5A6),
      metal: Color(0xFFCDAE6E),
      lacquer: Color(0xFFE0523E),
      onLacquer: Color(0xFF250B06),
      info: Color(0xFF9DBDF0),
      success: Color(0xFF9CC2A8),
      warning: Color(0xFFE8B866),
      danger: Color(0xFFF2848A),
      onDanger: Color(0xFF1C0607),
      eggshell: Color(0xFFEFE9DC),
      ebony: Color(0xFF1A1714),
    ),
    LacquerColors(
      brightness: Brightness.light,
      ground: Color(0xFFF9F8F4),
      surface: Color(0xFFFDFDFA),
      raised: Color(0xFFFFFFFC),
      sunk: Color(0xFFFFFFFD),
      line: Color(0xFFE4E1D8),
      lineStrong: Color(0xFF7D6430),
      ink: Color(0xFF1A1714),
      inkMuted: Color(0xFF514940),
      inkDisabled: Color(0xFF9D968B),
      disabled: Color(0xFFEBE7DD),
      accent: Color(0xFF5F4A1F),
      metal: Color(0xFF7D6430),
      lacquer: Color(0xFFA8331C),
      onLacquer: Color(0xFFFFF6EC),
      info: Color(0xFF2D5C9E),
      success: Color(0xFF3B6A4E),
      warning: Color(0xFF9A4D0E),
      danger: Color(0xFFA8283A),
      onDanger: Color(0xFFFFFFFF),
      eggshell: Color(0xFFF1E8D3),
      ebony: Color(0xFF191511),
    ),
  ),
  'galuchat': (
    LacquerColors(
      brightness: Brightness.dark,
      ground: Color(0xFF10231A),
      surface: Color(0xFF162D22),
      raised: Color(0xFF1D372A),
      sunk: Color(0xFF0B1A13),
      line: Color(0xFF2B4637),
      lineStrong: Color(0xFF8F8A5C),
      ink: Color(0xFFE9EFE6),
      inkMuted: Color(0xFFA9BBB0),
      inkDisabled: Color(0xFF56655C),
      disabled: Color(0xFF1F2C25),
      accent: Color(0xFFDCC28A),
      metal: Color(0xFFC9A35B),
      lacquer: Color(0xFFD9535F),
      onLacquer: Color(0xFF230A0B),
      info: Color(0xFF9DBDF0),
      success: Color(0xFFA8D0B0),
      warning: Color(0xFFE8B866),
      danger: Color(0xFFF2848A),
      onDanger: Color(0xFF1C0607),
      eggshell: Color(0xFFE3EBDF),
      ebony: Color(0xFF0F1A14),
    ),
    LacquerColors(
      brightness: Brightness.light,
      ground: Color(0xFFD3E3D3),
      surface: Color(0xFFE2EDE1),
      raised: Color(0xFFEEF5ED),
      sunk: Color(0xFFF2F8F1),
      line: Color(0xFFB9CDB9),
      lineStrong: Color(0xFF7A6328),
      ink: Color(0xFF12201A),
      inkMuted: Color(0xFF3C4F43),
      inkDisabled: Color(0xFF8D9A91),
      disabled: Color(0xFFDDE5DC),
      accent: Color(0xFF54431A),
      metal: Color(0xFF7A6328),
      lacquer: Color(0xFF9C2F22),
      onLacquer: Color(0xFFFFF6EE),
      info: Color(0xFF2D5C9E),
      success: Color(0xFF2F6343),
      warning: Color(0xFF9A4D0E),
      danger: Color(0xFFA8283A),
      onDanger: Color(0xFFFFFFFF),
      eggshell: Color(0xFFECF2E8),
      ebony: Color(0xFF0B1510),
    ),
  ),
  'macassar': (
    LacquerColors(
      brightness: Brightness.dark,
      ground: Color(0xFF2E1C0E),
      surface: Color(0xFF382416),
      raised: Color(0xFF432D1D),
      sunk: Color(0xFF24150A),
      line: Color(0xFF523A28),
      lineStrong: Color(0xFF9A7A4C),
      ink: Color(0xFFF2E7D6),
      inkMuted: Color(0xFFC4B096),
      inkDisabled: Color(0xFF66574A),
      disabled: Color(0xFF2E2219),
      accent: Color(0xFFE3C78E),
      metal: Color(0xFFC9A35B),
      lacquer: Color(0xFFD0603F),
      onLacquer: Color(0xFF240B05),
      info: Color(0xFF9DBDF0),
      success: Color(0xFF9CC2A8),
      warning: Color(0xFFE8B866),
      danger: Color(0xFFF2848A),
      onDanger: Color(0xFF1C0607),
      eggshell: Color(0xFFEDDFC4),
      ebony: Color(0xFF23160D),
    ),
    LacquerColors(
      brightness: Brightness.light,
      ground: Color(0xFFDEC7A5),
      surface: Color(0xFFE8D6BB),
      raised: Color(0xFFF1E4CF),
      sunk: Color(0xFFF5EADA),
      line: Color(0xFFC9AE87),
      lineStrong: Color(0xFF80602A),
      ink: Color(0xFF1F140B),
      inkMuted: Color(0xFF4A3524),
      inkDisabled: Color(0xFF9A8166),
      disabled: Color(0xFFD6BF9C),
      accent: Color(0xFF573F14),
      metal: Color(0xFF80602A),
      lacquer: Color(0xFF862A19),
      onLacquer: Color(0xFFFFF3E6),
      info: Color(0xFF22487E),
      success: Color(0xFF2C5A3E),
      warning: Color(0xFF82400B),
      danger: Color(0xFF8F1F2E),
      onDanger: Color(0xFFFFFFFF),
      eggshell: Color(0xFFF3E6CE),
      ebony: Color(0xFF1B1009),
    ),
  ),
  'lapis': (
    LacquerColors(
      brightness: Brightness.dark,
      ground: Color(0xFF0B1430),
      surface: Color(0xFF111C3D),
      raised: Color(0xFF17244A),
      sunk: Color(0xFF08102A),
      line: Color(0xFF233360),
      lineStrong: Color(0xFFB8975A),
      ink: Color(0xFFEDF0F6),
      inkMuted: Color(0xFFAAB3C9),
      inkDisabled: Color(0xFF56607A),
      disabled: Color(0xFF1C2850),
      accent: Color(0xFFE3C68E),
      metal: Color(0xFFC9A35B),
      lacquer: Color(0xFFC04530),
      onLacquer: Color(0xFFFFF4E8),
      info: Color(0xFFA9C6F2),
      success: Color(0xFF9CC2A8),
      warning: Color(0xFFE8B866),
      danger: Color(0xFFF2848A),
      onDanger: Color(0xFF1C0607),
      eggshell: Color(0xFFE5EAF2),
      ebony: Color(0xFF0D152C),
    ),
    LacquerColors(
      brightness: Brightness.light,
      ground: Color(0xFFDDE3EF),
      surface: Color(0xFFEBEFF6),
      raised: Color(0xFFF6F8FB),
      sunk: Color(0xFFF9FAFC),
      line: Color(0xFFC3CCDD),
      lineStrong: Color(0xFF7E6128),
      ink: Color(0xFF0F1730),
      inkMuted: Color(0xFF46506A),
      inkDisabled: Color(0xFF8E95A6),
      disabled: Color(0xFFDFE3EA),
      accent: Color(0xFF5E4718),
      metal: Color(0xFF7E6128),
      lacquer: Color(0xFFA62B23),
      onLacquer: Color(0xFFFFF5F2),
      info: Color(0xFF2D5C9E),
      success: Color(0xFF3B6A4E),
      warning: Color(0xFF9A4D0E),
      danger: Color(0xFFA8283A),
      onDanger: Color(0xFFFFFFFF),
      eggshell: Color(0xFFEEF1F6),
      ebony: Color(0xFF0F1730),
    ),
  ),
};

/// Lacquer's type: Marcellus, an inscriptional capital, for titles and
/// amounts; Jost, a geometric sans, for words; tracked capitals for labels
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
  });

  /// The look's type in [colors]' inks; set in [family] (titles too) when
  /// given, so any face reads as Lacquer through its tracking, its capitals
  /// and its brass.
  factory LacquerTextTheme.from(
    LacquerColors colors, {
    String? family,
    String? package,
  }) {
    final text = family ?? lacquerTextFamily;
    final display = family ?? lacquerDisplayFamily;
    final pack = family == null ? lacquerFontPackage : package;
    TextStyle s(
      String f,
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
      double spacing = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: f,
      package: pack,
      fontFamilyFallback: const [lacquerArabicFamily],
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: spacing,
      color: color ?? colors.ink,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    return LacquerTextTheme(
      display: s(display, 30, 1.2, spacing: 0.6),
      title: s(display, 22, 1.25, spacing: 0.44),
      heading: s(display, 18, 1.3, spacing: 0.36),
      body: s(text, 15, 1.45),
      secondary: s(text, 13.5, 1.4, color: colors.inkMuted),
      label: s(
        text,
        11.5,
        1.3,
        weight: FontWeight.w600,
        spacing: 1.84,
        color: colors.inkMuted,
      ),
      button: s(text, 13.5, 1.2, weight: FontWeight.w500, spacing: 1.35),
      figure: s(
        display,
        38,
        1.1,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }

  /// A screen's name over its content.
  final TextStyle display;

  /// A bar's title, a dialog's title.
  final TextStyle title;

  /// A card's heading.
  final TextStyle heading;

  /// Words.
  final TextStyle body;

  /// Second words.
  final TextStyle secondary;

  /// Tracked capitals over a section, a field and a table (set upper case
  /// by the part).
  final TextStyle label;

  /// A button's and a chip's tracked capitals (set upper case by the part).
  final TextStyle button;

  /// An amount.
  final TextStyle figure;

  /// These styles with no tracking: how Lacquer sets words right to left,
  /// where a script's letters (Arabic's) join. [LacquerTheme.of] gives it
  /// under a right-to-left [Directionality].
  LacquerTextTheme get untracked {
    TextStyle u(TextStyle s) => s.copyWith(letterSpacing: 0);
    return LacquerTextTheme(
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
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<TextStyle>('body', body));
  }
}

/// Lacquer's fixed measures: what its laws hold constant.
abstract final class LacquerMetrics {
  /// A button's, a field's and a select's height.
  static const double controlHeight = 44;

  /// A chip's and a segment's height (its target grows to 40 with the run
  /// spacing round it).
  static const double chipHeight = 32;

  /// How far inside a part its inlaid line runs.
  static const double inlayInset = 3;

  /// The checkbox's plate.
  static const double checkbox = 22;

  /// The radio's bezel.
  static const double radio = 22;

  /// The switch's track.
  static const Size switchTrack = Size(50, 28);

  /// The turned knob of a switch and a slider.
  static const double knob = 22;

  /// How far the switch's knob stops from the track's ends.
  static const double knobStop = 3;

  /// A slider's and a progress bar's hatched band.
  static const double band = 8;

  /// The widest a page of words reads.
  static const double readingWidth = 680;
}

/// Lacquer's spacing, on a 4 px grid.
abstract final class LacquerSpacing {
  /// 2 px: the finest step.
  static const double hairline = 2;

  /// 4 px: between the places in a side column.
  static const double tight = 4;

  /// 8 px: between buttons in a row.
  static const double small = 8;

  /// 12 px: between a mark and its words.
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

/// Lacquer's springs: the sheen answers slowly, the plate sinks quickly.
/// Every state change moves on one of these; nothing snaps.
abstract final class LacquerMotion {
  /// A hover's lift.
  static const ({double dampingRatio, double stiffness}) hover = (
    dampingRatio: 1,
    stiffness: 380,
  );

  /// A press sinking the plate.
  static const ({double dampingRatio, double stiffness}) press = (
    dampingRatio: 1,
    stiffness: 1600,
  );

  /// The plate coming back up.
  static const ({double dampingRatio, double stiffness}) release = (
    dampingRatio: 1,
    stiffness: 700,
  );

  /// A switch's knob travelling its groove, a check engraving.
  static const ({double dampingRatio, double stiffness}) toggle = (
    dampingRatio: 0.9,
    stiffness: 520,
  );

  /// A tab's baton sliding to the chosen tab.
  static const ({double dampingRatio, double stiffness}) baton = (
    dampingRatio: 0.86,
    stiffness: 280,
  );

  /// Focus lines rising from their middle, a wash growing.
  static const ({double dampingRatio, double stiffness}) focus = (
    dampingRatio: 1,
    stiffness: 330,
  );

  /// A colour changing.
  static const ({double dampingRatio, double stiffness}) colour = (
    dampingRatio: 1,
    stiffness: 500,
  );

  /// A dialog, a sheet or a panel arriving.
  static const ({double dampingRatio, double stiffness}) panel = (
    dampingRatio: 1,
    stiffness: 320,
  );
}

/// Where a large surface's ornament lives: in its border. Cards, dialogs,
/// sheets and the band under the app bar wear one; nothing rises above
/// their top edge or stands at their foot.
enum LacquerFrame {
  /// Ribbed stringing: two brass strings 6 apart, joined by short crosscuts
  /// either side of each corner, the long runs left quiet (Ruhlmann's
  /// Fuseaux cabinet).
  ribbed,

  /// A chevron fret rail: an open brass zigzag between the strings along
  /// the top and the bottom, laid out from a lozenge keystone at each
  /// edge's middle (Brandt's and Subes's wrought iron, 1925).
  chevron,

  /// Perle et bâton: brass pearls and batons between the strings along the
  /// top and the bottom, laid out from a brass tablet engraved with three
  /// speed lines at each edge's middle (a Cartier vanity case, 1925).
  pearl,

  /// The two brass strings alone, nothing laid between them: the
  /// quietest frame, for [LacquerOrnament.quiet] and
  /// [LacquerOrnament.plain].
  plain,
}

/// How much line work a small part's trim carries: one family of brass
/// hardware (corner équerres, a bevelled filet, corner pins, cardinal
/// ticks) at two levels.
enum LacquerTrim {
  /// The hardware alone: a filet, four équerres, four pins, four ticks.
  restrained,

  /// The hardware with its second line: studs on the filet, an open filet
  /// between the équerres, hairlines between the pins, an inner ring.
  rich,

  /// No hardware: each part keeps its brass rim (the line) and nothing on
  /// it, for [LacquerOrnament.plain].
  none,
}

/// How much of Lacquer's ornament a theme wears: one knob per decorative
/// layer, each turning its layer down or off. The identity is not a knob:
/// the brass line, the lacquer fill, the turned hardware (the switch's
/// clasp, the slider's knob, the radio's well) and focus as inlaid end
/// lines stay in every setting, and every setting keeps the laws (words
/// 4.5:1, marks 3:1, the touch floor, focus inside the material, RTL).
///
/// [full] is the look as drawn, and the default; [quiet] keeps the
/// identity with the loud layers off; [plain] is the identity alone, for
/// an app that wants only Lacquer's controls.
///
/// ```dart
/// LacquerThemeData.preset('noire', Brightness.dark, ornament: LacquerOrnament.quiet)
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
    this.sectionRules = true,
    this.polish = 1,
    this.grain = true,
  }) : assert(polish >= 0 && polish <= 1, 'polish runs from 0 to 1');

  /// The look as drawn: ribbed stringing, restrained trim, speed lines
  /// after a section's head, a press polishing toward brass, the switch in
  /// grained ebony and shagreen.
  static const LacquerOrnament full = LacquerOrnament();

  /// The identity with the loud layers off: the frame's two strings alone,
  /// the restrained trim and the section rules kept, half the polish, the
  /// switch's ebony and shagreen flat.
  static const LacquerOrnament quiet = LacquerOrnament(
    frame: LacquerFrame.plain,
    polish: 0.5,
    grain: false,
  );

  /// The identity alone: the frame's two strings, no trim, no section
  /// rules, a press that shades without polishing, flat materials.
  static const LacquerOrnament plain = LacquerOrnament(
    frame: LacquerFrame.plain,
    trim: LacquerTrim.none,
    sectionRules: false,
    polish: 0,
    grain: false,
  );

  /// The presets by name, for a settings screen or a URL.
  static const Map<String, LacquerOrnament> presets = {
    'full': full,
    'quiet': quiet,
    'plain': plain,
  };

  /// A card's, a dialog's, a sheet's and the band's frame.
  final LacquerFrame frame;

  /// The line work on a small part's rim.
  final LacquerTrim trim;

  /// Whether a section's head draws its speed lines after its words.
  final bool sectionRules;

  /// How far a press polishes toward brass, 0 to 1: at 1 the look's own
  /// polish, at 0 a press shades toward black (and by night brass toward
  /// black) and still shows.
  final double polish;

  /// Whether the switch's ebony carries its slanting grain and its
  /// shagreen its pale dots; off, both are flat fills of the same colour.
  final bool grain;

  /// A copy with the given layers.
  LacquerOrnament copyWith({
    LacquerFrame? frame,
    LacquerTrim? trim,
    bool? sectionRules,
    double? polish,
    bool? grain,
  }) => LacquerOrnament(
    frame: frame ?? this.frame,
    trim: trim ?? this.trim,
    sectionRules: sectionRules ?? this.sectionRules,
    polish: polish ?? this.polish,
    grain: grain ?? this.grain,
  );

  /// Between [a] and [b] at [t]: the polish moves; the other layers switch
  /// half way.
  static LacquerOrnament lerp(LacquerOrnament a, LacquerOrnament b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return LacquerOrnament(
      frame: s.frame,
      trim: s.trim,
      sectionRules: s.sectionRules,
      polish: (a.polish + (b.polish - a.polish) * t).clamp(0.0, 1.0),
      grain: s.grain,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerOrnament &&
      other.frame == frame &&
      other.trim == trim &&
      other.sectionRules == sectionRules &&
      other.polish == polish &&
      other.grain == grain;

  @override
  int get hashCode => Object.hash(frame, trim, sectionRules, polish, grain);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LacquerFrame>('frame', frame))
      ..add(EnumProperty<LacquerTrim>('trim', trim))
      ..add(
        FlagProperty(
          'sectionRules',
          value: sectionRules,
          ifFalse: 'no section rules',
        ),
      )
      ..add(DoubleProperty('polish', polish))
      ..add(FlagProperty('grain', value: grain, ifFalse: 'flat materials'));
  }
}

/// Lacquer's theme: its colours, type, shapes and each part's style.
@immutable
class LacquerThemeData with Diagnosticable {
  /// Every setting given; [shapeScheme] held to [shapeLimits].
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
    this.ornament = LacquerOrnament.full,
  }) : textTheme = textTheme ?? LacquerTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = shapeLimits.clamp(
         shapeScheme ?? defaultShapeScheme,
         look: 'lacquer',
       );

  /// Laque noire by day.
  factory LacquerThemeData.light({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.light, density: density);

  /// Laque noire by night: the look's first theme.
  factory LacquerThemeData.dark({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.dark, density: density);

  /// [brightness]'s Laque noire.
  factory LacquerThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.dark
      ? LacquerThemeData.dark(density: density)
      : LacquerThemeData.light(density: density);

  /// The six lacquers by name, each by night and by day, after the Deco
  /// lacquerers' materials, each strung with brass and choosing in red
  /// lacquer: `noire` (black lacquer, by day sycamore, the default),
  /// `rouge` (oxblood, by day rose plaster, crimson), `coquille` (warm
  /// slate, by day eggshell white, cinnabar), `galuchat` (green-black, by
  /// day pale shagreen), `macassar` (walnut, by day amber veneer, brick and
  /// oxblood) and `lapis` (lapis blue, by day a cool grey-blue, Chinese
  /// red). Each has its own eggshell and ebony (a cool pearl in Lapis).
  static const List<String> presets = [
    'noire',
    'rouge',
    'coquille',
    'galuchat',
    'macassar',
    'lapis',
  ];

  static const Map<String, String> _labels = {
    'noire': 'Laque noire',
    'rouge': 'Laque rouge',
    'coquille': 'Coquille',
    'galuchat': 'Galuchat',
    'macassar': 'Macassar',
    'lapis': 'Lapis',
  };

  /// The six lacquers as ui_core's [RawNamedPalette]s, for an app's palette
  /// menu: each one's id is its preset's, its swatches its ground, its
  /// metal and its lacquer fill, by day and by night.
  ///
  /// ```dart
  /// LacquerThemeData.preset(LacquerThemeData.palettes[3].id, Brightness.dark)
  /// ```
  static final List<RawNamedPalette> palettes = [
    for (final id in presets)
      RawNamedPalette(
        id: id,
        label: _labels[id]!,
        swatches: _swatches(LacquerColors.preset(id, Brightness.light)),
        darkSwatches: _swatches(LacquerColors.preset(id, Brightness.dark)),
      ),
  ];

  static List<Color> _swatches(LacquerColors c) => [
    c.ground,
    c.metal,
    c.lacquer,
  ];

  /// The lacquer [name] (one of [presets]) by [brightness].
  ///
  /// ```dart
  /// LacquerThemeData.preset('rouge', Brightness.dark)
  /// ```
  factory LacquerThemeData.preset(
    String name,
    Brightness brightness, {
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    assert(
      presets.contains(name),
      'Lacquer has no preset $name; it offers ${presets.join(', ')}.',
    );
    return LacquerThemeData(
      colors: LacquerColors.preset(name, brightness),
      density: density,
      shapeScheme: shapeScheme,
      ornament: ornament,
    );
  }

  /// A brand's Lacquer: its brass in [metal] ([LacquerColors.from]), set in
  /// [fontFamily] when given. The inlay, the Deco cut, the washes and the
  /// lacquer's roles stay the look's.
  ///
  /// ```dart
  /// LacquerThemeData.from(brightness: Brightness.dark, fontFamily: 'Georgia')
  /// ```
  factory LacquerThemeData.from({
    required Brightness brightness,
    Color? metal,
    String base = 'noire',
    String? fontFamily,
    String? fontPackage,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    final colors = LacquerColors.from(
      brightness: brightness,
      metal: metal,
      base: base,
    );
    return LacquerThemeData(
      colors: colors,
      textTheme: fontFamily == null
          ? null
          : LacquerTextTheme.from(
              colors,
              family: fontFamily,
              package: fontPackage,
            ),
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

  /// The bands Lacquer holds an app's scheme to: one corner style (round,
  /// at a hair on small parts; the stepped cut is fixed per large part), each step in a narrow band, the
  /// stroke between a hairline and a line and a half. A part's own corners
  /// (its style's `corners`) move together, one step on all four, from
  /// square to the medium step: never a pill, never one corner alone.
  static const RawShapeLimits shapeLimits = RawShapeLimits(
    styles: {RawCornerStyle.round},
    extraSmall: RawBand(0, 4),
    small: RawBand(0, 6),
    medium: RawBand(6, 14),
    large: RawBand(8, 18),
    extraLarge: RawBand(10, 22),
    stroke: RawBand(1, 1.5),
    cornerFreedom: RawCornerFreedom.uniform,
    cornerSteps: {
      RawCorner.none,
      RawCorner.extraSmall,
      RawCorner.small,
      RawCorner.medium,
    },
  );

  /// The lacquer.
  final LacquerColors colors;

  /// The type.
  final LacquerTextTheme textTheme;

  /// How tight the parts sit.
  final RawDensity density;

  /// The shapes, held to [shapeLimits].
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

  /// The checkbox's, radio's and switch's style.
  final LacquerStyle? toggleStyle;

  /// The chip's style.
  final LacquerStyle? chipStyle;

  /// The cartouche tag's style.
  final LacquerStyle? tagStyle;

  /// The tab's and segment's style.
  final LacquerStyle? tabStyle;

  /// The list row's style.
  final LacquerStyle? listTileStyle;

  /// The card's style.
  final LacquerStyle? cardStyle;

  /// The section header's style.
  final LacquerStyle? sectionHeaderStyle;

  /// The top bar's style.
  final LacquerStyle? appBarStyle;

  /// The navigation's style.
  final LacquerStyle? navigationStyle;

  /// The dialog's and sheet's style.
  final LacquerStyle? dialogStyle;

  /// The toast's style.
  final LacquerStyle? toastStyle;

  /// The slider's style.
  final LacquerStyle? sliderStyle;

  /// The progress bar's style.
  final LacquerStyle? progressStyle;

  /// How much of the look's ornament it wears ([LacquerOrnament.full] by
  /// default; [LacquerOrnament.quiet] and [LacquerOrnament.plain] tune it
  /// down).
  final LacquerOrnament ornament;

  /// Where a card's, a dialog's and a sheet's ornament lives: its border
  /// ([ornament]'s frame).
  LacquerFrame get frame => ornament.frame;

  /// How much line work a small part's rim carries ([ornament]'s trim).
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
    LacquerOrnament? ornament,
  }) => LacquerThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null ? this.textTheme : LacquerTextTheme.from(colors)),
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
    ornament: ornament ?? this.ornament,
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
      ornament: LacquerOrnament.lerp(a.ornament, b.ornament, t),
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
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    ornament,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerColors>('colors', colors))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<LacquerOrnament>('ornament', ornament));
  }
}

/// Puts a [LacquerThemeData] over [child]: the lacquer, the type, the
/// spacing, the tap targets and a Material theme under it for the few
/// Material pieces the parts stand on (a text field's selection, the page
/// transitions).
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

  /// The theme above [context], or Laque noire by night when there is none.
  /// Right to left, its words are set without tracking
  /// ([LacquerTextTheme.untracked]).
  static LacquerThemeData of(BuildContext context) =>
      _directed(context, maybeOf(context) ?? _fallback);

  /// The theme above [context], or null. Right to left, its words are set
  /// without tracking ([LacquerTextTheme.untracked]).
  static LacquerThemeData? maybeOf(BuildContext context) {
    final data = context
        .dependOnInheritedWidgetOfExactType<_InheritedLacquerTheme>()
        ?.theme
        .data;
    return data == null ? null : _directed(context, data);
  }

  static final Expando<LacquerThemeData> _untracked = Expando();

  // [data] as the words read in [context]: right to left, untracked.
  static LacquerThemeData _directed(
    BuildContext context,
    LacquerThemeData data,
  ) => Directionality.maybeOf(context) == TextDirection.rtl
      ? _untracked[data] ??= data.copyWith(textTheme: data.textTheme.untracked)
      : data;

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
    Widget under = _InheritedLacquerTheme(
      theme: this,
      child: Theme(
        data: material,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: tapTargets,
            child: DefaultSelectionStyle(
              cursorColor: colors.metal,
              selectionColor: colors.metal.withValues(alpha: 0.32),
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

  static final Expando<ThemeData> _bridges = Expando('LacquerTheme bridges');

  static ThemeData _materialUnder(LacquerThemeData data) {
    final colors = data.colors;
    return ThemeData(
      brightness: colors.brightness,
      fontFamily: data.textTheme.body.fontFamily,
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: lacquerPageTransitions,
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: NoSplash.splashFactory,
      highlightColor: const Color(0x00000000),
      splashColor: const Color(0x00000000),
      hoverColor: const Color(0x00000000),
      focusColor: const Color(0x00000000),
      scaffoldBackgroundColor: colors.ground,
      canvasColor: colors.raised,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.metal,
        brightness: colors.brightness,
        primary: colors.metal,
        onPrimary: colors.onMetal,
        surface: colors.surface,
        onSurface: colors.ink,
        error: colors.danger,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.metal,
        selectionColor: colors.metal.withValues(alpha: 0.32),
        selectionHandleColor: colors.metal,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerThemeData>('data', data));
  }
}

class _InheritedLacquerTheme extends InheritedTheme {
  const _InheritedLacquerTheme({required this.theme, required super.child});

  final LacquerTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      LacquerTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedLacquerTheme old) =>
      theme.data != old.theme.data;
}

/// [LacquerTheme] that moves to a new [data] on a calm spring (night to
/// day, one lacquer to another); at once under Reduce Motion.
///
/// ```dart
/// AnimatedLacquerTheme(data: LacquerThemeData.preset('galuchat', Brightness.dark), child: page)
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
          dampingRatio: 1,
          stiffness: LacquerMotion.colour.stiffness / 4,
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
