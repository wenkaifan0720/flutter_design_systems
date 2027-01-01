/// The table group's demo: records under their columns at width, and the
/// same records stacked as list items under the medium window class.
library;

import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../kit.dart';

/// The table group's demo, in [brightness].
Widget kitTableDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Table',
  sections: <Widget>[
    kitSection(
      'At width',
      children: <Widget>[_watering(RawWindowSizeClass.compact)],
    ),
    kitSection(
      'Stacked under 600',
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: kitSpecimenTable(),
          ),
        ),
      ],
    ),
    const _Data(),
    const _Hours(),
  ],
);

/// Four plants and their care, one row chosen, the figures tabular: ruled at
/// width, stacked on a phone.
Widget kitSpecimenTable() => ExpressiveTable(
  semanticLabel: 'Watering',
  columns: _columns,
  rows: _rows(),
);

/// The specimen's table, ruled from [stackBelow] wide.
Widget _watering(RawWindowSizeClass stackBelow) => ExpressiveTable(
  semanticLabel: 'Watering',
  stackBelow: stackBelow,
  columns: _columns,
  rows: _rows(),
);

const List<ExpressiveTableColumn> _columns = <ExpressiveTableColumn>[
  ExpressiveTableColumn(Text('Plant'), flex: 2),
  ExpressiveTableColumn(Text('Light')),
  ExpressiveTableColumn(Text('Water'), numeric: true),
];

List<ExpressiveTableRow> _rows() => <ExpressiveTableRow>[
  ExpressiveTableRow(const <Object>[
    'Fern',
    'Shade',
    '200 ml',
  ], onPressed: () {}),
  ExpressiveTableRow(
    const <Object>['Monstera', 'Bright', '350 ml'],
    onPressed: () {},
    selected: true,
  ),
  ExpressiveTableRow(const <Object>[
    'Cactus',
    'Sun',
    '50 ml',
  ], onPressed: () {}),
  ExpressiveTableRow(const <Object>[
    'Pothos',
    'Any',
    '150 ml',
  ], onPressed: () {}),
];

/// An order: its number, customer, state and total in cents.
typedef _Order = ({String id, String customer, String state, int cents});

const List<_Order> _orders = <_Order>[
  (id: '#4821', customer: 'Ada Okafor', state: 'Shipped', cents: 12840),
  (id: '#4822', customer: 'Ben Ito', state: 'Paid', cents: 4200),
  (id: '#4823', customer: 'Cleo Marsh', state: 'Refunded', cents: 1890),
  (id: '#4824', customer: 'Dev Patel', state: 'Shipped', cents: 31025),
  (id: '#4825', customer: 'Eli Romero', state: 'Paid', cents: 7610),
  (id: '#4826', customer: 'Fay Lund', state: 'Shipped', cents: 999),
  (id: '#4827', customer: 'Gus Abara', state: 'Paid', cents: 15400),
];

String _money(int cents) =>
    'USD ${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

RawDataTableController<_Order> _orderTable() => RawDataTableController<_Order>(
  rows: _orders,
  rowKey: (o) => o.id,
  pageSize: 5,
  columns: <RawDataColumn<_Order>>[
    RawDataColumn<_Order>(id: 'id', label: 'Order', sortKey: (o) => o.id),
    RawDataColumn<_Order>(
      id: 'customer',
      label: 'Customer',
      sortKey: (o) => o.customer,
    ),
    const RawDataColumn<_Order>(id: 'state', label: 'State'),
    RawDataColumn<_Order>(
      id: 'total',
      label: 'Total',
      numeric: true,
      sortKey: (o) => o.cents,
    ),
  ],
);

const Map<String, int> _orderFlex = <String, int>{'customer': 2};

Widget _orderCell(
  BuildContext context,
  _Order o,
  RawDataColumn<_Order> column,
) => Text(switch (column.id) {
  'id' => o.id,
  'customer' => o.customer,
  'state' => o.state,
  _ => _money(o.cents),
});

class _Data extends StatefulWidget {
  const _Data();

  @override
  State<_Data> createState() => _DataState();
}

