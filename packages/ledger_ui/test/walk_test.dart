// What a walk of the web build finds (every gallery page in a browser at 1440 and 600) and what holds it. The
// other tests pumped a gallery page alone; the web build opens it from Quill's index, inside Quill's frame (beside the
// rail from 600, the side bar from 1024), and so does every test here.
// - every example of a section starts on its column's edge (an example centred in its column, or set at
//   its end, while every other starts on the edge, is off);
// - a word is never broken across two lines (a phone preview that took the side bar's reach for its own broke
//   "Spending"; tiles squeezed into a measure broke "Groceries");
// - from 600 a category tile, a glyph round and a way keep to their content from the column's start, never filling
//   the column; a phone's share it;
// - a sheet's acts span their card on a phone (its one act too); from 600 each keeps to 320 (ui_core's
//   DesignWidthCheck), the row on the card's trailing end, the confirm last: a dialog's two share it, its one stands
//   at its end, as a tablet's bottom sheet's do.
// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ledger_ui/ledger_parts.dart';

import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/quill/quill.dart';
import 'tiers.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : ledgerFontFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _rest(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

Rect _global(RenderBox b, Rect r) =>
    MatrixUtils.transformRect(b.getTransformTo(null), r);

/// [r] of [b] on screen as its upright box: where it lands and how large, a turn left out. A seal pressed 4° off
/// square draws a round whose edge is its box's edge; the turned box's corners, which draw nothing, reach past it.
Rect _upright(RenderBox b, Rect r) {
  final m = b.getTransformTo(null);
  final scale = math.sqrt(
    m.storage[0] * m.storage[0] + m.storage[1] * m.storage[1],
  );
  return Rect.fromCenter(
    center: MatrixUtils.transformPoint(m, r.center),
    width: r.width * scale,
    height: r.height * scale,
  );
}

/// Opens [page] from Quill's index at [size], as the web build's `?part=` does, the window then grown to hold its
/// whole scroll.
Future<void> _open(WidgetTester t, GalleryPage page, Size size) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(
    QuillApp(
      key: UniqueKey(),
      parts: [for (final p in galleryPages) (title: p.title, build: p.build)],
      initialPart: galleryPages.indexOf(page),
    ),
  );
  await _rest(t);
  var extent = 0.0;
  for (final s in t.stateList<ScrollableState>(find.byType(Scrollable))) {
    final p = s.position;
    if (p.axis == Axis.vertical && p.hasContentDimensions) {
      extent = math.max(extent, p.maxScrollExtent);
    }
  }
  if (extent > 0) {
    t.view.physicalSize = Size(
      size.width,
      math.min(16000, size.height + extent),
    );
    await _rest(t);
  }
}

bool _shown(RenderObject o) {
  for (RenderObject? r = o; r != null; r = r.parent) {
    if (r is RenderOpacity && r.opacity == 0) return false;
    if (r is RenderAnimatedOpacity && r.opacity.value == 0) return false;
    if (r is RenderOffstage && r.offstage) return false;
  }
  return true;
}

/// Whether [d] draws a face a person sees as an edge: a fill other than the page's [paper], a picture, or a rule on
/// its start side, above or under it (a strip ruled above and under starts where its rules start).
bool _drawsAnEdge(Decoration d, Color paper) {
  if (d is ShapeDecoration) return true;
  if (d is! BoxDecoration) return false;
  final fill = d.color;
  if (fill != null && fill.a > .02 && fill != paper) return true;
  if (d.gradient != null || d.image != null) return true;
  final sides = switch (d.border) {
    final Border b => [b.left, b.top, b.bottom],
    final BorderDirectional b => [b.start, b.top, b.bottom],
    _ => const <BorderSide>[],
  };
  return sides.any(
    (side) =>
        side.style != BorderStyle.none && side.width > 0 && side.color.a > .02,
  );
}

/// The left of what [root] paints: a word's first glyph box, a face that draws an edge, a drawing, a picture; each cut
/// to the clips between it and [root]. Null when it paints none of these.
double? _inkLeft(RenderBox root, Color paper) {
  double? least;
  void take(Rect r, RenderObject o) {
    var rect = r;
    for (
      RenderObject? a = o.parent;
      a != null && a != root.parent;
      a = a.parent
    ) {
      if (a is RenderClipRect || a is RenderClipRRect || a is RenderClipPath) {
        final b = a as RenderBox;
        rect = rect.intersect(_global(b, Offset.zero & b.size));
      }
    }
    if (rect.width <= 0 || rect.height <= 0) return;
    least = least == null ? rect.left : math.min(least!, rect.left);
  }

  void visit(RenderObject o) {
    if (!_shown(o)) return;
    if (o is RenderBox && o.hasSize) {
      final box = Offset.zero & o.size;
      if (o is RenderParagraph) {
        final text = o.text.toPlainText();
        if (text.trim().isNotEmpty) {
          for (final b in o.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          )) {
            take(_upright(o, b.toRect()), o);
          }
        }
      } else if (o is RenderDecoratedBox && _drawsAnEdge(o.decoration, paper)) {
        take(_upright(o, box), o);
      } else if (o is RenderPhysicalModel ||
          o is RenderPhysicalShape ||
          o is RenderImage) {
        take(_upright(o, box), o);
      } else if (o is RenderCustomPaint &&
          (o.painter != null || o.foregroundPainter != null)) {
        take(_upright(o, box), o);
      }
    }
    o.visitChildren(visit);
  }

  visit(root);
  return least;
}

