// Keycap's six style presets (example/lib/presets): each builds, by night
// and by day, differs from Keycap's own, and is drawn on Jotter's overview
// and home at a phone's width and a desk's (goldens/presets), the presets
// sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import '../example/lib/kit_gallery/jotter/jotter.dart';
import '../example/lib/presets/keycap_presets.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

void main() {
  setUpAll(keycapLoadFonts);

  // The README's presets are the example's, word for word.
  test("the README's presets are the example's", () {
    final readme = File('README.md').readAsStringSync();
    final example = File('example/lib/presets/keycap_presets.dart')
        .readAsStringSync();
    final presets = example.substring(example.indexOf('/// Studio:')).trim();
    expect(readme, contains(presets));
  });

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
