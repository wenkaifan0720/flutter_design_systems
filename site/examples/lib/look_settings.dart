import 'package:ant_design_ui/ant_design_ui.dart' show AntThemeData;
import 'package:appliance_ui/appliance_ui.dart' show ApplianceThemeData;
import 'package:brutal_ui/brutal_ui.dart' show BrutalThemeData;
import 'package:civic_ui/civic_ui.dart' show CivicThemeData;
import 'package:clay_ui/clay_ui.dart' show ClayThemeData;
import 'package:comic_ui/comic_ui.dart' show ComicThemeData;
import 'package:cyberdeck_ui/cyberdeck_ui.dart' show CyberdeckThemeData;
import 'package:fluent2_design_ui/fluent2_design_ui.dart' show Fluent2ThemeData;
import 'package:flutter/widgets.dart' show Brightness;
import 'package:frosted_ui/frosted_ui.dart' show FrostedThemeData;
import 'package:gloss_ui/gloss_ui.dart' show GlossThemeData;
import 'package:hologram_ui/hologram_ui.dart' show HologramThemeData;
import 'package:keycap_ui/keycap_ui.dart' show KeycapThemeData;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerThemeData;
import 'package:ledger_ui/ledger_ui.dart' show LedgerThemeData;
import 'package:minimal_ui/minimal_ui.dart' show MinimalThemeData;
import 'package:neumorphism_ui/neumorphism_ui.dart' show NeumorphicThemeData;
import 'package:northern_lights_ui/northern_lights_ui.dart'
    show AuroraThemeData;
import 'package:mac_os_9_ui/mac_os_9_ui.dart' show MacOs9ThemeData;
import 'package:pixel_art_ui/pixel_art_ui.dart' show PixelThemeData;
import 'package:polariscope_ui/polariscope_ui.dart' show PolariscopeThemeData;
import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show RetroDesktopThemeData;
import 'package:sketch_ui/sketch_ui.dart' show SketchThemeData;
import 'package:stint_ant_design/design/settings.dart' as ant;
import 'package:stint_ant_design/design/theme.dart' as ant;
import 'package:stint_appliance/design/settings.dart' as appliance;
import 'package:stint_appliance/design/theme.dart' as appliance;
import 'package:stint_brutal/design/settings.dart' as brutal;
import 'package:stint_brutal/design/theme.dart' as brutal;
import 'package:stint_civic/design/settings.dart' as civic;
import 'package:stint_civic/design/theme.dart' as civic;
import 'package:stint_clay/design/settings.dart' as clay;
import 'package:stint_clay/design/theme.dart' as clay;
import 'package:stint_comic/design/settings.dart' as comic;
import 'package:stint_comic/design/theme.dart' as comic;
import 'package:stint_core/stint_core.dart'
    show LookChoice, LookSettings, LookSlider, LookSwitch;
import 'package:stint_cyberdeck/design/settings.dart' as cyberdeck;
import 'package:stint_cyberdeck/design/theme.dart' as cyberdeck;
import 'package:stint_fluent2_design/design/settings.dart' as fluent2_design;
import 'package:stint_fluent2_design/design/theme.dart' as fluent2_design;
import 'package:stint_frosted/design/settings.dart' as frosted;
import 'package:stint_frosted/design/theme.dart' as frosted;
import 'package:stint_gloss/design/settings.dart' as gloss;
import 'package:stint_gloss/design/theme.dart' as gloss;
import 'package:stint_hologram/design/settings.dart' as hologram;
import 'package:stint_hologram/design/theme.dart' as hologram;
import 'package:stint_keycap/design/settings.dart' as keycap;
import 'package:stint_keycap/design/theme.dart' as keycap;
import 'package:stint_lacquer/design/settings.dart' as lacquer;
import 'package:stint_lacquer/design/theme.dart' as lacquer;
import 'package:stint_ledger/design/settings.dart' as ledger;
import 'package:stint_ledger/design/theme.dart' as ledger;
import 'package:stint_liquid_glass_design/design/settings.dart' as liquid_glass;
import 'package:stint_liquid_glass_design/design/theme.dart' as liquid_glass;
import 'package:stint_material_expressive/design/settings.dart'
    as material_expressive;
import 'package:stint_material_expressive/design/theme.dart'
    as material_expressive;
