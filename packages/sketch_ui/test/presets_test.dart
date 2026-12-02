// Sketch's five style presets (example/lib/presets): each builds, by night
// and by day, differs from Sketch's own past its colours (paper, pen, hatch,
// the hand, sizes), keeps the look's laws, and is drawn on a strip of parts
// by day and by night (goldens/presets), the presets sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart' show sketchRegisteredFamily;
import 'package:sketch_ui/sketch_ui.dart';

import '../example/lib/presets/sketch_presets.dart';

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
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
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
  Widget build(BuildContext context) => SketchScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SketchCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            SketchCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            SketchSwitch(value: true, onChanged: (_) {}, semanticLabel: 'On'),
            const SizedBox(width: 8),
            SketchSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Off'),
            const SizedBox(width: 16),
            const SketchTag(label: Text('Reading')),
            const SizedBox(width: 8),
            const SketchTag(label: Text('Overdue'), tone: SketchTone.danger),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SketchTextField(
                labelText: 'Title',
                errorText: 'A title is needed',
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: SketchTextField(
                labelText: 'Author',
                hintText: 'Who wrote it',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            SketchButton.primary(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            SketchButton(onPressed: () {}, child: const Text('Cancel')),
            const SizedBox(width: 12),
            SketchChip(
              label: const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        SketchTabBar<String>(
          tabs: const [
            SketchSegment(value: 'shelves', label: 'Shelves'),
            SketchSegment(value: 'notes', label: 'Notes'),
            SketchSegment(value: 'lent', label: 'Lent'),
          ],
          value: 'shelves',
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        SketchSegmentedButton<int>(
          segments: const [
            SketchSegment(value: 0, label: 'Day'),
            SketchSegment(value: 1, label: 'Week'),
            SketchSegment(value: 2, label: 'Year'),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const SketchProgressBar(value: 0.6, semanticLabel: 'Read'),
        const SizedBox(height: 16),
        const SketchCard(
          child: Text('Middlemarch, back on the shelf on time.'),
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  // The README's presets are the example's, word for word, one block each.
  test("the README's presets are the example's", () {
    final readme = File('README.md').readAsStringSync();
    final example = File('example/lib/presets/sketch_presets.dart')
        .readAsStringSync();
    final names = [for (final p in sketchPresets.skip(1)) p.name];
    for (final (i, name) in names.indexed) {
      final start = example.indexOf('/// $name:');
      final end = i + 1 < names.length
          ? example.indexOf('/// ${names[i + 1]}:')
          : example.length;
      expect(start, isNonNegative, reason: name);
      final block = example.substring(start, end).trim();
      expect(readme, contains('```dart\n$block\n```'), reason: name);
    }
  });

  // A palette a style may be worn in besides its own: the look's own inks,
  // and a brand's.
  SketchColors brand(Brightness b) => SketchColors.from(
    brightness: b,
    accent: b == Brightness.dark
        ? const Color(0xFF5EEAD4)
        : const Color(0xFF0F766E),
  );

  test(
    'a style carries no colours: worn in any palette, it keeps the rest',
    () {
      for (final preset in sketchPresets) {
        for (final b in Brightness.values) {
          final own = preset.theme(b);
          for (final palette in [sketchPalette, brand]) {
            final worn = preset.style(palette(b));
            expect(worn.colors, palette(b), reason: preset.name);
            expect(worn.pen, own.pen, reason: preset.name);
            expect(worn.paper.kind, own.paper.kind, reason: preset.name);
            expect(worn.paper.gap, own.paper.gap, reason: preset.name);
            expect(worn.effects, own.effects, reason: preset.name);
            expect(worn.shadow, own.shadow, reason: preset.name);
            expect(worn.shapes, own.shapes, reason: preset.name);
            expect(worn.metrics, own.metrics, reason: preset.name);
            expect(worn.density, own.density, reason: preset.name);
            expect(
              worn.textTheme.handTypeface,
              own.textTheme.handTypeface,
              reason: preset.name,
            );
          }
        }
      }
    },
  );

  test('every preset builds by night and by day, each its own', () {
    expect(sketchPresets, hasLength(6));
    expect(sketchPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = sketchPresets.first.theme(b);
      expect(own, SketchThemeData.of(b));
      final seen = <SketchThemeData>{own};
      for (final preset in sketchPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(seen.add(theme), isTrue, reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(SketchThemeData.lerp(own, theme, 1), theme, reason: preset.name);
      }
    }
  });

  // Each preset reads as its own style at a glance, not as a recolour: its
  // paper, its pen, its hatching, its hand and its parts' sizes move.
  test('the presets reach past colour: paper, pen, hatch, hand, sizes', () {
    final themes = [
      for (final preset in sketchPresets) preset.theme(Brightness.light),
    ];
    Set<T> all<T>(T Function(SketchThemeData t) of) => themes.map(of).toSet();
    expect(all((t) => t.paper.kind), {
      SketchPaperKind.plain,
      SketchPaperKind.ruled,
      SketchPaperKind.grid,
      SketchPaperKind.dots,
    });
    expect(all((t) => t.pen), hasLength(5));
    expect(
      all((t) => t.effects.hatch.pattern),
      containsAll([
        SketchHatchPattern.hachure,
        SketchHatchPattern.crossHatch,
        SketchHatchPattern.dots,
        SketchHatchPattern.dashed,
        SketchHatchPattern.solid,
      ]),
    );
    expect(all((t) => t.effects.bowing), hasLength(greaterThanOrEqualTo(3)));
    expect(all((t) => t.effects.overshoot), hasLength(greaterThanOrEqualTo(3)));
    expect(all((t) => t.controlHeight), containsAll(<double>[36, 40, 44, 48]));
    expect(all((t) => t.metrics.checkSide), hasLength(greaterThanOrEqualTo(5)));
    expect(all((t) => t.metrics.switchSize), hasLength(6));
    expect(themes.where((t) => t.shadow != null), hasLength(1));
    expect(themes.where((t) => t.shapes.corners.medium > 0), hasLength(2));
    expect(
      all((t) => t.textTheme.handTypeface),
      containsAll([SketchTextTheme.caveat, SketchTextTheme.shantellSans]),
    );
  });

  // Sketch's laws hold in every preset: the hand no rougher than the look's
  // (so a part keeps its shape), keys no lower than a small key, and the
  // labels apart from the words to read (Print hand sets both in Shantell
  // Sans: the labels stand apart in its bold).
  test('every preset keeps the laws', () {
    for (final preset in sketchPresets) {
      for (final b in Brightness.values) {
        final t = preset.theme(b);
        expect(t.effects.wobble, lessThanOrEqualTo(1), reason: preset.name);
        expect(t.controlHeight, greaterThanOrEqualTo(36), reason: preset.name);
        final label = t.textTheme.label;
        final body = t.textTheme.body;
        expect(
          label.fontFamily != body.fontFamily ||
              label.fontWeight != body.fontWeight,
          isTrue,
          reason: preset.name,
        );
      }
    }
  });

  // The parts strip per preset, by day and by night, at twice the pixels.
  for (final preset in sketchPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_parts_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        tester.view.physicalSize = const Size(720, 620) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          SketchApp(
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
