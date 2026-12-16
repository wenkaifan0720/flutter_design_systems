import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Streamline's palette: vitreous enamel, cast catalin, the lamps behind them
/// and the inks printed on them.
///
/// By day the enamel is cream, the catalin cherry and custard; by Space night
/// the enamel is navy, the catalin orange and brass. Chrome is not a colour
/// here: it reflects the room ([highlight] is the lamp it reflects).
///
/// {@category Theme}
@immutable
class StreamlineColors with Diagnosticable {
  /// A palette with every role given.
  const StreamlineColors({
    required this.brightness,
    required this.page,
    required this.enamel,
    required this.well,
    required this.slot,
    required this.dial,
    required this.ink,
    required this.inkSoft,
    required this.engraved,
    required this.accent,
    required this.onAccent,
    required this.neutral,
    required this.onNeutral,
    required this.stop,
    required this.stopLegend,
    required this.error,
    required this.lamp,
    required this.lampCore,
    required this.lit,
    required this.highlight,
    required this.scrim,
    required this.teal,
    required this.cream,
    required this.red,
  });

  /// Cream enamel, cherry and custard catalin, a warm lamp.
  const StreamlineColors.day()
    : brightness = Brightness.light,
      page = const Color(0xFFEAE0C8),
      enamel = const Color(0xFFF5EEDD),
      well = const Color(0xFF161A20),
      slot = const Color(0xFF2B3542),
      dial = const Color(0xFFFBF7EC),
      ink = const Color(0xFF1C2630),
      inkSoft = const Color(0xFF55606B),
      engraved = const Color(0xFF222B35),
      accent = const Color(0xFFAE2529),
      onAccent = const Color(0xFFFFF4DC),
      neutral = const Color(0xFFE9D9AE),
      onNeutral = const Color(0xFF2A1E14),
      stop = const Color(0xFF2B2623),
      stopLegend = const Color(0xFFFF6B57),
      error = const Color(0xFFA8201A),
      lamp = const Color(0xFFFFB347),
      lampCore = const Color(0xFF8A4500),
      lit = const Color(0xFFFF5A47),
      highlight = const Color(0xFFFFFFFF),
      scrim = const Color(0x7A132452),
      teal = const Color(0xFF86B8AA),
      cream = const Color(0xFFF4D791),
      red = const Color(0xFFE8361C);

  /// The Space night: navy enamel, orange and brass catalin, pale gold lamps.
  const StreamlineColors.night()
    : brightness = Brightness.dark,
      page = const Color(0xFF19203A),
      enamel = const Color(0xFF222B47),
      well = const Color(0xFF060912),
      slot = const Color(0xFF0C1122),
      dial = const Color(0xFF10162B),
      ink = const Color(0xFFF4E6C4),
      inkSoft = const Color(0xFFAEB6CB),
      engraved = const Color(0xFFEFE2C0),
      accent = const Color(0xFFF07A12),
      onAccent = const Color(0xFF1B1A22),
      neutral = const Color(0xFFB89B68),
      onNeutral = const Color(0xFF2A1E14),
      stop = const Color(0xFF14121A),
      stopLegend = const Color(0xFFFF6B57),
      error = const Color(0xFFFF6B57),
      lamp = const Color(0xFFFFE6A6),
      lampCore = const Color(0xFFFFE6A6),
      lit = const Color(0xFFFFB25E),
      highlight = const Color(0xFFF6DFA4),
      scrim = const Color(0xC00A0D18),
      teal = const Color(0xFF86B8AA),
      cream = const Color(0xFFF4D791),
      red = const Color(0xFFE8361C);

  /// A palette from a few colours, the rest Streamline's own for
  /// [brightness]. The ink on [accent] is the darker or the lighter of
  /// [ink] and [page], whichever reads better on it.
  factory StreamlineColors.from({
    required Brightness brightness,
    Color? accent,
    Color? enamel,
    Color? page,
    Color? ink,
  }) {
    final base = brightness == Brightness.light
        ? const StreamlineColors.day()
        : const StreamlineColors.night();
    final a = accent ?? base.accent;
    final light = brightness == Brightness.light
        ? (page ?? base.page)
        : (ink ?? base.ink);
    final dark = brightness == Brightness.light
        ? (ink ?? base.ink)
        : (page ?? base.page);
    final onA = _contrast(a, light) >= _contrast(a, dark) ? light : dark;
    return base.copyWith(
      accent: a,
      onAccent: accent == null ? base.onAccent : onA,
      enamel: enamel,
      page: page,
      ink: ink,
    );
  }

  /// Day or Space night.
  final Brightness brightness;

  /// The page: enamel on pressed steel.
  final Color page;

  /// Cards, panels, bars and sheets.
  final Color enamel;

  /// The dark gap a part is set in, and the floor of slots and wells.
  final Color well;

  /// Dark glass and slots cut in the enamel.
  final Color slot;

  /// The dial a field's words are printed on, behind its glass.
  final Color dial;

  /// Text.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Legends engraved in chrome.
  final Color engraved;

  /// The one colour for on and chosen: cherry by day, orange by night.
  final Color accent;

  /// Text and glyphs on [accent].
  final Color onAccent;

  /// Custard catalin: ordinary keys and knobs.
  final Color neutral;

  /// Text and glyphs on [neutral].
  final Color onNeutral;

  /// The stop key of a destructive action: black bakelite.
  final Color stop;

  /// The stop key's legend.
  final Color stopLegend;

  /// Error text and the error jewel.
  final Color error;