import 'package:stint_minimal/design/settings.dart' as minimal;
import 'package:stint_minimal/design/theme.dart' as minimal;
import 'package:stint_neumorphism/design/settings.dart' as neumorphism;
import 'package:stint_neumorphism/design/theme.dart' as neumorphism;
import 'package:stint_northern_lights/design/settings.dart' as northern_lights;
import 'package:stint_northern_lights/design/theme.dart' as northern_lights;
import 'package:stint_mac_os_9/design/settings.dart' as mac_os_9;
import 'package:stint_mac_os_9/design/theme.dart' as mac_os_9;
import 'package:stint_pixel_art/design/settings.dart' as pixel_art;
import 'package:stint_pixel_art/design/theme.dart' as pixel_art;
import 'package:stint_polariscope/design/settings.dart' as polariscope;
import 'package:stint_polariscope/design/theme.dart' as polariscope;
import 'package:stint_retro_desktop/design/settings.dart' as retro_desktop;
import 'package:stint_retro_desktop/design/theme.dart' as retro_desktop;
import 'package:stint_sketch/design/settings.dart' as sketch;
import 'package:stint_sketch/design/theme.dart' as sketch;
import 'package:stint_streamline/design/settings.dart' as streamline;
import 'package:stint_streamline/design/theme.dart' as streamline;
import 'package:stint_studio/design/settings.dart' as studio;
import 'package:stint_studio/design/theme.dart' as studio;
import 'package:stint_terminal/design/settings.dart' as terminal;
import 'package:stint_terminal/design/theme.dart' as terminal;
import 'package:streamline_ui/streamline_ui.dart' show StreamlineThemeData;
import 'package:studio_ui/studio_ui.dart' show StudioThemeData;
import 'package:terminal_ui/terminal_ui.dart' show TermThemeData;
import 'package:windows_95_ui/windows_95_ui.dart' show Win95ThemeData;
import 'package:stint_windows_95/design/settings.dart' as windows_95;
import 'package:stint_windows_95/design/theme.dart' as windows_95;

/// The design systems whose settings the documentation offers under Adjust, by
/// id: each its settings, its styles and what a style gives its app.
final lookSettings = <String, SiteLook>{
  'ant': SiteLook<AntThemeData>(
    ant.siteSettings,
    ant.siteStyles.keys,
    (style, brightness) => ant.siteTheme(style, null, brightness),
  ),
  'appliance': SiteLook<ApplianceThemeData>(
    appliance.siteSettings,
    appliance.siteStyles.keys,
    (style, brightness) => appliance.siteTheme(style, null, brightness),
  ),
  'brutal': SiteLook<BrutalThemeData>(
    brutal.siteSettings,
    brutal.siteStyles.keys,
    (style, brightness) => brutal.siteTheme(style, null, brightness),
  ),
  'civic': SiteLook<CivicThemeData>(
    civic.siteSettings,
    civic.siteStyles.keys,
    (style, brightness) => civic.siteTheme(style, null, brightness),
  ),
  'clay': SiteLook<ClayThemeData>(
    clay.siteSettings,
    clay.siteStyles.keys,
    (style, brightness) => clay.siteTheme(style, null, brightness),
  ),
  'comic': SiteLook<ComicThemeData>(
    comic.siteSettings,
    comic.siteStyles.keys,
    (style, brightness) => comic.siteTheme(style, null, brightness),
  ),
  'cyberdeck': SiteLook<CyberdeckThemeData>(
    cyberdeck.siteSettings,
    cyberdeck.siteStyles.keys,
    (style, brightness) => cyberdeck.siteTheme(style, null, brightness),
  ),
  'fluent2': SiteLook<Fluent2ThemeData>(
    fluent2_design.siteSettings,
    fluent2_design.siteStyles.keys,
    (style, brightness) => fluent2_design.siteTheme(style, null, brightness),
  ),
  'frosted': SiteLook<FrostedThemeData>(
    frosted.siteSettings,
    frosted.siteStyles.keys,
    (style, brightness) => frosted.siteTheme(style, null, brightness),
  ),
  'gloss': SiteLook<GlossThemeData>(
    gloss.siteSettings,
    gloss.siteStyles.keys,
    (style, brightness) => gloss.siteTheme(style, null, brightness),
  ),
  'hologram': SiteLook<HologramThemeData>(
    hologram.siteSettings,
    hologram.siteStyles.keys,
    (style, brightness) => hologram.siteTheme(style, null, brightness),
  ),
  'keycap': SiteLook<KeycapThemeData>(
    keycap.siteSettings,
    keycap.siteStyles.keys,
    (style, brightness) => keycap.siteTheme(style, null, brightness),
  ),
  'lacquer': SiteLook<LacquerThemeData>(
    lacquer.siteSettings,
    lacquer.siteStyles.keys,
    (style, brightness) => lacquer.siteTheme(style, null, brightness),
  ),
  'ledger': SiteLook<LedgerThemeData>(
    ledger.siteSettings,
    ledger.siteStyles.keys,
    (style, brightness) => ledger.siteTheme(style, null, brightness),
  ),
  'liquid_glass': SiteLook<double>(
    liquid_glass.siteSettings,
    liquid_glass.siteStyles.keys,
    (_, _) => 0,
  ),
  'material_expressive': SiteLook<material_expressive.SiteExpressive>(
    material_expressive.siteSettings,
    material_expressive.siteStyles.keys,
    (style, brightness) =>
        material_expressive.siteExpressive(style, null, brightness),
  ),
  'minimal': SiteLook<MinimalThemeData>(
    minimal.siteSettings,
    minimal.siteStyles.keys,
    (style, brightness) => minimal.siteTheme(style, null, brightness),
  ),
  'neumorphism': SiteLook<NeumorphicThemeData>(
    neumorphism.siteSettings,
    neumorphism.siteStyles.keys,
    (style, brightness) => neumorphism.siteTheme(style, null, brightness),
  ),
  'northern_lights': SiteLook<AuroraThemeData>(
    northern_lights.siteSettings,
    northern_lights.siteStyles.keys,
    (style, brightness) => northern_lights.siteTheme(style, null, brightness),
  ),
  'mac_os_9': SiteLook<MacOs9ThemeData>(
    mac_os_9.siteSettings,
    mac_os_9.siteStyles.keys,
    (style, brightness) => mac_os_9.siteTheme(style, null, brightness),
  ),
  'pixel_art': SiteLook<PixelThemeData>(
    pixel_art.siteSettings,
    pixel_art.siteStyles.keys,
    (style, brightness) => pixel_art.siteTheme(style, null, brightness),
  ),
  'polariscope': SiteLook<PolariscopeThemeData>(
    polariscope.siteSettings,
    polariscope.siteStyles.keys,
    (style, brightness) => polariscope.siteTheme(style, null, brightness),
  ),
  'retro_desktop': SiteLook<RetroDesktopThemeData>(
    retro_desktop.siteSettings,
    retro_desktop.siteStyles.keys,
    (style, brightness) => retro_desktop.siteTheme(style, null, brightness),
  ),
  'sketch': SiteLook<SketchThemeData>(
    sketch.siteSettings,
    sketch.siteStyles.keys,
    (style, brightness) => sketch.siteTheme(style, null, brightness),
  ),
  'streamline': SiteLook<StreamlineThemeData>(
    streamline.siteSettings,
    streamline.siteStyles.keys,
    (style, brightness) => streamline.siteTheme(style, null, brightness),
  ),
  'studio': SiteLook<StudioThemeData>(
    studio.siteSettings,
    studio.siteStyles.keys,
    (style, brightness) => studio.siteTheme(style, null, brightness),
  ),
  'terminal': SiteLook<TermThemeData>(
    terminal.siteSettings,
    terminal.siteStyles.keys,
    (style, brightness) => terminal.siteTheme(style, null, brightness),
  ),
  'windows_95': SiteLook<Win95ThemeData>(
    windows_95.siteSettings,
    windows_95.siteStyles.keys,
    (style, brightness) => windows_95.siteTheme(style, null, brightness),
  ),
};

