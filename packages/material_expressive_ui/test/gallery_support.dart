// What the gallery tests share: a gallery page pumped in a preset and an appearance, on a phone as wide as the gallery
// device and as tall as the page, so every section is on screen at once.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/kit_gallery/theme.dart';

export '../example/lib/gallery_pages.dart';
import 'palette_fixtures.dart';

/// Loads the bundled faces under the names the components ask for (the package's, once it is one), so words are
/// measured and drawn as on a device.
Future<void> loadExpressiveFonts() async {
  for (final (family, files) in const [
    ('RobotoFlex', ['RobotoFlex.ttf']),
    ('Jost', ['Jost-400.ttf', 'Jost-500.ttf', 'Jost-600.ttf']),
    ('MaterialSymbolsRounded', ['MaterialSymbolsRounded.ttf']),
  ]) {
    final loader = FontLoader(expressiveFontFamily(family));
    for (final file in files) {
      final bytes = ByteData.sublistView(
        File('assets/fonts/$file').readAsBytesSync(),
      );
      loader.addFont(Future.value(bytes));
    }
    await loader.load();
  }
}

/// Every font the test bundle carries (the icons' among them), under the family names the manifest gives.
Future<void> loadBundledFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font
        in (family['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// [child] in English with Flutter's widgets words and direction, as an app
/// gives its pages: for a page pumped outside the example's app.
Widget inAppWords(Widget child) => Localizations(
  locale: const Locale('en'),
  delegates: RawWidgetsLocalizations.delegates,
  isApplicationLevel: true,
  child: child,
);

/// The gallery's phone width.
const galleryWidth = 390.0;

/// Pumps [page] in [preset] and [brightness] at [width] ([galleryWidth] unless given), then grows the view to the
/// page's whole height; in [direction] when given (the page's previews and overlays read it).
Future<void> pumpGalleryPage(
  WidgetTester tester,
  GalleryPage page,
  String preset,
  Brightness brightness, {
  double devicePixelRatio = 1,
  TextDirection? direction,
  double width = galleryWidth,
}) async {
  kitShownPreset = preset;
  // The gallery draws the package's one theme; a test draws [preset] as an
  // app builds it (palette_fixtures.dart), under any customization the test
  // has set.
  final custom = kitShownTheme;
  kitShownTheme = (base) {
    final theme = testTheme(preset, base.brightness);
    return custom?.call(theme) ?? theme;
  };
  addTearDown(() {
    kitShownPreset = kitPreset;
    kitShownTheme = custom;
  });
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(width, 844) * devicePixelRatio;
  addTearDown(tester.view.reset);
  final built = page.build(brightness);
  await tester.pumpWidget(
    KeyedSubtree(
      // The page's key (sectionsOrPage finds a page without sections by
      // it), with the direction only when one is given.
      key: ValueKey(
        '${page.id}/$preset/${brightness.name}'
        '${direction == null ? '' : '/${direction.name}'}',
      ),
      child: inAppWords(
        direction == null
            ? built
            : Directionality(textDirection: direction, child: built),
      ),
    ),
  );
  await settle(tester);
  final scrollables = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => s.position.axis == Axis.vertical);
  final extent = scrollables.isEmpty
      ? 0.0
      : scrollables.first.position.maxScrollExtent;
  if (extent > 0) {
    tester.view.physicalSize = Size(width, 844 + extent) * devicePixelRatio;
    await settle(tester);
  }
}

/// A second of frames: what an entrance takes, without waiting on a spinner that never stops.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 34));
  }
}

/// Every preset by day and by night.
Iterable<(String, Brightness)> get presetsAndModes sync* {
  for (final preset in testThemeIds) {
    for (final b in Brightness.values) {
      yield (preset, b);
    }
  }
}
