// Cyberdeck's five style presets (example/lib/presets): each builds, by
// night and by day, differs from Cyberdeck's own, and is drawn on Shelf's
// overview and books at a phone's width and a desk's (goldens/presets), the
// presets sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';
import '../example/lib/presets/cyberdeck_presets.dart';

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
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

// A preset's parts side by side: choices checked and not, switches, tags, a
// field with its label and an error, the buttons and a chip, tabs, a
// segmented button and a notice.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => CyberdeckScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CyberdeckCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            CyberdeckCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            CyberdeckRadio<int>(
              value: 0,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Shelf',
            ),
            const SizedBox(width: 8),
            CyberdeckRadio<int>(
              value: 1,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Box',
            ),
            const SizedBox(width: 16),
            CyberdeckSwitch(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Lit',
            ),
            const SizedBox(width: 8),
            CyberdeckSwitch(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Dim',
            ),
            const SizedBox(width: 16),
            const CyberdeckTag(label: Text('Lent')),
            const SizedBox(width: 8),
            const CyberdeckTag(
              label: Text('Overdue'),
              tone: CyberdeckTagTone.danger,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CyberdeckTextField(
                labelText: 'Title',
                errorText: 'A title is needed',
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: CyberdeckTextField(
                labelText: 'Author',
                hintText: 'Who wrote it',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CyberdeckButton.primary(
              onPressed: () {},
              child: const Text('Save'),
            ),
            const SizedBox(width: 12),
            CyberdeckButton(onPressed: () {}, child: const Text('Cancel')),
            const SizedBox(width: 12),
            CyberdeckChip(
              label: const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        CyberdeckTabBar(
          tabs: const [Text('Shelves'), Text('Notes'), Text('Lent')],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        CyberdeckSegmentedButton<int>(
          segments: const [
            CyberdeckSegment(value: 0, label: Text('Day')),
            CyberdeckSegment(value: 1, label: Text('Week')),
            CyberdeckSegment(value: 2, label: Text('Year')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const CyberdeckBanner(
          title: Text('Returned'),
          message: Text('Back on the shelf on time'),
          tone: CyberdeckTagTone.success,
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
    final example = File('example/lib/presets/cyberdeck_presets.dart')
        .readAsStringSync();
    final names = [for (final p in cyberdeckPresets.skip(1)) p.name];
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
  CyberdeckColors brand(Brightness b) => CyberdeckColors.from(
    brightness: b,
    fill: b == Brightness.dark
        ? const Color(0xFFFF8A3D)
        : const Color(0xFFB34700),
    line: b == Brightness.dark
        ? const Color(0xFF6FC3FF)
        : const Color(0xFF0A5C99),
  );
  final palettes = <String, CyberdeckColors Function(Brightness)?>{
    'own': null,
    'cyberdeck': cyberdeckPalette,
    'brand': brand,
  };

  test(
    'a style carries no colours: worn in any palette, it keeps the rest',
    () {
      for (final preset in cyberdeckPresets) {
        for (final b in Brightness.values) {
          final own = preset.theme(b);
          for (final palette in [cyberdeckPalette, brand]) {
            final worn = preset.style(palette(b));
            expect(worn.colors, palette(b), reason: preset.name);
            expect(worn.shapeScheme, own.shapeScheme, reason: preset.name);
            expect(worn.cuts, own.cuts, reason: preset.name);
            expect(worn.lineStyle, own.lineStyle, reason: preset.name);
            expect(worn.effects, own.effects, reason: preset.name);
            expect(worn.selection, own.selection, reason: preset.name);
            expect(
              worn.focusIndicator,
              own.focusIndicator,
              reason: preset.name,
            );
            expect(worn.density, own.density, reason: preset.name);
            expect(worn.motion, own.motion, reason: preset.name);
            expect(
              worn.textTheme.lettering,
              own.textTheme.lettering,
              reason: preset.name,
            );
            expect(worn.buttonStyle, own.buttonStyle, reason: preset.name);
            expect(worn.cardStyle, own.cardStyle, reason: preset.name);
          }
        }
      }
    },
  );

  test('every preset builds by night and by day, each its own', () {
    expect(cyberdeckPresets, hasLength(6));
    expect(cyberdeckPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = cyberdeckPresets.first.theme(b);
      expect(own, CyberdeckThemeData.of(b));
      final seen = <CyberdeckThemeData>{own};
      for (final preset in cyberdeckPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.colors.brightness, b, reason: preset.name);
        expect(seen.add(theme), isTrue, reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(
          CyberdeckThemeData.lerp(own, theme, 1),
          theme,
          reason: preset.name,
        );
      }
    }
  });

  // Cyberdeck's law: square corners or straight 45° cuts on a symmetric set
  // of corners, single solid lines (a bloom on one, or a card held by its
  // corner brackets, both straight). The rest are options an app may take:
  // the options sheet and the rebrand test show them, no preset does.
  const onLawCorners = {RawCornerStyle.bevel};
  const onLawCuts = {
    CyberdeckCuts.all,
    CyberdeckCuts.top,
    CyberdeckCuts.bottom,
  };
  const onLawLines = {
    CyberdeckLineStyle.solid,
    CyberdeckLineStyle.glow,
    CyberdeckLineStyle.brackets,
  };

  test('between them the presets show every option that keeps the laws', () {
    final themes = [
      for (final preset in cyberdeckPresets.skip(1))
        for (final b in Brightness.values) preset.theme(b),
    ];
    Set<T> all<T>(T Function(CyberdeckThemeData t) of) =>
        themes.map(of).toSet();
    // The shapes the presets' part styles give.
    final given = [
      for (final t in themes)
        for (final style in [
          t.cardStyle,
          t.buttonStyle,
          t.primaryButtonStyle,
          t.chipStyle,
          t.tagStyle,
          t.checkboxStyle,
          t.radioStyle,
          t.switchStyle,
        ])
          if (style?.shape?.resolve(const {}) case final OutlinedBorder shape)
            shape,
    ];
    expect(
      given.every((s) => s is CyberdeckCutBorder),
      isTrue,
      reason: 'a preset gives no shape but a cut',
    );
    final cutBorders = given.whereType<CyberdeckCutBorder>();
    final corners = {
      ...all((t) => t.shapeScheme.corners.style),
      ...cutBorders.map((b) => b.style),
    };
    expect(corners, onLawCorners);
    // Square corners, as well as cut ones.
    expect(
      themes.any((t) {
        final c = t.shapeScheme.corners;
        return [
          c.extraSmall,
          c.small,
          c.medium,
          c.large,
          c.extraLarge,
        ].every((r) => r == 0);
      }),
      isTrue,
    );
    expect(all((t) => t.cuts), onLawCuts);
    final lines = {
      ...all((t) => t.lineStyle),
      ...cutBorders.map((b) => b.line),
    };
    expect(lines, onLawLines);
    expect(
      all((t) => t.shapeScheme.stroke ?? 1).every((w) => w >= 1 && w <= 2),
      isTrue,
    );
    expect(all((t) => t.shapeScheme.stroke).length, greaterThan(1));
    expect(
      all((t) => t.effects.grid.kind),
      containsAll(CyberdeckGridKind.values),
    );
    expect(all((t) => t.effects.grid.scanlines), contains(true));
    expect(all((t) => t.selection), containsAll(CyberdeckSelection.values));
    // A preset keeps the keyboard's focus in sight: none is an app's call.
    expect(
      all((t) => t.focusIndicator),
      containsAll(CyberdeckFocus.values.where((f) => f != CyberdeckFocus.none)),
    );
    expect(
      all((t) => t.textTheme.lettering.capitals),
      containsAll([true, false]),
    );
  });

  // Each preset reads as its own style at a glance, not as a recolour: its
  // control height, its choices' sizes and the switch's track move, and two
  // of them give the checkbox a shape of their own (square, cut deep).
  test('the presets reach past colour into sizes and shapes', () {
    final themes = [
      for (final preset in cyberdeckPresets) preset.theme(Brightness.dark),
    ];
    Size? fixed(CyberdeckStyle? style) => style?.fixedSize?.resolve(const {});
    expect(
      themes.map((t) => t.controlHeight).toSet(),
      containsAll(<double>[40, 44, 48, 52]),
    );
    expect(
      themes.map((t) => fixed(t.checkboxStyle)).toSet(),
      hasLength(greaterThanOrEqualTo(5)),
    );
    expect(themes.map((t) => fixed(t.switchStyle)).toSet(), hasLength(6));
    expect(themes.where((t) => t.checkboxStyle?.shape != null), hasLength(2));
  });

  // The parts strip per preset, by day and by night, at twice the pixels.
  for (final preset in cyberdeckPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_parts_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        tester.view.physicalSize = const Size(720, 540) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          CyberdeckApp(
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

  // A preset's chosen row and chip read at a glance: drawn chosen and at
  // rest, most of their pixels differ clearly, whichever selection the
  // preset marks it with, in its own palette, the look's and a brand's.
  for (final preset in cyberdeckPresets) {
    for (final b in Brightness.values) {
      for (final palette in palettes.keys) {
        CyberdeckThemeData themed(Brightness b) => switch (palettes[palette]) {
          final wear? => preset.style(wear(b)),
          null => preset.theme(b),
        };
        testWidgets(
          '${preset.id} ${b.name} in $palette: the chosen row and chip stand out',
          (tester) async {
            Future<double> apart(Widget Function(bool chosen) part) async {
              final images = <ByteData>[];
              for (final chosen in [false, true]) {
                final key = GlobalKey();
                await tester.pumpWidget(
                  CyberdeckApp(
                    theme: themed(Brightness.light),
                    darkTheme: themed(Brightness.dark),
                    brightness: b,
                    // On the page's own ground, as a person sees it: a mark
                    // in a dark ink over a clear layer reads as nothing.
                    home: Center(
                      child: RepaintBoundary(
                        key: key,
                        child: ColoredBox(
                          color: themed(b).colors.ground,
                          child: part(chosen),
                        ),
                      ),
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                final boundary =
                    key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary;
                final data = await tester.runAsync(() async {
                  final image = await boundary.toImage();
                  final bytes = await image.toByteData();
                  image.dispose();
                  return bytes!;
                });
                images.add(data!);
              }
              final (rest, chosen) = (images[0], images[1]);
              expect(rest.lengthInBytes, chosen.lengthInBytes);
              var differ = 0;
              final n = rest.lengthInBytes ~/ 4;
              for (var i = 0; i < n; i++) {
                var most = 0;
                for (var k = 0; k < 3; k++) {
                  final d =
                      (rest.getUint8(i * 4 + k) - chosen.getUint8(i * 4 + k))
                          .abs();
                  if (d > most) most = d;
                }
                if (most > 16) differ++;
              }
              return differ / n;
            }

            final row = await apart(
              (chosen) => SizedBox(
                width: 320,
                child: CyberdeckListTile(
                  title: const Text('The Left Hand of Darkness'),
                  subtitle: const Text('Ursula K. Le Guin'),
                  selected: chosen,
                  onTap: () {},
                ),
              ),
            );
            final chip = await apart(
              (chosen) => CyberdeckChip(
                label: const Text('Reading'),
                selected: chosen,
                onSelected: (_) {},
              ),
            );
            expect(row, greaterThan(0.6), reason: 'row');
            expect(chip, greaterThan(0.5), reason: 'chip');
          },
        );
      }
    }
  }

  for (final preset in cyberdeckPresets) {
    for (final place in const [ShelfPlace.overview, ShelfPlace.books]) {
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
              ShelfApp(
                initialPlace: place,
                initialBrightness: brightness,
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
