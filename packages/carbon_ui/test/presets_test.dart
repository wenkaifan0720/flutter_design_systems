// Carbon's presets (example/lib/presets): each is a pair of Carbon's
// themes, builds by night and by day, keeps the look's laws, and is drawn
// on a strip of parts by day and by night (goldens/presets), the presets
// sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart'
    show RawNamedPalette, RawPalette, carbonRegisteredFamily;
import 'package:carbon_ui/carbon_ui.dart';

import '../example/lib/presets/carbon_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

// The bundled faces, so a preset's hands show as they are.
Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// A preset's parts side by side: choices ticked and not, switches, tags, a
// field with its label and an error, the keys and a chip, tabs, a segmented
// row, a progress bar and a card.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => CarbonScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CarbonCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            CarbonCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            CarbonSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
            const SizedBox(width: 8),
            CarbonSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
            const SizedBox(width: 16),
            const CarbonTag(label: Text('Reading')),
            const SizedBox(width: 8),
            const CarbonTag(label: Text('Overdue'), tone: CarbonTone.danger),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CarbonTextField(
                labelText: 'Title',
                errorText: 'A title is needed',
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: CarbonTextField(
                labelText: 'Author',
                hintText: 'Who wrote it',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CarbonButton.primary(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            CarbonButton(onPressed: () {}, child: const Text('Cancel')),
            const SizedBox(width: 12),
            CarbonChip(
              label: const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        CarbonTabBar<String>(
          tabs: const [
            CarbonSegment(value: 'shelves', label: 'Shelves'),
            CarbonSegment(value: 'notes', label: 'Notes'),
            CarbonSegment(value: 'lent', label: 'Lent'),
          ],
          value: 'shelves',
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        CarbonSegmentedButton<int>(
          segments: const [
            CarbonSegment(value: 0, label: 'Day'),
            CarbonSegment(value: 1, label: 'Week'),
            CarbonSegment(value: 2, label: 'Year'),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const CarbonProgressBar(value: 0.6, semanticLabel: 'Read'),
        const SizedBox(height: 16),
        const CarbonCard(
          child: Text('Middlemarch, back on the shelf on time.'),
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  // Carbon's four themes, the default first: each preset shows its theme in
  // its own brightness and its Carbon pair in the other.
  test("the presets are Carbon's four themes, White first", () {
    expect(carbonPresets.map((p) => p.id), ['white', 'g10', 'g90', 'g100']);
    final own = {
      'white': (Brightness.light, CarbonColors.white, CarbonColors.g100),
      'g10': (Brightness.light, CarbonColors.g10, CarbonColors.g90),
      'g90': (Brightness.dark, CarbonColors.g90, CarbonColors.g10),
      'g100': (Brightness.dark, CarbonColors.g100, CarbonColors.white),
    };
    for (final preset in carbonPresets) {
      final (b, theme, pair) = own[preset.id]!;
      final other = b == Brightness.light ? Brightness.dark : Brightness.light;
      expect(preset.brightness, b, reason: preset.name);
      expect(preset.theme(b).colors, theme, reason: preset.name);
      expect(preset.theme(other).colors, pair, reason: preset.name);
    }
    for (final b in Brightness.values) {
      expect(carbonPresets.first.theme(b), CarbonThemeData.of(b));
      for (final preset in carbonPresets) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
      }
    }
  });

  test("defaultPalette is Carbon's White and Gray 100; an app's own palette "
      "keeps Carbon's layers under the theme its ground names", () {
    for (final b in Brightness.values) {
      expect(
        CarbonThemeData.fromPalette(CarbonThemeData.defaultPalette, b),
        CarbonThemeData.of(b),
      );
    }
    const purple = RawNamedPalette(
      id: 'purple',
      label: 'Purple',
      swatches: [Color(0xFF8A3FFC), Color(0xFFFFFFFF), Color(0xFFF4F4F4)],
      darkSwatches: [Color(0xFFA56EFF), Color(0xFF393939), Color(0xFF262626)],
    );
    final day = CarbonThemeData.fromPalette(purple, Brightness.light).colors;
    expect(day.buttonPrimary, const Color(0xFF8A3FFC));
    expect(day.background, CarbonColors.g10.background);
    expect(day.layer01, CarbonColors.g10.layer01);
    final night = CarbonThemeData.fromPalette(purple, Brightness.dark).colors;
    expect(night.buttonPrimary, const Color(0xFFA56EFF));
    expect(night.background, CarbonColors.g90.background);
    expect(night.layer01, CarbonColors.g90.layer01);
  });

  // Carbon's laws hold in every preset: no depth under a part, the corners
  // inside the look's ranges, words apart from the background.
  test('every preset keeps the laws', () {
    for (final preset in carbonPresets) {
      for (final b in Brightness.values) {
        final t = preset.theme(b);
        expect(t.shapes.depth, 0, reason: preset.name);
        expect(
          CarbonShapes.shapeRanges.describe(t.shapes),
          isEmpty,
          reason: preset.name,
        );
        expect(
          RawPalette.contrastRatio(t.colors.textPrimary, t.colors.background),
          greaterThanOrEqualTo(4.5),
          reason: preset.name,
        );
        expect(
          RawPalette.contrastRatio(
            t.colors.textOnColor,
            t.colors.buttonPrimary,
          ),
          greaterThanOrEqualTo(4.5),
          reason: preset.name,
        );
      }
    }
  });

  // The parts strip per preset, by day and by night, at twice the pixels.
  for (final preset in carbonPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_parts_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        tester.view.physicalSize = const Size(720, 620) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          CarbonApp(
            debugShowCheckedModeBanner: false,
            theme: preset.theme(Brightness.light),
            darkTheme: preset.theme(Brightness.dark),
            brightness: brightness,
            home: const _Parts(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        if (_recorded) {
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        }
      });
    }
  }
}
