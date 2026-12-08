// What each collection does: the data table, the scroll area, the split
// view, the carousel, the list put in order by hand, the swipe row, pull to
// refresh and the tree.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';
import 'support/plain_page.dart';

typedef _Book = ({String title, int pages});

void main() {
  testWidgets('a data table sorts on its heading and chooses a row', (
    tester,
  ) async {
    final table = LacquerTableController<_Book>(
      rows: const [
        (title: 'Orlando', pages: 329),
        (title: 'Beloved', pages: 324),
        (title: 'Middlemarch', pages: 880),
      ],
      columns: [
        LacquerDataColumn(id: 'title', label: 'Title', sortKey: (b) => b.title),
        LacquerDataColumn(
          id: 'pages',
          label: 'Pages',
          numeric: true,
          sortKey: (b) => b.pages,
        ),
      ],
    );
    addTearDown(table.dispose);
    await pumpLacquer(
      tester,
      LacquerDataTable<_Book>(
        controller: table,
        cellBuilder: (context, b, column) =>
            Text(column == 'title' ? b.title : '${b.pages}'),
      ),
    );
    await tester.tap(find.text('TITLE'));
    await tester.pumpAndSettle();
    expect(table.pageRows.first.title, 'Beloved');
    expect(find.byIcon(LucideIcons.arrowUp), findsOneWidget);
    await tester.tap(find.text('Orlando'));
    await tester.pumpAndSettle();
    expect(table.selectedCount, 1);
  });

  testWidgets('a scroll area takes the keys once focused', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pumpLacquer(
      tester,
      SizedBox(
        height: 200,
        child: LacquerScrollArea(
          controller: scroll,
          semanticLabel: 'Notes',
          child: ListView(
            controller: scroll,
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('Note $i')),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('a split view moves its line with the arrows', (tester) async {
    final shares = <double>[];
    await pumpLacquer(
      tester,
      SizedBox(
        height: 200,
        child: LacquerSplitView(
          first: const Text('Shelves'),
          second: const Text('Poetry'),
          onChanged: shares.add,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(shares, isNotEmpty);
    expect(shares.last, greaterThan(0.5));
  });

  testWidgets('a carousel turns with its key', (tester) async {
    final turned = <int>[];
    await pumpLacquer(
      tester,
      LacquerCarousel(
        itemCount: 3,
        semanticLabel: 'Plates',
        onPageChanged: turned.add,
        itemBuilder: (context, i) =>
            Center(child: Text('LacquerPlate ${i + 1}')),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pumpAndSettle();
    expect(turned.last, 1);
  });

  testWidgets('a list put in order by hand has a grip on each row', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      LacquerReorderableList<String>(
        items: const ['Woolf', 'Rilke', 'Morrison'],
        onReorder: (from, to) {},
        labelOf: (s) => s,
        itemBuilder: (context, s) => Text(s),
      ),
    );
    expect(find.byIcon(LucideIcons.gripVertical), findsNWidgets(3));
  });

  testWidgets('a swipe row shows its action and the action runs', (
    tester,
  ) async {
    var removed = 0;
    await pumpLacquer(
      tester,
      LacquerSwipeRow(
        endActions: [
          LacquerSwipeAction(
            label: const Text('Remove'),
            isDestructiveAction: true,
            onPressed: () => removed++,
          ),
        ],
        child: const SizedBox(height: 56, child: Text('Orlando')),
      ),
    );
    await tester.drag(find.text('Orlando'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(removed, 1);
  });

  testWidgets('pull to refresh calls back once pulled past its mark', (
    tester,
  ) async {
    var refreshed = 0;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: lacquerPages,
        home: LacquerHost(
          child: LacquerPullToRefresh(
            onRefresh: () async => refreshed++,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 80, child: Text('Today'))],
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.text('Today'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });

  testWidgets('a tree opens a node on its chevron', (tester) async {
    final tree = LacquerTreeController<String>(
      roots: const ['Fiction'],
      childrenOf: (n) =>
          n == 'Fiction' ? const ['Orlando', 'Beloved'] : const [],
    );
    addTearDown(tree.dispose);
    await pumpLacquer(
      tester,
      LacquerTree<String>(
        controller: tree,
        labelOf: (n) => n,
        semanticLabel: 'Shelves',
      ),
    );
    expect(find.text('Orlando'), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.chevronDown));
    await tester.pumpAndSettle();
    expect(find.text('Orlando'), findsOneWidget);
  });
}
