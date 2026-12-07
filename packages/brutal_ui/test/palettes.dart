// Brutal's five palettes beside its own, which left the package in 1.0.0, as
// the docs site gives them to copy: built on the public API as an app
// builds its own. The suite keeps checking them, so a custom palette keeps
// its contrast, tones and layout.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// One of Brutal's palettes: its [named] id, label and swatches for a picker
/// (a `BrutalRadioGroup` with `BrutalPaletteSwatch`), and its colours by
/// [day] and by [night].
class BrutalPalette {
  /// The palette [named] on [day]'s and [night]'s colours.
  const BrutalPalette(this.named, this.day, this.night);

  /// Its id, label and swatches (its signal, its lead block, its page).
  final RawNamedPalette named;

  /// Its colours by day.
  final BrutalColors day;

  /// Its colours by night.
  final BrutalColors night;

  /// The id an app stores.
  String get id => named.id;

  /// The name a picker shows.
  String get label => named.label;

  /// Its theme at [brightness], for `BrutalApp(theme:, darkTheme:)` or a
  /// `BrutalHost`.
  BrutalThemeData theme(
    Brightness brightness, {
    BrutalDensity? density,
    RawTypeface typeface = BrutalThemeData.spaceGrotesk,
  }) => BrutalThemeData(
    colors: brightness == Brightness.dark ? night : day,
    density: density,
    typeface: typeface,
  );
}

/// `raw`: Brutal's own, the package's default
/// ([BrutalThemeData.defaultPalette], [BrutalColors.light] and
/// [BrutalColors.dark]): a signal orange and a lime lead on a white page.
const BrutalPalette raw = BrutalPalette(
  BrutalThemeData.defaultPalette,
  BrutalColors.light(),
  BrutalColors.dark(),
);

/// `poster`: bright primaries on a white page, a yellow signal and a green
/// lead, cobalt, hot pink and violet blocks.
const BrutalPalette poster = BrutalPalette(
  RawNamedPalette(
    id: 'poster',
    label: 'Poster',
    swatches: [Color(0xFFFFD000), Color(0xFF2ED573), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFFFD60A), Color(0xFF3DDC7A), Color(0xFF121212)],
  ),
  BrutalColors(
    brightness: Brightness.light,
    paper: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF000000),
    textMuted: Color(0xFF4D4D4D),
    disabled: Color(0xFF737373),
    signal: Color(0xFFFFD000),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFD7000F),
    onDanger: Color(0xFFFFFFFF),
    lead: Color(0xFF2ED573),
    blue: Color(0xFF4F7BFF),
    pink: Color(0xFFFF4F9A),
    violet: Color(0xFF9B7BFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0x80000000),
  ),
  BrutalColors(
    brightness: Brightness.dark,
    paper: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    foreground: Color(0xFFF2F2F2),
    textMuted: Color(0xFFB3B3B3),
    disabled: Color(0xFF888888),
    signal: Color(0xFFFFD60A),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFFF5A5F),
    onDanger: Color(0xFF000000),
    lead: Color(0xFF3DDC7A),
    blue: Color(0xFF6B8FFF),
    pink: Color(0xFFFF63A8),
    violet: Color(0xFFAA8FFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0xB3000000),
  ),
);

/// `zine`: soft colours on newsprint, a coral signal and a peach lead, sky,
/// bubblegum and lilac blocks on a cream page; by night a warm near-black and a
/// crimson danger, apart from the coral.
const BrutalPalette zine = BrutalPalette(
  RawNamedPalette(
    id: 'zine',
    label: 'Zine',
    swatches: [Color(0xFFFF7A59), Color(0xFFFFC2A1), Color(0xFFF4EFE3)],
    darkSwatches: [Color(0xFFFF8C6E), Color(0xFFFFC7A8), Color(0xFF17140F)],
  ),
  BrutalColors(
    brightness: Brightness.light,
    paper: Color(0xFFF4EFE3),
    surface: Color(0xFFFFFCF4),
    foreground: Color(0xFF000000),
    textMuted: Color(0xFF4F4A42),
    disabled: Color(0xFF706A62),
    signal: Color(0xFFFF7A59),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFD7000F),
    onDanger: Color(0xFFFFFFFF),
    lead: Color(0xFFFFC2A1),
    blue: Color(0xFF8DB4FF),
    pink: Color(0xFFFFA0D2),
    violet: Color(0xFFC1A6FF),
    onBlock: Color(0xFF000000),
    scrim: Color(0x80000000),
  ),
  BrutalColors(
    brightness: Brightness.dark,
    paper: Color(0xFF17140F),
    surface: Color(0xFF231F18),
    foreground: Color(0xFFF4EFE3),
    textMuted: Color(0xFFBDB5A6),
    disabled: Color(0xFF8E877C),
    signal: Color(0xFFFF8C6E),
    onSignal: Color(0xFF000000),
    // A crimson, apart from the coral signal; black words on it at 6.5:1.
    danger: Color(0xFFFF4D6D),
    onDanger: Color(0xFF000000),
    lead: Color(0xFFFFC7A8),
    blue: Color(0xFF97BBFF),
    pink: Color(0xFFFFA8D6),
    violet: Color(0xFFC8AEFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0xB3000000),
  ),
);

