// Civic's five palettes beside its own, which left the package in 1.0.0, as
// the docs site gives them to copy: an app's own palettes, built on the
// public API (CivicThemeData.fromPalette takes each first swatch as the
// action). The suite keeps checking them, so a custom palette keeps its
// contrast, its tones and its meaning.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';

/// `harbour`: a deep sea teal.
const RawNamedPalette harbour = RawNamedPalette(
  id: 'harbour',
  label: 'Harbour',
  swatches: [Color(0xFF00586A)],
  darkSwatches: [Color(0xFF66C8DA)],
);

/// `indigo`: a blue-violet ink.
const RawNamedPalette indigo = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFF343F9C)],
  darkSwatches: [Color(0xFFB4BCF5)],
);

/// `heather`: a moorland violet.
const RawNamedPalette heather = RawNamedPalette(
  id: 'heather',
  label: 'Heather',
  swatches: [Color(0xFF5A2D91)],
  darkSwatches: [Color(0xFFC5AEF2)],
);

/// `plum`: a red-violet.
const RawNamedPalette plum = RawNamedPalette(
  id: 'plum',
  label: 'Plum',
  swatches: [Color(0xFF7E1F5E)],
  darkSwatches: [Color(0xFFF0A6D2)],
);

/// `slate`: a near-black grey, the quietest.
const RawNamedPalette slate = RawNamedPalette(
  id: 'slate',
  label: 'Slate',
  swatches: [Color(0xFF25313B)],
  darkSwatches: [Color(0xFFD3DCE3)],
);

/// Civic's own first, then the five.
const List<RawNamedPalette> civicPalettes = [
  CivicThemeData.defaultPalette,
  harbour,
  indigo,
  heather,
  plum,
  slate,
];

/// The theme of the palette [id] names, by [brightness].
CivicThemeData civicPreset(String id, Brightness brightness) =>
    CivicThemeData.fromPalette(
      civicPalettes.firstWhere((p) => p.id == id),
      brightness,
    );
