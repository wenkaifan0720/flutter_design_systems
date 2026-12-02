// Chevrons right to left (a family usability floor). A part's chevron that
// turns as the part opens points the same way open in both reading
// directions, and points down open where it points along the line shut;
// shut it points the reading way where it points along the line (> left to
// right, < right to left) and the same way in both where it points across
// it. Read from the drawn pixels (where the chevron's point stands), so a
// mirror and a turn put together in the wrong order shows: a mirrored >
// turned a quarter points up. Each reading prints as a CENSUS line.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:gloss_ui/gloss_parts.dart' show GlossChevron;

class _Case {
  const _Case(this.part, this.make, this.chevron, {this.opens});

  final String part;

  /// The part, shut or open.
  final Widget Function(bool open) make;

  /// The chevron's own box.
  final Finder Function() chevron;

  /// The words a press on opens the part by, where it can't be built open.
  final String? opens;
}

final _cases = <_Case>[
  _Case('tree', (open) {
    final controller = GlossTreeController<String>(
      roots: const ['Design'],
      childrenOf: (n) => n == 'Design' ? const ['Brief.docx'] : const [],
      expanded: open ? const ['Design'] : const [],
    );
    addTearDown(controller.dispose);
    return GlossTree<String>(
      controller: controller,
      labelOf: (n) => n,
      semanticLabel: 'Files',
    );
  }, () => find.byType(GlossChevron).first),
  _Case(
    'disclosure',
    (open) => GlossDisclosure(
      title: const Text('Storage'),
      initiallyExpanded: open,
      child: const Text('Keeps three days in the fridge.'),
    ),
    () => find.byType(GlossChevron).first,
  ),
  _Case(
    'select',
    (open) => GlossSelect<String>(
      labelText: 'Channel',
      value: 'bravo',
      items: const [
        GlossSelectItem(value: 'alpha', label: Text('Alpha')),
        GlossSelectItem(value: 'bravo', label: Text('Bravo')),
      ],
      onChanged: (_) {},
    ),
    () => find.byType(GlossChevron).first,
    opens: 'Bravo',
  ),
];

