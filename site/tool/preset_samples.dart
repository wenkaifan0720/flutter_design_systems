part of 'generate.dart';

// The sample of every look's styles in each of its palettes, by look, style and palette.
final presetSamples = setSamples({
  for (final MapEntry(key: id, value: look) in looks.entries)
    if (look['reference'] == null)
      for (final style in (look['styles'] as Map).keys)
        for (final palette in [
          'preset',
          for (final p in look['paletteOptions'] as List) (p as Map)['id'],
        ])
          '$id/$style/$palette': presetSample(id, look, '$style', '$palette'),
});

// Each sample imports the same public recipe as the live preview. A recipe
// may take a colour set, a complete theme, or just a brightness.
String presetSample(String id, Json look, String style, String palette) {
  if (id == 'carbon') return carbonSample(look, style, palette);
  if (id == 'pixel_art') return pixelArtSample(look, style, palette);
  if (id == 'hologram') return hologramSample(look, style, palette);
  if (id == 'polariscope') return polariscopeSample(look, style, palette);
  if (id == 'streamline') return streamlineSample(look, style, palette);
  if (id == 'liquid_glass') return liquidGlassSample(look, style, palette);
  final theme = look['theme'] as String;
  final app = theme.replaceAll('ThemeData', 'App');
  final package = look['package'] as String;
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final custom = palette != 'preset' && palette != first;
  final source = (look['recipeSources'] as Map)[style] as String?;
  final named = palette != 'preset';
  final base = custom
      ? paletteSample(id, palette)
      : defaultThemeSample(id, theme);
  var expression = base;
  if (source != null) {
    final ref = source.split('#');
    final symbol = ref.length == 2
        ? ref.last
        : style.replaceAllMapped(RegExp(r'_(.)'), (m) => m[1]!.toUpperCase());
    expression = styleSample(id, style, symbol, named ? 'base' : null);
  }

  final helper = source != null && named
      ? '$theme themeFor(Brightness brightness) {\n  final base = $base;\n  return $expression;\n}'
      : '$theme themeFor(Brightness brightness) =>\n    $expression;';

  final params = id == 'fluent2' || id == 'minimal'
      ? ('light', 'dark')
      : ('theme', 'darkTheme');
  final imports = [
    "import 'package:$package/$package.dart';",
    if (custom) "import 'palettes.dart' as palettes;",
    if (source != null)
      "import 'presets/${source.split('#').first}' as preset;",
  ].join('\n');
  return '''$imports

$helper

void main() => runApp(
  $app(
    ${params.$1}: themeFor(Brightness.light),
    ${params.$2}: themeFor(Brightness.dark),
${id == 'ledger' ? "    currency: 'USD',\n" : ''}    home: const Center(child: Text('Hello')),
  ),
);''';
}

String defaultThemeSample(String id, String theme) {
  final factory = switch (id) {
    'fluent2' => 'lapis',
    'frosted' => 'opal',
    'gloss' => 'jade',
    'keycap' || 'sketch' => 'of',
    'material_expressive' => 'baseline',
    'minimal' => 'standard',
    'neumorphism' => 'porcelain',
    'retro_desktop' => 'classic',
    'studio' => 'anodised',
    _ => null,
  };
  return factory == null
      ? '$theme.fromPalette($theme.defaultPalette, brightness)'
      : '$theme.$factory(brightness)';
}

