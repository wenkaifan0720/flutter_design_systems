import 'package:flutter/foundation.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// The page to show in a test, where the URL has none.
@visibleForTesting
String? debugGateMorePage;

/// More parts at fixed places for the first-touch gate, one phone screen a
/// page (`#/gate-more?p=forms`, `fields`, `dates`, `pickers`, `lists`): each
/// run is a cold load and its first action the part's first touch.
class GateMoreSheet extends StatefulWidget {
  const GateMoreSheet({super.key});

  @override
  State<GateMoreSheet> createState() => _GateMoreSheetState();
}

typedef _Row = ({String name, int hours});

class _Node {
  const _Node(this.name, [this.children = const []]);
  final String name;
  final List<_Node> children;
}

const _roots = [
  _Node('Northwind', [_Node('Brand refresh'), _Node('Annual report')]),
  _Node('Contoso', [_Node('Onboarding')]),
];

class _GateMoreSheetState extends State<GateMoreSheet> {
  static final _today = DateTime(2026, 12, 13);
  static final _first = DateTime(2026);
  static final _last = DateTime(2027, 12, 31);

  String get _page {
    if (debugGateMorePage case final page?) return page;
    final f = Uri.base.fragment;
    final q = f.indexOf('?');
    if (q < 0) return 'forms';
    for (final kv in f.substring(q + 1).split('&')) {
      if (kv.startsWith('p=')) return kv.substring(2);
    }
    return 'forms';
  }

  Set<String> _days = {'Mon'};
  Set<String> _remind = {'Mail'};
  String _round = '15 min';
  String? _client;
  double? _hours = 7.5;
  List<String> _tags = ['design'];
  List<String> _files = ['brief.pdf'];
  double _stars = 3;
  PolariscopeRangeValues _range = const PolariscopeRangeValues(0.25, 0.7);
  DateTime? _day = DateTime(2026, 12, 18);
  DateTime? _due = DateTime(2026, 12, 18);
  PolariscopeDateRange? _span;
  DateTime? _meet = DateTime(2026, 12, 16, 14, 30);
  PolariscopeTimeOfDay? _start = const PolariscopeTimeOfDay(hour: 9, minute: 0);
  DateTime? _born = DateTime(1990, 4, 12);
  double _weight = 72;
  double _volume = 40;
  Color _color = const Color(0xFF2F6FDE);
  List<int> _duration = const [1, 30];
  int _dot = 0;
  double _split = 0.5;
  final List<String> _steps = ['Draft', 'Review', 'Send'];
  final ScrollController _scroll = ScrollController();
  late final PolariscopeDataTableController<_Row> _table =
      PolariscopeDataTableController(
        rows: const [
          (name: 'Northwind', hours: 12),
          (name: 'Contoso', hours: 3),
          (name: 'Fabrikam', hours: 8),
        ],
        rowKey: (r) => r.name,
        columns: [
          PolariscopeDataColumn(
            id: 'name',
            label: 'Client',
            sortKey: (r) => r.name,
          ),
          PolariscopeDataColumn(
            id: 'hours',
            label: 'Hours',
            numeric: true,
            sortKey: (r) => r.hours,
          ),
        ],
      );
  late final PolariscopeTreeController<_Node> _tree = PolariscopeTreeController(
    roots: _roots,
    childrenOf: (n) => n.children,
  );

