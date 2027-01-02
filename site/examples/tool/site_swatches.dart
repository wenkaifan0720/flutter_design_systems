// The colours the site's Style and Palette chips draw, read from each look's
// theme data when the site is built, so that they can't drift from the looks.
// site/tool/build.sh runs it before generating the pages:
//
//   flutter test tool/site_swatches.dart --dart-define=swatches=<file>
//
// It fails when a look's swatch roles don't give back its palettes' own
// swatches, in light and dark mode.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_ant_design/design/theme.dart' as ant;
import 'package:stint_appliance/design/theme.dart' as appliance;
import 'package:stint_brutal/design/theme.dart' as brutal;
import 'package:stint_carbon/design/theme.dart' as carbon;
import 'package:stint_civic/design/theme.dart' as civic;
import 'package:stint_clay/design/theme.dart' as clay;
import 'package:stint_comic/design/theme.dart' as comic;
import 'package:stint_core/stint_core.dart' show StintPalette;
import 'package:stint_cupertino/stint_cupertino.dart' as cupertino;
import 'package:stint_cyberdeck/design/theme.dart' as cyberdeck;
import 'package:stint_fluent2_design/design/theme.dart' as fluent2;
import 'package:stint_frosted/design/theme.dart' as frosted;
import 'package:stint_gloss/design/theme.dart' as gloss;
import 'package:stint_hologram/design/theme.dart' as hologram;
import 'package:stint_hyper_design/design/theme.dart' as hyper;
import 'package:stint_keycap/design/theme.dart' as keycap;
import 'package:stint_lacquer/design/theme.dart' as lacquer;
import 'package:stint_ledger/design/theme.dart' as ledger;
import 'package:stint_liquid_glass_design/design/theme.dart' as liquid_glass;
import 'package:stint_material_expressive/design/theme.dart'
    as material_expressive;
import 'package:stint_material/stint_material.dart' as material;
import 'package:stint_minimal/design/theme.dart' as minimal;
import 'package:stint_neumorphism/design/theme.dart' as neumorphism;
import 'package:stint_northern_lights/design/theme.dart' as northern_lights;
import 'package:stint_nothing/design/theme.dart' as nothing;
import 'package:stint_one_design/design/theme.dart' as one_ui;
import 'package:stint_mac_os_9/design/theme.dart' as mac_os_9;
import 'package:stint_pixel_art/design/theme.dart' as pixel_art;
import 'package:stint_polariscope/design/theme.dart' as polariscope;
import 'package:stint_retro_desktop/design/theme.dart' as retro_desktop;
import 'package:stint_sketch/design/theme.dart' as sketch;
import 'package:stint_spectrum/design/theme.dart' as spectrum;
import 'package:stint_streamline/design/theme.dart' as streamline;
import 'package:stint_studio/design/theme.dart' as studio;
import 'package:stint_terminal/design/theme.dart' as terminal;
import 'package:stint_we_design/design/theme.dart' as weui;
import 'package:stint_windows_95/design/theme.dart' as windows_95;
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

typedef SiteSwatches = List<Color> Function(
  String? style,
  String? palette,
  Brightness brightness,
);