String paletteSample(String id, String palette) {
  const lists = {
    'fluent2': 'fluent2Palettes',
    'frosted': 'frostedPalettes',
    'gloss': 'glossPalettes',
    'keycap': 'keycapColourways',
    'material_expressive': 'expressivePalettes',
  };
  if (lists[id] case final list?) {
    return "palettes.$list\n      .firstWhere((p) => p.id == '$palette')\n      .theme(brightness)";
  }
  return switch (id) {
    'appliance' ||
    'brutal' ||
    'clay' ||
    'retro_desktop' => 'palettes.$palette.theme(brightness)',
    'civic' => "palettes.civicPreset('$palette', brightness)",
    'comic' => "palettes.printRunTheme('$palette', brightness)",
    'cyberdeck' => "palettes.cyberdeckPreset('$palette', brightness)",
    'lacquer' => "palettes.lacquerPreset('$palette', brightness)",
    'ledger' => "palettes.ledgerPaletteTheme('$palette', brightness)",
    'minimal' => "palettes.minimalPaletteTheme('$palette', brightness)",
    'neumorphism' => "palettes.neumorphicPaletteTheme('$palette', brightness)",
    'sketch' =>
      '(brightness == Brightness.dark ? palettes.$palette.nightTheme : palettes.$palette.dayTheme)',
    'studio' => 'palettes.$palette(brightness)',
    'terminal' => 'palettes.termPaletteTheme(palettes.$palette, brightness)',
    _ => throw StateError('Missing palette sample for $id'),
  };
}

String styleSample(String id, String style, String symbol, String? base) {
  final recipe = 'preset.$symbol';
  if (id == 'civic' || id == 'comic' || id == 'terminal') {
    return base == null ? '$recipe.theme(brightness)' : '$recipe.style($base)';
  }
  if (id == 'studio' || id == 'retro_desktop') {
    final colors = base == null ? '' : ', colors: $base.colors';
    return 'preset.presetTheme($recipe, brightness$colors)';
  }
  if (id == 'fluent2' || id == 'lacquer' || id == 'gloss') {
    final call = id == 'gloss'
        ? '$recipe(preset.PorcelainEdition.$style, brightness)'
        : '$recipe(brightness)';
    return base == null ? call : '$call.copyWith(colors: $base.colors)';
  }
  final colors = switch (id) {
    'frosted' => const {
      'studio': 'quartzPalette',
      'wallpaper': 'garnetPalette',
      'porcelain': 'porcelainPalette',
      'thick': 'jadePalette',
      'clear': 'copperPalette',
    }[style]!,
    'cyberdeck' ||
    'keycap' ||
    'sketch' => symbol.replaceFirst(RegExp(r'Style$'), 'Palette'),
    _ => symbol.replaceFirst(RegExp(r'Style$'), 'Colors'),
  };
  final takesColors = const {
    'appliance',
    'brutal',
    'clay',
    'cyberdeck',
    'keycap',
    'neumorphism',
    'sketch',
  }.contains(id);
  final arg = base == null
      ? 'preset.$colors(brightness)'
      : takesColors
      ? '$base.colors'
      : base;
  return id == 'keycap' ? '$recipe($arg, brightness)' : '$recipe($arg)';
}

