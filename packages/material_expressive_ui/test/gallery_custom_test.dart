// Every offered Customize choice, and combined settings, on the gallery's
// pages: what a choice lays out anew is read on every page.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/gallery.dart';
import '../example/lib/kit_gallery/kit.dart';
import 'gallery_guidelines_test.dart' show galleryGuidelineFailures;
import 'gallery_support.dart';
import 'support/tiers.dart';
import 'palette_fixtures.dart';

/// The settings by what they lay out: the motion and the colours change no
/// layout, and a compact page is the same with every knob turned.
final layouts = <Map<String, GalleryCustom>>[
  {
    'standard': const GalleryCustom(density: 'standard'),
    'expressive motion': const GalleryCustom(motion: 'expressive'),
    'standard motion': const GalleryCustom(motion: 'standard'),
    for (final seed in ['baseline', 'teal', 'plum', 'grey'])
      seed: GalleryCustom(seed: seed),
  },
  {'comfortable': const GalleryCustom(density: 'comfortable')},
  {
    'compact': const GalleryCustom(density: 'compact'),
    'every knob': const GalleryCustom(
      density: 'compact',
      motion: 'standard',
      seed: 'teal',
    ),
  },
  {'ledger on teal': const GalleryCustom(style: 'ledger', seed: 'teal')},
];

void main() {
  setUpAll(() async {
    await loadExpressiveFonts();
    await loadBundledFonts();
  });

  void customize(GalleryCustom custom) {
    kitShownTheme = custom.apply;
    addTearDown(() => kitShownTheme = null);
  }

  test('the untouched panel preserves each preset', () {
    for (final (preset, mode) in presetsAndModes) {
      final base = testTheme(preset, mode);
      expect(const GalleryCustom().apply(base), base);
    }
  });

  test('an app face loads real proportional glyphs', () {
    final theme = ExpressiveThemeData.baseline(Brightness.light).copyWith(
      type: const ExpressiveTextTheme(
        display: ExpressiveTextTheme.jost,
        text: ExpressiveTextTheme.jost,
      ),
    );
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: theme.type.bodyMedium),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    // Flutter's unloaded-font fallback is Ahem: every glyph has equal width.
    expect(width('iiii'), lessThan(width('WWWW')));
  });

  group('custom settings', () {
    // Every layout on every page, its settings and day and night in turn; the
    // everyday tier reads each page in one layout in turn (support/tiers).
    for (final (row, page) in galleryExamplePages.indexed) {
      for (final (column, settings) in layouts.indexed) {
        final MapEntry(key: name, value: custom) = settings.entries.elementAt(
          row % settings.length,
        );
        final mode = (row ~/ settings.length + column).isEven
            ? Brightness.light
            : Brightness.dark;
        testWidgets('${page.id}, $name ${mode.name}: guidelines', (
          tester,
        ) async {
          customize(custom);
          final handle = tester.ensureSemantics();
          await pumpGalleryPage(tester, page, 'baseline', mode);
          final failed = await galleryGuidelineFailures(tester);
          expect(failed, isEmpty, reason: failed.join('\n'));
          handle.dispose();
        }, tags: sweepUnless(everydayTurn(row, column, layouts.length)));
      }
    }
  });
}