/// Each design system's chip colours, its palettes and its styles.
final looks =
    <
      String,
      ({
        SiteSwatches swatches,
        List<RawNamedPalette> palettes,
        Map<String, String> styles,
      })
    >{
      'ant': (
        swatches: ant.siteSwatches,
        palettes: ant.sitePalettes,
        styles: ant.siteStyles,
      ),
      'appliance': (
        swatches: appliance.siteSwatches,
        palettes: appliance.sitePalettes,
        styles: appliance.siteStyles,
      ),
      'brutal': (
        swatches: brutal.siteSwatches,
        palettes: brutal.sitePalettes,
        styles: brutal.siteStyles,
      ),
      'carbon': (
        swatches: carbon.siteSwatches,
        palettes: carbon.sitePalettes,
        styles: carbon.siteStyles,
      ),
      'liquid_glass': (
        swatches: liquid_glass.siteSwatches,
        palettes: liquid_glass.sitePalettes,
        styles: liquid_glass.siteStyles,
      ),
      'mac_os_9': (
        swatches: mac_os_9.siteSwatches,
        palettes: mac_os_9.sitePalettes,
        styles: mac_os_9.siteStyles,
      ),
      'pixel_art': (
        swatches: pixel_art.siteSwatches,
        palettes: pixel_art.sitePalettes,
        styles: pixel_art.siteStyles,
      ),
      'northern_lights': (
        swatches: northern_lights.siteSwatches,
        palettes: northern_lights.sitePalettes,
        styles: northern_lights.siteStyles,
      ),
      'nothing': (
        swatches: nothing.siteSwatches,
        palettes: nothing.sitePalettes,
        styles: nothing.siteStyles,
      ),
      'one_ui': (
        swatches: one_ui.siteSwatches,
        palettes: one_ui.sitePalettes,
        styles: one_ui.siteStyles,
      ),
      'polariscope': (
        swatches: polariscope.siteSwatches,
        palettes: polariscope.sitePalettes,
        styles: polariscope.siteStyles,
      ),
      'civic': (
        swatches: civic.siteSwatches,
        palettes: civic.sitePalettes,
        styles: civic.siteStyles,
      ),
      'clay': (
        swatches: clay.siteSwatches,
        palettes: clay.sitePalettes,
        styles: clay.siteStyles,
      ),
      'comic': (
        swatches: comic.siteSwatches,
        palettes: comic.sitePalettes,
        styles: comic.siteStyles,
      ),
      'cyberdeck': (
        swatches: cyberdeck.siteSwatches,
        palettes: cyberdeck.sitePalettes,
        styles: cyberdeck.siteStyles,
      ),
      'fluent2': (
        swatches: fluent2.siteSwatches,
        palettes: fluent2.sitePalettes,
        styles: fluent2.siteStyles,
      ),
      'frosted': (
        swatches: frosted.siteSwatches,
        palettes: frosted.sitePalettes,
        styles: frosted.siteStyles,
      ),
      'gloss': (
        swatches: gloss.siteSwatches,
        palettes: gloss.sitePalettes,
        styles: gloss.siteStyles,
      ),
      'hyper': (
        swatches: hyper.siteSwatches,
        palettes: hyper.sitePalettes,
        styles: hyper.siteStyles,
      ),
      'hologram': (
        swatches: hologram.siteSwatches,
        palettes: hologram.sitePalettes,
        styles: hologram.siteStyles,
      ),
      'keycap': (
        swatches: keycap.siteSwatches,
        palettes: keycap.sitePalettes,
        styles: keycap.siteStyles,
      ),
      'lacquer': (
        swatches: lacquer.siteSwatches,
        palettes: lacquer.sitePalettes,
        styles: lacquer.siteStyles,
      ),
      'ledger': (
        swatches: ledger.siteSwatches,
        palettes: ledger.sitePalettes,
        styles: ledger.siteStyles,
      ),
      'material_expressive': (
        swatches: material_expressive.siteSwatches,
        palettes: material_expressive.sitePalettes,
        styles: material_expressive.siteStyles,
      ),
      'minimal': (
        swatches: minimal.siteSwatches,
        palettes: minimal.sitePalettes,
        styles: minimal.siteStyles,
      ),
      'neumorphism': (
        swatches: neumorphism.siteSwatches,
        palettes: neumorphism.sitePalettes,
        styles: neumorphism.siteStyles,
      ),
      'retro_desktop': (
        swatches: retro_desktop.siteSwatches,
        palettes: retro_desktop.sitePalettes,
        styles: retro_desktop.siteStyles,
      ),
      'sketch': (
        swatches: sketch.siteSwatches,
        palettes: sketch.sitePalettes,
        styles: sketch.siteStyles,
      ),
      'spectrum': (
        swatches: spectrum.siteSwatches,
        palettes: spectrum.sitePalettes,
        styles: spectrum.siteStyles,
      ),
      'streamline': (
        swatches: streamline.siteSwatches,
        palettes: streamline.sitePalettes,
        styles: streamline.siteStyles,
      ),
      'studio': (
        swatches: studio.siteSwatches,
        palettes: studio.sitePalettes,
        styles: studio.siteStyles,
      ),
      'terminal': (
        swatches: terminal.siteSwatches,
        palettes: terminal.sitePalettes,
        styles: terminal.siteStyles,
      ),
      'weui': (
        swatches: weui.siteSwatches,
        palettes: weui.sitePalettes,
        styles: weui.siteStyles,
      ),
      'windows_95': (
        swatches: windows_95.siteSwatches,
        palettes: windows_95.sitePalettes,
        styles: windows_95.siteStyles,
      ),
    };

/// Flutter's own libraries: their Stint edition's palettes and the colours
/// each draws.
final references =
    <
      String,
      ({
        List<StintPalette> palettes,
        List<Color> Function(String palette, Brightness brightness) swatches,
      })
    >{
      'material': (
        palettes: material.stintMaterialPalettes,
        swatches: material.stintMaterialSwatches,
      ),
      'cupertino': (
        palettes: cupertino.stintCupertinoPalettes,
        swatches: cupertino.stintCupertinoSwatches,
      ),
    };

String hex(Color color) =>
    '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';

Map<String, List<String>> byDayAndNight(
  List<Color> Function(Brightness brightness) swatches,
) => {
  'day': swatches(Brightness.light).map(hex).toList(),
  'night': swatches(Brightness.dark).map(hex).toList(),
};

void main() {
  for (final MapEntry(key: id, value: look) in looks.entries) {
    test('$id draws its palettes in their own swatches', () {
      for (final palette in look.palettes) {
        expect(
          byDayAndNight(
            (brightness) => look.swatches(null, palette.id, brightness),
          ),
          {
            'day': palette.swatches.map(hex).toList(),
            'night': palette.darkSwatches.map(hex).toList(),
          },
          reason: palette.id,
        );
      }
    });
  }

  test('writes every style\'s and reference palette\'s colours', () {
    final colours = {
      for (final MapEntry(key: id, value: look) in looks.entries)
        id: {
          'styles': {
            for (final style in look.styles.keys)
              style: byDayAndNight(
                (brightness) => look.swatches(style, null, brightness),
              ),
          },
        },
      for (final MapEntry(key: id, value: reference) in references.entries)
        id: {
          'palettes': [
            for (final palette in reference.palettes)
              {
                'id': palette.id,
                'name': palette.name,
                ...byDayAndNight(
                  (brightness) => reference.swatches(palette.id, brightness),
                ),
              },
          ],
        },
    };
    const out = String.fromEnvironment('swatches');
    if (out.isNotEmpty) File(out).writeAsStringSync(jsonEncode(colours));
  });
}