// Carbon's styles are its four themes, each with its pair in the other
// brightness; a palette gives the theme its primary key.
String carbonSample(Json look, String style, String palette) {
  final pair = ((look['recipeSources'] as Map)[style] as String?)
      ?.split('#')
      .last;
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final colors = pair == null
      ? 'CarbonColors.of(brightness)'
      : 'preset.$pair(brightness)';
  final dark =
      ((look['stylePairs'] as Map?)?[style] as List?)?.first == 'night';
  final imports = [
    "import 'package:carbon_ui/carbon_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
    if (pair != null) "import 'presets/carbon_presets.dart' as preset;",
  ].join('\n');
  return '''$imports

CarbonThemeData themeFor(Brightness brightness) =>
    CarbonThemeData(colors: ${named ? 'palettes.$palette.colors($colors)' : colors});

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
${dark ? '    brightness: Brightness.dark,\n' : ''}    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Pixel's styles are how much decoration shows (its effects); a palette
// gives the theme its colours.
String pixelArtSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final effects = switch (style) {
    'quiet' => ', effects: PixelEffects.quiet',
    'plain' => ', effects: PixelEffects.plain',
    _ => '',
  };
  final theme = named
      ? "palettes.pixelPalettes\n      .firstWhere((p) => p.id == '$palette')\n      .theme(brightness$effects)"
      : 'brightness == Brightness.dark\n    ? PixelThemeData.night(${effects.substring(effects.isEmpty ? 0 : 2)})\n    : PixelThemeData.day(${effects.substring(effects.isEmpty ? 0 : 2)})';
  final imports = [
    "import 'package:pixel_art_ui/pixel_art_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
  ].join('\n');
  return '''$imports

PixelThemeData themeFor(Brightness brightness) =>
    $theme;

void main() => runApp(
  PixelApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Hologram's styles are how much of the projection shows (its effects); a
// palette gives the light its hue and chroma.
String hologramSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final arguments = [
    if (named) "colors: palettes.hologramPaletteColors('$palette', brightness)",
    if (style == 'full_projection') 'effects: HologramEffects.fullProjection',
    if (style == 'plain') 'effects: HologramEffects.plain',
  ].join(', ');
  final imports = [
    "import 'package:hologram_ui/hologram_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
  ].join('\n');
  return '''$imports

HologramThemeData themeFor(Brightness brightness) =>
    brightness == Brightness.dark
    ? HologramThemeData.night($arguments)
    : HologramThemeData.day($arguments);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Liquid Glass: one style; a site palette is an accent of the study's
// palettes.dart, a GlassAccent with its tones by day and by night, with and
// without Increase Contrast. Blue is the package's own and needs no accent.
String liquidGlassSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final glass = switch (style) {
    'ice' || 'crystal' => style,
    'soap' => 'soapBubble',
    _ => null,
  };
  final styled = glass == null ? '' : 'style: GlassStyle.$glass, ';
  const load = '''Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadGlass();''';
  if (!named) {
    return '''import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

$load
  runApp(const GlassApp(${styled}home: Center(child: Text('Hello'))));
}''';
  }
  return '''import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'palettes.dart' as palettes;

final accent = palettes.liquidGlassPalettes.firstWhere((p) => p.id == '$palette').accent;

$load
  runApp(GlassApp(accent: accent, ${styled}home: const Center(child: Text('Hello'))));
}''';
}

// Polariscope: a style is an effects level; a site palette is a palette
// entry of the study's palettes.dart.
String polariscopeSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final effects = switch (style) {
    'vivid' => 'effects: PolariscopeEffects.vivid',
    'quiet' => 'effects: PolariscopeEffects.quiet',
    'plain' => 'effects: PolariscopeEffects.plain',
    _ => '',
  };
  final theme = named
      ? "palettes.polariscopePalettes\n      .firstWhere((p) => p.id == '$palette')\n      .theme(brightness${effects.isEmpty ? '' : ', $effects'})"
      : 'brightness == Brightness.dark\n    ? PolariscopeThemeData.night($effects)\n    : PolariscopeThemeData.day($effects)';
  final imports = [
    "import 'package:polariscope_ui/polariscope_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
  ].join('\n');
  return '''$imports

PolariscopeThemeData themeFor(Brightness brightness) =>
    $theme;

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Streamline: a style is an effects level; a site palette is a palette entry
// of the study's palettes.dart.
String streamlineSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final effects = switch (style) {
    'vivid' => 'effects: StreamlineEffects.vivid',
    'quiet' => 'effects: StreamlineEffects.quiet',
    'plain' => 'effects: StreamlineEffects.plain',
    _ => '',
  };
  final theme = named
      ? "palettes.streamlinePalettes\n      .firstWhere((p) => p.id == '$palette')\n      .theme(brightness${effects.isEmpty ? '' : ', $effects'})"
      : 'brightness == Brightness.dark\n    ? StreamlineThemeData.night($effects)\n    : StreamlineThemeData.day($effects)';
  final imports = [
    "import 'package:streamline_ui/streamline_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
  ].join('\n');
  return '''$imports

StreamlineThemeData themeFor(Brightness brightness) =>
    $theme;

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}
