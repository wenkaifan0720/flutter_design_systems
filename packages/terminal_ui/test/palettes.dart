// The five palettes the docs site shows beside Terminal's own, kept as test
// fixtures: themes an app builds with the public API (TermThemeData.from,
// copyWith, RawHct, RawPalette.readableTone), which the package's tests
// build every part in, by day and by night. The docs site shows them as
// code to copy.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

/// `standard`: Terminal's own, [TermThemeData.defaultPalette] (the paper and
/// night screens with a cyan accent).
const RawNamedPalette standard = TermThemeData.defaultPalette;

/// `harbor`: a navy screen with a blue accent.
const RawNamedPalette harbor = RawNamedPalette(
  id: 'harbor',
  label: 'harbor',
  swatches: [Color(0xFF1F55B8), Color(0xFFF3F2F9)],
  darkSwatches: [Color(0xFF7FA9F5), Color(0xFF151B29)],
);

/// `dusk`: a plum screen with a magenta accent.
const RawNamedPalette dusk = RawNamedPalette(
  id: 'dusk',
  label: 'dusk',
  swatches: [Color(0xFF8A3399), Color(0xFFFAF1F6)],
  darkSwatches: [Color(0xFFD195E6), Color(0xFF221824)],
);

/// `mono`: one ink, as a monochrome terminal draws.
const RawNamedPalette mono = RawNamedPalette(
  id: 'mono',
  label: 'mono',
  swatches: [Color(0xFF1D1E21), Color(0xFFF6F3EB)],
  darkSwatches: [Color(0xFFD9DCE1), Color(0xFF0E1013)],
);

/// `phosphor`: one green ink.
const RawNamedPalette phosphor = RawNamedPalette(
  id: 'phosphor',
  label: 'phosphor',
  swatches: [Color(0xFF0D4D20), Color(0xFFEFF5EA)],
  darkSwatches: [Color(0xFFABEBAF), Color(0xFF0B110B)],
);

/// `amber`: one amber ink.
const RawNamedPalette amber = RawNamedPalette(
  id: 'amber',
  label: 'amber',
  swatches: [Color(0xFF653E00), Color(0xFFFFF1E6)],
  darkSwatches: [Color(0xFFFFB149), Color(0xFF160E06)],
);

/// The six, for a palette picker, `standard` first.
const List<RawNamedPalette> termPalettes = [
  standard,
  harbor,
  dusk,
  mono,
  phosphor,
  amber,
];

/// The theme of [palette], one of [termPalettes], in [brightness]: what
/// `TermHost(theme:, darkTheme:)` or `TermApp(theme:, darkTheme:)` takes.
TermThemeData termPaletteTheme(RawNamedPalette palette, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final own = dark ? TermPalette.night : TermPalette.paper;
  TermThemeData of(TermPalette screen, TermAnsi accent) =>
      TermThemeData.from(screen, brightness: brightness, accentSlot: accent);
  return switch (palette.id) {
    'harbor' => of(
      _screen(
        own,
        dark: dark,
        hue: const Color(0xFF2F6FD6),
        ground: dark ? 14 : 6,
        groundTone: dark ? 10 : null,
        words: 6,
      ),
      TermAnsi.blue,
    ),
    'dusk' => of(
      _screen(
        own,
        dark: dark,
        hue: const Color(0xFF9B4DB8),
        ground: dark ? 12 : 5,
        groundTone: dark ? 10 : null,
        words: 6,
      ),
      TermAnsi.magenta,
    ),
    'mono' => _inOneInk(of(own, TermAnsi.cyan)),
    'phosphor' => _inOneInk(
      of(
        _screen(
          own,
          dark: dark,
          hue: const Color(0xFF3FBF5F),
          ground: 8,
          words: 40,
          wordsTone: dark ? null : 28,
        ),
        TermAnsi.green,
      ),
    ),
    'amber' => _inOneInk(
      of(
        _screen(
          own,
          dark: dark,
          hue: const Color(0xFFF0A030),
          ground: 8,
          words: 50,
          wordsTone: dark ? 78 : 30,
        ),
        TermAnsi.yellow,
      ),
    ),
    _ => TermThemeData.fromPalette(palette, brightness),
  };
}

// [theme] drawn in its words' one ink: the accent and every tone, so a state
// reads by its shape and its glyph alone.
TermThemeData _inOneInk(TermThemeData theme) => theme.copyWith(
  accent: theme.foreground,
  onAccent: theme.background,
  success: theme.foreground,
  danger: theme.foreground,
  warning: theme.foreground,
  info: theme.foreground,
);

// [own]'s screen in [hue]: its ground and its words at their own tones (or
// [groundTone] and [wordsTone]) with [ground] and [words] chroma, the dim
// words between, and every colour stepped until it reads at 4.5:1 on the
// new ground and its surface.
TermPalette _screen(
  TermPalette own, {
  required bool dark,
  required Color hue,
  required double ground,
  required double words,
  double? groundTone,
  double? wordsTone,
}) {
  final h = RawHct.fromColor(hue);
  Color at(Color c, double chroma, [double? tone]) =>
      h.withChroma(chroma).withTone(tone ?? RawHct.fromColor(c).tone).toColor();
  final bg = at(own.background, ground, groundTone);
  final fg = RawPalette.readableTone(
    at(own.foreground, words, wordsTone),
    on: [bg],
    ratio: 7,
  );
  // The surface TermThemeData.from gives a palette of an app's own.
  final surface = Color.lerp(bg, fg, dark ? 0.05 : 0.06)!;
  Color fit(Color c) =>
      RawPalette.readableTone(c, on: [bg, surface], ratio: 4.5);
  return own.copyWith(
    background: bg,
    foreground: fg,
    black: at(own.black, ground),
    red: fit(own.red),
    green: fit(own.green),
    yellow: fit(own.yellow),
    blue: fit(own.blue),
    magenta: fit(own.magenta),
    cyan: fit(own.cyan),
    white: fit(at(own.white, words / 2)),
    brightBlack: fit(at(own.brightBlack, words / 3)),
    brightRed: fit(own.brightRed),
    brightGreen: fit(own.brightGreen),
    brightYellow: fit(own.brightYellow),
    brightBlue: fit(own.brightBlue),
    brightMagenta: fit(own.brightMagenta),
    brightCyan: fit(own.brightCyan),
    brightWhite: fit(at(own.brightWhite, words / 2)),
  );
}

/// The theme of the palette [id], one of [termPalettes]' ids, in
/// [brightness], for a test.
TermThemeData termPreset(String id, Brightness brightness) =>
    termPaletteTheme(termPalettes.firstWhere((p) => p.id == id), brightness);
