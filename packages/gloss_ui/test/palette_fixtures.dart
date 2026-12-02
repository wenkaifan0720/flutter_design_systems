/// The palettes the tests run every part in: Gloss's own and five an app
/// could make, each moulded from one gel through [GlossThemeData.from], so
/// every test proves that an app's own palettes hold. The docs site carries
/// the same five as copyable code.
library;

import 'package:gloss_ui/gloss_ui.dart';

// Each palette's gel; jade is Gloss's own theme.
const Map<String, (String, Color?)> _palettes = {
  'jade': ('Jade', null),
  'sapphire': ('Sapphire', Color(0xFF1E5BC6)),
  'amethyst': ('Amethyst', Color(0xFF7B3FB5)),
  'amber': ('Amber', Color(0xFFC25E00)),
  'rose': ('Rose', Color(0xFFC0306E)),
  'teal': ('Teal', Color(0xFF007C8A)),
};

/// The palettes, Gloss's own first: each one's swatch is its theme's gel and
/// page, by day and by night.
final List<RawNamedPalette> testPalettes = [
  for (final MapEntry(key: id, value: (label, _)) in _palettes.entries)
    RawNamedPalette(
      id: id,
      label: label,
      swatches: [testTheme(id).colors.jade, testTheme(id).colors.page],
      darkSwatches: [
        testTheme(id, Brightness.dark).colors.jade,
        testTheme(id, Brightness.dark).colors.page,
      ],
    ),
];

final Map<(String, Brightness), GlossThemeData> _made = {};

/// [id]'s theme in [brightness]; the same arguments give the same instance.
GlossThemeData testTheme(
  String id, [
  Brightness brightness = Brightness.light,
]) => _made[(id, brightness)] ??= switch (_palettes[id]) {
  null => throw ArgumentError.value(id, 'id'),
  (_, null) => GlossThemeData.jade(brightness),
  (_, final Color gel) => GlossThemeData.from(gel: gel, brightness: brightness),
};