/// Sections whose example stands off the column's edge by design, with the reason.
const Map<String, String> _offTheEdge = {
  "Home's watermark, behind its column":
      'a backdrop stands centred behind the column it is drawn behind',
  'Swipe, trailing':
      'the example is a row swiped open: its words slid out under its start, its figure and its acts at its end, as '
      'a swipe leaves it',
  "A tab's bar":
      "page chrome, as a page stands it: on a phone the strip's words stand its own 24 in (its fill and rule on the "
      "edge); at desktop width a tab's masthead holds its search and bell at its end, its title the page's own",
  'As a pushed page draws it':
      "page chrome: at desktop width the crumb's chevron hangs 4 into the gutter, so its stroke (4 inside its glyph's "
      'box) stands on the edge; this test reads the box',
  'Action bar, docked':
      'a docked band runs its rule edge to edge, as on a screen: past the column by its own 24 gutter, so its total '
      'and its act stand on the column\'s edges',
  'Action bar, alone': 'the same band, alone: its rule past the column by its gutter, its words on the column\'s edges',
  'Page marks':
      'marks a person can press each stand in a tap target at the finger\'s floor (40), so the first mark stands in '
      'the middle of its own, as a padded tap target lays out; marks that only show the place start on the edge',
  'A counter':
      'a rolling figure gives each digit the widest digit\'s place, so the figure never shivers as it rolls; a narrow '
      'leading 1 stands in the middle of its place, 4 in, as a tabular figure\'s does',
};

/// Where an example of a section does not start on its column's edge.
List<String> _offEdge(WidgetTester t, String where) {
  final found = <String>[];
  final paper = t.element(find.byType(QuillFrame)).ledgerTheme.background;
  final sections = find.byWidgetPredicate(
    (w) =>
        w is KeyedSubtree &&
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('kit-section:'),
  );
  for (final e in sections.evaluate()) {
    final label = ((e.widget as KeyedSubtree).key! as ValueKey<String>).value
        .substring('kit-section:'.length);
    if (_offTheEdge.containsKey(label)) continue;
    final column = e.renderObject;
    if (column is! RenderFlex || !column.hasSize) continue;
    final edge = _global(column, Offset.zero & column.size).left;
    var i = 0;
    for (
      var c = column.firstChild;
      c != null;
      c = (c.parentData! as FlexParentData).nextSibling, i++
    ) {
      final left = _inkLeft(c, paper);
      if (left == null) continue;
      if ((left - edge).abs() > 1) {
        found.add(
          '$where · "$label" #$i starts ${(left - edge).toStringAsFixed(1)} from its column\'s edge',
        );
      }
    }
  }
  return found;
}

/// Every wrapping paragraph on screen whose longest word is wider than its box: a word broken across two lines. A
/// paragraph held to one line never breaks one (a bar's title is cut with its ellipsis instead).
List<String> _brokenWords(WidgetTester t, String where) => [
  for (final e in find.byType(RichText).evaluate())
    if (e.renderObject case final RenderParagraph p
        when p.hasSize &&
            p.softWrap &&
            p.maxLines != 1 &&
            _shown(p) &&
            p.getMinIntrinsicWidth(double.infinity) > p.size.width + .5)
      '$where · "${p.text.toPlainText().replaceAll('\n', ' ')}" breaks a word: its longest needs '
          '${p.getMinIntrinsicWidth(double.infinity).toStringAsFixed(1)}, its box is ${p.size.width.toStringAsFixed(1)}',
];

void main() {
  setUpAll(_loadFonts);

  // A test per page, its leaks tracked without a creation stack per object. To leave out what the test helpers make,
  // leak tracking keeps the stack every tracked object was made on, and in a walk of every page they outlive the
  // test: 4.6 GB by the 99th page, against 0.6 GB untracked, so the walk outgrew a 7.75 GB Linux runner. The walk
  // makes nothing of its own through the helpers, so it tracks theirs too.
  final tracked = LeakTesting.settings.withTracked(createdByTestHelpers: true);
  // Each page's everyday case is one of the four widths, turning over the pages; its other three are the sweep's
  // (tiers.dart).
  const widths = [390.0, 600.0, 1024.0, 1440.0];
  for (final width in widths.skip(1)) {
    group(
      'every gallery page at ${width.round()}, opened from Quill\'s index: each example starts on its column\'s '
      'edge, and no word is broken',
      () {
        for (final (i, page) in galleryPages.indexed) {
          testWidgets(
            page.id,
            experimentalLeakTesting: tracked,
            tags: sweepUnless(width == turn(widths, i)),
            (t) async {
              addTearDown(t.view.reset);
              await _open(t, page, Size(width, 900));
              final where = '${page.id} ${width.round()}';
              final found = [..._offEdge(t, where), ..._brokenWords(t, where)];
              expect(found, isEmpty, reason: found.join('\n'));
            },
          );
        }
      },
    );
  }

  group('no word is broken at 390 either, on any gallery page opened from Quill\'s index', () {
    for (final (i, page) in galleryPages.indexed) {
      testWidgets(
        page.id,
        experimentalLeakTesting: tracked,
        tags: sweepUnless(turn(widths, i) == 390),
        (t) async {
          addTearDown(t.view.reset);
          await _open(t, page, const Size(390, 844));
          final found = _brokenWords(t, '${page.id} 390');
          expect(found, isEmpty, reason: found.join('\n'));
        },
      );
    }
  });
}
