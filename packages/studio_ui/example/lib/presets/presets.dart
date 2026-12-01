// Six presets, each written from the public API as an app writes its own: a name, a line on what it is, a style and
// the colours it comes in. A style sets the hardware (panel, display, knobs, keys, legends, lamps), the density and how
// a chosen row shows, over whatever colours it is given, and names none of its own, so any palette can wear it; the
// colours are the preset's own light and finish, by day and by night. Across them every option appears at least once.
// None is a constructor of the package; copy one into an app and change what it likes.
import 'package:studio_ui/studio_ui.dart';

/// A preset: its name, a line on what it is, its style over any colours, and its own colours by day and by night.
typedef StudioPreset = ({
  String name,
  String description,
  StudioThemeData Function(StudioThemeData theme) style,
  StudioColors Function(Brightness brightness) colors,
});

/// [preset]'s theme at [brightness]: its style over its own colours, or over [colors] (another palette, an app's own)
/// when given.
///
/// `StudioApp(theme: presetTheme(valveAmp, Brightness.light), darkTheme: presetTheme(valveAmp, Brightness.dark))`
StudioThemeData presetTheme(
  StudioPreset preset,
  Brightness brightness, {
  StudioColors? colors,
}) =>
    preset.style(StudioThemeData(colors: colors ?? preset.colors(brightness)));

/// [theme] with a chosen row's slot washed in its indicator, so the chosen row shows at a glance by day and by night.
StudioThemeData _chosenRows(StudioThemeData theme) {
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final wash = Color.lerp(c.displayLow, c.indicator, night ? 0.16 : 0.22)!;
  return theme.copyWith(
    listTileStyle: StudioStyle(
      fill: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? wash : null,
      ),
    ),
  );
}

/// The colours [StudioThemeData.from] makes of an [indicator] and a [finish], with the lit legends by day in
/// [dayInk], a deeper tone of the light that reads on a pale key.
StudioColors _lit(
  Brightness brightness, {
  required Color indicator,
  Color? finish,
  required Color dayInk,
}) {
  final c = StudioThemeData.from(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
  ).colors;
  return brightness == Brightness.dark ? c : c.copyWith(litLegend: dayInk);
}

/// The presets the gallery and the README show, in order.
final List<StudioPreset> studioPresets = [
  broadcastDesk,
  valveAmp,
  synth,
  labBench,
  hiFi,
  fieldRecorder,
];

/// Broadcast desk: anodised metal, a vacuum-fluorescent display, encoders and mechanical keys.
final StudioPreset broadcastDesk = (
  name: 'Broadcast desk',
  description:
      'Anodised metal, a vacuum-fluorescent display, encoders, mechanical keys with engraved legends, square lamps, '
      'compact; its own colours are slate metal under an amber light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      density: StudioDensity.compact,
      panel: StudioPanelMaterial.anodised,
      display: StudioDisplayTech.vfd.copyWith(ink: theme.colors.indicator),
      knob: StudioKnobForm.encoder,
      key: StudioKeyForm.mechanical,
      legend: StudioLegendPrint.engraved,
      lamp: StudioLampForm.square,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFFFFB347),
    finish: const Color(0xFF3A4A5E),
    dayInk: const Color(0xFF8F5200),
  ),
);

/// Valve amp: powder coat between walnut cheeks, chicken-head knobs and a jewel pilot lamp.
final StudioPreset valveAmp = (
  name: 'Valve amp',
  description:
      'Powder coat between walnut cheeks, chicken-head knobs, a jewel pilot lamp; its own colours are cream metal '
      'under a warm red light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      panel: StudioPanelMaterial.powderCoat.copyWith(
        cheeks: StudioPanelMaterial.walnut,
      ),
      knob: StudioKnobForm.chickenHead,
      lamp: StudioLampForm.jewel,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFFE4572E),
    finish: const Color(0xFFD8C49A),
    dayInk: const Color(0xFFA8361A),
  ),
);

/// Synth: matte plastic, LED segment figures, knurled knobs and rubber pads lit from behind.
final StudioPreset synth = (
  name: 'Synth',
  description:
      'Matte plastic, LED segment figures, knurled knobs, rubber pads with legends lit from behind, bar lamps; its own '
      'colours are dark plastic under a red light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      panel: StudioPanelMaterial.mattePlastic,
      display: StudioDisplayTech.ledSegment,
      knob: StudioKnobForm.knurled,
      key: StudioKeyForm.rubberPad,
      legend: StudioLegendPrint.backlit,
      lamp: StudioLampForm.bar,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFFFF4130),
    finish: const Color(0xFF34302E),
    dayInk: const Color(0xFFB81E10),
  ),
);

/// Lab bench: bead-blasted metal, an LCD, skirted knobs and membrane keys.
final StudioPreset labBench = (
  name: 'Lab bench',
  description:
      'Bead-blasted metal, a grey-green LCD, skirted knobs with a scale, membrane keys, ring lamps, comfortable; its own '
      'colours are beige metal under a green light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      density: StudioDensity.comfortable,
      panel: StudioPanelMaterial.beadBlasted,
      display: StudioDisplayTech.lcd,
      knob: StudioKnobForm.skirted,
      key: StudioKeyForm.membrane,
      lamp: StudioLampForm.ring,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFF2FBF71),
    finish: const Color(0xFFC9BD9A),
    dayInk: const Color(0xFF1B7444),
  ),
);

/// Hi-fi: brushed metal between teak cheeks, a vacuum-fluorescent display and fluted knobs.
final StudioPreset hiFi = (
  name: 'Hi-fi',
  description:
      'Brushed metal between teak cheeks, a vacuum-fluorescent display, fluted knobs, engraved legends; its own colours '
      'are the silver under a cyan light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      panel: StudioPanelMaterial.brushed.copyWith(
        cheeks: StudioPanelMaterial.teak,
      ),
      display: StudioDisplayTech.vfd,
      knob: StudioKnobForm.fluted,
      legend: StudioLegendPrint.engraved,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFF4FD8E6),
    dayInk: const Color(0xFF0B6F7A),
  ),
);

/// Field recorder: anodised metal, an OLED panel, smooth knobs and backlit rubber pads.
final StudioPreset fieldRecorder = (
  name: 'Field recorder',
  description:
      'Anodised metal, an OLED panel, smooth knobs, rubber pads with backlit legends; its own colours are black metal '
      'under a violet light.',
  style: (theme) => _chosenRows(
    theme.copyWith(
      panel: StudioPanelMaterial.anodised,
      display: StudioDisplayTech.oled,
      knob: StudioKnobForm.smooth,
      key: StudioKeyForm.rubberPad,
      legend: StudioLegendPrint.backlit,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFFB38CFF),
    finish: const Color(0xFF26262A),
    dayInk: const Color(0xFF5E36B8),
  ),
);
