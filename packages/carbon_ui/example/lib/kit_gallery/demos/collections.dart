import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The accordion, the data table, the data grid and the tree.
Widget kitCollectionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Accordion, table and tree',
  sections: const [_Accordion(), _Table(), _Grid(), _Tree()],
);

class _Accordion extends StatelessWidget {
  const _Accordion();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Accordion',
    note: "Carbon's accordion: a hairline between items, the chevron at the end turning as an item opens.",
    card: false,
    children: [
      CarbonAccordion(
        children: [
          CarbonDisclosure(
            title: Text('About this edition'),
            child: Text('First published in 1871, in eight parts.'),
          ),
          CarbonDisclosure(
            title: Text('Lending'),
            child: Text('Lent books come back to the shelf they left.'),
          ),
          CarbonDisclosure(
            title: Text('Notes'),
            child: Text('Notes stay with the book, page by page.'),
          ),
        ],
      ),
    ],
  );
}

class _Table extends StatefulWidget {
  const _Table();

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _books = CarbonTableController<Map<String, String>>(
    rows: const [
      {'title': 'The Salt Orchard', 'pages': '344'},
      {'title': 'Small Hours', 'pages': '212'},
      {'title': 'Paper Boats', 'pages': '198'},
      {'title': 'The Quiet Coast', 'pages': '402'},
    ],
    columns: [
      CarbonDataColumn(
        id: 'title',
        label: 'Title',
        sortKey: (b) => b['title']!,
        flex: 3,
      ),
      CarbonDataColumn(
        id: 'pages',
        label: 'Pages',
        numeric: true,
        sortKey: (b) => int.parse(b['pages']!),
      ),
    ],
  );

  @override
  void dispose() {
    _books.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Data table',
    note: "Carbon's data table: headings sort on a press, rows wash under the pointer and when chosen.",
    card: false,
    children: [
      CarbonDataTable<Map<String, String>>(
        controller: _books,
        cell: (book, column) => book[column] ?? '',
      ),
    ],
  );
}

class _Grid extends StatefulWidget {
  const _Grid();

  @override
  State<_Grid> createState() => _GridState();
}

class _GridState extends State<_Grid> {
  static const _branches = ['Harbour', 'Old town', 'Station'];

  final _loans = RawDataGridController<int>(
    rows: [for (var i = 0; i < 3000; i++) i],
    groupBy: const ['branch'],
    columns: [
      const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'card',
        label: 'Card',
        minWidth: 110,
        valueOf: (loan) => 'No. ${4100 + loan}',
      ),
      RawDataGridColumn.date(
        id: 'due',
        label: 'Due',
        width: 130,
        valueOf: (loan) => DateTime(2027, 1, 4 + loan % 20),
      ),
      RawDataGridColumn.text(
        id: 'branch',
        label: 'Branch',
        width: 120,
        valueOf: (loan) => _branches[loan * 5 % 7 % 3],
      ),
      RawDataGridColumn.number(
        id: 'books',
        label: 'Books',
        width: 90,
        hasTotal: true,
        valueOf: (loan) => loan % 4 + 1,
      ),
    ],
  );

  @override
  void dispose() {
    _loans.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Data grid',
    note: 'Thousands of rows: drag over cells, or tap one and pull its dots, and copy them into a spreadsheet.',
    card: false,
    children: [
      SizedBox(
        height: 360,
        child: CarbonDataGrid<int>(controller: _loans, semanticLabel: 'Loans'),
      ),
    ],
  );
}

class _Tree extends StatefulWidget {
  const _Tree();

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  static const _held = {
    'Fiction': ['The Salt Orchard', 'Small Hours'],
    'Poetry': ['Paper Boats'],
  };

  final _shelves = CarbonTreeController<String>(
    roots: const ['Fiction', 'Poetry', 'Lent out'],
    childrenOf: (shelf) => _held[shelf] ?? const [],
    expanded: const ['Fiction'],
  );

  @override
  void dispose() {
    _shelves.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Tree view',
    note: "Carbon's tree: each level indented, a chevron by each node that holds others.",
    children: [
      CarbonTree<String>(
        controller: _shelves,
        labelOf: (shelf) => shelf,
        semanticLabel: 'Shelves',
      ),
    ],
  );
}
