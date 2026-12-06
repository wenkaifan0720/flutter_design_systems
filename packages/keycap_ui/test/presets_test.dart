// Keycap's six style presets (example/lib/presets): each builds, by night
// and by day, differs from Keycap's own, reaches past colour into the parts'
// sizes and shapes, and is drawn on Jotter's overview and home at a phone's
// width and a desk's and as a strip of its parts (goldens/presets), the
// presets sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/kit_gallery/jotter/jotter.dart';
import '../example/lib/presets/keycap_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

// A preset's parts side by side: choices on and off, switches, tags, a field
// with its label and an error, the keys and a chip, tabs, a segmented row
// and a notice.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => KeycapScreen(
    scroll: false,
    maxWidth: 680,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            KeycapCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Kept',
            ),
            const SizedBox(width: 8),
            KeycapCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
            const SizedBox(width: 16),
            KeycapRadio<int>(
              value: 0,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Shelf',
            ),
            const SizedBox(width: 8),
            KeycapRadio<int>(
              value: 1,
              groupValue: 0,
              onChanged: (_) {},
              semanticLabel: 'Box',
            ),
            const SizedBox(width: 16),
            KeycapSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Lit'),
            const SizedBox(width: 8),
            KeycapSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Dim'),
            const SizedBox(width: 16),
            const KeycapTag(Text('Lent')),
            const SizedBox(width: 8),
            const KeycapTag(Text('Overdue'), tone: KeycapTone.danger),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: KeycapTextField(
                labelText: 'Title',
                errorText: 'A title is needed',
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: KeycapTextField(
                labelText: 'Author',
                hintText: 'Who wrote it',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            KeycapButton.accent(onPressed: () {}, child: const Text('Save')),
            const SizedBox(width: 12),
            KeycapButton(onPressed: () {}, child: const Text('Cancel')),
            const SizedBox(width: 12),
            KeycapChip(
              const Text('Fiction'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        KeycapTabBar<int>(
          tabs: const [
            KeycapSegment(value: 0, label: Text('Shelves')),
            KeycapSegment(value: 1, label: Text('Notes')),
            KeycapSegment(value: 2, label: Text('Lent')),
          ],
          value: 0,
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        KeycapSegmentedButton<int>(
          segments: const [
            KeycapSegment(value: 0, label: Text('Day')),
            KeycapSegment(value: 1, label: Text('Week')),
            KeycapSegment(value: 2, label: Text('Year')),
          ],
          selected: const {1},
          onSelectionChanged: (_) {},
        ),
        const SizedBox(height: 16),
        const KeycapBanner(
          title: Text('Returned'),
          message: Text('Back on the shelf on time'),
          tone: KeycapTone.success,
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(keycapLoadFonts);

  // The README's presets are the example's, word for word.
  test(
    "the README names the example's presets and the file that builds them",
    () {
      const path = 'example/lib/presets/keycap_presets.dart';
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

  // A preset whose colours are its identity keeps them by day and by night:
  // Arcade is a dark gaming board, its day apart from its night by the
  // backlight.
  const ownColours = {'arcade'};

  // No preset stretches a round key into a capsule: a wide key's ends run
  // straight before they round (user fault 11-30, Typewriter's pills).
  test('a wide key is a bar, never a capsule, in every preset', () {
    const wide = Rect.fromLTWH(0, 0, 240, 40);
    for (final preset in keycapPresets) {
      for (final b in Brightness.values) {
        final t = preset.theme(b);
        for (final style in [
          t.buttonStyle,
          t.modifierButtonStyle,
          t.accentButtonStyle,
          t.toggleStyle,
          t.checkboxStyle,
          t.radioStyle,
          t.switchStyle,
        ]) {
          final shape =
              style?.shape?.resolve(const {}) ??
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(t.radius(RawCorner.small)),
              );
          final path = shape.getOuterPath(wide);
          expect(
            path.contains(const Offset(1, 12)) &&
                path.contains(const Offset(1, 28)),
            isTrue,
            reason: '${preset.id} ${b.name}: $shape',
          );
        }
      }
    }
  });

  test('every preset builds by night and by day, each its own', () {
    expect(keycapPresets, hasLength(7));
    expect(keycapPresets.map((p) => p.id).toSet(), hasLength(7));
    for (final b in Brightness.values) {
      final own = keycapPresets.first.theme(b);
      expect(own.colors, KeycapThemeData.of(b).colors);
      final seen = <KeycapThemeData>{own};
      for (final preset in keycapPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(
          theme.colors.brightness,
          ownColours.contains(preset.id) ? Brightness.dark : b,
          reason: preset.name,
        );
        expect(seen.add(theme), isTrue, reason: preset.name);
        expect(theme.colors, isNot(own.colors), reason: preset.name);
        expect(
          KeycapThemeData.lerp(own, theme, 1).profile,
          theme.profile,
          reason: preset.name,
        );
      }
    }
  });

  // The elements two themes differ in.
  List<String> apart(KeycapThemeData a, KeycapThemeData b) => [
    if (a.colors != b.colors) 'colours',
    if (a.profile != b.profile) 'profile',
    if (a.legend != b.legend) 'legend',
    if (a.finish != b.finish) 'finish',
    if (a.backlight != b.backlight) 'backlight',
    if (a.shapeScheme != b.shapeScheme || a.buttonStyle != b.buttonStyle)
      'shapes',
    if (a.density != b.density) 'density',
  ];

  test('each preset changes several things, each apart from the others', () {
    for (final b in Brightness.values) {
      final own = keycapPresets.first.theme(b);
      final presets = keycapPresets.skip(1).toList();
      for (final (i, p) in presets.indexed) {
        expect(
          apart(own, p.theme(b)).length,
          greaterThanOrEqualTo(4),
          reason: p.name,
        );
        for (final q in presets.skip(i + 1)) {
          expect(
            apart(p.theme(b), q.theme(b)).length,
            greaterThanOrEqualTo(3),
            reason: '${p.name} and ${q.name}',
          );
        }
      }
    }
  });

  test('between them the presets show every option', () {
    final themes = [
      for (final preset in keycapPresets.skip(1))
        for (final b in Brightness.values) preset.theme(b),
    ];
    Set<T> all<T>(T Function(KeycapThemeData t) of) => themes.map(of).toSet();
    expect(all((t) => t.profile.dish), containsAll(KeycapDish.values));
    expect(
      all((t) => t.profile),
      containsAll(const [
        // OEM's deep front lip shows in the options sheet: Typewriter, which
        // wore it, keeps its ring as wide all round (user fault, 11-30).
        KeycapProfile.lowSculpted,
        KeycapProfile.sa,
        KeycapProfile.dsa,
        KeycapProfile.xda,
        KeycapProfile.chiclet,
      ]),
    );
    expect(all((t) => t.legend), containsAll(KeycapLegendPlacement.values));
    expect(
      all((t) => t.finish),
      containsAll(const [KeycapFinish.pbt, KeycapFinish.abs]),
    );
    expect(
      all((t) => t.finish)
          .where((f) => f != KeycapFinish.pbt && f != KeycapFinish.abs),
      isNotEmpty,
    );
    // Under every key with no lit legend is an option, in the options sheet:
    // a board lit under its keys lights their legends too.
    expect(
      all((t) => t.backlight.mode),
      containsAll(
        KeycapBacklightMode.values.where((m) => m != KeycapBacklightMode.under),
      ),
    );
    expect(all((t) => t.backlight.glow), containsAll(KeycapGlow.values));
    expect(
      all((t) => t.shapeScheme.corners.style),
      containsAll(const [
        RawCornerStyle.round,
        RawCornerStyle.continuous,
        RawCornerStyle.bevel,
      ]),
    );
    // A preset gives its keys a shape of its own over the corner scale
    // (Typewriter: round keys and rimmed bars).
    expect(
      all((t) => t.buttonStyle?.shape?.resolve(const {})),
      contains(isA<OutlinedBorder>()),
    );
    expect(
      all((t) => t.density),
      containsAll([RawDensity.compact, RawDensity.comfortable]),
    );
  });

  // Each preset reads as its own style at a glance, not as a recolour: its
  // key height, its choices' sizes and the switch's track move, and two of
  // them give the checkbox a shape of its own (an arcade button's round
  // square, a laptop key's squircle).
  test('the presets reach past colour into sizes and shapes', () {
    final themes = [
      for (final preset in keycapPresets) preset.theme(Brightness.dark),
    ];
    Size? fixed(KeycapStyle? style) => style?.fixedSize?.resolve(const {});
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
  for (final preset in keycapPresets) {
    for (final brightness in Brightness.values) {
      final name = '${preset.id}_parts_${brightness.name}';
      testWidgets('$name draws', (tester) async {
        tester.view.physicalSize = const Size(720, 540) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          KeycapApp(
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

  // A preset's chosen row and chip read at a glance: drawn chosen and not,
  // a good share of the part's pixels differ.
  for (final preset in keycapPresets) {
    for (final b in Brightness.values) {
      testWidgets('${preset.id} ${b.name}: the chosen row and chip stand out', (
        tester,
      ) async {
        Future<double> apart(Widget Function(bool chosen) part) async {
          final images = <ByteData>[];
          var area = 0.0;
          for (final chosen in [false, true]) {
            final key = GlobalKey();
            final inner = GlobalKey();
            await tester.pumpWidget(
              KeycapApp(
                theme: preset.theme(Brightness.light),
                darkTheme: preset.theme(Brightness.dark),
                brightness: b,
                home: Center(
                  child: RepaintBoundary(
                    key: key,
                    // A box as large as either, so a chosen chip's mark
                    // lays nothing out anew.
                    child: SizedBox(
                      width: 340,
                      height: 96,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: KeyedSubtree(key: inner, child: part(chosen)),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
            if (!chosen) {
              final size = tester.getSize(find.byKey(inner));
              area = size.width * size.height;
            }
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
              final d = (rest.getUint8(i * 4 + k) - chosen.getUint8(i * 4 + k))
                  .abs();
              if (d > most) most = d;
            }
            if (most > 16) differ++;
          }
          return differ / area;
        }

        final row = await apart(
          (chosen) => SizedBox(
            width: 320,
            child: KeycapListGroup(
              children: [
                KeycapListTile(
                  title: const Text('Seed list'),
                  subtitle: const Text('Garden'),
                  selected: chosen,
                  onTap: () {},
                ),
              ],
            ),
          ),
        );
        final chip = await apart(
          (chosen) => KeycapChip(
            const Text('Pinned'),
            selected: chosen,
            onSelected: (_) {},
          ),
        );
        expect(row, greaterThan(0.3), reason: 'row');
        expect(chip, greaterThan(0.3), reason: 'chip');
      });
    }
  }

  for (final preset in keycapPresets) {
    for (final place in const [JotterPlace.overview, JotterPlace.home]) {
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
              JotterApp(
                initialPlace: place,
                initialAppearance: brightness == Brightness.dark
                    ? JotterAppearance.dark
                    : JotterAppearance.light,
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
