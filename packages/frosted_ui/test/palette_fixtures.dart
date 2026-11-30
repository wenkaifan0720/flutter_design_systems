/// The palettes the tests run every part in: Frosted's own, Opal, and five
/// an app could make, each from one accent through [FrostedThemeData.from],
/// so every test proves that an app's own palettes hold. The docs site
/// carries the same five as copyable code.
library;

import 'package:frosted_ui/frosted_ui.dart';

// Each palette's accent; opal is Frosted's own theme.
const Map<String, (String, Color?)> _palettes = {
  'opal': ('Opal', null),
  'quartz': ('Quartz', Color(0xFF5B50E6)),
  'garnet': ('Garnet', Color(0xFFC42648)),
  'glacier': ('Glacier', Color(0xFF0B7D8C)),
  'jade': ('Jade', Color(0xFF00834A)),
  'copper': ('Copper', Color(0xFFC7470A)),
};

/// The palettes, Opal first: each one's swatches are its theme's act and
/// canvas, by day and by night.
final List<RawNamedPalette> testPalettes = [
  for (final MapEntry(key: id, value: (label, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [
        testTheme(id).colorScheme.accent,
        testTheme(id).colorScheme.background,
      ],
      darkSwatches: [
        testTheme(id, Brightness.dark).colorScheme.accent,
        testTheme(id, Brightness.dark).colorScheme.background,
      ],
    ),
];

final Map<(String, Brightness), FrostedThemeData> _made = {};

/// [id]'s theme in [brightness]; the same arguments give the same instance.
/// An id none of them has gives Opal, as a stored choice the app no longer
/// offers would.
FrostedThemeData testTheme(
  String id, [
  Brightness brightness = Brightness.light,
]) => switch (_palettes[id]?.$2) {
  final accent? => _made[(id, brightness)] ??= FrostedThemeData.from(
    accent: accent,
    brightness: brightness,
    id: id,
  ),
  null => FrostedThemeData.opal(brightness),
};
