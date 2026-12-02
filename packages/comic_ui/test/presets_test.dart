// Comic's five style presets (example/lib/presets), each a style with no colours of its own and its own palette by
// day and by night: each builds, differs from Comic's own and keeps to Comic's laws; between them they show every
// option within those laws; each style leaves a palette's colours as they are and reads in Comic's own palette and in
// another (its chosen row, chip and tab apart); and each is drawn in its own colours on the preset page at a phone's
// width and a desk's in the presets sheet (test/goldens/presets), at twice the pixels. The parts strip shows Comic's own
// and one app style set on the theme, by day and by night.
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

  // The parts strip at a desk's width, by day and by night: in Comic's own style, then with one app style set once on
  // the theme (_appStyle) that every part reads, frames and what stands nested in them included.
  for (final (name, theme) in [
    ('parts_own', (Brightness b) => ComicThemeData(brightness: b)),
    ('app_style', _appStyle),
  ]) {
    for (final b in Brightness.values) {
      testWidgets(
        '${name.replaceAll('_', ' ')} on every part, by ${b.name}',
        (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = const Size(2080, 1560);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_parts(theme, b));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/${name}_${b.name}.png'),
          );
        },
        tags: const ['goldens'],
        skip: _noGoldens,
      );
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

// An app's style set once on the theme: a bevelled outline with a 3-point side on the faces and frames, boxes of 28,
// controls at least 48 high. What stands nested in a frame (a segment, a tab, a row, a command) keeps the frame's
// corners, concentric.
ComicThemeData _appStyle(Brightness b) {
  final base = ComicThemeData(brightness: b);
  final side = BorderSide(color: base.colors.text, width: 3);
  const bevel = BeveledRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );
  final face = ComicStyle.from(shape: bevel, side: side);
  final tall = ComicStyle.from(
    shape: bevel,
    side: side,
    minimumSize: const Size(0, 48),
  );
  return base.copyWith(
    components: base.components.copyWith(
      checkboxStyle: ComicStyle.from(
        fixedSize: const Size.square(28),
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        side: side,
      ),
      radioStyle: ComicStyle.from(fixedSize: const Size.square(28), side: side),
      switchStyle: ComicStyle.from(
        fixedSize: const Size(56, 30),
        shape: bevel,
        side: side,
      ),
      textFieldStyle: tall,
      buttonStyle: tall,
      filledButtonStyle: tall,
      chipStyle: face,
      segmentedButtonStyle: tall,
      tabBarStyle: tall,
      bannerStyle: face,
      listSectionStyle: face,
      menuStyle: face,
    ),
  );
}

// The parts an app's style reaches, in three columns: choices and fields, actions and bands, rows and a palette.
Widget _parts(ComicThemeData Function(Brightness) theme, Brightness b) =>
    ComicApp(
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      brightness: b,
      home: ComicScaffold(
        scroll: false,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ComicCheckRow(
                    label: const Text('Email me'),
                    value: true,
                    onChanged: (_) {},
                  ),
                  ComicSwitchRow(
                    label: const Text('Reminders'),
                    value: true,
                    onChanged: (_) {},
                  ),
                  ComicRadioGroup<String>(
                    labelText: 'Format',
                    groupValue: 'print',
                    options: const [
                      ComicRadio('print', 'Print'),
                      ComicRadio('digital', 'Digital'),
                    ],
                    onChanged: (_) {},
                  ),
                  const ComicTextField(labelText: 'Name'),
                  const ComicSelectField(value: 'Thursday', labelText: 'Day'),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ComicButton(onPressed: () {}, child: const Text('Details')),
                  ComicButton.filled(
                    onPressed: () {},
                    child: const Text('Subscribe'),
                  ),
                  ComicSegmentedButton<String>(
                    semanticLabel: 'View',
                    segments: const [
                      ComicButtonSegment('all', 'All'),
                      ComicButtonSegment('saved', 'Saved'),
                    ],
                    value: 'all',
                    onChanged: (_) {},
                  ),
                  ComicTabBar(
                    tabs: const ['All', 'Saved', 'Done'],
                    selectedIndex: 1,
                    onTap: (_) {},
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ComicChip.filter(
                        const Text('Ink'),
                        selected: true,
                        onSelected: (_) {},
                      ),
                      ComicChip.filter(
                        const Text('Colour'),
                        selected: false,
                        onSelected: (_) {},
                      ),
                    ],
                  ),
                  const ComicBanner(Text('Your issue ships Friday')),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ComicListSection(
                    children: [
                      ComicListTile(
                        title: const Text('Issue one'),
                        isFirst: true,
                        onPressed: () {},
                      ),
                      ComicListTile(
                        title: const Text('Issue two'),
                        selected: true,
                        onPressed: () {},
                      ),
                      ComicListTile(
                        title: const Text('Issue three'),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  ComicCommand(
                    maxHeight: 200,
                    commands: [
                      RawCommand(label: 'New issue', onPressed: () {}),
                      RawCommand(label: 'Open', onPressed: () {}),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
