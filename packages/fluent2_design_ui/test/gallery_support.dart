// What the gallery tests share: a gallery page pumped in a preset and an appearance, on a phone as wide as the gallery
// device and as tall as the page, so every section is on screen at once; and the bundled faces.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core_test/guidelines.dart';

// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/kit.dart';
import 'palette_fixtures.dart';
import '../example/lib/kit_gallery/theme.dart';

export '../example/lib/gallery_pages.dart';

/// The gallery's phone width.
const galleryWidth = 390.0;

/// Fluent 2's finger floor as Flutter's guideline reads it: every target at least Fluent's own 24 by 24
/// (`Fluent2Layout.tapTargets`, WCAG 2.2's target size minimum), the floor `Fluent2Host` declares. An app raises it
/// with the theme's `tapTargets`; Flutter's Android 48 and iOS 44 guidelines ask more than the floor.
final touchFloorGuideline = DesignTapTargetGuideline(
  size: Fluent2Layout.tapTargets.touch,
);

/// Fluent2 Text, the bundled face drawn to Segoe UI's measures, under the
/// Windows version's Segoe UI Variable families, which a test can't load: the
/// options and presets tests draw that version in its stand-in.
Future<void> loadDesktopStandInFonts() => _loadStandIn(const [
  'Segoe UI Variable Small',
  'Segoe UI Variable Text',
  'Segoe UI Variable Display',
]);

/// The same face under the families of the phone's design, San Francisco and
/// Roboto.
Future<void> loadPhoneStandInFonts() => _loadStandIn(const [
  'CupertinoSystemText',
  'CupertinoSystemDisplay',
  'Roboto',
]);

Future<void> _loadStandIn(List<String> families) async {
  for (final family in families) {
    final loader = FontLoader(family);
    for (final weight in const ['Regular', 'Semibold', 'Bold']) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(
            File('assets/fonts/Fluent2Text-$weight.ttf').readAsBytesSync(),
          ),
        ),
      );
    }
    await loader.load();
  }
}

/// Loads the gallery's photograph, which takes real time. A page then has it at once: a test that ended with it on its
/// way would leave it to the next one, where nobody disposes it.
Future<void> _loadPhoto() {
  final loaded = Completer<void>();
  final photo = kitPhoto.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener((image, _) {
    image.dispose();
    photo.removeListener(listener);
    loaded.complete();
  }, onError: loaded.completeError);
  photo.addListener(listener);
  return loaded.future;
}

/// Loads the faces the pubspec bundles (Fluent2 Text and the two glyph sets) and every family in the FontManifest, so
/// words are measured and inked as they would be on a device, and the gallery's photograph.
Future<void> loadFluent2TestFonts() async {
  await _loadPhoto();
  final faces = <String, List<String>>{};
  String? family;
  for (final line in File('pubspec.yaml').readAsLinesSync()) {
    final found = RegExp(r'^\s*- family:\s*(.+)$').firstMatch(line);
    final asset = RegExp(r'^\s*- asset:\s*(.+)$').firstMatch(line);
    if (found != null) family = found[1]!.trim();
    if (asset != null && family != null) {
      (faces[family] ??= []).add(asset[1]!.trim());
    }
  }
  for (final MapEntry(key: name, value: files) in faces.entries) {
    final loader = FontLoader(fluent2FontFamily(name));
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }
  // Then every family the package's FontManifest.json names, under its own
  // name, so no word or glyph falls back to the test's own font.
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(entry['family']! as String);
    for (final f in (entry['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(f['asset']! as String));
    }
    await loader.load();
  }
}

/// Pumps [page] in [preset] and [brightness] at [galleryWidth], then grows the view to the page's whole height.
Future<void> pumpGalleryPage(
  WidgetTester tester,
  GalleryPage page,
  String preset,
  Brightness brightness, {
  double devicePixelRatio = 1,
  Fluent2Device device = Fluent2Device.web,
}) async {
  kitShownPreset = preset;
  addTearDown(() => kitShownPreset = kitPreset);
  // The package's gallery draws Fluent 2's own theme; the palettes come in
  // through the shown theme, as an app's own would.
  kitShownTheme = (b) => testTheme(preset, b, device);
  addTearDown(() => kitShownTheme = null);
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = const Size(galleryWidth, 844) * devicePixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(
      key: ValueKey('${page.id}/$preset/${brightness.name}'),
      child: page.build(brightness),
    ),
  );
  await settle(tester);
  // A lazy list knows its height only as it builds its rows, so its extent is an estimate until all are built: grow
  // until nothing is left to scroll, or a row would stand cut at the capture's edge.
  var height = 844.0;
  for (var i = 0; i < 8; i++) {
    final scrollables = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .where((s) => s.position.axis == Axis.vertical);
    final extent = scrollables.isEmpty
        ? 0.0
        : scrollables.first.position.maxScrollExtent;
    if (extent <= 0) break;
    height += extent;
    tester.view.physicalSize = Size(galleryWidth, height) * devicePixelRatio;
    await settle(tester);
  }
}

