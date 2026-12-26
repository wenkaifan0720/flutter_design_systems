// Quire is the package default. The five additional palettes use the public
// ledger_ui theme API and supply colours for light and dark mode.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each palette as an app writes it: its paper, ink and seal in light mode, and
// what it takes in dark mode where the derived dark isn't the one wanted.
// In light mode terracotta, indigo and verdigris write in their seal's hue, as
// prussian does: a dark ink of the accent's own colour.
LedgerThemeData _terracotta(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFBF7F0),
  text: const Color(0xFF3D180D),
  accent: const Color(0xFFA63F1F),
  // A crimson for spending past a limit, so it never reads as the clay seal.
  over: const Color(0xFFA01848),
  darkPaper: const Color(0xFF17120F),
  darkText: const Color(0xFFF6EEE3),
  darkAccent: const Color(0xFFE08A57),
  brightness: brightness,
);

LedgerThemeData _indigo(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF4F6FA),
  text: const Color(0xFF1B1C4B),
  accent: const Color(0xFF3A3FD8),
  darkPaper: const Color(0xFF10141C),
  darkText: const Color(0xFFEDF1F7),
  darkAccent: const Color(0xFF2E6BFF),
  brightness: brightness,
);

LedgerThemeData _verdigris(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF3F7F9),
  // Less of the teal than the other two, so a goal behind (the second ink)
  // stays apart from money in (the seal).
  text: const Color(0xFF172426),
  accent: const Color(0xFF0B7D8C),
  darkPaper: const Color(0xFF0F1A1F),
  darkText: const Color(0xFFE9EFF4),
  darkAccent: const Color(0xFF3FB6C6),
  brightness: brightness,
);

LedgerThemeData _carbon(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFFFFFF),
  text: const Color(0xFF111111),
  accent: const Color(0xFF111111),
  // By lamplight the words a step down from white, so the seal stands out
  // as the one bright mark.
  darkPaper: const Color(0xFF141414),
  darkText: const Color(0xFFE0E0E0),
  darkAccent: const Color(0xFFFFFFFF),
  brightness: brightness,
);

LedgerThemeData _prussian(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFECE2C8),
  text: const Color(0xFF182640),
  accent: const Color(0xFF1F4E86),
  darkPaper: const Color(0xFF0F1E33),
  darkText: const Color(0xFFECE2C8),
  brightness: brightness,
);

const Map<String, String> _labels = {
  'terracotta': 'Terracotta',
  'indigo': 'Indigo',
  'verdigris': 'Verdigris',
  'carbon': 'Carbon',
  'prussian': 'Prussian',
};

final Map<String, LedgerThemeData Function(Brightness)> _builders = {
  'terracotta': _terracotta,
  'indigo': _indigo,
  'verdigris': _verdigris,
  'carbon': _carbon,
  'prussian': _prussian,
};

/// The theme of palette [id] in [brightness]; Quire for any other id.
LedgerThemeData ledgerPaletteTheme(String id, Brightness brightness) =>
    switch (_builders[id]) {
      final build? => build(brightness),
      null => LedgerThemeData.fromPalette(
        LedgerThemeData.defaultPalette,
        brightness,
      ),
    };

/// The six palettes, Quire first, for a palette picker (each drawn by
/// LedgerPaletteSwatch): each one's seal and paper as its theme draws them.
final List<RawNamedPalette> ledgerPalettes = [
  LedgerThemeData.defaultPalette,
  for (final MapEntry(key: id, value: label) in _labels.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [
        ledgerPaletteTheme(id, Brightness.light).accent,
        ledgerPaletteTheme(id, Brightness.light).background,
      ],
      darkSwatches: [
        ledgerPaletteTheme(id, Brightness.dark).accent,
        ledgerPaletteTheme(id, Brightness.dark).background,
      ],
    ),
];
