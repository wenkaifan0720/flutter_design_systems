// Clay's five palettes beside its own, which left the package in 1.0.0, as
// the docs site gives them to copy (packs/_v100_1129/clay/palettes.dart):
// built on the public API as an app builds its own. The suite keeps checking
// them, so a custom palette keeps its contrast, tones and layout.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One of Clay's palettes: its [named] id, label and swatches for a picker
/// (a `ClayRadioGroup` with `ClayPaletteSwatch`), and its colours by
/// [day] and by [night].
class ClayPalette {
  /// The palette [named] on [day]'s and [night]'s colours.
  const ClayPalette(this.named, this.day, this.night);

  /// Its id, label and swatches (its key, then its ground).
  final RawNamedPalette named;

  /// Its colours by day.
  final ClayColors day;

  /// Its colours by night.
  final ClayColors night;

  /// The id an app stores.
  String get id => named.id;

  /// The name a picker shows.
  String get label => named.label;

  /// Its theme at [brightness], for `ClayApp(theme:, darkTheme:)` or a
  /// `ClayHost`.
  ClayThemeData theme(Brightness brightness, {ClayDensity? density}) =>
      ClayThemeData(
        colors: brightness == Brightness.dark ? night : day,
        density: density,
      );
}

RawNamedPalette _named(String id, ClayColors day, ClayColors night) =>
    RawNamedPalette(
      id: id,
      label: id[0].toUpperCase() + id.substring(1),
      swatches: [day.accent, day.background],
      darkSwatches: [night.accent, night.background],
    );

ClayPalette _palette(String id, ClayColors day, ClayColors night) =>
    ClayPalette(_named(id, day, night), day, night);

/// `clay`: Clay's own, the package's default ([ClayThemeData.defaultPalette],
/// [ClayColors.light] and [ClayColors.dark]): white clay on a pale lilac
/// ground, a coral key.
const ClayPalette clay = ClayPalette(
  ClayThemeData.defaultPalette,
  ClayColors.light(),
  ClayColors.dark(),
);

/// `mint`: a pale mint clay on a mint-grey ground, a fresh mint key; by night a
/// deep green-grey ground and the same mint key.
final ClayPalette mint = _palette(
  'mint',
  const ClayColors.light().copyWith(
    background: const Color(0xFFE4EEE6),
    backgroundShade: const Color(0xFF097855),
    clay: const Color(0xFFF8FCF7),
    clayShade: const Color(0xFF268763),
    well: const Color(0xFFD3E4D9),
    text: const Color(0xFF1A2C23),
    textSecondary: const Color(0xFF406352),
    textDisabled: const Color(0xFF778E81),
    accent: const Color(0xFF3CC594),
    onAccent: const Color(0xFF1A2C23),
    accentText: const Color(0xFF007251),
    focus: const Color(0xFF007251),
    inverse: const Color(0xFF093323),
    onInverse: const Color(0xFFEFF8F0),
    scrim: const Color(0x590A2E20),
    paletteTint: ClayTint.mint,
  ),
  const ClayColors.dark().copyWith(
    background: const Color(0xFF0E1914),
    backgroundShade: const Color(0xFF000603),
    clay: const Color(0xFF1F2A24),
    clayShade: const Color(0xFF030C08),
    well: const Color(0xFF07120D),
    text: const Color(0xFFE8F5EB),
    textSecondary: const Color(0xFFADBAB1),
    textDisabled: const Color(0xFF636F67),
    accent: const Color(0xFF3CC594),
    onAccent: const Color(0xFF18231D),
    accentText: const Color(0xFF3CC594),
    focus: const Color(0xFF3CC594),
    inverse: const Color(0xFFE2EFE6),
    onInverse: const Color(0xFF18231D),
    scrim: const Color(0x99000603),
    paletteTint: ClayTint.mint,
  ),
);

/// `sky`: a pale blue clay on a cool blue-grey ground, a sky-blue key; by night
/// a deep navy ground and the same blue key.
final ClayPalette sky = _palette(
  'sky',
  const ClayColors.light().copyWith(
    background: const Color(0xFFE7ECF5),
    backgroundShade: const Color(0xFF316CA5),
    clay: const Color(0xFFFAFAFF),
    clayShade: const Color(0xFF437BB5),
    well: const Color(0xFFD8E1EF),
    text: const Color(0xFF1F2935),
    textSecondary: const Color(0xFF495E77),
    textDisabled: const Color(0xFF7E8A9C),
    accent: const Color(0xFF5B9DF5),
    onAccent: const Color(0xFF1F2935),
    accentText: const Color(0xFF0864B9),
    focus: const Color(0xFF0864B9),
    inverse: const Color(0xFF152E47),
    onInverse: const Color(0xFFF2F5FE),
    scrim: const Color(0x5914293F),
    paletteTint: ClayTint.sky,
  ),
  const ClayColors.dark().copyWith(
    background: const Color(0xFF0B1826),
    backgroundShade: const Color(0xFF00040D),
    clay: const Color(0xFF1C2937),
    clayShade: const Color(0xFF010B18),
    well: const Color(0xFF05111E),
    text: const Color(0xFFECF2FE),
    textSecondary: const Color(0xFFABB8CB),
    textDisabled: const Color(0xFF616D7E),
    accent: const Color(0xFF5B9DF5),
    onAccent: const Color(0xFF152130),
    accentText: const Color(0xFF5B9DF5),
    focus: const Color(0xFF5B9DF5),
    inverse: const Color(0xFFE5ECFA),
    onInverse: const Color(0xFF152130),
    scrim: const Color(0x9900050E),
    paletteTint: ClayTint.sky,
  ),
);

