// The family's right-to-left floor for chevrons (11-30, from studio's review): a part that turns its triangle to open
// points it down when open, either way round, and closed points it along the reading direction (▸ left to right, ◂
// right to left); a submenu's mark and a trail's separators point along the reading direction too, and a select's
// arrows stay up and down. Read from the drawn pixels, so a mirror laid over a turn (a ▸ turned a quarter after the
// mirror points up) shows here.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'gallery_support.dart' show loadBundledFonts;

/// The way each drawn triangle points, from its ink: a triangle's mass stands toward its base, away from its tip.
Future<List<AxisDirection>> _drawnMarks(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final ratio = tester.view.devicePixelRatio;
  late final int width;
  late final ByteData bytes;
  await tester.runAsync(() async {
    final image = await layer.toImage(view.paintBounds, pixelRatio: 1);
    try {
      width = image.width;
      bytes = (await image.toByteData())!;
    } finally {
      image.dispose();
    }
  });
  int pixel(int x, int y) => bytes.getUint32((y * width + x) * 4); // RGBA
  int distance(int a, int b) {
    var sum = 0;
    for (var shift = 8; shift < 32; shift += 8) {
      sum += (((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs();
    }
    return sum;
  }

  final ways = <AxisDirection>[];
  for (final element in find.byType(RetroDesktopTriangleMark).evaluate()) {
    final mark = element.widget as RetroDesktopTriangleMark;
    final box = element.renderObject! as RenderBox;
    if (!box.attached || !box.hasSize) continue;
    final centre = box.localToGlobal(box.size.center(Offset.zero)) * ratio;
    final half = mark.size * ratio / 2;
    final left = (centre.dx - half).floor(), top = (centre.dy - half).floor();
    final right = (centre.dx + half).ceil(), bottom = (centre.dy + half).ceil();
    final ground = pixel(left, top);
    var n = 0.0, sx = 0.0, sy = 0.0;
    var minX = right, maxX = left, minY = bottom, maxY = top;
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        if (distance(pixel(x, y), ground) < 96) continue;
        n++;
        sx += x;
        sy += y;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
    expect(n, greaterThan(4), reason: 'a triangle is drawn at $centre');
    final dx = (sx / n - (minX + maxX) / 2) / (maxX - minX + 1);
    final dy = (sy / n - (minY + maxY) / 2) / (maxY - minY + 1);
    ways.add(
      dx.abs() > dy.abs()
          ? (dx < 0 ? AxisDirection.right : AxisDirection.left)
          : (dy < 0 ? AxisDirection.down : AxisDirection.up),
    );
  }
  return ways;
}

class _Tree extends StatefulWidget {
  const _Tree({required this.open});
  final bool open;
  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  late final _tree = RawTreeController<String>(
    roots: const ['Letters'],
    childrenOf: (name) =>
        name == 'Letters' ? const ['Bills', 'Notes'] : const [],
  );

  @override
  void initState() {
    super.initState();
    if (widget.open) _tree.expand('Letters');
  }

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: RetroDesktopTreeView<String>(
      controller: _tree,
      labelOf: (name) => name,
    ),
  );
}

/// Each part, closed and open: the way its turning triangle should point.
final _turning = <String, Widget Function(bool open)>{
  'tree': (open) => _Tree(open: open),
  'disclosure': (open) => RetroDesktopDisclosure(
    title: const Text('Cut list'),
    expanded: open,
    onExpansionChanged: (_) {},
    child: const Text('18 parts'),
  ),
  'part head': (open) =>
      RetroDesktopPartHead(const Text('Next 12 hours'), isExpanded: open),
};

Widget _app(TextDirection direction, Widget part) => RetroDesktopApp(
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Shelf')),
      body: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(width: 420, child: part),
      ),
    ),
  ),
);

Future<void> _show(
  WidgetTester tester,
  TextDirection direction,
  Widget part,
) async {
  tester.view
    ..physicalSize = const Size(800, 600) * 4
    ..devicePixelRatio = 4;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(direction, part));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadBundledFonts);

  for (final direction in TextDirection.values) {
    final along = direction == TextDirection.rtl
        ? AxisDirection.left
        : AxisDirection.right;
    for (final MapEntry(key: name, value: part) in _turning.entries) {
      for (final open in [false, true]) {
        testWidgets(
          '$name ${open ? 'open' : 'closed'} ${direction.name}: its triangle points '
          '${open ? 'down' : 'along the reading direction'}',
          (tester) async {
            await _show(tester, direction, part(open));
            final ways = await _drawnMarks(tester);
            // ignore: avoid_print
            print(
              'CHEVRON ${direction.name} $name ${open ? 'open' : 'closed'}: ${ways.map((w) => w.name).join(' ')}',
            );
            expect(ways, isNotEmpty);
            expect(ways.first, open ? AxisDirection.down : along);
          },
        );
      }
    }

    testWidgets(
      'a trail ${direction.name}: its separators point along the reading direction',
      (tester) async {
        await _show(
          tester,
          direction,
          RetroDesktopBreadcrumb(
            items: [
              RetroDesktopBreadcrumbItem('Everything', onPressed: () {}),
              RetroDesktopBreadcrumbItem('Letters', onPressed: () {}),
              const RetroDesktopBreadcrumbItem('Bills'),
            ],
          ),
        );
        final ways = await _drawnMarks(tester);
        // ignore: avoid_print
        print(
          'CHEVRON ${direction.name} trail: ${ways.map((w) => w.name).join(' ')}',
        );
        expect(ways, [along, along]);
      },
    );

    testWidgets(
      'a submenu ${direction.name}: its mark points along the reading direction',
      (tester) async {
        await _show(
          tester,
          direction,
          RetroDesktopMenuBar(
            menus: [
              RawMenuEntry(
                label: 'File',
                children: [
                  RawMenuEntry(label: 'New', onPressed: () {}),
                  RawMenuEntry(
                    label: 'Open recent',
                    children: [RawMenuEntry(label: 'Bills', onPressed: () {})],
                  ),
                ],
              ),
            ],
          ),
        );
        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
        final ways = await _drawnMarks(tester);
        // ignore: avoid_print
        print(
          'CHEVRON ${direction.name} submenu: ${ways.map((w) => w.name).join(' ')}',
        );
        expect(ways, [along]);
      },
    );

    testWidgets('a popup button ${direction.name}: its arrows stay up and down', (
      tester,
    ) async {
      await _show(
        tester,
        direction,
        RetroDesktopPopupButton(const Text('Workshop'), onPressed: () {}),
      );
      final ways = await _drawnMarks(tester);
      // ignore: avoid_print
      print(
        'CHEVRON ${direction.name} popup: ${ways.map((w) => w.name).join(' ')}',
      );
      expect(ways, isNotEmpty);
      expect(ways, everyElement(isIn([AxisDirection.up, AxisDirection.down])));
    });
  }
}
