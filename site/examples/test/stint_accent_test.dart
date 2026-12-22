import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:stint_keycap/design/theme.dart' as keycap;
import 'package:stint_lacquer/design/theme.dart' as lacquer;
import 'package:stint_ledger/design/theme.dart' as ledger;
import 'package:stint_liquid_glass_design/design/theme.dart' as liquid_glass;
import 'package:stint_material_expressive/design/theme.dart'
    as material_expressive;
import 'package:stint_minimal/design/theme.dart' as minimal;
import 'package:stint_neumorphism/design/theme.dart' as neumorphism;
import 'package:stint_pixel_art/design/theme.dart' as pixel_art;
import 'package:stint_polariscope/design/theme.dart' as polariscope;
import 'package:stint_retro_desktop/design/theme.dart' as retro_desktop;
import 'package:stint_sketch/design/theme.dart' as sketch;
import 'package:stint_streamline/design/theme.dart' as streamline;
import 'package:stint_studio/design/theme.dart' as studio;
import 'package:stint_terminal/design/theme.dart' as terminal;
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

final editionDesigns =
    <String, ({List<RawNamedPalette> palettes, Map<String, String> styles})>{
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
      'pixel_art': (
        palettes: pixel_art.sitePalettes,
        styles: pixel_art.siteStyles,
      ),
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
      'streamline': (
        palettes: streamline.sitePalettes,
        styles: streamline.siteStyles,
      ),
      'studio': (palettes: studio.sitePalettes, styles: studio.siteStyles),
      'terminal': (
        palettes: terminal.sitePalettes,
        styles: terminal.siteStyles,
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

/// Every edition offers the Stint page's accent menu its look's six named
/// palettes, the look's own first, and nothing else; and opens in each of
/// them, by day and by night, at phone and desktop width, with nothing
/// thrown (an assert included) and nothing overflowing.
void main() {
  final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map)
      .keys
      .cast<String>();
  test('every edition has its look\'s palettes listed here', () {
    expect(paletteIds.keys.toSet(), looks.toSet());
  });
  test(
    'look pages match the styles, palettes and swatches offered in Stint',
    () {
      final listed =
          jsonDecode(File('../looks.json').readAsStringSync()) as Map;
      String hex(Color color) =>
          '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
      for (final MapEntry(:key, :value) in editionDesigns.entries) {
        final page = listed[key] as Map;
        expect(page['styles'], value.styles, reason: key);
        expect(page['paletteOptions'], [
          for (final palette in value.palettes)
            {
              'id': palette.id,
              'name': palette.label,
              'day': palette.swatches.map(hex).toList(),
              'night': palette.darkSwatches.map(hex).toList(),
            },
        ], reason: key);
      }
    },
  );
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
      expect(offered, hasLength(6));
      expect(offered.map((p) => p.name).toSet(), hasLength(6));
      if (editionDesigns[look]?.palettes case final palettes?) {
        expect(offered.map((p) => p.name), [
          for (final p in palettes) p.label,
        ], reason: 'each palette by its site recipe name');
      }
      expect(settings.palette, offered.first, reason: 'the look\'s own');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
    testWidgets(
      '$look renders every preset with every palette by day and night',
      (tester) async {
        tester.view
          ..physicalSize = const Size(1440, 960)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final entry =
            (jsonDecode(File('../looks.json').readAsStringSync()) as Map)[look]
                as Map;
        final settings = StintSettings(const StintLaunch());
        final app = await tester.runAsync(
          () => studies.openStudy(look, const StintLaunch().sharing(settings)),
        );
        await tester.pumpWidget(app!);
        await tester.pump(const Duration(milliseconds: 600));
        final failures = <String>[];
        // Flutter's own libraries have no style presets of ours.
        final styles = (entry['styles'] as Map?) ?? const {'default': ''};
        for (final style in styles.keys.cast<String>()) {
          for (final palette in [null, ...paletteIds[look]!]) {
            for (final mode in [Appearance.day, Appearance.night]) {
              final original = FlutterError.onError;
              final route = '$look / $style / $palette / $mode';
              FlutterError.onError = (details) {
                final summary = details.exceptionAsString().split('\n').first;
                failures.add('$route — $summary');
                if (failures.length == 1) {
                  debugPrint(details.toString());
                  for (final node
                      in details.informationCollector?.call() ??
                          <DiagnosticsNode>[]) {
                    debugPrint(node.toStringDeep());
                  }
                }
              };
              try {
                settings.update(() {
                  settings.preset = style;
                  settings.accent = palette;
                  settings.appearance = mode;
                });
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 600));
              } finally {
                FlutterError.onError = original;
              }
              expect(failures, isEmpty, reason: route);
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        settings.dispose();
      },
    );
    for (final size in [const Size(390, 844), const Size(1440, 960)]) {
      testWidgets('$look in every palette at ${size.width.round()}', (
        tester,
      ) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final accent in paletteIds[look]!) {
          for (final appearance in [Appearance.day, Appearance.night]) {
            final settings = StintSettings(
              StintLaunch(accent: accent, appearance: appearance),
            );
            // Opening loads the look's fonts, real I/O the test's fake
            // clock would never finish.
            final app = await tester.runAsync(
              () => studies.openStudy(
                look,
                StintLaunch(
                  accent: accent,
                  appearance: appearance,
                ).sharing(settings),
              ),
            );
            await tester.pumpWidget(app!);
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 400));
            }
            expect(
              tester.takeException(),
              isNull,
              reason: '$look, $accent, ${appearance.name}',
            );
            expect(settings.palette?.id, accent);
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 1));
            settings.dispose();
          }
        }
      });
    }
  }
}