/// `riso`: risograph inks on a white page, a fluorescent pink signal and a
/// yellow lead.
const BrutalPalette riso = BrutalPalette(
  RawNamedPalette(
    id: 'riso',
    label: 'Riso',
    swatches: [Color(0xFFFF48B0), Color(0xFFFFE600), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFFF5CB9), Color(0xFFFFE81F), Color(0xFF141312)],
  ),
  BrutalColors(
    brightness: Brightness.light,
    paper: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF000000),
    textMuted: Color(0xFF4D4A45),
    disabled: Color(0xFF74716B),
    signal: Color(0xFFFF48B0),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFD7000F),
    onDanger: Color(0xFFFFFFFF),
    lead: Color(0xFFFFE600),
    blue: Color(0xFF5C8DFF),
    pink: Color(0xFFFF9BD2),
    violet: Color(0xFFA68BFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0x80000000),
  ),
  BrutalColors(
    brightness: Brightness.dark,
    paper: Color(0xFF141312),
    surface: Color(0xFF201E1C),
    foreground: Color(0xFFF5F2EC),
    textMuted: Color(0xFFB7B2AA),
    disabled: Color(0xFF8A867F),
    signal: Color(0xFFFF5CB9),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFFF5A5F),
    onDanger: Color(0xFF000000),
    lead: Color(0xFFFFE81F),
    blue: Color(0xFF6E9BFF),
    pink: Color(0xFFFFA3D6),
    violet: Color(0xFFAE96FF),
    onBlock: Color(0xFF000000),
    scrim: Color(0xB3000000),
  ),
);

/// `blueprint`: cool and technical, a cobalt signal, a periwinkle lead and a
/// sky block on a pale blue page; by night a navy-black.
const BrutalPalette blueprint = BrutalPalette(
  RawNamedPalette(
    id: 'blueprint',
    label: 'Blueprint',
    swatches: [Color(0xFF4F7BFF), Color(0xFF8AA4FF), Color(0xFFE9F0FF)],
    darkSwatches: [Color(0xFF6B8FFF), Color(0xFF93ABFF), Color(0xFF0E1424)],
  ),
  BrutalColors(
    brightness: Brightness.light,
    paper: Color(0xFFE9F0FF),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF000000),
    textMuted: Color(0xFF474D5C),
    disabled: Color(0xFF656B7B),
    signal: Color(0xFF4F7BFF),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFD7000F),
    onDanger: Color(0xFFFFFFFF),
    lead: Color(0xFF8AA4FF),
    blue: Color(0xFF6CC6FF),
    pink: Color(0xFFFF85C8),
    violet: Color(0xFFA68BFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0x80000000),
  ),
  BrutalColors(
    brightness: Brightness.dark,
    paper: Color(0xFF0E1424),
    surface: Color(0xFF182036),
    foreground: Color(0xFFEAF0FF),
    textMuted: Color(0xFFAEB8D0),
    disabled: Color(0xFF838DA6),
    signal: Color(0xFF6B8FFF),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFFF5A5F),
    onDanger: Color(0xFF000000),
    lead: Color(0xFF93ABFF),
    blue: Color(0xFF79CDFF),
    pink: Color(0xFFFF8FCC),
    violet: Color(0xFFAE96FF),
    onBlock: Color(0xFF000000),
    scrim: Color(0xB3000000),
  ),
);

/// `acid`: loud, an acid green signal and an electric cyan lead, hot pink and
/// violet blocks; by night on black.
const BrutalPalette acid = BrutalPalette(
  RawNamedPalette(
    id: 'acid',
    label: 'Acid',
    swatches: [Color(0xFFB4FF2B), Color(0xFF3DE7FF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFFB4FF2B), Color(0xFF3DE7FF), Color(0xFF0D0D0D)],
  ),
  BrutalColors(
    brightness: Brightness.light,
    paper: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF000000),
    textMuted: Color(0xFF4D4D4D),
    disabled: Color(0xFF737373),
    signal: Color(0xFFB4FF2B),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFD7000F),
    onDanger: Color(0xFFFFFFFF),
    lead: Color(0xFF3DE7FF),
    blue: Color(0xFF6E8BFF),
    pink: Color(0xFFFF5CC8),
    violet: Color(0xFFA27BFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0x80000000),
  ),
  BrutalColors(
    brightness: Brightness.dark,
    paper: Color(0xFF0D0D0D),
    surface: Color(0xFF1A1A1A),
    foreground: Color(0xFFF2F2F2),
    textMuted: Color(0xFFB3B3B3),
    disabled: Color(0xFF888888),
    signal: Color(0xFFB4FF2B),
    onSignal: Color(0xFF000000),
    danger: Color(0xFFFF5A5F),
    onDanger: Color(0xFF000000),
    lead: Color(0xFF3DE7FF),
    blue: Color(0xFF7A97FF),
    pink: Color(0xFFFF6CCE),
    violet: Color(0xFFAE8CFF),
    onBlock: Color(0xFF000000),
    scrim: Color(0xB3000000),
  ),
);

/// The six, Brutal's own first.
const List<BrutalPalette> brutalPalettes = [
  raw,
  poster,
  zine,
  riso,
  blueprint,
  acid,
];

/// The palette called [id].
BrutalPalette brutalPalette(String id) =>
    brutalPalettes.firstWhere((p) => p.id == id);
