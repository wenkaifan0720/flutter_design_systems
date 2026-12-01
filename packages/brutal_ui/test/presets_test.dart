// Brutal's five style presets (example/lib/presets): each builds, by day and
// by night, differs from Brutal's own, and is drawn on the same screen at a
// phone's width and a desk's (goldens/presets), the presets sheet; each style
// also takes colours not its own, and reads in Brutal's and a brand's pink.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/admit/admit.dart';
import '../example/lib/presets/brutal_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : brutalRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// The chosen row, chip, tab and segment beside their unchosen neighbours.
Widget _chosenPanel() => BrutalScreen(
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BrutalListGroup(
        children: [
          BrutalListTile(title: const Text('Doors'), onTap: () {}),
          BrutalListTile(
            title: const Text('Seats'),
            selected: true,
            onTap: () {},
          ),
          BrutalListTile(title: const Text('Bar'), onTap: () {}),
        ],
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, word) in const ['Jazz', 'Folk', 'Punk'].indexed)
            BrutalChip(label: Text(word), selected: i == 1, onSelected: (_) {}),
        ],
      ),
      const SizedBox(height: 16),
      BrutalTabBar(
        tabs: const [Text('Today'), Text('Week'), Text('Month')],
        selectedIndex: 1,
        onTap: (_) {},
      ),
      const SizedBox(height: 16),
      BrutalSegmentedButton<int>(
        segments: const [
          BrutalSegment(value: 0, label: Text('List')),
          BrutalSegment(value: 1, label: Text('Grid')),
          BrutalSegment(value: 2, label: Text('Map')),
        ],
        value: 1,
        onChanged: (_) {},
      ),
    ],
  ),
);

void main() {
  setUpAll(_loadFonts);

  // Colours not a preset's own: Brutal's, and a brand's pink and yellow (as
  // Riso's), each by day and by night.
  final others = <String, BrutalColors Function(Brightness)>{
    'brutal': brutalColors,
    'pink': (b) => BrutalThemeData.from(
      signal: const Color(0xFFFF48B0),
      lead: const Color(0xFFFFE600),
      brightness: b,
    ).colors,
  };

  test('each style takes colours not its own', () {
    for (final preset in brutalPresets) {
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

  // Each style in Brutal's colours and in a brand's pink, by day and by
  // night: the style reads, and its chosen parts read apart, in colours not
  // its own (goldens/presets/style_*).
  for (final preset in brutalPresets) {
    for (final MapEntry(key: palette, value: colorsOf) in others.entries) {
      for (final brightness in Brightness.values) {
        final name = 'style_${preset.id}_${palette}_${brightness.name}';
        testWidgets(
          '${preset.name} in $palette by ${brightness.name} matches its golden',
          (tester) async {
            tester.view.physicalSize = const Size(390, 520);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final theme = preset.style(colorsOf(brightness));
            await tester.pumpWidget(
              BrutalApp(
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

  test('every preset builds by day and by night, each its own', () {
    expect(brutalPresets, hasLength(6));
    expect(brutalPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = brutalPresets.first.theme(b);
      expect(
        own,
        b == Brightness.dark ? BrutalThemeData.dark() : BrutalThemeData.light(),
      );
      for (final preset in brutalPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(BrutalThemeData.lerp(own, theme, 1), theme, reason: preset.name);
      }
    }
  });

  // The chosen row, chip, tab and segment beside their unchosen neighbours,
  // in each preset by day and by night: each reads apart at a glance.
  for (final preset in brutalPresets) {
    for (final brightness in Brightness.values) {
      final name = 'chosen_${preset.id}_${brightness.name}';
      testWidgets(
        '${preset.name}: chosen parts by ${brightness.name} match their golden',
        (tester) async {
          tester.view.physicalSize = const Size(390, 520);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final theme = preset.theme(brightness);
          await tester.pumpWidget(
            BrutalApp(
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

  for (final preset in brutalPresets) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${preset.id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          '${preset.name} at ${width.toInt()} by ${brightness.name} matches its golden',
          (tester) async {
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              AdmitApp(
                initialPlace: AdmitPlace.events,
                initialScene: AdmitScene.event,
                initialAppearance: brightness == Brightness.dark
                    ? AdmitAppearance.dark
                    : AdmitAppearance.light,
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
