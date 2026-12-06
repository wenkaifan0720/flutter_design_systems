/// The palettes the tests run every part in: Ledger's own, Quire, and five
/// an app could make, each from its paper, ink and seal through
/// [LedgerThemeData.from], so every test proves that an app's own palettes
/// hold. The docs site carries the same five as copyable code.
library;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

// Each palette as an app writes it: its paper, ink and seal by day, and
// what it takes by lamplight where the derived night isn't the one wanted.
// By day terracotta, indigo and verdigris write in their seal's hue, as
// prussian does: a dark ink of the accent's own colour.
LedgerThemeData _terracotta(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFBF7F0),
  ink: const Color(0xFF3D180D),
  accent: const Color(0xFFA63F1F),
  // A crimson for spending past a limit, so it never reads as the clay seal.
  over: const Color(0xFFA01848),
  nightPaper: const Color(0xFF17120F),
  nightInk: const Color(0xFFF6EEE3),
  nightAccent: const Color(0xFFE08A57),
  brightness: brightness,
);

LedgerThemeData _indigo(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF4F6FA),
  ink: const Color(0xFF1B1C4B),
  accent: const Color(0xFF3A3FD8),
  nightPaper: const Color(0xFF10141C),
  nightInk: const Color(0xFFEDF1F7),
  nightAccent: const Color(0xFF2E6BFF),
  brightness: brightness,
);

LedgerThemeData _verdigris(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFF3F7F9),
  // Less of the teal than the other two, so a goal behind (the second ink)
  // stays apart from money in (the seal).
  ink: const Color(0xFF172426),
  accent: const Color(0xFF0B7D8C),
  nightPaper: const Color(0xFF0F1A1F),
  nightInk: const Color(0xFFE9EFF4),
  nightAccent: const Color(0xFF3FB6C6),
  brightness: brightness,
);

LedgerThemeData _carbon(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFFFFFFF),
  ink: const Color(0xFF111111),
  accent: const Color(0xFF111111),
  // By lamplight the words a step down from white, so the seal stands out
  // as the one bright mark.
  nightPaper: const Color(0xFF141414),
  nightInk: const Color(0xFFE0E0E0),
  nightAccent: const Color(0xFFFFFFFF),
  brightness: brightness,
);

LedgerThemeData _prussian(Brightness brightness) => LedgerThemeData.from(
  paper: const Color(0xFFECE2C8),
  ink: const Color(0xFF182640),
  accent: const Color(0xFF1F4E86),
  nightPaper: const Color(0xFF0F1E33),
  nightInk: const Color(0xFFECE2C8),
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

/// Quire first, then the five: each one's swatches are its seal and its
/// paper, by day and by lamplight, as its theme draws them.
final List<RawNamedPalette> testPalettes = [
  LedgerThemeData.defaultPalette,
  for (final MapEntry(key: id, value: label) in _labels.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [testTheme(id).accent, testTheme(id).background],
      darkSwatches: [
        testTheme(id, Brightness.dark).accent,
        testTheme(id, Brightness.dark).background,
      ],
    ),
];

final Map<(String, Brightness), LedgerThemeData> _made = {};

/// [id]'s theme in [brightness]; the same arguments give the same instance.
/// Quire, or an id none of them has, is Ledger's own book.
LedgerThemeData testTheme(
  String id, [
  Brightness brightness = Brightness.light,
]) => switch (_builders[id]) {
  final build? => _made[(id, brightness)] ??= build(
    brightness,
  ).copyWith(id: id),
  null => LedgerThemeData.fromPalette(
    LedgerThemeData.defaultPalette,
    brightness,
  ),
};
