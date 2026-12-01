// Appliance's four style presets (example/lib/presets): each builds, by day
// and by night, differs from Appliance's own, shows its chosen row, chip, tab
// and segment apart from their neighbours, and is drawn on the same screens
// at a phone's width and a desk's (goldens/presets), the presets sheet; each
// style also takes colours not its own, and reads in Appliance's and a
// brand's.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/larder/larder.dart';
import '../example/lib/presets/appliance_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : applianceRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// The chosen row, chip, tab and segment beside their unchosen neighbours.
Widget _chosenPanel() => ApplianceScreen(
  body: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplianceListGroup(
          children: [
            ApplianceListTile(title: const Text('Kettle'), onTap: () {}),
            ApplianceListTile(
              title: const Text('Toaster'),
              selected: true,
              onTap: () {},
            ),
            ApplianceListTile(title: const Text('Radio'), onTap: () {}),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const [
              'Daily',
              'Weekly',
              'Monthly',
            ].indexed)
              ApplianceChip(Text(word), selected: i == 1, onSelected: (_) {}),
          ],
        ),
        const SizedBox(height: 16),
        ApplianceTabBar<int>(
          tabs: const [
            ApplianceSegment(value: 0, label: Text('Today')),
            ApplianceSegment(value: 1, label: Text('Week')),
            ApplianceSegment(value: 2, label: Text('Month')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        ApplianceSegmentedButton<int>(
          segments: const [
            ApplianceSegment(value: 0, label: Text('List')),
            ApplianceSegment(value: 1, label: Text('Grid')),
            ApplianceSegment(value: 2, label: Text('Map')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  // Colours not a preset's own: Appliance's, and a brand's blue on a sea
  // plastic, each by day and by night.
  final others = <String, ApplianceColors Function(Brightness)>{
    'appliance': applianceColors,
    'sea': (b) => ApplianceColors.from(
      brightness: b,
      finish: const Color(0xFFE3EEF6),
      signal: const Color(0xFF1F6FA8),
    ),
  };

  test('each style takes colours not its own', () {
    for (final preset in appliancePresets) {
      for (final MapEntry(key: name, value: colorsOf) in others.entries) {
        for (final b in Brightness.values) {
          final colors = colorsOf(b);
          final theme = preset.style(colors);
          expect(theme.colors, colors, reason: '${preset.id} in $name');
          expect(theme.copyWith(), theme, reason: '${preset.id} in $name');
        }
      }
    }
  });

  test('every preset builds by day and by night, each its own', () {
    expect(appliancePresets, hasLength(5));
    expect(appliancePresets.map((p) => p.id).toSet(), hasLength(5));
    for (final b in Brightness.values) {
      final own = appliancePresets.first.theme(b);
      expect(
        own,
        b == Brightness.dark
            ? ApplianceThemeData.dark()
            : ApplianceThemeData.light(),
      );
      for (final preset in appliancePresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(
          ApplianceThemeData.lerp(own, theme, 1),
          theme,
          reason: preset.name,
        );
      }
    }
  });

  // Each style in Appliance's colours and in a brand's, by day and by night
  // (goldens/presets/style_*).
  for (final preset in appliancePresets.skip(1)) {
    for (final MapEntry(key: palette, value: colorsOf) in others.entries) {
      for (final brightness in Brightness.values) {
        final name = 'style_${preset.id}_${palette}_${brightness.name}';
        testWidgets(
          '${preset.name} in $palette by ${brightness.name} matches its golden',
          (tester) async {
            tester.view.physicalSize = const Size(390, 560);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final theme = preset.style(colorsOf(brightness));
            await tester.pumpWidget(
              ApplianceApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                darkTheme: theme,
                brightness: brightness,
                home: _chosenPanel(),
              ),
            );
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile('goldens/presets/$name.png'),
            );
          },
          skip: !_recorded,
          tags: const ['goldens'],
        );
      }
    }
  }

  // The chosen parts in each preset's own colours, by day and by night.
  for (final preset in appliancePresets) {
    for (final brightness in Brightness.values) {
      final name = 'chosen_${preset.id}_${brightness.name}';
      testWidgets(
        '${preset.name}: chosen parts by ${brightness.name} match their golden',
        (tester) async {
          tester.view.physicalSize = const Size(390, 560);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final theme = preset.theme(brightness);
          await tester.pumpWidget(
            ApplianceApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: _chosenPanel(),
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }

  for (final preset in appliancePresets.skip(1)) {
    for (final (id, place) in const [
      ('overview', LarderPlace.overview),
      ('settings', LarderPlace.settings),
    ]) {
      for (final width in const [390.0, 1440.0]) {
        for (final brightness in Brightness.values) {
          final name = '${preset.id}_${id}_${width.toInt()}_${brightness.name}';
          testWidgets(
            '${preset.name}: $id at ${width.toInt()} by ${brightness.name} matches its golden',
            (tester) async {
              tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              await tester.pumpWidget(
                LarderApp(
                  initialPlace: place,
                  initialAppearance: brightness == Brightness.dark
                      ? LarderAppearance.dark
                      : LarderAppearance.light,
                  theme: preset.theme,
                ),
              );
              await tester.pumpAndSettle();
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile('goldens/presets/$name.png'),
              );
            },
            skip: !_recorded,
            tags: const ['goldens'],
          );
        }
      }
    }
  }
}
