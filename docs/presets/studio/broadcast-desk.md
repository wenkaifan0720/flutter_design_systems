# Broadcast desk, a preset of Studio

Like a desk in a radio station: blue-grey metal, amber light, a glowing display, small knobs and compact buttons.

- Design system: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md)
- Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`

## What it changes

- Display: Glass → Tubes
- Keys: Cap → Mechanical
- Labels: Printed → Engraved
- Lamps: Round → Square
- Knob mark: Line → Dot
- Button travel: 100% → 130%

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `StudioApp` the settings that `main` gives it.

```dart
// Broadcast desk, a preset of Studio.
// Add the package first: flutter pub add studio_ui
import 'package:studio_ui/studio_ui.dart';

StudioThemeData themeFor(Brightness brightness) =>
    presetTheme(broadcastDesk, brightness);

void main() => runApp(
  StudioApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// A preset: its name, a line on what it is, its style over any colours, and its own colours in light and dark mode.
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

/// [theme] with a chosen row's slot washed in its indicator, so the chosen row shows at a glance in light and dark
/// mode.
StudioThemeData _chosenRows(StudioThemeData theme) {
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final wash = Color.lerp(c.displayLow, c.indicator, night ? 0.16 : 0.22)!;
  return theme.copyWith(
    listTileStyle: StudioStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? wash : null,
      ),
    ),
  );
}

/// [theme] with its hardware's own sizes: checkboxes and radios a [box] square, switches a [toggle] slot, knobs a
/// [knob] across and, when given, keys at least [keyHeight] high. Each stays one of Studio's parts: a key, a slot, a
/// knob, only larger or smaller.
StudioThemeData _sized(
  StudioThemeData theme, {
  required double box,
  required Size toggle,
  required double knob,
  double? keyHeight,
}) {
  final choice = StudioStyle.from(fixedSize: Size.square(box));
  final key = keyHeight == null
      ? null
      : StudioStyle.from(minimumSize: Size(0, keyHeight));
  return theme.copyWith(
    checkboxStyle: choice,
    radioStyle: choice,
    switchStyle: StudioStyle.from(fixedSize: toggle),
    knobStyle: StudioStyle.from(fixedSize: Size.square(knob)),
    buttonStyle: key,
    litButtonStyle: key,
  );
}

/// The colours [StudioThemeData.from] makes of an [indicator] and a [finish], with the lit legends in light mode in
/// [lightInk], a deeper tone of the light that reads on a pale key.
StudioColors _lit(
  Brightness brightness, {
  required Color indicator,
  Color? finish,
  required Color lightInk,
}) {
  final c = StudioThemeData.from(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
  ).colors;
  return brightness == Brightness.dark ? c : c.copyWith(litLegend: lightInk);
}

/// Broadcast desk: anodised metal, a vacuum-fluorescent display, encoders and mechanical keys.
final StudioPreset broadcastDesk = (
  name: 'Broadcast desk',
  description:
      'Anodised metal, a vacuum-fluorescent display, small encoders, mechanical keys with engraved legends, square '
      'lamps, compact with small choice keys; its own colours are slate metal under an amber light.',
  style: (theme) => _chosenRows(
    _sized(
      theme.copyWith(
        density: StudioDensity.compact,
        panel: StudioPanelMaterial.anodised,
        display: StudioDisplayTech.vfd.copyWith(color: theme.colors.indicator),
        knob: StudioKnobForm.encoder,
        key: StudioKeyForm.mechanical,
        legend: StudioLegendPrint.engraved,
        lamp: StudioLampForm.square,
      ),
      box: 20,
      toggle: const Size(44, 24),
      knob: 36,
    ),
  ),
  colors: (brightness) => _lit(
    brightness,
    indicator: const Color(0xFFFFB347),
    finish: const Color(0xFF3A4A5E),
    lightInk: const Color(0xFF774300),
  ),
);
```
