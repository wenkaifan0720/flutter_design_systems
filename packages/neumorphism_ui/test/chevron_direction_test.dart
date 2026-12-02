// Chevrons point the same way in both reading directions where they turn up and down, and toward the reading
// direction where they point along the line (family check, RTL): a tree's closed row points along the line (right, or
// left right to left) and down when open; a disclosure, a select and a split button's menu point down when closed and
// up when open, as Material's expansion tile does; a submenu row points along the line, and back points to where the
// line starts. Read from each chevron's drawn transform (the look's turn and any mirror included).
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/panel.dart';

final _chevrons = <IconData, Offset>{
  NeumorphicGlyphs.chevronDown: const Offset(0, 1),
  NeumorphicGlyphs.chevronUp: const Offset(0, -1),
  NeumorphicGlyphs.chevronLeft: const Offset(-1, 0),
  NeumorphicGlyphs.chevronRight: const Offset(1, 0),
};

/// Where the first chevron inside [part] points on the screen.
String _points(WidgetTester tester, Finder part) {
  final icon = find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (w) => w is Icon && _chevrons.containsKey(w.icon),
        ),
      )
      .first;
  final base = _chevrons[tester.widget<Icon>(icon).icon]!;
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
    NeumorphicApp(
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

void main() {
  for (final dir in TextDirection.values) {
    final along = dir == TextDirection.ltr ? 'right' : 'left';
    final back = dir == TextDirection.ltr ? 'left' : 'right';

    testWidgets('a tree: closed along the line, open down, ${dir.name}', (
      tester,
    ) async {
      final tree = RawTreeController<String>(
        roots: const ['Home'],
        childrenOf: (n) => n == 'Home' ? const ['Kitchen'] : const [],
      );
      addTearDown(tree.dispose);
      await _pump(
        tester,
        dir,
        NeumorphicTreeView<String>(
          controller: tree,
          labelOf: (n) => n,
          semanticLabel: 'Rooms',
        ),
      );
      final part = find.byType(NeumorphicTreeView<String>);
      expect(_points(tester, part), along);
      tree.expand('Home');
      await tester.pumpAndSettle();
      expect(_points(tester, part), 'down');
    });

    testWidgets('a disclosure: closed down, open up, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        const NeumorphicDisclosure(
          title: Text('House rules'),
          child: Text('Quiet after ten'),
        ),
      );
      final part = find.byType(NeumorphicDisclosure);
      expect(_points(tester, part), 'down');
      await tester.tap(find.text('House rules'));
      await tester.pumpAndSettle();
      expect(_points(tester, part), 'up');
    });

    testWidgets('a select: closed down, open up, ${dir.name}', (tester) async {
      await _pump(
        tester,
        dir,
        NeumorphicSelect<String>(
          labelText: 'Space',
          options: const [NeumorphicMenuItem('room', label: Text('Room'))],
          onChanged: (_) {},
        ),
      );
      final part = find.byType(NeumorphicSelect<String>);
      expect(_points(tester, part), 'down');
      await tester.tap(part);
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
          child: NeumorphicSplitButton(
            label: const Text('Save'),
            onPressed: () {},
            actions: [
              NeumorphicSplitAction(
                label: const Text('Save a copy'),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final part = find.byType(NeumorphicSplitButton);
      expect(_points(tester, part), 'down');
      await tester.tap(
        find.descendant(
          of: part,
          matching: find.byWidgetPredicate(
            (w) => w is Icon && w.icon == NeumorphicGlyphs.chevronDown,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_points(tester, part), 'up');
    });

    testWidgets('a submenu row points along the line, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        const NeumorphicPanelRow(
          label: Text('Share'),
          states: <WidgetState>{},
          submenu: true,
        ),
      );
      expect(_points(tester, find.byType(NeumorphicPanelRow)), along);
    });

    testWidgets('back points to where the line starts, ${dir.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        dir,
        Center(child: NeumorphicBackButton(onPressed: () {})),
      );
      expect(_points(tester, find.byType(NeumorphicBackButton)), back);
    });
  }
}
