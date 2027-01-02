import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_ant_design/design/theme.dart' as ant;
import 'package:stint_appliance/design/theme.dart' as appliance;
import 'package:stint_brutal/design/theme.dart' as brutal;
import 'package:stint_carbon/design/theme.dart' as carbon;
import 'package:stint_civic/design/theme.dart' as civic;
import 'package:stint_clay/design/theme.dart' as clay;
import 'package:stint_comic/design/theme.dart' as comic;
import 'package:stint_core/stint_core.dart';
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

import 'looks.dart';

final editionDesigns =
    <String, ({List<RawNamedPalette> palettes, Map<String, String> styles})>{
      'ant': (palettes: ant.sitePalettes, styles: ant.siteStyles),
      'appliance': (
        palettes: appliance.sitePalettes,
        styles: appliance.siteStyles,
      ),
      'brutal': (palettes: brutal.sitePalettes, styles: brutal.siteStyles),
      'carbon': (palettes: carbon.sitePalettes, styles: carbon.siteStyles),
      'liquid_glass': (
        palettes: liquid_glass.sitePalettes,
        styles: liquid_glass.siteStyles,
      ),
      'mac_os_9': (
        palettes: mac_os_9.sitePalettes,
        styles: mac_os_9.siteStyles,
      ),
      'pixel_art': (
        palettes: pixel_art.sitePalettes,
        styles: pixel_art.siteStyles,
      ),
      'northern_lights': (
        palettes: northern_lights.sitePalettes,
        styles: northern_lights.siteStyles,
      ),
      'nothing': (palettes: nothing.sitePalettes, styles: nothing.siteStyles),
      'one_ui': (palettes: one_ui.sitePalettes, styles: one_ui.siteStyles),
      'polariscope': (
        palettes: polariscope.sitePalettes,
        styles: polariscope.siteStyles,
      ),
      'civic': (palettes: civic.sitePalettes, styles: civic.siteStyles),
      'clay': (palettes: clay.sitePalettes, styles: clay.siteStyles),
      'comic': (palettes: comic.sitePalettes, styles: comic.siteStyles),
      'cyberdeck': (
        palettes: cyberdeck.sitePalettes,
        styles: cyberdeck.siteStyles,
      ),
      'fluent2': (palettes: fluent2.sitePalettes, styles: fluent2.siteStyles),
      'frosted': (palettes: frosted.sitePalettes, styles: frosted.siteStyles),
      'gloss': (palettes: gloss.sitePalettes, styles: gloss.siteStyles),
      'hyper': (palettes: hyper.sitePalettes, styles: hyper.siteStyles),
      'hologram': (
        palettes: hologram.sitePalettes,
        styles: hologram.siteStyles,
      ),
      'keycap': (palettes: keycap.sitePalettes, styles: keycap.siteStyles),
      'lacquer': (palettes: lacquer.sitePalettes, styles: lacquer.siteStyles),
      'ledger': (palettes: ledger.sitePalettes, styles: ledger.siteStyles),
      'material_expressive': (
        palettes: material_expressive.sitePalettes,
        styles: material_expressive.siteStyles,
      ),
      'minimal': (palettes: minimal.sitePalettes, styles: minimal.siteStyles),
      'neumorphism': (
        palettes: neumorphism.sitePalettes,
        styles: neumorphism.siteStyles,
      ),
      'retro_desktop': (
        palettes: retro_desktop.sitePalettes,
        styles: retro_desktop.siteStyles,
      ),
      'sketch': (palettes: sketch.sitePalettes, styles: sketch.siteStyles),
      'spectrum': (
        palettes: spectrum.sitePalettes,
        styles: spectrum.siteStyles,
      ),
      'streamline': (
        palettes: streamline.sitePalettes,
        styles: streamline.siteStyles,
      ),
      'studio': (palettes: studio.sitePalettes, styles: studio.siteStyles),
      'terminal': (
        palettes: terminal.sitePalettes,
        styles: terminal.siteStyles,
      ),
      'weui': (palettes: weui.sitePalettes, styles: weui.siteStyles),
      'windows_95': (
        palettes: windows_95.sitePalettes,
        styles: windows_95.siteStyles,
      ),
    };

