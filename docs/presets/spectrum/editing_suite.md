# Editing suite, a preset of Adobe Spectrum

For an app that edits pictures: grey square panels with gaps between them, sunken lists and a dark background on the selected tool.

- Design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md)
- Based on: [the first Spectrum](https://github.com/adobe/spectrum-css), Apache-2.0
- Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`

## What it changes

- Corner radius: 8 px → 4 px
- Panel corners: 16 px → 4 px
- Other buttons: Filled → Outlined
- Frame colour: #f8f8f8 → #cfcfcf
- Page colour: #ffffff → #f0f0f0
- Accent colour: #3b63fb → #0265dc

## Its code

It is a small app that runs as it is. To use it in your own, copy everything but `main`, and give your `SpectrumApp` the settings that `main` gives it.

```dart
// Editing suite, a preset of Adobe Spectrum based on the first Spectrum (Apache-2.0).
// Add the package first: flutter pub add spectrum_ui
import 'package:spectrum_ui/spectrum_ui.dart';

SpectrumThemeData themeFor(Brightness brightness) => editingSuite(brightness);

void main() => runApp(
  SpectrumApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);

/// Editing suite: after the first Spectrum, the look of Adobe's editors. Grey
/// panels stand in a darker frame with a gutter round them, lists and fields are
/// sunk into them, tools have a line round them and the chosen one a full plate.
/// Corners of 4, but buttons that decide keep their round ends.
SpectrumThemeData editingSuite(Brightness brightness, {SpectrumHue? accent}) {
  final dark = brightness == Brightness.dark;
  final own = dark ? SpectrumColors.dark : SpectrumColors.light;
  final palette = SpectrumPalette(
    gray: SpectrumRamp.gray([
      for (final step in dark ? _darkGrays : _lightGrays) Color(step),
    ]),
    hues: own.palette.hues,
  );
  final gray = palette.gray;
  final blue = accent == null
      ? SpectrumRamp.from(const Color(0xFF0265DC), dark: dark)
      : palette[accent];
  final colors = own.copyWith(
    palette: palette,
    accent: blue,
    focus: blue[800],
    base: Color(dark ? 0xFF323232 : 0xFFF0F0F0),
    layer1: Color(dark ? 0xFF1C1C1C : 0xFFCFCFCF),
    layer2: Color(dark ? 0xFF3D3D3D : 0xFFFAFAFA),
    pasteboard: Color(dark ? 0xFF1C1C1C : 0xFFCFCFCF),
    heading: gray[900],
    body: gray[800],
    subdued: gray[700],
    detail: gray[600],
    neutral: gray[dark ? 500 : 700],
    disabled: gray[400],
    disabledFill: gray[100],
    line: gray[300],
  );
  // What is chosen: a full plate, dark in light mode and light in dark mode.
  T? chosen<T>(Set<WidgetState> states, T value) =>
      states.contains(WidgetState.selected) ? value : null;
  final plate = SpectrumStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => chosen(states, gray[800]),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => chosen(states, gray[25]),
    ),
    iconColor: WidgetStateProperty.resolveWith(
      (states) => chosen(states, gray[25]),
    ),
  );
  return (dark ? SpectrumThemeData.dark() : SpectrumThemeData.light()).copyWith(
    colors: colors,
    corners: const SpectrumCorners(
      control: 4,
      box: 2,
      card: 4,
      menu: 4,
      panel: 4,
    ),
    // Only the button that decides is filled; the others have a line.
    outlinedButtons: const {
      SpectrumButtonVariant.primary,
      SpectrumButtonVariant.secondary,
      SpectrumButtonVariant.negative,
    },
    segmentedStyle: plate,
    toggleButtonStyle: plate,
    // Cards and lists are sunk into their panel, with a line and no shadow.
    cardStyle: SpectrumStyle(
      backgroundColor: WidgetStatePropertyAll(gray[25]),
      side: WidgetStatePropertyAll(
        BorderSide(color: dark ? colors.layer1 : gray[200]),
      ),
      shadows: const WidgetStatePropertyAll([]),
    ),
    boardStyle: SpectrumStyle(
      borderRadius: WidgetStatePropertyAll(BorderRadius.circular(4)),
    ),
    actionButtonStyle: SpectrumStyle(
      side: WidgetStatePropertyAll(BorderSide(color: gray[300])),
    ),
  );
}

const _lightGrays = [
  0xFFFFFFFF, 0xFFFAFAFA, 0xFFF5F5F5, //
  0xFFDEDEDE, 0xFFD1D1D1, 0xFFB8B8B8, 0xFF9E9E9E, 0xFF808080, //
  0xFF666666, 0xFF4B4B4B, 0xFF323232, 0xFF1F1F1F, 0xFF000000,
];

const _darkGrays = [
  0xFF252525, 0xFF2A2A2A, 0xFF2F2F2F, //
  0xFF454545, 0xFF505050, 0xFF5C5C5C, 0xFF787878, 0xFF6E6E6E, //
  0xFF9A9A9A, 0xFFBDBDBD, 0xFFE3E3E3, 0xFFF2F2F2, 0xFFFFFFFF,
];
```