class _DataState extends State<_Data> {
  // Sorted by order from the start, so the sort arrow the caption names
  // shows (unsorted, a column only keeps its room).
  late final RawDataTableController<_Order> _table = _orderTable()..sort('id');

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => kitSection(
    'Data table · sort, select and page',
    children: <Widget>[
      ExpressiveDataTable<_Order>(
        controller: _table,
        columnFlex: _orderFlex,
        cellBuilder: _orderCell,
      ),
    ],
  );
}

/// Work that was done: for whom, what, how long and whether it has been billed.
typedef _Work = ({
  int id,
  String client,
  String task,
  double hours,
  bool isBilled,
});

const List<String> _clients = <String>['Ada Okafor', 'Ben Ito', 'Cleo Marsh'];
const List<String> _tasks = <String>['Prune', 'Repot', 'Water', 'Feed'];

/// Hundreds of rows in groups, with cells that can be changed.
class _Hours extends StatefulWidget {
  const _Hours();

  @override
  State<_Hours> createState() => _HoursState();
}

class _HoursState extends State<_Hours> {
  late final RawDataGridController<_Work> _work = RawDataGridController<_Work>(
    rows: <_Work>[
      for (var i = 0; i < 300; i++)
        (
          id: i,
          client: _clients[i * 5 % 7 % 3],
          task: _tasks[i % 4],
          hours: (i * 7 % 15 + 1) / 4,
          isBilled: i % 4 == 0,
        ),
    ],
    rowKey: (work) => work.id,
    groupBy: const <String>['client'],
    columns: <RawDataGridColumn<_Work>>[
      const RawDataGridColumn<_Work>.selection(),
      RawDataGridColumn<_Work>.text(
        id: 'task',
        label: 'Task',
        minWidth: 120,
        valueOf: (work) => work.task,
      ),
      RawDataGridColumn<_Work>.text(
        id: 'client',
        label: 'Client',
        width: 140,
        valueOf: (work) => work.client,
      ),
      RawDataGridColumn<_Work>.number(
        id: 'hours',
        label: 'Hours',
        width: 112,
        fractionDigits: 2,
        hasTotal: true,
        valueOf: (work) => work.hours,
        withValue: (work, hours) => (
          id: work.id,
          client: work.client,
          task: work.task,
          hours: hours?.toDouble() ?? 0,
          isBilled: work.isBilled,
        ),
      ),
      RawDataGridColumn<_Work>.yesNo(
        id: 'billed',
        label: 'Billed',
        width: 112,
        valueOf: (work) => work.isBilled,
        withValue: (work, isBilled) => (
          id: work.id,
          client: work.client,
          task: work.task,
          hours: work.hours,
          isBilled: isBilled,
        ),
      ),
    ],
  );

  @override
  void dispose() {
    _work.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => kitSection(
    'Data grid · select, change and add up cells',
    children: <Widget>[
      SizedBox(
        height: 420,
        child: ExpressiveDataGrid<_Work>(
          controller: _work,
          semanticLabel: 'Hours',
          onRowsChanged: (changes) {
            final now = <int, _Work>{
              for (final change in changes) change.after.id: change.after,
            };
            _work.rows = <_Work>[
              for (final work in _work.rows) now[work.id] ?? work,
            ];
          },
        ),
      ),
    ],
  );
}

/// Five orders sorted by total, two chosen.
Widget kitSpecimenDataTableOrders() => const _ChosenOrders();

/// [kitSpecimenDataTableOrders]'s table, which owns its controller and
/// disposes it.
class _ChosenOrders extends StatefulWidget {
  const _ChosenOrders();

  @override
  State<_ChosenOrders> createState() => _ChosenOrdersState();
}

class _ChosenOrdersState extends State<_ChosenOrders> {
  late final RawDataTableController<_Order> _table = _orderTable()
    ..sort('total')
    ..toggle(_orders[0])
    ..toggle(_orders[3]);

  @override
  void dispose() {
    _table.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExpressiveDataTable<_Order>(
    controller: _table,
    columnFlex: _orderFlex,
    cellBuilder: _orderCell,
  );
}
