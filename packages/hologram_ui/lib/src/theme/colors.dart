import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

import 'oklch.dart';

/// Hologram's colours: one hue of light in a room.
///
/// By night the room is near black and every surface is light of one hue,
/// added over it. By day the room is a pale table and light is what is
/// brighter or more vivid than it: planes a luminous film, dense light a
/// vivid body with dark words on it, lines with a deep core. Status keeps fixed
/// meanings (success green, warning amber, danger red), and a status hue that
/// would sit on the light's own steps away from it.
///
/// [HologramColors.night] and [HologramColors.day] build a palette from a hue
/// and a chroma; the default is the cyan of the package. Any colour can be
/// replaced with [copyWith]. By day, [dayStyle] chooses how dense light is
/// drawn: a vivid body with dark words ([HologramDayStyle.vivid]), or the
/// hue's deep ink with white words ([HologramDayStyle.ink], the Classic
/// look).
///
/// ```dart
/// HologramThemeData.night(colors: HologramColors.night(hue: 293, chroma: .14))
/// ```
///
/// {@category Theme}
@immutable
class HologramColors with Diagnosticable {
  /// Every colour given.
  const HologramColors({
    required this.brightness,
    required this.room,
    required this.panel,
    required this.light,
    required this.core,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.onSolid,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.infoCore,
    required this.successCore,
    required this.warningCore,
    required this.dangerCore,
    this.dayStyle = defaultDayStyle,
  });

  /// The palette by night: light of [hue] (OKLCH degrees) at [chroma] in a
  /// near-black room. [lightness] is the light's OKLCH lightness; when null
  /// it is 0.84, stepped down (to 0.76 at most) for a hue sRGB cannot hold
  /// at that chroma, so blues and violets keep their colour.
  factory HologramColors.night({
    double hue = defaultHue,
    double chroma = defaultChroma,
    double? lightness,
  }) {
    final h = hue;
    final lightL = lightness ?? hologramNightLightness(hue, chroma);
    final s = _statusHues(h);
    return HologramColors(
      brightness: Brightness.dark,
      room: hologramOklch(0.135, 0.014, h),
      panel: hologramOklch(0.135, 0.014, h),
      light: hologramOklch(lightL, chroma, h),
      core: hologramOklch(0.97, _min(chroma * 0.3, 0.03), h),
      ink: hologramOklch(0.975, 0.012, h),
      inkMuted: hologramOklch(0.80, 0.03, h),
      inkFaint: hologramOklch(0.67, 0.022, h),
      onSolid: hologramOklch(0.975, 0.012, h),
      info: s.info == h
          ? hologramOklch(lightL, chroma, h)
          : hologramOklch(
              hologramNightLightness(s.info, chroma),
              chroma,
              s.info,
            ),
      success: hologramOklch(0.83, 0.15, s.success),
      warning: hologramOklch(0.86, 0.135, s.warning),
      danger: hologramOklch(0.74, 0.16, s.danger),
      infoCore: hologramOklch(0.97, 0.03, s.info),
      successCore: hologramOklch(0.97, 0.03, s.success),
      warningCore: hologramOklch(0.97, 0.03, s.warning),
      dangerCore: hologramOklch(0.97, 0.03, s.danger),
    );
  }

