// Test fixtures: the five palettes beyond the default, as the docs site gives
// them to an app, so the suite keeps proving that an app's own palettes hold.
import 'package:minimal_ui/minimal_ui.dart';

/// The six palettes, the default first: what a palette choice lists, each
/// with its label and its accent and ground by day and by night as swatches
/// (what [MinimalPaletteSwatch] draws), and the id an app stores and hands
/// back to [minimalPaletteTheme].
const List<RawNamedPalette> minimalPalettes = <RawNamedPalette>[
  RawNamedPalette(
    id: 'standard',
    label: 'Standard',
    swatches: [Color(0xFF3E63DD), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF4669E0), Color(0xFF0E0E11)],
  ),
  RawNamedPalette(
    id: 'graphite',
    label: 'Graphite',
    swatches: [Color(0xFF17171A), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFEDEDF0), Color(0xFF0E0E11)],
  ),
  RawNamedPalette(
    id: 'ember',
    label: 'Ember',
    swatches: [Color(0xFFE5602F), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFFF8A5C), Color(0xFF110F0E)],
  ),
  RawNamedPalette(
    id: 'iris',
    label: 'Iris',
    swatches: [Color(0xFF9417CF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFC05EED), Color(0xFF0E0E13)],
  ),
  RawNamedPalette(
    id: 'lagoon',
    label: 'Lagoon',
    swatches: [Color(0xFF0E7490), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF22B8D6), Color(0xFF0C0E13)],
  ),
  RawNamedPalette(
    id: 'berry',
    label: 'Berry',
    swatches: [Color(0xFFB0278F), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFE86AB8), Color(0xFF0D0E13)],
  ),
];

/// The theme of one of [minimalPalettes], by its id, by day or by night.
/// The same id and brightness return the same theme, so a rebuild that asks
/// again changes nothing. Throws [ArgumentError] for another id.
///
/// `standard` is Minimal's own ([MinimalThemeData.standard]); `graphite`
/// spends the ink itself as the accent and `ember` an orange on warm
/// neutrals, each drawn role by role; `iris` (a purple on cool greys),
/// `lagoon` (a cyan on slate greys) and `berry` (a magenta on zinc greys)
/// are drawn from an accent and a neutral by [MinimalThemeData.from], the
/// accent lifted by night.
MinimalThemeData minimalPaletteTheme(String id, Brightness brightness) {
  final night = brightness == Brightness.dark;
  return _themes[(id, brightness)] ??= switch (id) {
    'standard' => MinimalThemeData.standard(brightness),
    'graphite' => night ? _graphiteNight : _graphiteDay,
    'ember' => night ? _emberNight : _emberDay,
    'iris' => _from(
      id,
      night ? const Color(0xFFC05EED) : const Color(0xFF9417CF),
      const Color(0xFF8E8C99),
      brightness,
    ),
    'lagoon' => _from(
      id,
      night ? const Color(0xFF22B8D6) : const Color(0xFF0E7490),
      const Color(0xFF64748B),
      brightness,
    ),
    'berry' => _from(
      id,
      night ? const Color(0xFFE86AB8) : const Color(0xFFB0278F),
      const Color(0xFF71717A),
      brightness,
    ),
    _ => throw ArgumentError.value(
      id,
      'id',
      'not one of minimalPalettes '
          '(${[for (final palette in minimalPalettes) palette.id].join(', ')})',
    ),
  };
}

final Map<(String, Brightness), MinimalThemeData> _themes = {};

MinimalThemeData _from(
  String id,
  Color primary,
  Color neutral,
  Brightness brightness,
) => MinimalThemeData.from(
  primary: primary,
  neutral: neutral,
  brightness: brightness,
).copyWith(id: id);

final MinimalThemeData _graphiteDay = MinimalThemeData(
  id: 'graphite',
  colors: const MinimalColors(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFFF7F7F8),
    sunken: Color(0xFFF2F2F4),
    surfaceInverse: Color(0xFF17171A),
    border: Color(0xFFE8E8EB),
    borderStrong: Color(0xFFD4D4D9),
    input: Color(0xFF8E8E98),
    foreground: Color(0xFF17171A),
    mutedForeground: Color(0xFF6E6E78),
    textTertiary: Color(0xFFA1A1AA),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFF17171A),
    primaryForeground: Color(0xFFFFFFFF),
    primarySubtle: Color(0xFFF0F0F2),
    primaryText: Color(0xFF17171A),
    success: Color(0xFF2F9E66),
    onSuccess: Color(0xFF17171A),
    successSubtle: Color(0xFFE8F6EF),
    successText: Color(0xFF1E7A4C),
    warning: Color(0xFFC27B00),
    warningSubtle: Color(0xFFFDF4E3),
    warningText: Color(0xFFA15F00),
    destructive: Color(0xFFD63535),
    destructiveForeground: Color(0xFFFFFFFF),
    destructiveSubtle: Color(0xFFFCEBEB),
    destructiveText: Color(0xFFC22F2F),
    info: Color(0xFF17171A),
    overlay: Color(0x610A0A0E),
    ring: Color(0xFF17171A),
    selection: Color(0xFFF0F0F2),
  ),
);

