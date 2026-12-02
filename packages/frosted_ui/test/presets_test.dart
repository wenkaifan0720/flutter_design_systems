// Frosted's five presets and the look as it ships (example/lib/presets). Each
// builds by day and by night and differs from Frosted's own. Each style keeps
// its palette's colours and reads over another palette. Every option within
// the look's laws appears in some preset. Each preset is drawn on the same
// screen at a phone's width and a desk's (goldens/presets, the presets
// sheet), with its chosen row, chip, tab and segment beside their neighbours,
// and its parts (choices, a field, buttons, tabs, a tag) beside one app style
// given through the theme (app_style.dart), and the parts that draw fills
// inside a frame, as Frosted and that style draw them.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The presets are the example app's; a test reads them from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/presets/frosted_presets.dart';
import '../example/lib/presets/frosted_showcase.dart';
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

Widget _app(FrostedThemeData theme, Brightness brightness, Widget home) =>
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      brightness: brightness,
      home: home,
    );

/// A chosen row, chip, tab and segment, each between unchosen neighbours.
Widget _chosen(FrostedThemeData theme, Brightness brightness) => _app(
  theme,
  brightness,
  FrostedScaffold(
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        FrostedListSection(
          rows: [
            for (final (i, (word, icon)) in const [
              ('Doors', LucideIcons.house),
              ('Seats', LucideIcons.armchair),
              ('Bar', LucideIcons.star),
            ].indexed)
              FrostedListTile(
                leading: Icon(icon),
                title: Text(word),
                selected: i == 1,
                onPressed: () {},
              ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, word) in const ['Jazz', 'Folk', 'Punk'].indexed)
              FrostedChip(Text(word), selected: i == 1, onPressed: () {}),
          ],
        ),
        FrostedTabBar(
          tabs: const [Text('Today'), Text('Week'), Text('Month')],
          selectedIndex: 1,
          onChanged: (_) {},
        ),
        FrostedSegmentedButton<int>(
          label: 'View',
          segments: const [
            FrostedButtonSegment(0, Text('List')),
            FrostedButtonSegment(1, Text('Grid')),
            FrostedButtonSegment(2, Text('Map')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
      ],
    ),
  ),
);

/// The parts an app sizes and shapes (choices, a field, buttons, tabs and a
/// tag), as [theme] draws them: the range of the presets reads side by side.
Widget _parts(FrostedThemeData theme, Brightness brightness) => _app(
  theme,
  brightness,
  FrostedScaffold(
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 12,
          children: [
            FrostedCheckbox(
              value: true,
              semanticLabel: 'Doors',
              onChanged: (_) {},
            ),
            FrostedCheckbox(
              value: false,
              semanticLabel: 'Seats',
              onChanged: (_) {},
            ),
            FrostedSwitch(value: true, semanticLabel: 'Bar', onChanged: (_) {}),
            FrostedSwitch(
              value: false,
              semanticLabel: 'Late',
              onChanged: (_) {},
            ),
          ],
        ),
        FrostedRadioGroup<int>(
          labelText: 'Seats',
          value: 0,
          onChanged: (_) {},
          options: const [
            FrostedRadio(0, Text('Stalls')),
            FrostedRadio(1, Text('Circle')),
          ],
        ),
        FrostedTextField(
          labelText: 'Name',
          value: 'Mara Holt',
          onChanged: (_) {},
        ),
        Row(
          spacing: 8,
          children: [
            FrostedButton(onPressed: () {}, child: const Text('Book')),
            FrostedButton.glass(onPressed: () {}, child: const Text('Later')),
          ],
        ),
        FrostedTabBar(
          tabs: const [Text('Today'), Text('Week'), Text('Month')],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        const Row(
          children: [FrostedTag(Text('On sale'), tone: FrostedTone.success)],
        ),
      ],
    ),
  ),
);