  /// The palette by day: a pale table, planes a luminous film of [hue],
  /// dense light its vivid body with dark words on it. Not the night
  /// inverted: thin light would wash out in a lit room, so edges and the
  /// emitter keep a deep core.
  ///
  /// With [style] [HologramDayStyle.ink], dense light is the hue's deep ink
  /// with white words on it, as a projection drawn on paper: [core] and the
  /// status cores are then the pale tint of a plane's film.
  factory HologramColors.day({
    double hue = defaultHue,
    double chroma = defaultChroma,
    HologramDayStyle style = defaultDayStyle,
  }) {
    final h = hue;
    final s = _statusHues(h);
    final inkC = _min(chroma + 0.02, 0.15);
    if (style == HologramDayStyle.ink) {
      final film = chroma * 0.75 < 0.02 ? 0.02 : chroma * 0.75;
      return HologramColors(
        brightness: Brightness.light,
        dayStyle: style,
        room: hologramOklch(0.925, 0.013, h),
        panel: hologramOklch(0.965, 0.010, h),
        light: hologramOklch(0.47, inkC, h),
        core: hologramOklch(0.84, film, h),
        ink: hologramOklch(0.23, 0.03, h),
        inkMuted: hologramOklch(0.43, 0.035, h),
        inkFaint: hologramOklch(0.50, 0.025, h),
        onSolid: hologramOklch(0.985, 0.01, h),
        info: hologramOklch(0.45, inkC, s.info),
        success: hologramOklch(0.45, 0.12, s.success),
        warning: hologramOklch(0.47, 0.11, s.warning - 14),
        danger: hologramOklch(0.48, 0.17, s.danger),
        infoCore: hologramOklch(0.84, film, s.info),
        successCore: hologramOklch(0.86, 0.08, s.success),
        warningCore: hologramOklch(0.88, 0.08, s.warning),
        dangerCore: hologramOklch(0.86, 0.07, s.danger),
      );
    }
    final vivid = _min(chroma + 0.015, 0.13);
    return HologramColors(
      brightness: Brightness.light,
      room: hologramOklch(0.925, 0.013, h),
      panel: hologramOklch(0.965, 0.010, h),
      light: hologramOklch(0.47, inkC, h),
      core: hologramOklch(0.84, vivid, h),
      ink: hologramOklch(0.23, 0.03, h),
      inkMuted: hologramOklch(0.43, 0.035, h),
      inkFaint: hologramOklch(0.50, 0.025, h),
      onSolid: hologramOklch(0.23, 0.03, h),
      info: hologramOklch(0.45, inkC, s.info),
      success: hologramOklch(0.45, 0.12, s.success),
      warning: hologramOklch(0.47, 0.11, s.warning - 14),
      danger: hologramOklch(0.48, 0.17, s.danger),
      infoCore: hologramOklch(0.84, vivid, s.info),
      successCore: hologramOklch(0.84, 0.13, s.success),
      warningCore: hologramOklch(0.87, 0.12, s.warning),
      dangerCore: hologramOklch(0.80, 0.11, s.danger),
    );
  }

  /// The package's hue: cyan, OKLCH 212°.
  static const double defaultHue = 212;

  /// The package's chroma.
  static const double defaultChroma = 0.115;

  /// How the package draws dense light by day.
  static const HologramDayStyle defaultDayStyle = HologramDayStyle.vivid;

  /// How dense light is drawn by day; night ignores it.
  final HologramDayStyle dayStyle;

  /// Day or night.
  final Brightness brightness;

  /// The room: the ground under every page.
  final Color room;

  /// What a raised surface blanks the projection behind it with: a menu, a
  /// dialog or a sheet stands on it so the page does not show through.
  final Color panel;

  /// The light. By night every surface's fill, edge and bloom; by day the
  /// ink of its lines and the solid primary.
  final Color light;

  /// By night the light's hot core, where light piles up; by day its vivid
  /// body: dense light (the primary, a checked box, a switch's track), and
  /// the tint of a plane's film and its halo.
  final Color core;

  /// Words and glyphs.
  final Color ink;

  /// Secondary words: a row's second line, a label.
  final Color inkMuted;

  /// The least words: a hint, a caption, a turned-off label.
  final Color inkFaint;

  /// Words and marks on dense light by day, dark on its vivid body (by
  /// night, [ink]).
  final Color onSolid;

  /// Information: the palette's own light.
  final Color info;

  /// Success.
  final Color success;

  /// Warning.
  final Color warning;

  /// Danger: an error, a destructive action.
  final Color danger;

  /// [info]'s core.
  final Color infoCore;

  /// [success]'s core.
  final Color successCore;

  /// [warning]'s core.
  final Color warningCore;

  /// [danger]'s core.
  final Color dangerCore;

  /// Whether this is the night palette.
  bool get isNight => brightness == Brightness.dark;

  /// A thin rule between rows.
  Color get rule => light.withValues(alpha: isNight ? 0.16 : 0.22);

  /// The light of a tone: [light] for none.
  Color toneLight(HologramTone? tone) => switch (tone) {
    null => light,
    HologramTone.info => info,
    HologramTone.success => success,
    HologramTone.warning => warning,
    HologramTone.danger => danger,
  };

  /// Whether dense light is drawn by day in the deep ink of [light], with
  /// [onSolid] words on it ([HologramDayStyle.ink]).
  bool get inkByDay => !isNight && dayStyle == HologramDayStyle.ink;

  /// The core of a tone: [core] for none.
  Color toneCore(HologramTone? tone) => switch (tone) {
    null => core,
    HologramTone.info => infoCore,
    HologramTone.success => successCore,
    HologramTone.warning => warningCore,
    HologramTone.danger => dangerCore,
  };