final MinimalThemeData _graphiteNight = MinimalThemeData(
  id: 'graphite',
  colors: const MinimalColors(
    brightness: Brightness.dark,
    background: Color(0xFF0E0E11),
    card: Color(0xFF0E0E11),
    muted: Color(0xFF1A1A1F),
    sunken: Color(0xFF1D1D22),
    surfaceInverse: Color(0xFFEDEDF0),
    border: Color(0xFF27272C),
    borderStrong: Color(0xFF3A3A42),
    input: Color(0xFF66666F),
    foreground: Color(0xFFEDEDF0),
    mutedForeground: Color(0xFF8B8B96),
    textTertiary: Color(0xFF5C5C66),
    textInverse: Color(0xFF0E0E11),
    primary: Color(0xFFEDEDF0),
    primaryForeground: Color(0xFF0E0E11),
    primarySubtle: Color(0xFF1F1F24),
    primaryText: Color(0xFFEDEDF0),
    success: Color(0xFF4CC38A),
    onSuccess: Color(0xFF0E0E11),
    successSubtle: Color(0xFF13261D),
    successText: Color(0xFF4CC38A),
    warning: Color(0xFFF5B642),
    warningSubtle: Color(0xFF2A2112),
    warningText: Color(0xFFF5B642),
    destructive: Color(0xFFD63535),
    destructiveForeground: Color(0xFFFFFFFF),
    destructiveSubtle: Color(0xFF2C1515),
    destructiveText: Color(0xFFF06B6B),
    info: Color(0xFFEDEDF0),
    overlay: Color(0x99000000),
    ring: Color(0xFFEDEDF0),
    selection: Color(0xFF1F1F24),
  ),
);

final MinimalThemeData _emberDay = MinimalThemeData(
  id: 'ember',
  colors: const MinimalColors(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFFF8F7F5),
    sunken: Color(0xFFF3F1EE),
    surfaceInverse: Color(0xFF1B1917),
    border: Color(0xFFEAE7E3),
    borderStrong: Color(0xFFD7D2CC),
    input: Color(0xFF8F8A84),
    foreground: Color(0xFF1B1917),
    mutedForeground: Color(0xFF726D67),
    textTertiary: Color(0xFFA8A29B),
    textInverse: Color(0xFFFFFFFF),
    primary: Color(0xFFE5602F),
    primaryForeground: Color(0xFF1B1917),
    primarySubtle: Color(0xFFFCEEE8),
    primaryText: Color(0xFFB5461C),
    success: Color(0xFF2F9E66),
    onSuccess: Color(0xFF1B1917),
    successSubtle: Color(0xFFE8F6EF),
    successText: Color(0xFF1E7A4C),
    warning: Color(0xFFA88400),
    warningSubtle: Color(0xFFFAF4DC),
    warningText: Color(0xFF846800),
    destructive: Color(0xFFC2305A),
    destructiveForeground: Color(0xFFFFFFFF),
    destructiveSubtle: Color(0xFFFBE9EE),
    destructiveText: Color(0xFFC2305A),
    info: Color(0xFFB5461C),
    overlay: Color(0x61110F0E),
    ring: Color(0xFFE5602F),
    selection: Color(0xFFFCEEE8),
  ),
);

final MinimalThemeData _emberNight = MinimalThemeData(
  id: 'ember',
  colors: const MinimalColors(
    brightness: Brightness.dark,
    background: Color(0xFF110F0E),
    card: Color(0xFF110F0E),
    muted: Color(0xFF1E1B19),
    sunken: Color(0xFF221F1C),
    surfaceInverse: Color(0xFFF2EFEC),
    border: Color(0xFF2B2724),
    borderStrong: Color(0xFF3F3934),
    input: Color(0xFF716A64),
    foreground: Color(0xFFF2EFEC),
    mutedForeground: Color(0xFF968F88),
    textTertiary: Color(0xFF5F5953),
    textInverse: Color(0xFF110F0E),
    primary: Color(0xFFFF8A5C),
    primaryForeground: Color(0xFF110F0E),
    primarySubtle: Color(0xFF2E1B13),
    primaryText: Color(0xFFFF8A5C),
    success: Color(0xFF4CC38A),
    onSuccess: Color(0xFF110F0E),
    successSubtle: Color(0xFF13261D),
    successText: Color(0xFF4CC38A),
    warning: Color(0xFFEACB5A),
    warningSubtle: Color(0xFF26210F),
    warningText: Color(0xFFEACB5A),
    destructive: Color(0xFFEA4E78),
    destructiveForeground: Color(0xFF110F0E),
    destructiveSubtle: Color(0xFF2E1520),
    destructiveText: Color(0xFFEA4E78),
    info: Color(0xFFFF8A5C),
    overlay: Color(0x99000000),
    ring: Color(0xFFFF8A5C),
    selection: Color(0xFF2E1B13),
  ),
);
