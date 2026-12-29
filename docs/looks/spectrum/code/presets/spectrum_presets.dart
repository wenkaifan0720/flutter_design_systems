import 'package:spectrum_ui/spectrum_ui.dart';

/// A preset: a name, a line on what it is, and its theme in light and dark mode.
/// Its accent is its own unless an app picks one of Spectrum's hues.
class SpectrumPreset {
  const SpectrumPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.theme,
  });

  final String id;
  final String name;
  final String description;
  final SpectrumThemeData Function(Brightness brightness, {SpectrumHue? accent})
  theme;
}

/// Spectrum's presets beside its own look. Copy one into an app.
const spectrumPresets = <SpectrumPreset>[
  SpectrumPreset(
    id: 'editing_suite',
    name: 'Editing suite',
    description:
        'After the first Spectrum: the grey rooms of a picture editor, square '
        'panels with gutters between them, sunken lists and a dark plate on the '
        'chosen tool.',
    theme: editingSuite,
  ),
];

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

// The greys from 25 to 1000. The first ones are what lists and fields are sunk
// into: darker than a panel in dark mode.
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
