// The family's floor for marks that turn (right to left, a usability
// floor, not a style rule): an open tree row's or disclosure's chevron points
// down read either way, a shut one along the reading (> left to right, <
// right to left), a row that opens a page points along the reading too, and a
// select's arrow points the same way read either way, shut and open. Each
// mark's way is read from the pixels it draws (chevron_way.dart), so a turn
// put on after the mirror (a mirrored > turned a quarter is ^) fails.
// ignore_for_file: avoid_print
import 'package:civic_ui/civic_ui.dart';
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
      CivicApp(
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _key = ValueKey('part');

Widget _page(Widget part) => CivicScreen(
  body: Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(
      width: 420,
      child: KeyedSubtree(key: _key, child: part),
    ),
  ),
);

/// The way the mark on [label]'s line points: the first mark there that
/// points at all, or null when none does (a cell that fills, a plus).
Future<AxisDirection?> _wayBy(
  WidgetTester tester,
  String label,
  String what,
) async {
  final shot = await ChevronShot.take(tester);
  final line = tester.getRect(find.text(label).first);
  final marks = [
    for (final rect in marksUnder(tester, find.byKey(_key)))
      if ((rect.center.dy - line.center.dy).abs() < 16) rect,
  ];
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
  setUpAll(civicLoadFonts);

  for (final dir in TextDirection.values) {
    final along = dir == TextDirection.ltr
        ? AxisDirection.right
        : AxisDirection.left;
    group('marks point the right way (${dir.name})', () {
      testWidgets('a tree row, shut and open', (tester) async {
        final tree = RawTreeController<String>(
          roots: const ['Housing', 'Roads'],
          childrenOf: (node) =>
              node == 'Housing' ? const ['Repairs'] : const [],
        );
        addTearDown(tree.dispose);
        await _app(
          tester,
          _page(CivicTree<String>(controller: tree, labelOf: (n) => n)),
          direction: dir,
        );
        final shut = await _wayBy(tester, 'Housing', 'tree, shut, ${dir.name}');
        tree.expandAll();
        await tester.pumpAndSettle();
        final open = await _wayBy(tester, 'Housing', 'tree, open, ${dir.name}');
        _expectHinge(shut, open, along, 'tree, ${dir.name}');
      });

      testWidgets('a disclosure, shut and open', (tester) async {
        await _app(
          tester,
          _page(
            const CivicDetails(
              title: Text('Pantry'),
              child: Text('What a permit covers'),
            ),
          ),
          direction: dir,
        );
        final shut = await _wayBy(
          tester,
          'Pantry',
          'disclosure, shut, ${dir.name}',
        );
        await tester.tap(find.text('Pantry'));
        await tester.pumpAndSettle();
        final open = await _wayBy(
          tester,
          'Pantry',
          'disclosure, open, ${dir.name}',
        );
        _expectHinge(shut, open, along, 'disclosure, ${dir.name}');
      });

      testWidgets('an accordion section, shut and open', (tester) async {
        await _app(
          tester,
          _page(
            const CivicAccordion(
              sections: [
                CivicAccordionSection(title: 'Larder', child: Text('Shelves')),
              ],
            ),
          ),
          direction: dir,
        );
        // The section's mark stands beside its Show and Hide words, under
        // its title.
        final shut = await _wayBy(
          tester,
          'Show',
          'accordion, shut, ${dir.name}',
        );
        await tester.tap(find.text('Larder'));
        await tester.pumpAndSettle();
        final open = await _wayBy(
          tester,
          'Hide',
          'accordion, open, ${dir.name}',
        );
        _expectHinge(shut, open, along, 'accordion, ${dir.name}');
      });

      testWidgets('a row that opens a page', (tester) async {
        await _app(
          tester,
          _page(
            CivicListGroup(
              children: [
                CivicListRow(title: const Text('Settings'), onTap: () {}),
              ],
            ),
          ),
          direction: dir,
        );
        expect(await _wayBy(tester, 'Settings', 'row, ${dir.name}'), along);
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
          CivicSelect<String>(
            labelText: 'Sort',
            value: 'Newest',
            items: const [
              CivicSelectItem(value: 'Newest', label: 'Newest'),
              CivicSelectItem(value: 'Oldest', label: 'Oldest'),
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
      await tester.tap(find.text('Newest'));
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
