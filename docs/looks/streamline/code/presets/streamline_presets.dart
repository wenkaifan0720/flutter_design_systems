// Ways to make Streamline an app's own, written with the look's public API
// only (README, "The material" and "One part, one kind, the whole app"). Each
// preset is a style and its own colours: the style sets everything but the
// colours (how the chrome is polished, the light on it, corners, bezels) on
// whatever colours it is given, so it can be worn in any palette. Copy the one
// nearest your app and change what you like; none is part of the package's
// API.
import 'package:streamline_ui/streamline_ui.dart';

/// A preset: a [style] and its own [colors].
class StreamlinePreset {
  /// A preset called [name].
  const StreamlinePreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`brushed`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line.
  final String description;

  /// Everything but the colours, on the colours given.
  final StreamlineThemeData Function(StreamlineColors colors) style;

  /// Its own colours in light and in dark mode.
  final StreamlineColors Function(Brightness brightness) colors;

  /// The preset whole: its [style] in its own [colors].
  StreamlineThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the presets.
const streamlinePresets = <StreamlinePreset>[
  StreamlinePreset(
    id: 'streamline',
    name: 'Streamline',
    description:
        'The look as it ships: mirror chrome, one lamp under the pointer, '
        'round catalin keys.',
    style: streamlineStyle,
    colors: streamlineColors,
  ),
  StreamlinePreset(
    id: 'vivid',
    name: 'Vivid',
    description:
        'More of everything the chrome does: brighter reflections and a '
        'stronger lamp.',
    style: vividStyle,
    colors: streamlineColors,
  ),
  StreamlinePreset(
    id: 'quiet',
    name: 'Quiet',
    description: 'Satin chrome with soft reflections.',
    style: quietStyle,
    colors: streamlineColors,
  ),
  StreamlinePreset(
    id: 'plain',
    name: 'Plain',
    description: 'Brushed chrome with no reflection and no ornament.',
    style: plainStyle,
    colors: streamlineColors,
  ),
  StreamlinePreset(
    id: 'brushed',
    name: 'Brushed',
    description:
        'Brushed aluminium: grey satin panels, small corners, no ornament '
        'and one signal colour.',
    style: brushedStyle,
    colors: brushedColors,
  ),
];

/// The look's own style.
StreamlineThemeData streamlineStyle(StreamlineColors colors) =>
    StreamlineThemeData(colors: colors);

/// The look's own colours.
StreamlineColors streamlineColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const StreamlineColors.dark()
    : const StreamlineColors.light();

/// Vivid: brighter reflections and a stronger lamp.
StreamlineThemeData vividStyle(StreamlineColors colors) =>
    StreamlineThemeData(colors: colors, effects: StreamlineEffects.vivid);

/// Quiet: satin chrome.
StreamlineThemeData quietStyle(StreamlineColors colors) =>
    StreamlineThemeData(colors: colors, effects: StreamlineEffects.quiet);

/// Plain: brushed chrome, no reflection, no ornament.
StreamlineThemeData plainStyle(StreamlineColors colors) =>
    StreamlineThemeData(colors: colors, effects: StreamlineEffects.plain);

/// Brushed: satin metal that reflects nothing, no ornament, a low lamp,
/// slimmer bezels, and corners of 8 on every key in place of round ends.
StreamlineThemeData brushedStyle(StreamlineColors colors) {
  const small = StreamlineStyle(
    borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(8))),
  );
  return StreamlineThemeData(
    colors: colors,
    effects: StreamlineEffects.standard.copyWith(
      finish: StreamlineFinish.satin,
      reflection: 0,
      glossReflection: 0,
      ornament: false,
      lampGlow: 0.4,
    ),
    shapes: const StreamlineShapes().copyWith(
      field: 6,
      card: 10,
      menu: 8,
      row: 6,
      dialog: 10,
      bezel: 1.4,
    ),
    buttonStyle: small,
    primaryButtonStyle: small,
    iconButtonStyle: small,
    chromeButtonStyle: small,
    chipStyle: small,
    fabStyle: small,
  );
}

/// Brushed's pale grey panels in light mode and graphite in dark mode, each
/// with one orange for what matters.
StreamlineColors brushedColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const StreamlineColors.dark().copyWith(
        page: const Color(0xFF141618),
        enamel: const Color(0xFF24272B),
        well: const Color(0xFF070809),
        slot: const Color(0xFF0D0F11),
        dial: const Color(0xFF1A1D20),
        ink: const Color(0xFFEBEDEF),
        inkSoft: const Color(0xFFA4AAB1),
        engraved: const Color(0xFFDFE2E5),
        chrome: const Color(0xFF85888C),
        accent: const Color(0xFFFF7A1F),
        onAccent: const Color(0xFF1A0F06),
        neutral: const Color(0xFF8C939B),
        onNeutral: const Color(0xFF101214),
        lamp: const Color(0xFFFFB066),
        lampCore: const Color(0xFFFFB066),
        teal: const Color(0xFF8995A2),
        cream: const Color(0xFFB4BBC3),
        highlight: const Color(0xFFD5DAE0),
        scrim: const Color(0xC00B0C0E),
      )
    : const StreamlineColors.light().copyWith(
        page: const Color(0xFFCDD1D5),
        enamel: const Color(0xFFE3E6E9),
        well: const Color(0xFF26292D),
        slot: const Color(0xFF3A3F45),
        dial: const Color(0xFFF3F4F6),
        ink: const Color(0xFF1B1E22),
        inkSoft: const Color(0xFF50565D),
        engraved: const Color(0xFF24282D),
        accent: const Color(0xFFC63F0A),
        onAccent: const Color(0xFFFFFFFF),
        neutral: const Color(0xFFC3C8CE),
        onNeutral: const Color(0xFF1B1E22),
        teal: const Color(0xFF66727F),
        cream: const Color(0xFFD9DDE1),
        red: const Color(0xFFC63F0A),
        scrim: const Color(0x7A24282D),
      );