  /// A copy with the colours given replaced.
  HologramColors copyWith({
    Brightness? brightness,
    Color? room,
    Color? panel,
    Color? light,
    Color? core,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? onSolid,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? infoCore,
    Color? successCore,
    Color? warningCore,
    Color? dangerCore,
    HologramDayStyle? dayStyle,
  }) => HologramColors(
    brightness: brightness ?? this.brightness,
    room: room ?? this.room,
    panel: panel ?? this.panel,
    light: light ?? this.light,
    core: core ?? this.core,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    onSolid: onSolid ?? this.onSolid,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    infoCore: infoCore ?? this.infoCore,
    successCore: successCore ?? this.successCore,
    warningCore: warningCore ?? this.warningCore,
    dangerCore: dangerCore ?? this.dangerCore,
    dayStyle: dayStyle ?? this.dayStyle,
  );

  /// Between [a] and [b].
  static HologramColors lerp(HologramColors a, HologramColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return HologramColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      room: c(a.room, b.room),
      panel: c(a.panel, b.panel),
      light: c(a.light, b.light),
      core: c(a.core, b.core),
      ink: c(a.ink, b.ink),
      inkMuted: c(a.inkMuted, b.inkMuted),
      inkFaint: c(a.inkFaint, b.inkFaint),
      onSolid: c(a.onSolid, b.onSolid),
      info: c(a.info, b.info),
      success: c(a.success, b.success),
      warning: c(a.warning, b.warning),
      danger: c(a.danger, b.danger),
      infoCore: c(a.infoCore, b.infoCore),
      successCore: c(a.successCore, b.successCore),
      warningCore: c(a.warningCore, b.warningCore),
      dangerCore: c(a.dangerCore, b.dangerCore),
      dayStyle: t < 0.5 ? a.dayStyle : b.dayStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramColors &&
      other.brightness == brightness &&
      other.room == room &&
      other.panel == panel &&
      other.light == light &&
      other.core == core &&
      other.ink == ink &&
      other.inkMuted == inkMuted &&
      other.inkFaint == inkFaint &&
      other.onSolid == onSolid &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.infoCore == infoCore &&
      other.successCore == successCore &&
      other.warningCore == warningCore &&
      other.dangerCore == dangerCore &&
      other.dayStyle == dayStyle;

  @override
  int get hashCode => Object.hash(
    brightness,
    room,
    panel,
    light,
    core,
    ink,
    inkMuted,
    inkFaint,
    onSolid,
    info,
    success,
    warning,
    danger,
    infoCore,
    successCore,
    warningCore,
    dangerCore,
    dayStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('room', room))
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('ink', ink))
      ..add(
        EnumProperty<HologramDayStyle>(
          'dayStyle',
          dayStyle,
          defaultValue: defaultDayStyle,
        ),
      );
  }
}

/// How Hologram draws dense light by day: the primary action, a checked
/// box, a switch's track, a slider's value.
///
/// {@category Theme}
enum HologramDayStyle {
  /// Light brighter than the table: a vivid body of the hue with dark words
  /// on it, light knobs, planes a luminous film.
  vivid,

  /// The Classic look: the hue's deep ink with white words on it, dark
  /// knobs, planes a pale film, as a projection drawn on paper.
  ink,
}

/// A status a part can speak in: its light takes the tone's colour.
///
/// {@category Theme}
enum HologramTone {
  /// Information, in the palette's own light.
  info,

  /// Success.
  success,

  /// Warning.
  warning,

  /// Danger.
  danger,
}

double _min(double a, double b) => a < b ? a : b;

/// Status hues, each stepped away from the light's hue where they would
/// collide (a mint palette's success goes yellower, a rose's danger more
/// orange), so every status reads apart from the light and from each other.
({double info, double success, double warning, double danger}) _statusHues(
  double hue,
) {
  double apart(double a, double b) => (((a - b + 540) % 360) - 180).abs();
  double away(double status, double gap, double step) {
    final d = ((hue - status + 540) % 360) - 180; // signed, -180..180
    if (d.abs() >= gap) return status;
    return status - (d >= 0 ? step : -step);
  }

  final success = away(150, 30, 22);
  final warning = away(80, 25, 14);
  final danger = away(25, 40, 5);
  // Info is the hue's own light, unless the hue is near a status's own:
  // then it is blue, so that a note never reads as a warning or a fault.
  final near = [success, warning, danger].any((s) => apart(hue, s) < 45);
  return (
    info: near ? 250 : hue,
    success: success,
    warning: warning,
    danger: danger,
  );
}
