part of 'generate.dart';

// The sample of every look's styles in each of its palettes, by look, style and palette.
final presetSamples = setSamples({
  for (final MapEntry(key: id, value: look) in looks.entries)
    if (look['reference'] == null)
      for (final style in (look['styles'] as Map).keys.cast<String>())
        for (final palette in ['preset', ...palettesOf(look, style)])
          '$id/$style/$palette': presetSample(id, look, style, palette),
});

// The ids of the palettes [style] offers: those drawn for it alone, else the
// look's.
List<String> palettesOf(Json look, String style) => [
  for (final palette
      in (look['stylePalettes'] as Map?)?[style] as List? ??
          look['paletteOptions'] as List)
    (palette as Map)['id'] as String,
];

// Each sample imports the same public recipe as the live preview. A recipe
// may take a colour set, a complete theme, or just a brightness.
String presetSample(String id, Json look, String style, String palette) {
  final side = (look['styleSides'] as Map?)?[style] as String?;
  final bar = (look['styleBars'] as Map?)?[style] as String?;
  if (id == 'gloss' && side != null) return glossSideSample(look, style, side);
  if (side != null || bar != null) {
    return partThemeSample(look, style, palette, side: side, bar: bar);
  }
  if (palette != 'preset' &&
      ((look['stylePalettes'] as Map?)?.containsKey(style) ?? false)) {
    return stylePaletteSample(id, look, style, palette);
  }
  if (id == 'carbon') return carbonSample(look, style, palette);
  if (id == 'ant') return antSample(look, style, palette);
  if (recipeStyles[id]?.contains(style) ?? false) {
    return recipeStyleSample(look, style, palette);
  }
  if (id == 'northern_lights') return northernLightsSample(style, palette);
  if (id == 'nothing') return nothingSample(look, style, palette);
  if (id == 'one_ui') return oneSample(style, palette);
  if (id == 'hyper') return hyperSample(style, palette);
  if (id == 'spectrum') return spectrumSample(look, style, palette);
  if (id == 'weui') return weuiSample(look, style, palette);
  if (id == 'mac_os_9') return macOs9Sample(palette);
  if (id == 'pixel_art') return pixelArtSample(look, style, palette);
  if (id == 'windows_95') return win95Sample(style, palette);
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

// A palette drawn for one style comes from the style's own file.
String stylePaletteSample(String id, Json look, String style, String palette) {
  final package = look['package'] as String;
  final theme = look['theme'] as String;
  final name = theme.replaceAll('ThemeData', '');
  final word = '${name[0].toLowerCase()}${name.substring(1)}';
  final source = (look['recipeSources'] as Map)[style] as String;
  final file = source.split('#').first;
  String camel(String id) =>
      id.replaceAllMapped(RegExp('_(.)'), (m) => m[1]!.toUpperCase());
  // A recipe that takes its palette, or one that takes the palette's colours.
  final made = switch (id) {
    'terminal' =>
      '${camel(style)}.theme(brightness, palette: preset.${camel(palette)})',
    // The hotels of Ocean Drive.
    'lacquer' =>
      'oceanDrive(brightness, preset.OceanDrive.${palette.split('_').last})',
    _ =>
      "${source.split('#').last}(preset.${word}PresetPalette('$palette', brightness))",
  };
  final (light, dark) = id == 'minimal'
      ? ('light', 'dark')
      : ('theme', 'darkTheme');
  return '''import 'package:$package/$package.dart';
import 'presets/$file' as preset;

$theme themeFor(Brightness brightness) =>
    preset.$made;

void main() => runApp(
  ${name}App(
    $light: themeFor(Brightness.light),
    $dark: themeFor(Brightness.dark),
${id == 'ledger' ? "    currency: 'USD',\n" : ''}    home: const Center(child: Text('Hello')),
  ),
);''';
}

// A style whose sidebar and tab bar ("styleSides" in looks.json) or whose bar
// across the window ("styleBars") stands in a theme of its own.
String partThemeSample(
  Json look,
  String style,
  String palette, {
  String? side,
  String? bar,
}) {
  final package = look['package'] as String;
  final name = (look['theme'] as String).replaceAll('ThemeData', '');
  final word = '${name[0].toLowerCase()}${name.substring(1)}';
  final [file, symbol] = ((look['recipeSources'] as Map)[style] as String)
      .split('#');
  final colors = palette == 'preset'
      ? 'preset.${symbol.replaceFirst(RegExp(r'Style$'), 'Colors')}(brightness)'
      : "preset.${word}PresetPalette('$palette', brightness)";
  // A style whose headings follow the window takes its width.
  final wide = style == 'swiss_poster';
  final (type, given) = wide ? (', double width', ', width') : ('', '');
  final styled = wide ? ', width: width' : '';
  return '''import 'package:$package/$package.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'presets/$file' as preset;

${name}ThemeData colorsFor(Brightness brightness) =>
    $colors;

${name}ThemeData themeFor(Brightness brightness$type) =>
    preset.$symbol(colorsFor(brightness)$styled);

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
${wide ? '    final width = MediaQuery.sizeOf(context).width;\n' : ''}    return ${name}App(
      light: themeFor(Brightness.light$given),
      dark: themeFor(Brightness.dark$given),
      home: const Home(),
    );
  }
}

${side != null ? _sideHome(name, side) : _barHome(name, bar!)}''';
}

// The shell takes the side's theme, and the page inside it the app's.
String _sideHome(String name, String side) =>
    '''/// The sidebar and the tab bar have a theme of their own, the page the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = ${name}Theme.of(context);
    return ${name}Theme(
      data: preset.$side(colorsFor(page.brightness)),
      child: ${name}AppShell(
        destinations: const [
          ${name}NavItem(Icon(LucideIcons.calendar), 'Today'),
          ${name}NavItem(Icon(LucideIcons.folder), 'Projects'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (index) {},
        body: ${name}Theme(
          data: page,
          child: ${name}Scaffold(
            body: Text('Good morning, Maya', style: page.text.display),
          ),
        ),
      ),
    );
  }
}''';

// The bar takes its theme, and all that is under it the app's.
String _barHome(String name, String bar) =>
    '''/// The bar across the window has a theme of its own, the rest the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = ${name}Theme.of(context);
    final bar = preset.$bar(colorsFor(page.brightness));
    return Column(
      children: [
        ${name}Theme(
          data: bar,
          child: ColoredBox(
            color: bar.background,
            child: const SafeArea(
              bottom: false,
              child: ${name}AppBar(title: 'Studio', large: false),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: ${name}AppShell(
              destinations: const [
                ${name}NavItem(Icon(LucideIcons.calendar), 'Today'),
                ${name}NavItem(Icon(LucideIcons.folder), 'Projects'),
              ],
              selectedIndex: 0,
              onDestinationSelected: (index) {},
              body: ${name}Scaffold(
                body: Text('Good morning, Maya', style: page.text.display),
              ),
            ),
          ),
        ),
      ],
    );
  }
}''';

// A style of Gloss whose bars stand in a theme of their own.
String glossSideSample(Json look, String style, String side) {
  final [file, symbol] = ((look['recipeSources'] as Map)[style] as String)
      .split('#');
  return '''import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'presets/$file' as preset;

void main() => runApp(
  GlossApp(
    theme: preset.$symbol(Brightness.light),
    darkTheme: preset.$symbol(Brightness.dark),
    home: const Home(),
  ),
);

/// The bars have a theme of their own, the page the app's.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    final page = GlossTheme.of(context);
    final bars = preset.$side(page);
    return GlossTheme(
      data: bars,
      child: GlossAppShell(
        destinations: const [
          GlossDestination(
            icon: Icon(LucideIcons.calendar),
            label: Text('Today'),
          ),
          GlossDestination(
            icon: Icon(LucideIcons.folder),
            label: Text('Projects'),
          ),
        ],
        branches: [
          for (final (title, words) in const [
            ('Today', 'Good morning, Maya'),
            ('Projects', 'Field guide'),
          ])
            (context) => GlossTheme(
              data: page,
              child: GlossScreen(
                topBar: GlossTheme(
                  data: bars,
                  child: GlossTopBar(title: Text(title)),
                ),
                body: Text(words),
              ),
            ),
        ],
      ),
    );
  }
}''';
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
    final call = '$recipe(brightness)';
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
    // The relief is the preset; its colours are the look's.
    'neumorphism' when style == 'hairline' => 'neumorphismColors',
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

// The styles of Pixel, Polariscope and Streamline that are more than one of the
// look's effects: each comes from the look's presets file, in its own colours
// or in a palette's.
const recipeStyles = {
  'pixel_art': ['chunky', 'handheld', 'one_ink'],
  'polariscope': ['amber'],
  'streamline': ['brushed'],
};

String recipeStyleSample(Json look, String style, String palette) {
  final package = look['package'] as String;
  final theme = look['theme'] as String;
  final name = theme.replaceAll('ThemeData', '');
  final word = '${name[0].toLowerCase()}${name.substring(1)}';
  final [file, symbol] = ((look['recipeSources'] as Map)[style] as String)
      .split('#');
  final own = switch (style) {
    'chunky' => 'pixelColors',
    'amber' => 'polariscopeColors',
    _ => symbol.replaceFirst(RegExp(r'Style$'), 'Colors'),
  };
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final worn = palette != 'preset' && palette != first;
  final colors = worn
      ? "palettes.${word}Palettes\n        .firstWhere((p) => p.id == '$palette')\n        .theme(brightness)\n        .colors,\n  "
      : 'preset.${palette == first ? '${word}Colors' : own}(brightness)';
  final imports = [
    "import 'package:$package/$package.dart';",
    if (worn) "import 'palettes.dart' as palettes;",
    "import 'presets/$file' as preset;",
  ].join('\n');
  return '''$imports

$theme themeFor(Brightness brightness) =>
    preset.$symbol(${worn ? '\n      $colors  ' : colors});

void main() => runApp(
  ${name}App(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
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
      : 'brightness == Brightness.dark\n    ? PixelThemeData.dark(${effects.substring(effects.isEmpty ? 0 : 2)})\n    : PixelThemeData.light(${effects.substring(effects.isEmpty ? 0 : 2)})';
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
  final source = (look['recipeSources'] as Map)[style] as String?;
  if (source?.split('#') case [final file, final theme]) {
    return hologramThemeSample(file, theme, palette);
  }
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
    ? HologramThemeData.dark($arguments)
    : HologramThemeData.light($arguments);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// A style of Hologram with a theme of its own: in its own colours, or in a
// palette's.
String hologramThemeSample(String file, String theme, String palette) {
  final named = palette != 'preset';
  final imports = [
    "import 'package:hologram_ui/hologram_ui.dart';",
    if (named) "import 'palettes.dart' as palettes;",
    "import 'presets/$file' as preset;",
  ].join('\n');
  final arguments = named
      ? "\n      brightness,\n      colors: palettes.hologramPaletteColors('$palette', brightness),\n    "
      : 'brightness';
  return '''$imports

HologramThemeData themeFor(Brightness brightness) =>
    preset.$theme($arguments);

void main() => runApp(
  HologramApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Liquid Glass: one style; a site palette is an accent of the study's
// palettes.dart, a GlassAccent with its tones in light and dark mode, with and
// without Increase Contrast. Blue is the package's own and needs no accent.
String liquidGlassSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  final named = palette != 'preset' && palette != first;
  final glass = switch (style) {
    'ice' => style,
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
      : 'brightness == Brightness.dark\n    ? PolariscopeThemeData.dark($effects)\n    : PolariscopeThemeData.light($effects)';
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
      : 'brightness == Brightness.dark\n    ? StreamlineThemeData.dark($effects)\n    : StreamlineThemeData.light($effects)';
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

// Northern Lights: a style is a set of effects, a site palette a set of
// lights; both are the package's own.
String northernLightsSample(String style, String palette) {
  final given = [
    if (palette != 'preset' && palette != 'boreal')
      'lights: AuroraLights.$palette',
    if (style != 'default') 'effects: AuroraEffects.$style',
  ];
  final settings = given.isEmpty
      ? '()'
      : '(\n      ${given.map((line) => '$line,').join('\n      ')}\n    )';
  return '''import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light$settings,
    darkTheme: AuroraThemeData.dark$settings,
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Nothing: a style is the typeface of its titles and figures, or its corners;
// a site palette is an accent. An app sets each on its own.
String nothingSample(Json look, String style, String palette) {
  final options = (look['paletteOptions'] as List).cast<Map>();
  final chosen = options.where((option) => option['id'] == palette).firstOrNull;
  final given = [
    if (chosen != null && chosen != options.first)
      'accent: const Color(0xFF${((chosen['day'] as List).first as String).substring(1).toUpperCase()})',
    if (style == 'plain') ...[
      'titles: NothingTitles.plain',
      'figures: NothingFigures.plain',
    ],
    if (style == 'square') 'corners: const NothingCorners.all(4)',
  ];
  final settings = given.isEmpty
      ? '()'
      : '(\n      ${given.map((line) => '$line,').join('\n      ')}\n    )';
  return '''import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light$settings,
    darkTheme: NothingThemeData.dark$settings,
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Hyper: a style is a set of levers, a site palette an accent for the light
// look and a brighter one for the dark.
String hyperSample(String style, String palette) {
  const accents = {
    'orange': ('0xFFF2660A', '0xFFFF7A1F'),
    'green': ('0xFF12A05F', '0xFF1FB871'),
    'violet': ('0xFF6A5AE8', '0xFF8577F5'),
    'rose': ('0xFFE5407A', '0xFFF05A8E'),
    'graphite': ('0xFF3C4048', '0xFFD5D8DE'),
  };
  final isPreset = style != 'default';
  // Square is black and white by itself: there Blue is an accent to give.
  final accent = style == 'square' && palette == 'blue'
      ? ('0xFF3482FF', '0xFF4788FF')
      : accents[palette];
  String theme(String brightness, String? colour) {
    final call = isPreset
        ? 'preset.${style}Theme'
        : 'HyperThemeData.$brightness';
    final given = [
      if (isPreset) 'Brightness.$brightness',
      if (colour != null)
        isPreset
            ? 'accent: const Color($colour)'
            : 'feel: const HyperFeel(accent: Color($colour))',
    ];
    return colour == null
        ? '$call(${given.join()})'
        : '$call(\n      ${given.map((line) => '$line,').join('\n      ')}\n    )';
  }

  return '''import 'package:hyper_design_ui/hyper_design_ui.dart';
${isPreset ? "\nimport 'presets/hyper_presets.dart' as preset;\n" : ''}
void main() => runApp(
  HyperApp(
    theme: ${theme('light', accent?.$1)},
    darkTheme: ${theme('dark', accent?.$2)},
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Spectrum: a site palette is one of its hues, as the accent.
String spectrumSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  if ((look['recipeSources'] as Map)[style] case final String source) {
    final [file, symbol] = source.split('#');
    final accent = palette == 'preset' ? '' : ', accent: SpectrumHue.$palette';
    return '''import 'package:spectrum_ui/spectrum_ui.dart';
import 'presets/$file' as preset;

SpectrumThemeData themeFor(Brightness brightness) =>
    preset.$symbol(brightness$accent);

void main() => runApp(
  SpectrumApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
  }
  final given = palette == 'preset' || palette == first
      ? '()'
      : '(accent: SpectrumHue.$palette)';
  return '''import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    theme: SpectrumThemeData.light$given,
    darkTheme: SpectrumThemeData.dark$given,
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Mac OS 9: a site palette is an accent made from one colour.
String macOs9Sample(String palette) {
  const accents = {
    'teal': '0xFF66CCCC',
    'sage': '0xFF99CC99',
    'apricot': '0xFFFFCC66',
    'rose': '0xFFFF99CC',
    'slate': '0xFF99AACC',
  };
  String theme(String brightness) {
    final accent = accents[palette];
    return accent == null
        ? 'MacOs9ThemeData.$brightness()'
        : '''
MacOs9ThemeData(
      colors: MacOs9Colors.$brightness(
        accent: MacOs9Accent.from(const Color($accent)),
      ),
    )''';
  }

  return '''import 'package:mac_os_9_ui/mac_os_9_ui.dart';

void main() => runApp(
  MacOs9App(
    theme: ${theme('light')},
    darkTheme: ${theme('dark')},
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// `windows_95`: a style is a year, a site palette an accent and the colour of the desktop
// in light and in dark mode.
String win95Sample(String style, String palette) {
  const colors = {
    'maroon': ('0xFF800000', '0xFF8C7B6B', '0xFF2F2722'),
    'green': ('0xFF006000', '0xFF5B8266', '0xFF1A2C20'),
    'olive': ('0xFF606000', '0xFF8A8A5C', '0xFF2A2A1A'),
    'purple': ('0xFF800080', '0xFF7A7398', '0xFF282438'),
    'teal': ('0xFF006868', '0xFF4A7A94', '0xFF16303C'),
  };
  final own = colors[palette];
  String theme(String brightness, String? desktop) {
    final values = [
      if (style == 'y1995') 'year: Win95Year.y1995,',
      if (own != null)
        '''
colors: const Win95Colors.$brightness()
          .withAccent(const Color(${own.$1}))
          .copyWith(desktop: const Color($desktop)),''',
    ];
    return values.isEmpty
        ? 'Win95ThemeData.$brightness()'
        : 'Win95ThemeData(\n${values.map((value) => '      $value\n').join()}    )';
  }

  return '''import 'package:windows_95_ui/windows_95_ui.dart';

void main() => runApp(
  Win95App(
    theme: ${theme('light', own?.$2)},${own == null ? '' : '\n    darkTheme: ${theme('dark', own.$3)},'}
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// One UI: a style is a set of levers, a site palette the colours made from one.
String oneSample(String style, String palette) {
  const seeds = {
    'meadow': '0xFF3F8F5B',
    'clay': '0xFFB5603A',
    'plum': '0xFF8A5BB8',
    'rose': '0xFFC94F78',
    'slate': '0xFF55687F',
  };
  final seed = seeds[palette];
  final compact = style == 'compact';
  String theme(String brightness) {
    final given = [
      if (seed != null) ...[
        'colors: OneColors.from(',
        '  const Color($seed),',
        if (brightness == 'dark') '  brightness: Brightness.dark,',
        '  page: true,',
        ')',
      ],
      if (compact) ...[
        'feel: const OneFeel(corners: 0.6, headroom: 0)',
        'bar: OneBarPlace.fixed',
      ],
    ];
    return given.isEmpty
        ? 'OneThemeData.$brightness()'
        : 'OneThemeData.$brightness(\n      '
              '${given.map((line) => line.endsWith('(') || line.endsWith(',') ? line : '$line,').join('\n      ')}\n    )';
  }

  return '''import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: ${theme('light')},
    darkTheme: ${theme('dark')},
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// Ant Design: a site palette is one of its hues, as the main colour.
String antSample(Json look, String style, String palette) {
  final first = ((look['paletteOptions'] as List).first as Map)['id'];
  if ((look['recipeSources'] as Map)[style] case final String source) {
    final [file, symbol] = source.split('#');
    final primary = palette == 'preset'
        ? ''
        : ', primary: AntHue.$palette.color';
    return '''import 'package:ant_design_ui/ant_design_ui.dart';
import 'presets/$file' as preset;

AntThemeData themeFor(Brightness brightness) =>
    preset.$symbol(brightness$primary);

void main() => runApp(
  AntApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(child: Text('Hello')),
  ),
);''';
  }
  final given = palette == 'preset' || palette == first
      ? '()'
      : '(primary: AntHue.$palette.color)';
  return '''import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    theme: AntThemeData.light$given,
    darkTheme: AntThemeData.dark$given,
    home: const Center(child: Text('Hello')),
  ),
);''';
}

// WeUI: a site palette is another accent, a lighter and a darker one where the
// two differ, and care mode a setting of the theme.
String weuiSample(Json look, String style, String palette) {
  final options = (look['paletteOptions'] as List).cast<Json>();
  final first = options.first['id'];
  String theme(String brightness, String half) {
    final option = options.firstWhere(
      (option) => option['id'] == palette,
      orElse: () => options.first,
    );
    final accent = ((option[half] as List).first as String)
        .substring(1)
        .toUpperCase();
    final given = [
      if (palette != 'preset' && palette != first)
        'accent: const Color(0xFF$accent)',
      if (style == 'care') 'care: true',
    ].join(', ');
    return 'WeThemeData.$brightness($given)';
  }

  return '''import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    theme: ${theme('light', 'day')},
    darkTheme: ${theme('dark', 'night')},
    home: const Center(child: Text('Hello')),
  ),
);''';
}