  @override
  void dispose() {
    _scroll.dispose();
    _table.dispose();
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (_page) {
          'fields' => _fields(),
          'dates' => _dates(),
          'pickers' => _pickers(),
          'lists' => _lists(),
          _ => _forms(),
        },
      ),
    ),
  );

  static const _gap = SizedBox(height: 14);

  List<Widget> _forms() => [
    PolariscopeToggleGroup<String>(
      semanticLabel: 'Days',
      options: const [
        PolariscopeToggleOption(value: 'Mon', label: 'Mon'),
        PolariscopeToggleOption(value: 'Tue', label: 'Tue'),
        PolariscopeToggleOption(value: 'Wed', label: 'Wed'),
      ],
      selected: _days,
      onSelectionChanged: (s) => setState(() => _days = s),
    ),
    _gap,
    Row(
      children: [
        PolariscopeSplitButton(
          label: 'Export',
          onPressed: () {},
          actions: [
            PolariscopeSplitAction(label: 'As CSV', onPressed: () {}),
            PolariscopeSplitAction(label: 'As PDF', onPressed: () {}),
          ],
        ),
        const SizedBox(width: 20),
        PolariscopeLink(onPressed: () {}, child: const Text('Billing terms')),
      ],
    ),
    _gap,
    PolariscopeCheckboxGroup<String>(
      legendText: 'Remind me by',
      direction: Axis.horizontal,
      options: const ['Mail', 'Text', 'Push'],
      labelOf: (v) => v,
      value: _remind,
      onChanged: (v) => setState(() => _remind = v),
    ),
    _gap,
    PolariscopeRadioGroup<String>(
      legendText: 'Round time to',
      direction: Axis.horizontal,
      options: const ['5 min', '15 min', '30 min'],
      labelOf: (v) => v,
      groupValue: _round,
      onChanged: (v) => setState(() => _round = v),
    ),
    _gap,
    const PolariscopeSearchField(hintText: 'Search tasks'),
    _gap,
    const PolariscopePasswordField(label: 'Password'),
    _gap,
    PolariscopeCombobox<String>(
      label: 'Client',
      hintText: 'Type to filter',
      options: const ['Open studio', 'Northwind', 'Lumen labs'],
      value: _client,
      displayStringForOption: (c) => c,
      onSelected: (c) => setState(() => _client = c),
    ),
  ];

  List<Widget> _fields() => [
    PolariscopeNumberField(
      label: 'Hours',
      value: _hours,
      min: 0,
      max: 24,
      step: 0.5,
      fractionDigits: 1,
      onChanged: (v) => setState(() => _hours = v),
    ),
    _gap,
    const PolariscopeOtpField(label: 'Sign-in code'),
    _gap,
    PolariscopeTagInput<String>(
      label: 'Tags',
      hintText: 'Add a tag',
      values: _tags,
      onCreate: (t) => t.trim().isEmpty ? null : t.trim(),
      onChanged: (v) => setState(() => _tags = v),
    ),
    _gap,
    PolariscopeFileUpload(
      buttonLabel: 'Add files',
      files: _files,
      onPressed: () => setState(() => _files = [..._files, 'more.pdf']),
      onRemoved: (i) => setState(() => _files = [..._files]..removeAt(i)),
    ),
    _gap,
    Row(
      children: [
        PolariscopeRating(
          value: _stars,
          semanticLabel: 'Rating',
          onChanged: (v) => setState(() => _stars = v),
        ),
      ],
    ),
    _gap,
    PolariscopeRangeSlider(
      values: _range,
      onChanged: (v) => setState(() => _range = v),
    ),
    _gap,
    const PolariscopeDisclosure(
      title: Text('Billing details'),
      child: Text('Invoices go out on the first of the month.'),
    ),
  ];

  List<Widget> _dates() => [
    PolariscopeCalendar(
      firstDate: _first,
      lastDate: _last,
      currentDate: _today,
      selectedDate: _day,
      onDateChanged: (d) => setState(() => _day = d),
    ),
    _gap,
    Row(
      children: [
        Expanded(
          child: PolariscopeDatePicker(
            label: 'Due',
            value: _due,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (d) => setState(() => _due = d),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PolariscopeTimeField(
            label: 'Starts at',
            value: _start,
            onChanged: (t) => setState(() => _start = t),
          ),
        ),
      ],
    ),
    _gap,
    Row(
      children: [
        Expanded(
          child: PolariscopeDateRangePicker(
            label: 'Period',
            value: _span,
            firstDate: _first,
            lastDate: _last,
            currentDate: _today,
            onChanged: (r) => setState(() => _span = r),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PolariscopeDateField(
            label: 'Born',
            value: _born,
            onChanged: (d) => setState(() => _born = d),
          ),
        ),
      ],
    ),
    _gap,
    PolariscopeDateTimePicker(
      label: 'Meeting',
      value: _meet,
      firstDate: _first,
      lastDate: _last,
      currentDate: _today,
      onChanged: (d) => setState(() => _meet = d),
    ),
  ];

  List<Widget> _pickers() => [
    PolariscopeRulerPicker(
      value: _weight,
      min: 30,
      max: 160,
      step: 0.5,
      majorEvery: 10,
      semanticLabel: 'Weight',
      onChanged: (v) => setState(() => _weight = v),
    ),
    _gap,
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PolariscopeDialPicker(
          value: _volume,
          size: 150,
          semanticLabel: 'Volume',
          onChanged: (v) => setState(() => _volume = v),
        ),
        SizedBox(
          width: 220,
          child: PolariscopeWheelPicker(
            semanticLabel: 'Duration',
            selection: _duration,
            onChanged: (s) => setState(() => _duration = s),
            columns: [
              PolariscopeWheelColumn(
                itemCount: 24,
                itemLabel: (i) => '$i h',
                semanticLabel: 'Hours',
              ),
              PolariscopeWheelColumn(
                itemCount: 60,
                itemLabel: (i) => '$i min',
                semanticLabel: 'Minutes',
              ),
            ],
          ),
        ),
      ],
    ),
    _gap,
    PolariscopeColorPicker(
      value: _color,
      onChanged: (c) => setState(() => _color = c),
    ),
  ];

  List<Widget> _lists() => [
    PolariscopeDataTable<_Row>(
      controller: _table,
      cellBuilder: (context, r, c) =>
          Text(c.id == 'name' ? r.name : '${r.hours}'),
    ),
    _gap,
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PolariscopeTree<_Node>(
            controller: _tree,
            labelOf: (n) => n.name,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PolariscopeReorderableList<String>(
            items: _steps,
            labelOf: (s) => s,
            onReorder: (from, to) => setState(() {
              final s = _steps.removeAt(from);
              _steps.insert(to, s);
            }),
          ),
        ),
      ],
    ),
    _gap,
    PolariscopeCard(
      padding: const EdgeInsets.all(4),
      child: PolariscopeSwipeActions(
        endActions: [
          PolariscopeSwipeAction(label: 'Archive', onPressed: () {}),
          PolariscopeSwipeAction(
            label: 'Delete',
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        child: const PolariscopeListTile(title: Text('Swipe me')),
      ),
    ),
    _gap,
    SizedBox(
      height: 150,
      child: PolariscopeCarousel(
        itemCount: 3,
        showControls: false,
        itemBuilder: (context, i) => ColoredBox(
          color: const [
            Color(0xFF4E6A8E),
            Color(0xFF8E744E),
            Color(0xFF5E7E5A),
          ][i],
        ),
      ),
    ),
    _gap,
    Row(
      children: [
        PolariscopePageDots(
          pageCount: 4,
          page: _dot,
          onPageChanged: (i) => setState(() => _dot = i),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 70,
            child: PolariscopeCard(
              padding: const EdgeInsets.all(4),
              child: PolariscopeSplitView(
                fraction: _split,
                onChanged: (f) => setState(() => _split = f),
                first: const SizedBox.expand(),
                second: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ],
    ),
    _gap,
    Expanded(
      child: PolariscopeScrollArea(
        controller: _scroll,
        alwaysShown: true,
        child: ListView.builder(
          controller: _scroll,
          itemCount: 30,
          itemExtent: 36,
          itemBuilder: (context, i) => Text('Entry ${i + 1}'),
        ),
      ),
    ),
  ];
}
