// Family floor (large text): at 200% text a long label (about 40 characters)
// in a tree row, a list row, a menu item, a select's option and a tab is never cut mid-word with no ellipsis. It ellipsizes
// (the full label stays in semantics) or its row grows with the words. At a
// phone's width, left to right and right to left. Printed (LONGLABEL) for the
// READY.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _long = 'Quarterly planning notes for the studio';

/// The long label's paragraph: whole, wrapped onto more lines, or ellipsized
/// where its lines run out; never cut with no ellipsis, by its own box or by a
/// clip above it. The full label stays in semantics.
void _expectWhole(WidgetTester tester, Finder label, String where) {
  final p = tester.renderObject<RenderParagraph>(label);
  final width = p.size.width;
  final cutBelow = p.getMaxIntrinsicHeight(width) > p.size.height + 0.5;
  final cutAlong =
      !p.softWrap &&
      p.overflow != TextOverflow.ellipsis &&
      p.getMaxIntrinsicWidth(double.infinity) > width + 0.5;
  debugPrint(
    'LONGLABEL $where: ${p.size.width.toStringAsFixed(1)}x'
    '${p.size.height.toStringAsFixed(1)}, '
    '${p.didExceedMaxLines ? 'ellipsized (${p.overflow.name})' : 'whole'}',
  );
  expect(cutBelow, isFalse, reason: '$where: lines cut below the box');
  expect(cutAlong, isFalse, reason: '$where: cut along the line');
  if (p.didExceedMaxLines) {
    expect(
      p.overflow,
      TextOverflow.ellipsis,
      reason: '$where: its lines run out with no ellipsis',
    );
  }
  final rect = MatrixUtils.transformRect(
    p.getTransformTo(null),
    Offset.zero & p.size,
  );
  for (RenderObject? o = p.parent; o != null; o = o.parent) {
    if (o is RenderClipRect || o is RenderClipRRect || o is RenderClipPath) {
      final box = o as RenderBox;
      final clip = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      ).inflate(0.5);
      expect(
        clip.contains(rect.topLeft) && clip.contains(rect.bottomRight),
        isTrue,
        reason: '$where: a clip above it cuts it ($rect in $clip)',
      );
    }
  }
  expect(
    find.bySemanticsLabel(RegExp(RegExp.escape(_long))),
    findsWidgets,
    reason: '$where: the full label is heard',
  );
}

Future<void> _pump(WidgetTester tester, TextDirection dir, Widget part) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    NeumorphicApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: Directionality(textDirection: dir, child: app!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.all(16), child: part),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final dir in TextDirection.values) {
    testWidgets('a tree row, ${dir.name}', (tester) async {
      final tree = RawTreeController<String>(
        roots: const [_long],
        childrenOf: (_) => const [],
      );
      addTearDown(tree.dispose);
      await _pump(
        tester,
        dir,
        NeumorphicTreeView<String>(
          controller: tree,
          labelOf: (n) => n,
          semanticLabel: 'Notes',
        ),
      );
      _expectWhole(tester, find.text(_long), 'tree row ${dir.name}');
    });

    testWidgets('a list row, ${dir.name}', (tester) async {
      await _pump(
        tester,
        dir,
        NeumorphicListTile(title: const Text(_long), onPressed: () {}),
      );
      _expectWhole(tester, find.text(_long), 'list row ${dir.name}');
    });

    testWidgets('a menu item, ${dir.name}', (tester) async {
      await _pump(
        tester,
        dir,
        NeumorphicMenu<String>(
          items: const [
            NeumorphicMenuItem('notes', label: Text(_long)),
            NeumorphicMenuItem('plan', label: Text('Plan')),
          ],
          onSelected: (_) {},
        ),
      );
      _expectWhole(tester, find.text(_long), 'menu item ${dir.name}');
    });

    testWidgets("a select's option, ${dir.name}", (tester) async {
      await _pump(
        tester,
        dir,
        NeumorphicSelect<String>(
          labelText: 'Notes',
          options: const [
            NeumorphicMenuItem('notes', label: Text(_long)),
            NeumorphicMenuItem('plan', label: Text('Plan')),
          ],
          onChanged: (_) {},
        ),
      );
      await tester.tap(find.byType(NeumorphicSelect<String>));
      await tester.pumpAndSettle();
      _expectWhole(tester, find.text(_long).last, 'select option ${dir.name}');
    });

    testWidgets('a tab, ${dir.name}', (tester) async {
      await _pump(
        tester,
        dir,
        NeumorphicTabBar(
          tabs: const [Text(_long), Text('Plan')],
          onChanged: (_) {},
        ),
      );
      _expectWhole(tester, find.text(_long), 'tab ${dir.name}');
    });
  }
}