void main() {
  test('the README shows each preset as the example writes it', () {
    final readme = File('README.md').readAsStringSync();
    final source = File('example/lib/presets/frosted_presets.dart')
        .readAsStringSync();
    final at = readme.indexOf('### Five presets');
    final section = readme.substring(at, readme.indexOf('\n## ', at));
    final blocks = [
      for (final m in RegExp(r'```dart\n([\s\S]*?)```').allMatches(section))
        m.group(1)!,
    ];
    // One block for each preset past Frosted's own, each with the helpers it
    // uses, so each compiles alone.
    expect(blocks, hasLength(frostedPresets.length - 1));
    for (final block in blocks) {
      for (final declaration in block.trim().split('\n\n')) {
        expect(
          source,
          contains(declaration),
          reason: declaration.split('\n').first,
        );
      }
    }
    for (final preset in frostedPresets.skip(1)) {
      expect(section, contains('**${preset.name}.**'));
    }
  });

  setUpAll(() async {
    await frostedLoadFonts();
    await loadBundledFonts();
  });

  test('every preset builds by day and by night, each its own', () {
    expect(frostedPresets, hasLength(6));
    expect(frostedPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = frostedPresets.first.theme(b);
      expect(own, FrostedThemeData.opal(b));
      for (final preset in frostedPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(own.lerp(theme, 1), theme, reason: preset.name);
      }
    }
  });

  test("each style keeps the palette's colours, over Opal and Quartz", () {
    for (final b in Brightness.values) {
      for (final palette in <FrostedPalette>[
        FrostedThemeData.opal,
        quartzPalette,
      ]) {
        final colours = palette(b);
        for (final preset in frostedPresets) {
          final theme = preset.over(palette, b);
          expect(theme.brightness, b, reason: preset.name);
          expect(theme.colorScheme, colours.colorScheme, reason: preset.name);
          expect(theme.hues, colours.hues, reason: preset.name);
          if (preset != frostedPresets.first) {
            expect(theme, isNot(colours), reason: preset.name);
          }
        }
      }
    }
  });

  test("every option within Frosted's laws is in some preset", () {
    final themes = [
      for (final p in frostedPresets)
        for (final b in Brightness.values) p.theme(b),
    ];
    final own = FrostedThemeData.opal();
    expect(
      themes.map((t) => t.thickness).toSet(),
      FrostedGlassThickness.values.toSet(),
    );
    // An image backdrop needs an app's picture, and the night sky's points
    // show through clear glass and a painted chosen plate under words: the
    // options sheet shows both.
    expect(themes.map((t) => t.backdrop.kind).toSet(), {
      FrostedBackdropKind.dawn,
      FrostedBackdropKind.plain,
      FrostedBackdropKind.decoration,
    });
    expect(themes.map((t) => t.grain).toSet(), {
      FrostedGrain.none,
      FrostedGrain.fine,
      FrostedGrain.coarse,
    });
    expect(themes.any((t) => t.rim.width != 1), isTrue, reason: 'rim width');
    expect(themes.any((t) => t.rim.strength < 1), isTrue, reason: 'soft rim');
    expect(themes.any((t) => t.rim.strength > 1), isTrue, reason: 'bright rim');
    expect(themes.any((t) => t.rim.angle != 0), isTrue, reason: 'rim angle');
    expect(themes.any((t) => t.lights.strength < own.lights.strength), isTrue);
    expect(themes.any((t) => t.opaqueMaterials), isTrue);
    expect(themes.any((t) => t.density.vertical < 0), isTrue);
    expect(themes.any((t) => t.density.vertical > 0), isTrue);
    final medium = own.shapeScheme.corners.medium;
    expect(themes.any((t) => t.shapeScheme.corners.medium < medium), isTrue);
    expect(themes.any((t) => t.shapeScheme.corners.medium > medium), isTrue);
    expect(themes.map((t) => t.shapeScheme.corners.style).toSet(), {
      RawCornerStyle.round,
      RawCornerStyle.continuous,
    });
    expect(themes.any((t) => t.displayTypeface != own.displayTypeface), isTrue);
    expect(themes.any((t) => t.motion != own.motion), isTrue);
    expect(themes.any((t) => t.components != own.components), isTrue);
  });

  final untracked = LeakTesting.settings.withIgnoredAll();

  // The chosen row, chip, tab and segment beside their unchosen neighbours,
  // in each preset by day and by night: each reads apart at a glance.
  for (final preset in frostedPresets) {
    for (final brightness in Brightness.values) {
      final name = 'chosen_${preset.id}_${brightness.name}';
      testWidgets(
        '${preset.name}: chosen parts by ${brightness.name} match their golden',
        skip: !_recorded,
        tags: const ['goldens'],
        experimentalLeakTesting: untracked,
        (tester) => _drawn(TargetPlatform.iOS, () async {
          tester.view.physicalSize = const Size(390, 420);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _chosen(preset.theme(brightness), brightness),
          );
          await settle(tester);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }),
      );
    }
  }

  // The parts an app sizes and shapes in each preset, then one app style
  // through the theme over Opal, by day and by night.
  final partThemes = <String, FrostedPalette>{
    for (final preset in frostedPresets) preset.id: preset.theme,
    'app_style': (b) => appStyle(FrostedThemeData.opal(b)),
  };
  for (final MapEntry(key: id, value: theme) in partThemes.entries) {
    for (final brightness in Brightness.values) {
      final name = 'parts_${id}_${brightness.name}';
      testWidgets(
        '$id: parts by ${brightness.name} match their golden',
        skip: !_recorded,
        tags: const ['goldens'],
        experimentalLeakTesting: untracked,
        (tester) => _drawn(TargetPlatform.iOS, () async {
          tester.view.physicalSize = const Size(390, 520);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_parts(theme(brightness), brightness));
          await settle(tester);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }),
      );
    }
  }

  // The parts that draw fills inside a frame, as Frosted draws them and
  // under the app style: each fill runs concentric with its frame.
  final framedThemes = <String, FrostedPalette>{
    frostedPresets.first.id: frostedPresets.first.theme,
    'app_style': (b) => appStyle(FrostedThemeData.opal(b)),
  };
  for (final MapEntry(key: id, value: theme) in framedThemes.entries) {
    for (final brightness in Brightness.values) {
      final name = 'framed_${id}_${brightness.name}';
      testWidgets(
        '$id: framed parts by ${brightness.name} match their golden',
        skip: !_recorded,
        tags: const ['goldens'],
        experimentalLeakTesting: untracked,
        (tester) => _drawn(TargetPlatform.iOS, () async {
          tester.view.physicalSize = const Size(390, 760);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            _app(
              theme(brightness),
              brightness,
              FrostedScaffold(body: framedParts()),
            ),
          );
          await settle(tester);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }),
      );
    }
  }

  // Each preset on the same home screen, as a phone and as a desk shows it.
  for (final preset in frostedPresets) {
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
              tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              await tester.pumpWidget(
                _app(
                  preset.theme(brightness),
                  brightness,
                  const FrostedShowcase(),
                ),
              );
              await settle(tester);
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile('goldens/presets/$name.png'),
              );
            },
          ),
        );
      }
    }
  }
}