/// Which way the chevron in [chevron]'s box points: the side its point
/// stands on, the side whose edge of the ink is narrowest and centred. The
/// ink is what stands apart from its row's own ground.
Future<String> _pointing(WidgetTester tester, Finder chevron) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final box = tester.renderObject<RenderBox>(chevron);
  const scale = 4.0;
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(boundary),
    Offset.zero & box.size,
  );
  final image = (await tester.runAsync(
    () => boundary.toImage(pixelRatio: scale),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  // The box and 6 px beside it: each row's ground is read in that margin,
  // clear of the chevron (a glazed bead's light falls from the top, so one
  // colour for the whole box would read the glaze's rows as ink, and in the
  // box itself a stroke can fill most of a row).
  final l = ((rect.left - 6) * scale).floor().clamp(0, image.width - 1);
  final t = ((rect.top - 2) * scale).floor().clamp(0, image.height - 1);
  final r = ((rect.right + 6) * scale).ceil().clamp(1, image.width);
  final b = ((rect.bottom + 2) * scale).ceil().clamp(1, image.height);
  final inL = ((rect.left - 1) * scale).floor(),
      inR = ((rect.right + 1) * scale).ceil();
  int at(int x, int y) => bytes.getUint32((y * image.width + x) * 4);
  int apart(int a, int c) =>
      ((a >> 24) - (c >> 24)).abs() +
      ((a >> 16 & 0xFF) - (c >> 16 & 0xFF)).abs() +
      ((a >> 8 & 0xFF) - (c >> 8 & 0xFF)).abs();
  final grounds = <int, int>{};
  for (var y = t; y < b; y++) {
    final counts = <int, int>{};
    for (var x = l; x < r; x++) {
      if (x >= inL && x < inR) continue;
      counts.update(at(x, y), (n) => n + 1, ifAbsent: () => 1);
    }
    grounds[y] =
        (counts.entries.toList()..sort((p, q) => q.value - p.value)).first.key;
  }
  var most = 0;
  for (var y = t; y < b; y++) {
    for (var x = inL; x < inR; x++) {
      final d = apart(at(x, y), grounds[y]!);
      if (d > most) most = d;
    }
  }
  final ink = [
    for (var y = t; y < b; y++)
      for (var x = inL; x < inR; x++)
        if (apart(at(x, y), grounds[y]!) * 2 > most) (x, y),
  ];
  image.dispose();
  if (ink.isEmpty) return 'none';
  var (x0, y0, x1, y1) = (
    ink.first.$1,
    ink.first.$2,
    ink.first.$1,
    ink.first.$2,
  );
  for (final (x, y) in ink) {
    if (x < x0) x0 = x;
    if (x > x1) x1 = x;
    if (y < y0) y0 = y;
    if (y > y1) y1 = y;
  }
  final w = (x1 - x0 + 1).toDouble(), h = (y1 - y0 + 1).toDouble();
  var best = 'none';
  var narrowest = double.infinity;
  for (final side in const ['right', 'left', 'down', 'up']) {
    final across = [
      for (final (x, y) in ink)
        if (switch (side) {
          'right' => x >= x1 - 0.2 * w,
          'left' => x <= x0 + 0.2 * w,
          'down' => y >= y1 - 0.2 * h,
          _ => y <= y0 + 0.2 * h,
        })
          side == 'right' || side == 'left' ? (y - y0) / h : (x - x0) / w,
    ];
    if (across.isEmpty) continue;
    final mean = across.reduce((p, q) => p + q) / across.length;
    if ((mean - 0.5).abs() > 0.15) continue;
    final spread =
        across.reduce((p, q) => p > q ? p : q) -
        across.reduce((p, q) => p < q ? p : q);
    if (spread < narrowest) {
      narrowest = spread;
      best = side;
    }
  }
  return best;
}

Future<String> _show(
  WidgetTester tester,
  _Case c,
  TextDirection direction, {
  required bool open,
}) async {
  tester.view
    ..physicalSize = const Size(800, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final page = Align(
    alignment: AlignmentDirectional.topStart,
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(width: 360, child: c.make(open && c.opens == null)),
    ),
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      child: GlossApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (open && c.opens != null) {
    await tester.tap(find.text(c.opens!).first);
    await tester.pumpAndSettle();
  }
  return _pointing(tester, c.chevron());
}

void main() {
  setUpAll(glossLoadFonts);

  for (final c in _cases) {
    testWidgets('${c.part}: the chevron points the same way open in both '
        'reading directions, and shut the reading way', (tester) async {
      final ways = {
        for (final direction in TextDirection.values)
          for (final open in const [false, true])
            (direction, open): await _show(tester, c, direction, open: open),
      };
      for (final MapEntry(key: (direction, open), value: way) in ways.entries) {
        // ignore: avoid_print
        print(
          'CENSUS chevron ${c.part} ${direction.name} '
          '${open ? 'open' : 'shut'}: points $way',
        );
      }
      final shutLtr = ways[(TextDirection.ltr, false)]!;
      final shutRtl = ways[(TextDirection.rtl, false)]!;
      final openLtr = ways[(TextDirection.ltr, true)]!;
      final openRtl = ways[(TextDirection.rtl, true)]!;
      expect(openRtl, openLtr, reason: 'open, the same way in both');
      expect(const ['up', 'down'], contains(openLtr), reason: 'open, across');
      if (shutLtr == 'right' || shutLtr == 'left') {
        expect(shutLtr, 'right', reason: 'shut, the reading way');
        expect(shutRtl, 'left', reason: 'shut, the reading way');
        expect(openLtr, 'down', reason: 'open, down');
      } else {
        expect(const ['up', 'down'], contains(shutLtr));
        expect(shutRtl, shutLtr, reason: 'shut, the same way in both');
      }
    });
  }
}
