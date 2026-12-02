// The family's floor for marks that turn (right to left, a usability
// floor, not a style rule): an open tree row's or disclosure's chevron points
// down read either way, a shut one along the reading (> left to right, <
// right to left), a row that opens a page points along the reading too, and a
// select's arrow points the same way read either way, shut and open. Each
// mark's way is read from the pixels it draws (chevron_way.dart), so a turn
// put on after the mirror (a mirrored > turned a quarter is ^) fails.
// ignore_for_file: avoid_print
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chevron_way.dart';

Future<void> _app(
  WidgetTester tester,
  Widget home, {
  required TextDirection direction,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(900, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    chevronFramed(
      ComicApp(
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _key = ValueKey('part');

// Words as Comic letters them: a title in capitals.
Finder _words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

// The part stands clear of the page's corner art, so each crop holds the mark alone.
Widget _page(Widget part) => ComicScaffold(
  body: Padding(
    padding: const EdgeInsets.all(96),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: 420,
        child: KeyedSubtree(key: _key, child: part),
      ),
    ),
  ),
);

/// The way the mark on [label]'s line points: the first mark there that
/// points at all, or null when none does (a cell that fills, a plus).
Future<AxisDirection?> _wayBy(
  WidgetTester tester,
  String label,
  String what, {
  bool allowNone = false,
}) async {
  final shot = await ChevronShot.take(tester);
  final line = tester.getRect(_words(label).first);
  final marks = [
    for (final rect in marksUnder(tester, find.byKey(_key)))
      if ((rect.center.dy - line.center.dy).abs() < 16) rect,
  ];
  if (marks.isEmpty && allowNone) {
    print('chevron | $what | no mark');
    return null;
  }
  expect(marks, isNotEmpty, reason: '$what: no mark on "$label"\'s line');
  for (final rect in marks) {
    final way = shot.way(rect);
    if (way == null) continue;
    await shot.save(tester, rect, what.replaceAll(', ', '_'));
    print('chevron | $what | ${way.name}');
    return way;
  }
  await shot.save(tester, marks.first, what.replaceAll(', ', '_'));
  print('chevron | $what | no point (${marks.length} marks)');
  return null;
}

/// A tree row's or a disclosure's mark: shut, along the reading; open, down.
/// A mark that points neither way in either state (a plus that loses its
/// stroke) is not a chevron, and passes, as does one that points down shut
/// and up open, the same both ways.
void _expectHinge(
  AxisDirection? shut,
  AxisDirection? open,
  AxisDirection along,
  String what,
) {
  if (shut == null && open == null) {
    print('chevron | $what | not a chevron: no way in either state');
    return;
  }
  // Down while shut and up while open (Material's ExpansionTile's way) is the
  // same read either way: no mirror reaches it.
  if (shut == AxisDirection.down && open == AxisDirection.up) {
    print('chevron | $what | down shut, up open: the same read either way');
    return;
  }
  expect(shut, along, reason: '$what, shut');
  expect(open, AxisDirection.down, reason: '$what, open');
}

void main() {
  setUpAll(comicLoadFonts);

  for (final dir in TextDirection.values) {
    final along = dir == TextDirection.ltr
        ? AxisDirection.right
        : AxisDirection.left;
    group('marks point the right way (${dir.name})', () {
      testWidgets('a tree row, shut and open', (tester) async {
        final tree = RawTreeController<String>(
          roots: const ['Kitchen', 'Hall'],
          childrenOf: (node) => node == 'Kitchen' ? const ['Shelf'] : const [],
        );
        addTearDown(tree.dispose);
        await _app(
          tester,
          _page(ComicTreeView<String>(controller: tree, labelOf: (n) => n)),
          direction: dir,
        );
        final shut = await _wayBy(tester, 'Kitchen', 'tree, shut, ${dir.name}');
        tree.expandAll();
        await tester.pumpAndSettle();
        final open = await _wayBy(tester, 'Kitchen', 'tree, open, ${dir.name}');
        _expectHinge(shut, open, along, 'tree, ${dir.name}');
      });

      testWidgets('a disclosure, shut and open', (tester) async {
        await _app(
          tester,
          _page(
            const ComicDisclosure(title: Text('Pantry'), child: Text('Jars')),
          ),
          direction: dir,
        );
        final shut = await _wayBy(
          tester,
          'Pantry',
          'disclosure, shut, ${dir.name}',
        );
        await tester.tap(_words('Pantry').first);
        await tester.pumpAndSettle();
        final open = await _wayBy(
          tester,
          'Pantry',
          'disclosure, open, ${dir.name}',
        );
        _expectHinge(shut, open, along, 'disclosure, ${dir.name}');
      });

      testWidgets('a row that opens a page', (tester) async {
        await _app(
          tester,
          _page(
            ComicListSection(
              children: [
                ComicListTile(title: const Text('Settings'), onPressed: () {}),
              ],
            ),
          ),
          direction: dir,
        );
        // Comic marks no row that opens a page; a mark there would point along the reading.
        final way = await _wayBy(
          tester,
          'Settings',
          'row, ${dir.name}',
          allowNone: true,
        );
        if (way != null) expect(way, along);
      });
    });
  }

  testWidgets("a select's arrow points the same way read either way", (
    tester,
  ) async {
    final ways = <String, AxisDirection?>{};
    for (final dir in TextDirection.values) {
      await _app(
        tester,
        _page(
          ComicSelect<String>(
            labelText: 'Sort',
            value: 'Newest',
            options: const [
              ComicSelectOption('Newest', 'Newest'),
              ComicSelectOption('Oldest', 'Oldest'),
            ],
            onChanged: (_) {},
          ),
        ),
        direction: dir,
      );
      ways['shut ${dir.name}'] = await _wayBy(
        tester,
        'Newest',
        'select, shut, ${dir.name}',
      );
      await tester.tap(_words('Newest').first);
      await tester.pumpAndSettle();
      ways['open ${dir.name}'] = await _wayBy(
        tester,
        'Newest',
        'select, open, ${dir.name}',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    }
    expect(ways['shut rtl'], ways['shut ltr'], reason: 'shut: $ways');
    expect(ways['open rtl'], ways['open ltr'], reason: 'open: $ways');
  });
}
