// What the gallery tests share: a gallery page pumped in a preset and an appearance, on a phone as wide as the gallery
// device and as tall as the page, so every section is on screen at once.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart'
    show RawButton, RawCalendarDatePicker, RawTapTargets, RetroDesktopPressable;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// ignore_for_file: avoid_relative_lib_imports — the example app's pages are what this test checks; example/ is not a dependency of the package.
import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/kit.dart';
import 'palettes.dart';

export '../example/lib/gallery_pages.dart';

/// The gallery's phone width.
const galleryWidth = 390.0;

/// Pumps [page] in [preset] and [brightness] at [galleryWidth], then grows the view to the page's whole height. Given a
/// [direction], the page's screens read that way.
Future<void> pumpGalleryPage(
  WidgetTester tester,
  GalleryPage page,
  String preset,
  Brightness brightness, {
  double devicePixelRatio = 1,
  TextDirection? direction,
}) async {
  final shownTheme = kitShownTheme;
  kitShownTheme = (b) => paletteTheme(preset, b);
  addTearDown(() => kitShownTheme = shownTheme);
  if (direction != null) {
    final shown = kitShownDirection;
    kitShownDirection = direction;
    addTearDown(() => kitShownDirection = shown);
  }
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

/// A second of frames: what an entrance takes, without waiting on a spinner that never stops.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 34));
  }
}

/// Every preset by day and by night.
Iterable<(String, Brightness)> get presetsAndModes sync* {
  for (final preset in paletteIds) {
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
/// (iOS). A calendar's day is held to it too: a press in a week's row of seven Expanded cells, in ui_core's
/// [RawCalendarDatePicker] (a [RawButton]) or in [RetroDesktopDatePicker] (a [RetroDesktopPressable]).
///
/// The days of each week must tile their row with no dead gap between them (a tap between two days reaches one), and
/// none may overhang the next; a gap or an overlap fails here.
AccessibilityGuideline touchFloorTargets(WidgetTester tester) {
  final days = [
    for (final (calendar, press) in const [
      (RawCalendarDatePicker, RawButton),
      (RetroDesktopDatePicker, RetroDesktopPressable),
    ])
      ...find
          .descendant(of: find.byType(calendar), matching: find.byType(press))
          .evaluate(),
  ];
  final rows = <Widget, List<Rect>>{};
  for (final element in days) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    // A week's row: seven Expanded cells (a month's head, with its arrows, is not one).
    final row = element.findAncestorWidgetOfExactType<Row>();
    if (row == null ||
        row.children.length != 7 ||
        !row.children.every((c) => c is Expanded)) {
      continue;
    }
    (rows[row] ??= []).add(box.localToGlobal(Offset.zero) & box.size);
  }
  for (final rects in rows.values) {
    rects.sort((a, b) => a.left.compareTo(b.left));
    for (var i = 1; i < rects.length; i++) {
      final gap = rects[i].left - rects[i - 1].right;
      expect(
        gap.abs(),
        lessThanOrEqualTo(.5),
        reason:
            'a calendar\'s days tile their row: ${rects[i - 1]} then ${rects[i]} '
            '${gap > 0 ? 'leave a gap' : 'overlap'} of ${gap.abs()}',
      );
    }
  }
  return MinimumTapTargetGuideline(
    size: RawTapTargets.fallback.touch,
    link:
        'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html',
  );
}
