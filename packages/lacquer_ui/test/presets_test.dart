// Lacquer's five presets (example/lib/presets): each builds by night and by
// day, apart from Lacquer's own and from each other in more than colour
// (sizes and shapes too), keeps the look's laws, and is drawn on Folio's
// overview and library at a phone's width and a desk's and on a strip of
// its parts (goldens/presets), the presets sheet. Brand house's faces (Inter
// and Playfair Display, OFL) are an app's to bundle: they are laid with the
// goldens, in test/goldens/fonts/brand, and loaded for the sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import '../example/lib/presets/lacquer_presets.dart';
import 'law_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Brand house's faces, when test/goldens/fonts/brand holds them.
Future<void> loadBrandFaces() async {
  final dir = Directory('test/goldens/fonts/brand');
  if (!dir.existsSync()) return;
  final files = dir.listSync().whereType<File>().toList();
  for (final (family, prefix) in const [
    ('Inter', 'Inter-'),
    ('Playfair Display', 'PlayfairDisplay-'),
  ]) {
    final loader = FontLoader(family);
    for (final f in files.where(
      (f) => f.uri.pathSegments.last.startsWith(prefix),
    )) {
      loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await loader.load();
  }
}

// The elements two themes differ in.
List<String> _apart(LacquerThemeData a, LacquerThemeData b) => [
  if (a.colors != b.colors) 'colours',
  if (a.ornament.frame != b.ornament.frame) 'frame',
  if (a.ornament.trim != b.ornament.trim) 'trim',
  if (a.ornament.rule != b.ornament.rule) 'rule',
  if (a.ornament.grain != b.ornament.grain) 'grain',
  if (a.ornament.inlay != b.ornament.inlay) 'inlay',
  if (a.ornament.step != b.ornament.step) 'corners',
  if (a.ornament.polish != b.ornament.polish) 'polish',
  if (a.textTheme.typeface != b.textTheme.typeface) 'faces',
  if (a.density != b.density) 'density',
  if (a.motion != b.motion) 'motion',
  if (a.primaryButtonStyle != b.primaryButtonStyle) 'main button',
  if (a.metrics != b.metrics) 'sizes',
  if (a.shapeScheme != b.shapeScheme) 'corner scale',
  if (a.checkboxStyle != b.checkboxStyle ||
      a.radioStyle != b.radioStyle ||
      a.switchStyle != b.switchStyle)
    'choices',
];

// A strip of the parts a preset changes most, side by side: the choices on
// and off, two tags, a field with its label and an error beside a plain
// one, the main and the plain button, tabs and a notice.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => LacquerScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            LacquerCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            LacquerCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            LacquerRadio<int>(
              value: 0,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Shelf',
            ),
            const SizedBox(width: 8),
            LacquerRadio<int>(
              value: 1,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Box',
            ),
            const SizedBox(width: 16),
            LacquerSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Lit'),
            const SizedBox(width: 8),
            LacquerSwitch(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Dim',
            ),
            const SizedBox(width: 16),
            const LacquerTag(Text('Lent')),
            const SizedBox(width: 8),
            const LacquerTag(Text('Overdue'), tone: LacquerTone.danger),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LacquerTextField(
                labelText: 'Title',
                errorText: 'A title is needed',
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: LacquerTextField(
                labelText: 'Author',
                hintText: 'Who wrote it',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            LacquerButton.primary(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            LacquerButton(onPressed: () {}, child: const Text('Cancel')),
          ],
        ),
        const SizedBox(height: 16),
        LacquerTabBar<int>(
          tabs: const [
            LacquerSegment(value: 0, label: Text('Shelves')),
            LacquerSegment(value: 1, label: Text('Notes')),
            LacquerSegment(value: 2, label: Text('Lent')),
          ],
          value: 0,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const LacquerBanner(
          title: Text('Returned on time'),
          tone: LacquerTone.success,
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadLacquerFonts();
    await loadBrandFaces();
  });

  // The README's presets are the example's, word for word.
  test(
    "the README names the example's presets and the file that builds them",
    () {
      const path = 'example/lib/presets/lacquer_presets.dart';
      final readme = File('README.md')
          .readAsStringSync()
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(readme, contains('`$path`'));
      final names = [
        for (final m in RegExp(
          r"name: '([^']+)'",
        ).allMatches(File(path).readAsStringSync()))
          m.group(1)!,
      ].skip(1);
      expect(names, isNotEmpty);
      for (final name in names) {
        expect(readme, contains(name), reason: name);
      }
    },
  );

  test('every preset builds by night and by day, each its own', () {
    expect(lacquerPresets, hasLength(6));
    expect(lacquerPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = lacquerPresets.first.theme(b);
      expect(own.colors, LacquerThemeData.of(b).colors);
      for (final preset in lacquerPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(theme.colors, isNot(own.colors), reason: preset.name);
        expect(
          _apart(own, theme).length,
          greaterThanOrEqualTo(3),
          reason: preset.name,
        );
        expect(LacquerThemeData.lerp(own, theme, 1).ornament, theme.ornament);
      }
      final presets = lacquerPresets.skip(1).toList();
      for (final (i, p) in presets.indexed) {
        for (final q in presets.skip(i + 1)) {
          expect(
            _apart(p.theme(b), q.theme(b)).length,
            greaterThanOrEqualTo(3),
            reason: '${p.name} and ${q.name}',
          );
        }
      }
    }
  });

  // Every preset keeps Lacquer's laws: its corners step or cut alike on all
  // four inside the look's own ranges, its relief a sheen and never a
  // raised shadow.
  test("every preset keeps the look's laws", () {
    for (final preset in lacquerPresets) {
      for (final b in Brightness.values) {
        final theme = preset.theme(b);
        expect(
          LacquerThemeData.shapeRanges.describe(theme.shapeScheme),
          isEmpty,
          reason: preset.name,
        );
        expect(theme.ornament.polish, greaterThanOrEqualTo(0));
        expect(theme.primaryButtonStyle?.shadows, isNull);
        expect(theme.primaryButtonStyle?.shape, isNull);
      }
    }
  });

  // Each preset reads as its own style at a glance, not as a recolour: its
  // control height, its choices' sizes and the switch's track move, and four
  // of them give the choices a shape of their own.
  test('the presets reach past colour into sizes and shapes', () {
    final own = lacquerPresets.first.theme(Brightness.dark);
    for (final preset in lacquerPresets.skip(1)) {
      expect(
        _apart(own, preset.theme(Brightness.dark)),
        contains('sizes'),
        reason: preset.name,
      );
    }
    final themes = [
      for (final preset in lacquerPresets) preset.theme(Brightness.dark),
    ];
    expect(
      themes.map((t) => t.metrics.controlHeight).toSet(),
      containsAll(<double>[40, 44, 48, 52]),
    );
    expect(
      themes.map((t) => t.metrics.checkbox).toSet(),
      containsAll(<double>[18, 22, 24, 26]),
    );
    expect(
      themes.map((t) => t.metrics.switchTrack).toSet(),
      hasLength(greaterThanOrEqualTo(5)),
    );
    expect(
      themes.where(
        (t) => [
          t.checkboxStyle,
          t.radioStyle,
          t.switchStyle,
        ].any((s) => s?.shape != null),
      ),
      hasLength(4),
    );
  });

  test('the presets reach past the look in each layer', () {
    final themes = [
      for (final preset in lacquerPresets.skip(1))
        for (final b in Brightness.values) preset.theme(b),
    ];
    Set<T> all<T>(T Function(LacquerThemeData t) of) => themes.map(of).toSet();
    expect(
      all((t) => t.ornament.frame),
      containsAll([
        LacquerFrame.meander,
        LacquerFrame.rope,
        LacquerFrame.stepped,
        LacquerFrame.beading,
        LacquerFrame.plain,
      ]),
    );
    expect(
      all((t) => t.ornament.trim),
      containsAll([LacquerTrim.restrained, LacquerTrim.rich, LacquerTrim.none]),
    );
    expect(all((t) => t.ornament.rule), contains(LacquerRule.none));
    expect(
      all((t) => t.ornament.grain),
      containsAll([LacquerGrain.coquilleDOeuf, LacquerGrain.none]),
    );
    expect(all((t) => t.ornament.inlay), contains(LacquerInlay.nacre));
    expect(all((t) => t.ornament.step), contains(LacquerStep.notch));
    expect(all((t) => t.ornament.polish), containsAll([0.0, 0.5, 1.0]));
    expect(all((t) => t.density), contains(RawDensity.compact));
    expect(all((t) => t.motion), contains(LacquerMotion.off));
    expect(all((t) => t.textTheme.typeface.family), containsAll(['Inter']));
  });

  // The parts strip per preset, by day and by night, at twice the pixels.
  for (final preset in lacquerPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_parts_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        tester.view.physicalSize = const Size(720, 410) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          LacquerApp(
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

  for (final preset in lacquerPresets) {
    for (final place in const [FolioPlace.overview, FolioPlace.library]) {
      for (final width in const [390.0, 1440.0]) {
        for (final brightness in Brightness.values) {
          final name =
              '${preset.id}_${place.name}_${width.toInt()}_${brightness.name}';
          testWidgets('$name draws', (tester) async {
            // Shot at twice the pixels, for a sharp sheet on a Retina screen.
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              FolioApp(
                initialPlace: place,
                initialAppearance: brightness == Brightness.dark
                    ? FolioAppearance.dark
                    : FolioAppearance.light,
                theme: preset.theme,
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(seconds: 2));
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
  }
}