/// `butter`: a warm cream clay on a butter ground, a butter-yellow key; by night
/// a warm charcoal ground and the same yellow key.
final ClayPalette butter = _palette(
  'butter',
  const ClayColors.light().copyWith(
    background: const Color(0xFFF4EBD7),
    backgroundShade: const Color(0xFF7E6700),
    clay: const Color(0xFFFFFAF6),
    clayShade: const Color(0xFF8F760E),
    well: const Color(0xFFEBDFC3),
    text: const Color(0xFF2E2812),
    textSecondary: const Color(0xFF685B30),
    textDisabled: const Color(0xFF948869),
    accent: const Color(0xFFFFC23D),
    onAccent: const Color(0xFF2E2812),
    accentText: const Color(0xFF825D00),
    focus: const Color(0xFF825D00),
    inverse: const Color(0xFF362C02),
    onInverse: const Color(0xFFFEF5E2),
    scrim: const Color(0x59312703),
    paletteTint: ClayTint.butter,
  ),
  const ClayColors.dark().copyWith(
    background: const Color(0xFF191710),
    backgroundShade: const Color(0xFF050401),
    clay: const Color(0xFF2A2820),
    clayShade: const Color(0xFF0C0A05),
    well: const Color(0xFF12100A),
    text: const Color(0xFFF8F1E5),
    textSecondary: const Color(0xFFBDB7AC),
    textDisabled: const Color(0xFF706C63),
    accent: const Color(0xFFFFC23D),
    onAccent: const Color(0xFF232019),
    accentText: const Color(0xFFFFC23D),
    focus: const Color(0xFFFFC23D),
    inverse: const Color(0xFFF2EBE0),
    onInverse: const Color(0xFF232019),
    scrim: const Color(0x99060402),
    paletteTint: ClayTint.butter,
  ),
);

/// `peach`: a soft peach clay on a blush-apricot ground, an apricot key; by
/// night a warm charcoal ground and the same apricot key.
final ClayPalette peach = _palette(
  'peach',
  const ClayColors.light().copyWith(
    background: const Color(0xFFFEE7DC),
    backgroundShade: const Color(0xFFA05526),
    clay: const Color(0xFFFFF9F8),
    clayShade: const Color(0xFFB26434),
    well: const Color(0xFFF9DACB),
    text: const Color(0xFF382318),
    textSecondary: const Color(0xFF7B533C),
    textDisabled: const Color(0xFFA48272),
    accent: const Color(0xFFFF9A62),
    onAccent: const Color(0xFF382318),
    accentText: const Color(0xFF9E4D1C),
    focus: const Color(0xFF9E4D1C),
    inverse: const Color(0xFF46240F),
    onInverse: const Color(0xFFFFF3EE),
    scrim: const Color(0x593F200E),
    paletteTint: ClayTint.peach,
  ),
  const ClayColors.dark().copyWith(
    background: const Color(0xFF1C1512),
    backgroundShade: const Color(0xFF070302),
    clay: const Color(0xFF2E2622),
    clayShade: const Color(0xFF0F0906),
    well: const Color(0xFF150F0B),
    text: const Color(0xFFFEEFE8),
    textSecondary: const Color(0xFFC2B5AF),
    textDisabled: const Color(0xFF756A65),
    accent: const Color(0xFFFF9A62),
    onAccent: const Color(0xFF271F1B),
    accentText: const Color(0xFFFF9A62),
    focus: const Color(0xFFFF9A62),
    inverse: const Color(0xFFF8E9E3),
    onInverse: const Color(0xFF271F1B),
    scrim: const Color(0x99080402),
    paletteTint: ClayTint.peach,
  ),
);

/// `lavender`: a warm white clay on a pale stone ground, a lavender key; by
/// night a warm graphite ground and the same lavender key.
final ClayPalette lavender = _palette(
  'lavender',
  const ClayColors.light().copyWith(
    background: const Color(0xFFF3EAE3),
    backgroundShade: const Color(0xFF7C6648),
    clay: const Color(0xFFFFFAF7),
    clayShade: const Color(0xFF8C7456),
    well: const Color(0xFFE9DED5),
    text: const Color(0xFF30271B),
    textSecondary: const Color(0xFF665A4C),
    textDisabled: const Color(0xFF91877C),
    accent: const Color(0xFFA391FA),
    onAccent: const Color(0xFF30271B),
    accentText: const Color(0xFF6654B8),
    focus: const Color(0xFF6654B8),
    inverse: const Color(0xFF352B1D),
    onInverse: const Color(0xFFFCF4ED),
    scrim: const Color(0x5930271B),
    paletteTint: ClayTint.lilac,
  ),
  const ClayColors.dark().copyWith(
    background: const Color(0xFF191613),
    backgroundShade: const Color(0xFF050402),
    clay: const Color(0xFF2B2723),
    clayShade: const Color(0xFF0C0A07),
    well: const Color(0xFF13100C),
    text: const Color(0xFFF9F0EA),
    textSecondary: const Color(0xFFBDB6B0),
    textDisabled: const Color(0xFF716B66),
    accent: const Color(0xFFA391FA),
    onAccent: const Color(0xFF23201C),
    accentText: const Color(0xFFA391FA),
    focus: const Color(0xFFA391FA),
    inverse: const Color(0xFFF3EBE4),
    onInverse: const Color(0xFF23201C),
    scrim: const Color(0x99060403),
    paletteTint: ClayTint.lilac,
  ),
);

/// The six, Clay's own first.
final List<ClayPalette> clayPalettes = [
  clay,
  mint,
  sky,
  butter,
  peach,
  lavender,
];
