// Chevrons point the same way in both reading directions where they turn up
// and down, and toward the reading direction where they point along the line
// (family check, RTL): a tree's closed row points along the line (right, or
// left right to left) and down when open; a disclosure and a split button's
// menu point down when closed and up when open, as Material's expansion tile
// does; a row that opens a page points along the line, and back points to
// where the line starts. Read from each chevron's drawn transform (the look's
// turn and any mirror included).
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// By code point: the look draws Lucide's glyphs on their 300 cut, at the same
// code points.
final _chevrons = <int, Offset>{
  LucideIcons.chevronDown.codePoint: const Offset(0, 1),
  LucideIcons.chevronUp.codePoint: const Offset(0, -1),
  LucideIcons.chevronLeft.codePoint: const Offset(-1, 0),
  LucideIcons.chevronRight.codePoint: const Offset(1, 0),
};

/// Where the first chevron inside [part] points on the screen.
String _points(WidgetTester tester, Finder part) {
  final icon = find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (w) => w is Icon && _chevrons.containsKey(w.icon?.codePoint),
        ),
      )
      .first;
  final base = _chevrons[tester.widget<Icon>(icon).icon!.codePoint]!;
  final box = tester.renderObject<RenderBox>(
    find.descendant(of: icon, matching: find.byType(RichText)),
  );
  final m = box.getTransformTo(null);
  final c = box.size.center(Offset.zero);
  final v =
      MatrixUtils.transformPoint(m, c + base * 10) -
      MatrixUtils.transformPoint(m, c);
  return v.dx.abs() > v.dy.abs()
      ? (v.dx > 0 ? 'right' : 'left')
      : (v.dy > 0 ? 'down' : 'up');
}

Future<void> _pump(WidgetTester tester, TextDirection dir, Widget child) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinimalApp(
      builder: (context, app) =>
          Directionality(textDirection: dir, child: app!),
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _rooms = <String, List<String>>{
  'Home': ['Kitchen'],
};

void main() {
  for (final dir in TextDirection.values) {
    final along = dir == TextDirection.ltr ? 'right' : 'left';
    final back = dir == TextDirection.ltr ? 'left' : 'right';

    for (final open in [false, true]) {
      testWidgets(
        'a tree row ${open ? 'open points down' : 'closed points along the line'}, ${dir.name}',
        (tester) async {
          await _pump(
            tester,
            dir,
            MinimalTreeView<String>(
              roots: const ['Home'],
              childrenOf: (n) => _rooms[n] ?? const [],
              labelOf: (n) => n,
              initiallyExpanded: open ? const ['Home'] : const [],
            ),
          );
          expect(
            _points(tester, find.byType(MinimalTreeView<String>)),
            open ? 'down' : along,
          );
        },
      );
    }

    testWidgets('a disclosure: closed down, open up, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        const MinimalDisclosure(
          title: Text('House rules'),
          child: Text('Quiet after ten'),
        ),
      );
      final part = find.byType(MinimalDisclosure);
      expect(_points(tester, part), 'down');
      await tester.tap(find.text('House rules'));
      await tester.pumpAndSettle();
      expect(_points(tester, part), 'up');
    });

    testWidgets("a split button's menu: closed down, open up, ${dir.name}", (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        Center(
          child: MinimalSplitButton(
            'Save',
            onPressed: () {},
            actions: [MinimalMenuItem('Save a copy', onPressed: () {})],
          ),
        ),
      );
      final part = find.byType(MinimalSplitButton);
      expect(_points(tester, part), 'down');
      await tester.tap(
        find.descendant(
          of: part,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Icon &&
                w.icon?.codePoint == LucideIcons.chevronDown.codePoint,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_points(tester, part), 'up');
    });

    testWidgets('a row that opens a page points along the line, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        MinimalListTile(
          title: const Text('Account'),
          chevron: true,
          onTap: () {},
        ),
      );
      expect(_points(tester, find.byType(MinimalListTile)), along);
    });

    testWidgets("a select's sheet row points along the line, ${dir.name}", (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        MinimalSelect<String>(
          labelText: 'Space',
          value: null,
          options: const [MinimalSelectOption('room', 'Room')],
          presentation: MinimalSelectPresentation.sheet,
          onChanged: (_) {},
        ),
      );
      expect(_points(tester, find.byType(MinimalSelect<String>)), along);
    });

    testWidgets('back points to where the line starts, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        Builder(
          builder: (context) => MinimalButton(
            onPressed: () => Navigator.of(context).push(
              PageRouteBuilder<void>(
                pageBuilder: (_, _, _) => const MinimalScaffold(
                  topBar: MinimalAppBar(title: 'Detail'),
                  body: SizedBox(height: 100),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(_points(tester, find.byType(MinimalAppBar)), back);
    });
  }
}
