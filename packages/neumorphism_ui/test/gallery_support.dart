// What the gallery tests share: a gallery page pumped in a preset and an appearance, on a phone as wide as the gallery
// device and as tall as the page, so every section is on screen at once.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core/ui_core.dart';

// ignore_for_file: avoid_relative_lib_imports — the gallery under test is the example app, not a package dependency.
import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/kit.dart';
import '../example/lib/kit_gallery/theme.dart';
import 'palettes.dart';

export '../example/lib/gallery_pages.dart';

/// The gallery's phone width.
const galleryWidth = 390.0;

/// Pumps [page] in [preset] and [brightness] at [galleryWidth], then grows the view to the page's whole height.
Future<void> pumpGalleryPage(
  WidgetTester tester,
  GalleryPage page,
  String preset,
  Brightness brightness, {
  double devicePixelRatio = 1,
}) async {
  kitShownPreset = preset;
  addTearDown(() => kitShownPreset = kitPreset);
  // The package's gallery draws Porcelain; a palette from the docs site's file stands in for its preset, unless the
  // test has given a theme of its own.
  final given = kitShownTheme;
  kitShownTheme ??= (b) => neumorphicPaletteTheme(preset, b);
  addTearDown(() => kitShownTheme = given);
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
  final scrollables = tester
      .stateList<ScrollableState>(find.byType(Scrollable))
      .where((s) => s.position.axis == Axis.vertical);
  final extent = scrollables.isEmpty
      ? 0.0
      : scrollables.first.position.maxScrollExtent;
  if (extent > 0) {
    tester.view.physicalSize =
        Size(galleryWidth, 844 + extent) * devicePixelRatio;
    await settle(tester);
  }
}

/// Up to a second of frames: what an entrance takes, without waiting on a spinner that never stops (the Feedback page's
/// indeterminate progress and skeletons). It stops as soon as nothing asks for another frame.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 34));
    if (!tester.binding.hasScheduledFrame) return;
  }
}

/// Grows the view until the page's own scroll (the tallest vertical one) has nothing past it, at most [most] tall: a
/// lazy list then builds and paints every row, none left built in its cache but never painted (which a reader of the
/// screen's pixels refuses).
Future<void> fitPage(WidgetTester tester, {double most = 40000}) async {
  for (var i = 0; i < 10; i++) {
    ScrollPosition? page;
    for (final s in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final p = s.position;
      if (p.axis != Axis.vertical ||
          !p.hasContentDimensions ||
          !p.hasViewportDimension) {
        continue;
      }
      if (page == null || p.viewportDimension > page.viewportDimension) {
        page = p;
      }
    }
    if (page == null || page.maxScrollExtent <= 0) return;
    final ratio = tester.view.devicePixelRatio;
    final now = tester.view.physicalSize / ratio;
    final next = math.min(most, now.height + page.maxScrollExtent);
    if (next <= now.height) return;
    tester.view.physicalSize = Size(now.width, next) * ratio;
    await settle(tester);
  }
}

/// Every preset by day and by night.
Iterable<(String, Brightness)> get presetsAndModes sync* {
  for (final preset in neumorphicPalettes.map((p) => p.id)) {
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

/// ui_core's touch floor (`RawTapTargets.fallback`, 40 by 40) as Flutter's tap-target guidelines measure it, on the
/// semantics box of every tap target. The floor holds on every platform, in place of Flutter's 48 (Android) and 44
/// (iOS).
///
/// A typed date's figures (its day, month, hour) stand the width of their digits and are left out: the keys spin them, and
/// a finger picks the moment through the field's calendar button, which meets the floor (WCAG 2.2's equivalent control).
final AccessibilityGuideline touchFloorTargets = _TouchFloorGuideline();

class _TouchFloorGuideline extends MinimumTapTargetGuideline {
  _TouchFloorGuideline()
    : super(
        size: RawTapTargets.fallback.touch,
        link: 'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html',
      );

  @override
  bool shouldSkipNode(SemanticsNode node) {
    if (super.shouldSkipNode(node)) return true;
    final data = node.getSemanticsData();
    return data.hasAction(SemanticsAction.increase) &&
        data.hasAction(SemanticsAction.decrease) &&
        !data.flagsCollection.isSlider &&
        node.rect.height < size.height;
  }
}