/// A design system's settings, with the theme of each of its styles.
class SiteLook<T> {
  const SiteLook(this.settings, this.styles, this.theme);

  final LookSettings<T> settings;
  final Iterable<String> styles;
  final T Function(String style, Brightness brightness) theme;

  /// The value of every setting in [style], by its id; with [changed] set, where
  /// something is.
  Map<String, String> values(
    String style, {
    Brightness brightness = Brightness.light,
    Map<String, String> changed = const {},
  }) {
    final own = settings.apply(theme(style, brightness), changed);
    return {for (final setting in settings.all) setting.id: setting.read(own)};
  }

  /// Which of [LookSettings.computers] the theme of [style] is, with [changed] the
  /// one chosen on a page.
  String computer(String style, {String? changed}) => settings.computers!.read(
    settings.apply(theme(style, Brightness.light), {'device': ?changed}),
  );

  /// All a page needs of it, for the file the site is generated from: the
  /// sliders with their stops, and each style's own values.
  Map<String, Object> toJson() => {
    if (settings.computers case final computers?)
      'computers': {
        'names': computers.options,
        // Those of the styles that have another than the first.
        'own': {
          for (final style in styles)
            if (computer(style) case final value
                when value != computers.values.first)
              style: value,
        },
      },
    'settings': [
      for (final s in settings.all)
        {
          'kind': switch (s) {
            LookSlider() || LookChoice(inOrder: true) => 'slider',
            LookSwitch() => 'switch',
            LookChoice() => 'choice',
          },
          'id': s.id,
          'name': s.name,
          'values': s.values,
          'note': ?s.note,
          'where': ?s.where,
          if (s.goneWith case (final id, final value)) 'goneWith': [id, value],
          ...switch (s) {
            LookSlider(:final unit, :final first, :final last) => {
              if (unit.isNotEmpty) 'unit': unit,
              'first': ?first,
              'last': ?last,
            },
            LookSwitch() => const {},
            LookChoice(:final options, :final styleOnly) => {
              'names': [for (final value in s.values) options[value]],
              // By its name, and where it lies on a slider: half way on from
              // the stop before it.
              if (styleOnly.isNotEmpty)
                'styleOnly': {
                  for (final value in styleOnly)
                    value: [
                      options[value],
                      options.keys
                              .takeWhile((other) => other != value)
                              .where(s.values.contains)
                              .length -
                          .5,
                    ],
                },
            },
          },
        },
    ],
    'styles': {
      for (final style in styles)
        style: {
          'values': values(style),
          // A style may have one of its own in the dark.
          if (_dark(style) case final dark when dark.isNotEmpty) 'dark': dark,
        },
    },
  };

  /// The values in dark mode that [style] doesn't have in the light.
  Map<String, String> _dark(String style) {
    final light = values(style);
    return {
      for (final MapEntry(key: id, :value) in values(
        style,
        brightness: Brightness.dark,
      ).entries)
        if (value != light[id]) id: value,
    };
  }
}
