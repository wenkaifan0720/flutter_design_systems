/// [FrostedDataTable]: records to sort, select and page through,
/// [FrostedDataGrid]: thousands of them, to add up, copy and change, and
/// [FrostedTreeView]: nested rows to open and close.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

typedef _File = ({String name, String kind, int kb});

const List<_File> _files = [
  (name: 'Brief', kind: 'Document', kb: 48),
  (name: 'Cover', kind: 'Image', kb: 2310),
  (name: 'Budget', kind: 'Sheet', kb: 96),
  (name: 'Interview', kind: 'Audio', kb: 18420),
  (name: 'Notes', kind: 'Document', kb: 12),
  (name: 'Plan', kind: 'Document', kb: 64),
  (name: 'Poster', kind: 'Image', kb: 5120),
  (name: 'Survey', kind: 'Sheet', kb: 210),
];

String _size(int kb) =>
    kb >= 1024 ? '${(kb / 1024).toStringAsFixed(1)} MB' : '$kb KB';

class _Folder {
  const _Folder(this.name, [this.children = const []]);

  final String name;
  final List<_Folder> children;
}

const _roots = [
  _Folder('Projects', [
    _Folder('Launch', [_Folder('Brief'), _Folder('Plan')]),
    _Folder('Research', [_Folder('Survey'), _Folder('Interview')]),
  ]),
  _Folder('Shared', [_Folder('Poster')]),
  _Folder('Notes'),
];

Widget kitDataDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Data',
  sections: [
    kitSection('Data table', children: [kitSpecimenDataTable()]),
    kitSection('Data grid', children: [kitSpecimenDataGrid()]),
    kitSection('Tree view', children: [kitSpecimenTreeView()]),
  ],
);

RawDataTableController<_File> _filesTable() => RawDataTableController<_File>(
  rows: _files,
  rowKey: (f) => f.name,
  pageSize: 5,
  columns: [
    RawDataColumn(id: 'name', label: 'Name', sortKey: (f) => f.name),
    RawDataColumn(id: 'kind', label: 'Kind', sortKey: (f) => f.kind),
    RawDataColumn(
      id: 'size',
      label: 'Size',
      numeric: true,
      sortKey: (f) => f.kb,
    ),
  ],
);

RawTreeController<_Folder> _folders() => RawTreeController<_Folder>(
  roots: _roots,
  childrenOf: (f) => f.children,
  expanded: [_roots.first],
);

/// Files to sort, select and page through, five a page.
Widget kitSpecimenDataTable() => KitOwned<RawDataTableController<_File>>(
  _filesTable,
  (rows) => FrostedDataTable<_File>(
    controller: rows,
    semanticLabel: 'Files',
    cellBuilder: (context, f, column) => Text(switch (column.id) {
      'name' => f.name,
      'kind' => f.kind,
      _ => _size(f.kb),
    }),
  ),
);

typedef _Payment = ({
  int id,
  DateTime day,
  String account,
  double amount,
  bool isChecked,
});

/// Years of payments, by their account: cells to copy, and a check to set.
Widget kitSpecimenDataGrid() => KitOwned<RawDataGridController<_Payment>>(
  _payments,
  (payments) => SizedBox(
    height: 420,
    child: FrostedDataGrid<_Payment>(
      controller: payments,
      semanticLabel: 'Payments',
      onRowsChanged: (changes) {
        final now = {
          for (final change in changes) change.after.id: change.after,
        };
        payments.rows = [
          for (final payment in payments.rows) now[payment.id] ?? payment,
        ];
      },
    ),
  ),
);

RawDataGridController<_Payment> _payments() => RawDataGridController<_Payment>(
  rows: [
    for (var i = 0; i < 4000; i++)
      (
        id: i,
        day: DateTime(2026, 10, 31 - i ~/ 4),
        account: const ['Everyday', 'Savings', 'Card'][i % 3],
        amount: (i * 377 % 9000 + 250) / 100,
        isChecked: i % 5 != 0,
      ),
  ],
  rowKey: (payment) => payment.id,
  groupBy: const ['account'],
  columns: [
    const RawDataGridColumn.selection(),
    RawDataGridColumn.date(
      id: 'day',
      label: 'Day',
      minWidth: 130,
      valueOf: (payment) => payment.day,
    ),
    RawDataGridColumn.text(
      id: 'account',
      label: 'Account',
      width: 130,
      valueOf: (payment) => payment.account,
    ),
    RawDataGridColumn.number(
      id: 'amount',
      label: 'Amount',
      width: 140,
      fractionDigits: 2,
      hasTotal: true,
      valueOf: (payment) => payment.amount,
    ),
    RawDataGridColumn.yesNo(
      id: 'checked',
      label: 'Checked',
      width: 110,
      valueOf: (payment) => payment.isChecked,
      withValue: (payment, isChecked) => (
        id: payment.id,
        day: payment.day,
        account: payment.account,
        amount: payment.amount,
        isChecked: isChecked,
      ),
    ),
  ],
);

/// Folders, the first open.
Widget kitSpecimenTreeView() => KitOwned<RawTreeController<_Folder>>(
  _folders,
  (nodes) => FrostedTreeView<_Folder>(
    controller: nodes,
    semanticLabel: 'Folders',
    labelOf: (f) => f.name,
    leadingOf: (f) =>
        Icon(f.children.isEmpty ? LucideIcons.file : LucideIcons.folder),
  ),
);
