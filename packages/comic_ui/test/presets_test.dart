// Comic's five style presets (example/lib/presets), each a style with no colours of its own and its own palette by
// day and by night: each builds, differs from Comic's own and keeps to Comic's laws; between them they show every
// option within those laws; each style leaves a palette's colours as they are and reads in Comic's own palette and in
// another (its chosen row, chip and tab apart); and each is drawn in its own colours on the preset page at a phone's
// width and a desk's in the presets sheet (test/goldens/presets), at twice the pixels.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/presets/preset_page.dart';
import '../example/lib/presets/presets.dart';
import 'gallery_support.dart' show loadBundledFonts;
import 'support.dart';

String _slug(String name) => name
    .toLowerCase()
    .replaceAll(RegExp('[^a-z]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');

final bool _noGoldens =
    !autoUpdateGoldenFiles && !Directory('test/goldens/presets').existsSync();

void main() {
  setUpAll(() async {
    await loadComicFonts();
    await loadBundledFonts();
  });

  test('every preset builds by day and by night, each its own', () {
    expect(comicStylePresets, hasLength(6));
    expect(comicStylePresets.first.palette, ComicThemeData.defaultPalette);
    for (final p in comicStylePresets.skip(1)) {
      for (final b in Brightness.values) {
        final own = ComicThemeData(brightness: b);
        final theme = p.theme(b);
        expect(theme.brightness, b, reason: p.name);
        expect(theme, isNot(own), reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
        expect(ComicThemeData.lerp(own, theme, 1), same(theme));
        expect(ComicThemeData.lerp(own, theme, .5), isA<ComicThemeData>());
        expect(p.description, isNotEmpty);
        expect(p.palette.swatchesFor(b), hasLength(4));
        expect(theme.colors.primary, p.palette.swatchesFor(b).first);
      }
    }
  });

  test("a preset's style leaves the palette's colours as they are", () {
    for (final p in comicStylePresets) {
      for (final palette in [ComicThemeData.defaultPalette, noirPulp.palette]) {
        for (final b in Brightness.values) {
          final base = ComicThemeData.fromPalette(palette, b);
          expect(p.style(base).colors, base.colors, reason: p.name);
        }
      }
    }
  });

  // Presets keep to Comic's laws (corners small 0-8, medium 0-12, large 0-16; a stroke of 2-4; a print 0.5-1.5 deep),
  // and between them show every option that fits those laws: each pen, screen, focus form, balloon form and density.
  // Off-law options (rounder corners, a heavier or lighter stroke, no print or a deeper one) show in the option
  // sheets and the rebrand test alone.
  test(
    "the presets keep to Comic's laws and show every option within them",
    () {
      final themes = [
        for (final p in comicStylePresets)
          for (final b in Brightness.values) p.theme(b),
      ];
      for (final t in themes) {
        final c = t.shapeScheme.corners;
        expect(c.small, inInclusiveRange(0, 8));
        expect(c.medium, inInclusiveRange(0, 12));
        expect(c.large, inInclusiveRange(0, 16));
        expect(t.stroke, inInclusiveRange(2, 4));
        expect(t.depth, inInclusiveRange(.5, 1.5));
      }
      expect({for (final t in themes) t.pen.kind}, ComicPenKind.values.toSet());
      expect({
        for (final t in themes) t.focusForm,
      }, ComicFocusForm.values.toSet());
      expect({for (final t in themes) t.density}, hasLength(3));
      expect({
        for (final t in themes) t.screen.runtimeType,
      }, containsAll([ComicDots, ComicLines, ComicCrosshatch, ComicStipple]));
      expect(themes.any((t) => t.screen == ComicScreen.flat), isTrue);
      final forms = {
        for (final t in themes)
          switch (t.components.balloonStyle.shape?.resolve(const {})) {
            final ComicBalloonBorder border => border.form,
            _ => ComicBalloonForm.rounded,
          },
      };
      expect(forms, ComicBalloonForm.values.toSet());
    },
  );

  for (final p in comicStylePresets) {
    for (final b in Brightness.values) {
      testWidgets('${p.name} draws the preset page by ${b.name}', (
        tester,
      ) async {
        await _pumpPage(tester, p.theme, b, 390, 1400);
        expect(tester.takeException(), isNull);
      });
      for (final (width, height) in const [(390.0, 1400.0), (1440.0, 900.0)]) {
        testWidgets(
          '${p.name} by ${b.name} at ${width.toInt()}: the presets sheet',
          (tester) async {
            await _pumpPage(tester, p.theme, b, width, height);
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile(
                'goldens/presets/${_slug(p.name)}_${b.name}_${width.toInt()}.png',
              ),
            );
          },
          tags: const ['goldens'],
          skip: _noGoldens,
        );
      }
    }
  }

  // The chosen row, chip and tab in each preset, by day and by night: in its own colours, then its style in Comic's
  // own palette and in another preset's; each stands apart from the rest at a glance.
  for (final (i, p) in comicStylePresets.indexed) {
    final other = comicStylePresets[(i + 1) % comicStylePresets.length].palette;
    for (final (tag, palette) in [
      ('', p.palette),
      if (p.palette != ComicThemeData.defaultPalette)
        ('_in_offset', ComicThemeData.defaultPalette),
      ('_in_${other.id}', other),
    ]) {
      for (final b in Brightness.values) {
        testWidgets(
          '${p.name}${tag.replaceAll('_', ' ')} by ${b.name}: the chosen row, chip and tab',
          (tester) async {
            tester.view.devicePixelRatio = 2;
            tester.view.physicalSize = const Size(780, 840);
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              _chosen((b) => p.theme(b, palette: palette), b),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile(
                'goldens/presets/chosen_${_slug(p.name)}${tag}_${b.name}.png',
              ),
            );
          },
          tags: const ['goldens'],
          skip: _noGoldens,
        );
      }
    }
  }
}

Future<void> _pumpPage(
  WidgetTester tester,
  ComicThemeData Function(Brightness) preset,
  Brightness b,
  double width,
  double height,
) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width * 2, height * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ComicApp(
      debugShowCheckedModeBanner: false,
      theme: preset(Brightness.light),
      darkTheme: preset(Brightness.dark),
      brightness: b,
      home: const PresetPage(),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _chosen(ComicThemeData Function(Brightness) preset, Brightness b) =>
    ComicApp(
      debugShowCheckedModeBanner: false,
      theme: preset(Brightness.light),
      darkTheme: preset(Brightness.dark),
      brightness: b,
      home: ComicScaffold(
        scroll: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ComicTabBar(
              tabs: const ['All', 'Saved', 'Done'],
              selectedIndex: 1,
              onTap: (_) {},
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final (words, on) in const [
                  ('Ink', false),
                  ('Colour', true),
                  ('Letters', false),
                ])
                  ComicChip.filter(
                    Text(words),
                    selected: on,
                    onSelected: (_) {},
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ComicListSection(
              children: [
                for (final (words, on) in const [
                  ('Issue one', false),
                  ('Issue two', true),
                  ('Issue three', false),
                ])
                  ComicListTile(
                    title: Text(words),
                    selected: on,
                    isFirst: words == 'Issue one',
                    onPressed: () {},
                  ),
              ],
            ),
          ],
        ),
      ),
    );
