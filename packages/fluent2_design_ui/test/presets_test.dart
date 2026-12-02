// Fluent 2's five style presets (example/lib/presets): each builds, by day
// and by night, differs from Fluent 2's own, and is drawn on the same screen
// at a phone's width and a desk's (goldens/presets), the presets sheet; its
// chosen row, chip, tab and segment beside their neighbours; and its parts
// (choices, fields, buttons, tabs, tags, a slider, avatars) beside one app
// style given through the theme (app_style.dart).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

// The presets are the example app's; a test reads them from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/presets/fluent2_presets.dart';
import 'app_style.dart';
import 'gallery_support.dart';

/// The goldens are kept with the source and laid here by its build; a
/// published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Pixels as a browser draws them: shadows blurred (flutter_test draws them
/// unblurred) on [platform].
Future<void> _drawn(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
  }
}

Widget _chosen(Fluent2ThemeData theme, Brightness brightness) => Fluent2App(
  debugShowCheckedModeBanner: false,
  light: theme,
  dark: theme,
  brightness: brightness,
  home: Builder(
    builder: (context) => ColoredBox(
      color: Fluent2Theme.of(context).background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Fluent2Card(
              children: [
                Fluent2ListItem(
                  title: const Text('Doors'),
                  icon: const Fluent2Icon(Fluent2Icons.home),
                  onTap: () {},
                ),
                Fluent2ListItem(
                  title: const Text('Seats'),
                  icon: const Fluent2Icon(Fluent2Icons.people),
                  selected: true,
                  onTap: () {},
                ),
                Fluent2ListItem(
                  title: const Text('Bar'),
                  icon: const Fluent2Icon(Fluent2Icons.star),
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const ['Jazz', 'Folk', 'Punk'].indexed)
                  Fluent2InteractionTag(
                    Text(word),
                    selected: i == 1,
                    onPressed: () {},
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Fluent2TabList.items(
              items: const [
                Fluent2Tab('Today', icon: Fluent2Icon(Fluent2Icons.home)),
                Fluent2Tab('Week', icon: Fluent2Icon(Fluent2Icons.grid)),
                Fluent2Tab('Month', icon: Fluent2Icon(Fluent2Icons.folder)),
              ],
              selectedIndex: 1,
              onChanged: (_) {},
            ),
            const SizedBox(height: 16),
            Fluent2SegmentedButton<int>(
              semanticLabel: 'View',
              segments: const [
                Fluent2ButtonSegment(0, 'List'),
                Fluent2ButtonSegment(1, 'Grid'),
                Fluent2ButtonSegment(2, 'Map'),
              ],
              value: 1,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    ),
  ),
);

Widget _parts(Fluent2ThemeData theme, Brightness brightness) => Fluent2App(
  debugShowCheckedModeBanner: false,
  light: theme,
  dark: theme,
  brightness: brightness,
  home: Builder(
    builder: (context) => ColoredBox(
      color: Fluent2Theme.of(context).background,
      child: Padding(padding: const EdgeInsets.all(16), child: appParts()),
    ),
  ),
);

void main() {
  setUpAll(() async {
    await loadFluent2TestFonts();
    await loadDesktopStandInFonts();
  });

  test('every preset builds by day and by night, each its own', () {
    expect(fluent2Presets, hasLength(6));
    expect(fluent2Presets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = fluent2Presets.first.theme(b);
      expect(own, Fluent2ThemeData.lapis(b));
      for (final preset in fluent2Presets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(own.lerp(theme, 1), theme, reason: preset.name);
      }
    }
  });

  final untracked = LeakTesting.settings.withIgnoredAll();

  // The chosen row, chip, tab and segment beside their unchosen neighbours,
  // in each preset by day and by night: each reads apart at a glance.
  for (final preset in fluent2Presets) {
    for (final brightness in Brightness.values) {
      final name = 'chosen_${preset.id}_${brightness.name}';
      testWidgets(
        '${preset.name}: chosen parts by ${brightness.name} match their golden',
        skip: !_recorded,
        tags: const ['goldens'],
        (tester) => _drawn(TargetPlatform.macOS, () async {
          tester.view.physicalSize = const Size(390, 420);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _chosen(preset.theme(brightness), brightness),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }),
      );
    }
  }

  // The parts an app sizes and shapes in each preset and in one app style
  // given through the theme, by day and by night: the presets differ beyond
  // colour, and an app's sizes, radius and side reach every part.
  final styles = <(String, String, Fluent2ThemeData Function(Brightness))>[
    for (final preset in fluent2Presets) (preset.id, preset.name, preset.theme),
    ('app', 'One app style', (b) => appStyle(Fluent2ThemeData.lapis(b))),
  ];
  for (final (id, label, theme) in styles) {
    for (final brightness in Brightness.values) {
      final name = 'parts_${id}_${brightness.name}';
      testWidgets(
        '$label: its parts by ${brightness.name} match their golden',
        skip: !_recorded,
        tags: const ['goldens'],
        (tester) => _drawn(TargetPlatform.macOS, () async {
          tester.view.physicalSize = const Size(390, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_parts(theme(brightness), brightness));
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }),
      );
    }
  }

  // Each preset on Northwind's home, as a phone and as a desk shows it.
  for (final preset in fluent2Presets) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${preset.id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          '${preset.name} at ${width.toInt()} by ${brightness.name} matches its golden',
          skip: !_recorded,
          tags: const ['goldens'],
          experimentalLeakTesting: untracked,
          (tester) => _drawn(
            width < 600 ? TargetPlatform.iOS : TargetPlatform.macOS,
            () async {
              kitShownTheme = preset.theme;
              addTearDown(() => kitShownTheme = null);
              tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              final page = galleryPages.firstWhere(
                (p) => p.id == 'app-overview',
              );
              await tester.pumpWidget(page.build(brightness));
              await settle(tester);
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile('goldens/presets/$name.png'),
              );
              await tester.pumpWidget(const SizedBox());
              await tester.pump(const Duration(seconds: 1));
              releaseImages();
            },
          ),
        );
      }
    }
  }
}
