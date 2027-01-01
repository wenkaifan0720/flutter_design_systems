// The example's Customize panel, at every setting it offers: Flutter's four guidelines on every gallery page, by day
// and by night (Android's 48 px and iOS's 44 px targets, labelled targets, text contrast read with each word's own
// ink). Comic's corners and type sizes are the look's own: the panel offers neither (0.2.0).

import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

// The panel is the example app's; a test reads its settings from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/gallery.dart';
import 'gallery_support.dart';
import 'support.dart';
import 'palettes.dart';

/// Every setting: each knob away from the look's own, each pair of your own colours, and every knob at once.
final Map<String, GalleryCustom> settings = {
  'bold strokes': const GalleryCustom(bold: true),
  'comfortable': const GalleryCustom(density: ComicDensity.comfortable),
  'compact': const GalleryCustom(density: ComicDensity.compact),
  'shantell alone': const GalleryCustom(oneFace: true),
  for (final pair in galleryColours)
    pair.name.toLowerCase(): GalleryCustom(colours: pair),
  'every knob': GalleryCustom(
    bold: true,
    density: ComicDensity.compact,
    oneFace: true,
    colours: galleryColours.first,
  ),
};

/// The settings every section is built in at a phone's width and a desk's.
const builtSettings = ['bold strokes', 'compact'];

void main() {
  setUpAll(() async {
    await loadComicFonts();
    await loadBundledFonts();
  });

  void customize(GalleryCustom custom) {
    kitShownTheme = (brightness) => custom.theme('offset', brightness);
    addTearDown(() => kitShownTheme = null);
  }

  test('the panel untouched is the preset as designed', () {
    for (final b in Brightness.values) {
      expect(
        const GalleryCustom().theme('offset', b),
        // The panel names the density, also the usual one.
        printRunTheme('offset', b).copyWith(density: ComicDensity.standard),
      );
    }
  });

  for (final MapEntry(key: name, value: custom) in settings.entries) {
    for (final page in galleryPages) {
      for (final b in Brightness.values) {
        testWidgets(
          '${page.id} by ${b == Brightness.light ? 'day' : 'night'}, $name: the guidelines hold',
          (tester) async {
            customize(custom);
            await pumpGalleryPage(tester, page, 'offset', b);
            final failed = <String>[];
            for (final (what, guideline) in [
              ('40 px targets (the floor)', touchFloorGuideline),
              ('labelled targets', labeledTapTargetGuideline),
            ]) {
              final result = await guideline.evaluate(tester);
              if (!result.passed) failed.add('$what: ${result.reason}');
            }
            expect(failed, isEmpty, reason: failed.join('\n'));
          },
        );
      }
    }
  }

  for (final name in builtSettings) {
    for (final page in galleryPages) {
      for (final width in [galleryWidth, 1440.0]) {
        for (final brightness in Brightness.values) {
          testWidgets(
            '${page.id}, $name, ${brightness.name} at $width: each section builds',
            (tester) async {
              customize(settings[name]!);
              await pumpGalleryPage(
                tester,
                page,
                'offset',
                brightness,
                width: width,
              );
              expect(tester.takeException(), isNull);
              final found = sections();
              expect(found, isNotEmpty);
            },
          );
        }
      }
    }
  }
}