/// Each edition's palette ids, its own first.
final paletteIds = <String, List<String>>{
  for (final MapEntry(:key, :value) in editionDesigns.entries)
    key: [for (final p in value.palettes) p.id],
  // Flutter's own libraries: their own colours, then Stint's five seeds.
  'material': ['look', for (final a in StintAccent.values) a.name],
  'cupertino': ['look', for (final a in StintAccent.values) a.name],
};

/// The palettes drawn for one style alone, by look and style; none for a style
/// that keeps to its own colours.
final stylePalettes = <String, Map<String, List<RawNamedPalette>>>{
  'appliance': appliance.siteStylePalettes,
  'brutal': brutal.siteStylePalettes,
  'clay': clay.siteStylePalettes,
  'fluent2': fluent2.siteStylePalettes,
  'gloss': gloss.siteStylePalettes,
  'lacquer': lacquer.siteStylePalettes,
  'ledger': ledger.siteStylePalettes,
  'minimal': minimal.siteStylePalettes,
  'pixel_art': pixel_art.siteStylePalettes,
  'sketch': sketch.siteStylePalettes,
  'terminal': terminal.siteStylePalettes,
};

/// The palette ids [look] offers in [style], after the style's own colours.
List<String> offeredIn(String look, String style) => [
  if (stylePalettes[look]?[style] case final palettes?)
    for (final palette in palettes) palette.id
  else
    ...paletteIds[look]!,
];

/// Every edition offers the Stint page's accent menu its look's named
/// palettes, the look's own first, and nothing else.
void main() {
  if (withShared) {
    test('every edition has its look\'s palettes listed here', () {
      expect(paletteIds.keys.toSet(), allLooks.toSet());
    });
    test('look pages match the styles, palettes and swatches offered in Stint', () {
      final listed =
          jsonDecode(File('../looks.json').readAsStringSync()) as Map;
      String hex(Color color) =>
          '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
      List<Object> options(List<RawNamedPalette> palettes) => [
        for (final palette in palettes)
          {
            'id': palette.id,
            'name': palette.label,
            'day': palette.swatches.map(hex).toList(),
            'night': palette.darkSwatches.map(hex).toList(),
          },
      ];
      for (final MapEntry(:key, :value) in editionDesigns.entries) {
        final page = listed[key] as Map;
        expect(page['styles'], value.styles, reason: key);
        expect(page['paletteOptions'], options(value.palettes), reason: key);
        expect(page['stylePalettes'], switch (stylePalettes[key]) {
          null => null,
          final own => own.map((id, some) => MapEntry(id, options(some))),
        }, reason: key);
      }
    });
  }
  for (final look in looks) {
    testWidgets('$look offers its look\'s palettes, its own first', (
      tester,
    ) async {
      final settings = StintSettings(const StintLaunch());
      addTearDown(settings.dispose);
      final app = await tester.runAsync(
        () => studies.openStudy(look, const StintLaunch().sharing(settings)),
      );
      await tester.pumpWidget(app!);
      await tester.pump(const Duration(milliseconds: 400));
      final offered = settings.palettes;
      expect(offered.map((p) => p.id), paletteIds[look]);
      // A look whose palettes come with its package has as many as those.
      final entry =
          (jsonDecode(File('../looks.json').readAsStringSync()) as Map)[look]
              as Map;
      final many = entry['shipsPalettes'] == true
          ? (entry['paletteOptions'] as List).length
          : 6;
      expect(offered, hasLength(many));
      expect(offered.map((p) => p.name).toSet(), hasLength(many));
      if (editionDesigns[look]?.palettes case final palettes?) {
        expect(offered.map((p) => p.name), [
          for (final p in palettes) p.label,
        ], reason: 'each palette by its site recipe name');
      }
      expect(settings.palette, offered.first, reason: 'the look\'s own');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