  /// The lamp behind a part that has the keyboard focus.
  final Color lamp;

  /// The lamp's core, at the edge where its light is strongest: by day a
  /// deep amber, so that the lamp stands at 3:1 from the cream, chrome and
  /// catalin it lies on even in greyscale; by Space night the lamp itself,
  /// bright on the dark.
  final Color lampCore;

  /// A legend lit from behind (the switch's I).
  final Color lit;

  /// The lamp as chrome and gloss reflect it.
  final Color highlight;

  /// The room going dark behind a dialog or sheet.
  final Color scrim;

  /// Teal enamel, for ornament and chart series.
  final Color teal;

  /// Cream enamel, for ornament and chart series.
  final Color cream;

  /// Signal red, for ornament and chart series.
  final Color red;

  /// Whether this is the day palette's brightness.
  bool get isDay => brightness == Brightness.light;

  /// The accent lit from behind through glass, as the switch's I is: a
  /// slider's or meter's fill, a chart's chosen series in a [slot]. The
  /// accent itself where it reads at [litFillContrast] on the slot;
  /// otherwise the accent at full colour, brightened with its hue kept
  /// until it does. Cherry by day lights to F54449.
  Color get litAccent => _litAccent[this] ??= _lightUp(accent, slot);

  /// How far [litAccent] stands from the empty [slot]: 3.4:1, so a fill
  /// reads as lit, and apart from the slot in greyscale, with room for its
  /// shading.
  static const double litFillContrast = 3.4;

  static final Expando<Color> _litAccent = Expando<Color>();

  /// A copy with the given roles replaced.
  StreamlineColors copyWith({
    Brightness? brightness,
    Color? page,
    Color? enamel,
    Color? well,
    Color? slot,
    Color? dial,
    Color? ink,
    Color? inkSoft,
    Color? engraved,
    Color? accent,
    Color? onAccent,
    Color? neutral,
    Color? onNeutral,
    Color? stop,
    Color? stopLegend,
    Color? error,
    Color? lamp,
    Color? lampCore,
    Color? lit,
    Color? highlight,
    Color? scrim,
    Color? teal,
    Color? cream,
    Color? red,
  }) => StreamlineColors(
    brightness: brightness ?? this.brightness,
    page: page ?? this.page,
    enamel: enamel ?? this.enamel,
    well: well ?? this.well,
    slot: slot ?? this.slot,
    dial: dial ?? this.dial,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    engraved: engraved ?? this.engraved,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    neutral: neutral ?? this.neutral,
    onNeutral: onNeutral ?? this.onNeutral,
    stop: stop ?? this.stop,
    stopLegend: stopLegend ?? this.stopLegend,
    error: error ?? this.error,
    lamp: lamp ?? this.lamp,
    lampCore: lampCore ?? this.lampCore,
    lit: lit ?? this.lit,
    highlight: highlight ?? this.highlight,
    scrim: scrim ?? this.scrim,
    teal: teal ?? this.teal,
    cream: cream ?? this.cream,
    red: red ?? this.red,
  );

  /// Between [a] and [b]; the brightness switches half way.
  static StreamlineColors lerp(
    StreamlineColors a,
    StreamlineColors b,
    double t,
  ) {
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return StreamlineColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      page: l(a.page, b.page),
      enamel: l(a.enamel, b.enamel),
      well: l(a.well, b.well),
      slot: l(a.slot, b.slot),
      dial: l(a.dial, b.dial),
      ink: l(a.ink, b.ink),
      inkSoft: l(a.inkSoft, b.inkSoft),
      engraved: l(a.engraved, b.engraved),
      accent: l(a.accent, b.accent),
      onAccent: l(a.onAccent, b.onAccent),
      neutral: l(a.neutral, b.neutral),
      onNeutral: l(a.onNeutral, b.onNeutral),
      stop: l(a.stop, b.stop),
      stopLegend: l(a.stopLegend, b.stopLegend),
      error: l(a.error, b.error),
      lamp: l(a.lamp, b.lamp),
      lampCore: l(a.lampCore, b.lampCore),
      lit: l(a.lit, b.lit),
      highlight: l(a.highlight, b.highlight),
      scrim: l(a.scrim, b.scrim),
      teal: l(a.teal, b.teal),
      cream: l(a.cream, b.cream),
      red: l(a.red, b.red),
    );
  }

  List<Object> get _props => [
    brightness,
    page,
    enamel,
    well,
    slot,
    dial,
    ink,
    inkSoft,
    engraved,
    accent,
    onAccent,
    neutral,
    onNeutral,
    stop,
    stopLegend,
    error,
    lamp,
    lampCore,
    lit,
    highlight,
    scrim,
    teal,
    cream,
    red,
  ];

  @override
  bool operator ==(Object other) =>
      other is StreamlineColors && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('page', page))
      ..add(ColorProperty('enamel', enamel))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('ink', ink));
  }
}

Color _lightUp(Color accent, Color slot) {
  if (_contrast(accent, slot) >= StreamlineColors.litFillContrast) {
    return accent;
  }
  final hsl = HSLColor.fromColor(accent);
  final full = hsl.withSaturation(hsl.saturation < 0.9 ? 0.9 : hsl.saturation);
  for (var l = hsl.lightness; l <= 0.95; l += 0.005) {
    final lit = full.withLightness(l).toColor();
    if (_contrast(lit, slot) >= StreamlineColors.litFillContrast) return lit;
  }
  return full.withLightness(0.95).toColor();
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}
