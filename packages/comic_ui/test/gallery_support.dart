// What the gallery tests share: a gallery page pumped in a preset and an appearance, on a phone as wide as the gallery
// device and as tall as the page, so every section is on screen at once.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/kit_gallery/theme.dart';
import '../example/lib/gallery.dart' show GalleryCustom;

import 'support.dart' show comicRounded;

export '../example/lib/gallery_pages.dart';

/// The family's finger floor as Flutter's guideline reads it: every target at least ui_core's 40 by 40
/// (`RawTapTargets.fallback`'s touch, WCAG 2.2's target size minimum), which Comic stands under a finger and a pointer
/// alike. Flutter's Android 48 and iOS 44 guidelines ask more than the floor.
final touchFloorGuideline = MinimumTapTargetGuideline(
  size: RawTapTargets.fallback.touch,
  link: 'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum',
);

/// The corner scales the 0.1.x gallery offered. Comic is square and an app sets no corner scale (0.8.0 removed
/// `ComicShapes.rounded` and `copyWith(shapes:)`), but a part takes its own corner through its style's `shape`, so
/// these tests still draw every part on them (`copyWith(shapes:)`).
enum GalleryCorners {
  /// Square inked controls and surfaces: the look's own.
  square,

  /// A restrained small corner scale.
  small,

  /// A medium corner scale.
  medium,

  /// A generous corner scale.
  large,
}

/// The gallery's settings on one of [GalleryCorners].
class CornerCustom extends GalleryCustom {
  /// [corners] beside the panel's own settings.
  const CornerCustom({
    this.corners = GalleryCorners.square,
    super.bold,
    super.density,
    super.oneFace,
    super.colours,
  });

  /// The corner scale.
  final GalleryCorners corners;

  /// Flutter borders on [corners].
  ComicShapes get shapes => switch (corners) {
    GalleryCorners.square => const ComicShapes(),
    GalleryCorners.small => comicRounded(4),
    GalleryCorners.medium => comicRounded(8),
    GalleryCorners.large => comicRounded(12),
  };

  @override
  ComicThemeData theme(String preset, Brightness brightness) =>
      super.theme(preset, brightness).copyWith(shapes: shapes);
}

/// The gallery's phone width.
const galleryWidth = 390.0;

/// Pumps [page] in [preset] and [brightness] at [width], then grows the view to the page's whole height.
Future<void> pumpGalleryPage(
  WidgetTester tester,
  GalleryPage page,
  String preset,
  Brightness brightness, {
  double devicePixelRatio = 1,
  double width = galleryWidth,
}) async {
  kitShownPreset = preset;
  addTearDown(() => kitShownPreset = kitPreset);
  tester.view.devicePixelRatio = devicePixelRatio;
  tester.view.physicalSize = Size(width, 844) * devicePixelRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeyedSubtree(
      key: ValueKey('${page.id}/$preset/${brightness.name}'),
      child: page.build(brightness),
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

/// [shape] as it draws at [size]: a rounded rectangle whose every corner is half the shorter side paints the capsule,
/// as a segmented trough keeps one row's capsule corner in case its choices stack.
OutlinedBorder drawnShape(OutlinedBorder shape, Size? size) {
  if (shape is! RoundedRectangleBorder || size == null) return shape;
  final r = shape.borderRadius.resolve(TextDirection.ltr),
      half = size.shortestSide / 2;
  final capsule = [
    r.topLeft,
    r.topRight,
    r.bottomLeft,
    r.bottomRight,
  ].every((c) => (c.x - half).abs() < .01 && (c.y - half).abs() < .01);
  return capsule ? StadiumBorder(side: shape.side) : shape;
}

/// The gallery's print run (the package's one, offset) by day and by night.
Iterable<(String, Brightness)> get presetsAndModes sync* {
  for (final preset in const [kitPreset]) {
    for (final b in Brightness.values) {
      yield (preset, b);
    }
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

/// Every widget class the package's barrel exports, read from its source: the census the gallery tests hold the
/// gallery and the live example to.
Set<String> publicComicWidgets() {
  final barrel = File('lib/src/comic.dart');
  final widgets = <String>{};
  for (final directive in RegExp(
    r"export '([^']+)'([^;]*);",
  ).allMatches(barrel.readAsStringSync())) {
    final path = File('${barrel.parent.path}/${directive[1]}');
    if (!path.existsSync()) continue;
    final hidden = directive[2]!.contains('hide')
        ? RegExp(r'\b\w+\b').allMatches(directive[2]!).map((m) => m[0]!).toSet()
        : <String>{};
    for (final type in RegExp(
      r'class (\w+)(?:<[^\n]+?>)?\s+extends (\w+)',
    ).allMatches(path.readAsStringSync())) {
      if (type[1]!.startsWith('_') || hidden.contains(type[1])) continue;
      if (const {
        'StatelessWidget',
        'StatefulWidget',
        'InheritedWidget',
        'InheritedTheme',
        'ImplicitlyAnimatedWidget',
        'MultiChildRenderObjectWidget',
        'LeafRenderObjectWidget',
        'ParentDataWidget',
        'SingleChildRenderObjectWidget',
      }.contains(type[2])) {
        widgets.add(type[1]!);
      }
    }
  }
  return widgets;
}
