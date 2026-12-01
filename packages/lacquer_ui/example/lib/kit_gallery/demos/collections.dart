/// Lacquer's collections: the data table, a scroll area, a split view, a
/// carousel, a reorderable list, a swipe row, pull to refresh and a tree.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The tables, lists and trees page.
Widget kitCollectionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Tables, lists and trees',
  sections: [
    const KitSection(title: 'Data table', children: [_Books()]),
    const KitSection(title: 'Scroll area', children: [_Chapters()]),
    const KitSection(
      title: 'Split view',
      note: 'Drag the brass handle, or focus it and use the arrow keys.',
      children: [
        SizedBox(
          height: 220,
          child: LacquerSplitView(
            semanticLabel: 'Shelves and books',
            first: Center(child: Text('Shelves')),
            second: Center(child: Text('Books')),
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Carousel',
      children: [
        LacquerCarousel(
          semanticLabel: 'Covers',
          itemCount: 4,
          itemBuilder: (context, i) => Center(
            child: Text(const ['Orlando', 'Beloved', 'Persuasion', 'Ariel'][i]),
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Reorder and swipe',
      children: [
        KitLive<List<String>>(
          initial: const ['Orlando', 'Beloved', 'Persuasion'],
          builder: (context, queue, set) => LacquerReorderableList<String>(
            items: queue,
            labelOf: (s) => s,
            onReorder: (from, to) {
              final next = [...queue];
              next.insert(to, next.removeAt(from));
              set(next);
            },
            itemBuilder: (context, s) => Text(s),
          ),
        ),
        LacquerSwipeRow(
          startActions: [
            LacquerSwipeAction(
              label: Text('Finished'),
              icon: const Icon(LucideIcons.check),
              onPressed: () {},
            ),
          ],
          endActions: [
            LacquerSwipeAction(
              label: Text('Remove'),
              icon: const Icon(LucideIcons.trash2),
              isDestructiveAction: true,
              onPressed: () {},
            ),
          ],
          child: const LacquerListTile(
            title: Text('Orlando'),
            subtitle: Text('Swipe either way'),
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Pull to refresh',
      children: [
        SizedBox(
          height: 220,
          child: LacquerPullToRefresh(
            onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
            child: ListView(
              children: const [
                LacquerListTile(title: Text('Orlando'), value: Text('62%')),
                LacquerListTile(title: Text('Beloved'), value: Text('18%')),
                LacquerListTile(title: Text('Persuasion'), value: Text('Done')),
              ],
            ),
          ),
        ),
      ],
    ),
    const KitSection(title: 'Tree', children: [_Shelves()]),
  ],
);

class _Book {
  const _Book(this.title, this.author, this.pages);

  final String title;
  final String author;
  final int pages;
}

class _Books extends StatefulWidget {
  const _Books();

  @override
  State<_Books> createState() => _BooksState();
}

class _BooksState extends State<_Books> {
  final _table = LacquerTableController<_Book>(
    rows: const [
      _Book('Orlando', 'Virginia Woolf', 333),
      _Book('Beloved', 'Toni Morrison', 324),
      _Book('Persuasion', 'Jane Austen', 249),
      _Book('Giovanni’s Room', 'James Baldwin', 169),
    ],
    rowKey: (b) => b.title,
    columns: [
      LacquerDataColumn(
        id: 'title',
        label: 'Book',
        sortKey: (b) => b.title,
        flex: 2,
      ),
      LacquerDataColumn(
        id: 'author',
        label: 'Author',
        sortKey: (b) => b.author,
        flex: 2,
      ),
      LacquerDataColumn(
        id: 'pages',
        label: 'Pages',
        sortKey: (b) => b.pages,
        numeric: true,
      ),
    ],
  );

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LacquerDataTable<_Book>(
    controller: _table,
    cellBuilder: (context, b, column) => Text(switch (column) {
      'title' => b.title,
      'author' => b.author,
      _ => '${b.pages}',
    }),
  );
}

class _Chapters extends StatefulWidget {
  const _Chapters();

  @override
  State<_Chapters> createState() => _ChaptersState();
}

class _ChaptersState extends State<_Chapters> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: LacquerScrollArea(
      controller: _scroll,
      semanticLabel: 'Chapters',
      child: ListView(
        controller: _scroll,
        children: [
          for (var i = 1; i <= 12; i++)
            LacquerListTile(title: Text('Chapter $i')),
        ],
      ),
    ),
  );
}

class _Shelf {
  const _Shelf(this.name, [this.children = const []]);

  final String name;
  final List<_Shelf> children;
}

class _Shelves extends StatefulWidget {
  const _Shelves();

  @override
  State<_Shelves> createState() => _ShelvesState();
}

class _ShelvesState extends State<_Shelves> {
  static const _roots = [
    _Shelf('Fiction', [_Shelf('Orlando'), _Shelf('Beloved')]),
    _Shelf('Poetry', [_Shelf('Ariel'), _Shelf('Leaves of Grass')]),
    _Shelf('Essays'),
  ];

  final _tree = LacquerTreeController<_Shelf>(
    roots: _roots,
    childrenOf: (s) => s.children,
    expanded: [_roots.first],
  );

  @override
  void dispose() {
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LacquerTree<_Shelf>(
    controller: _tree,
    semanticLabel: 'Shelves',
    labelOf: (s) => s.name,
    iconOf: (s) => Icon(
      s.children.isEmpty ? LucideIcons.bookOpen : LucideIcons.libraryBig,
    ),
  );
}