/// Pumps [page] at [width] in the shown preset, [brightness] and [density], grows the view to the page's whole height,
/// then holds it still to be read: what runs for ever (a spinner, a shimmer) stops where it is.
Future<void> pumpWhole(
  WidgetTester t,
  GalleryPage page,
  double width, {
  Brightness brightness = Brightness.light,
  Fluent2Density density = Fluent2Density.standard,
}) async {
  kitShownTheme = (b) =>
      testTheme(kitShownPreset, b).copyWith(density: density);
  addTearDown(() => kitShownTheme = null);
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, 900);
  addTearDown(t.view.reset);
  Widget shown({required bool ticking}) => TickerMode(
    enabled: ticking,
    child: KeyedSubtree(
      key: ValueKey(('${page.id}/$width/${brightness.name}', density)),
      child: page.build(brightness),
    ),
  );
  // The page before goes first: a demo's scroll controller is one object
  // and serves one scroll view at a time.
  await t.pumpWidget(const SizedBox());
  await t.pump();
  await t.pumpWidget(shown(ticking: true));
  await settle(t);
  var height = 900.0;
  for (var i = 0; i < 8; i++) {
    final scrollables = t
        .stateList<ScrollableState>(find.byType(Scrollable))
        .where((s) => s.position.axis == Axis.vertical);
    final extent = scrollables.isEmpty
        ? 0.0
        : scrollables.first.position.maxScrollExtent;
    if (extent <= 0) break;
    height += extent;
    t.view.physicalSize = Size(width, height);
    await settle(t);
  }
  await t.pumpWidget(shown(ticking: false));
}

/// The screen on show: a Northwind root's scaffold (the others wait off stage) or the page's own, else the whole
/// page.
Element shownScreen(WidgetTester t) {
  final scaffold = find.byType(Fluent2Scaffold).hitTestable();
  return t.element(
    scaffold.evaluate().isEmpty
        ? find.byType(KeyedSubtree).first
        : scaffold.first,
  );
}

/// A second of frames: what an entrance takes, without waiting on a spinner that never stops.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 34));
  }
}

/// Track widget disposal in both appearances of the first preset. The other
/// presets exercise the same lifecycle with different colours and dimensions.
LeakTesting? leakTestingIn(String preset) =>
    preset == testPalettes.map((p) => p.id).first
    ? null
    : LeakTesting.settings.withIgnoredAll();

/// Every preset, light and dark.
Iterable<(String, Brightness)> get presetsAndModes sync* {
  for (final preset in testPalettes.map((p) => p.id)) {
    for (final b in Brightness.values) {
      yield (preset, b);
    }
  }
}

/// The gallery's sections on screen, by their labels, in the page's order.
List<(String, Finder)> sections() {
  final found = find.byWidgetPredicate(
    (w) =>
        w is RepaintBoundary &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('kit-section/'),
  );
  final seen = <String, int>{};
  return [
    for (var i = 0; i < found.evaluate().length; i++)
      () {
        final label =
            ((found.at(i).evaluate().single.widget.key!) as ValueKey<String>)
                .value
                .substring('kit-section/'.length);
        final n = seen[label] = (seen[label] ?? 0) + 1;
        return (n == 1 ? label : '$label $n', found.at(i));
      }(),
  ];
}

/// [label] as a file name.
String slug(String label) => label
    .toLowerCase()
    .replaceAll(RegExp('[^a-z0-9]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');
