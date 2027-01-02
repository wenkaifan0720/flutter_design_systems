/// A specimen of each of Terminal's parts, by the name the looks share for it: what the gallery's pages show
/// ([kitParts]).
library;

import 'package:terminal_ui/terminal_parts.dart';

/// Each part's specimen, by its row's name.
const Map<String, WidgetBuilder> kitSpecimens = {
  'Button': _button,
  'IconButton': _iconButton,
  'ButtonGroup': _buttonGroup,
  'ToggleGroup': _toggleGroup,
  'SplitButton': _splitButton,
  'Link': _link,
  'Kbd': _kbd,
  'TextField': _textField,
  'TextArea': _textArea,
  'SearchField': _searchField,
  'PasswordField': _passwordField,
  'InputGroup': _inputGroup,
  'InputOtp': _inputOtp,
  'NumberField': _numberField,
  'Select': _select,
  'Combobox': _combobox,
  'MultiSelect': _multiSelect,
  'Checkbox': _checkbox,
  'RadioGroup': _radioGroup,
  'Switch': _switch,
  'Slider': _slider,
  'RangeSlider': _rangeSlider,
  'SegmentedButton': _segmented,
  'Chip': _chip,
  'Rating': _rating,
  'FileUpload': _fileUpload,
  'DatePicker': _datePicker,
  'DateRangePicker': _dateRangePicker,
  'MonthPicker': _monthPicker,
  'TimeRangePicker': _timeRangePicker,
  'TimePicker': _timePicker,
  'Calendar': _calendar,
  'ColorPicker': _colorPicker,
  'FormField': _formField,
  'AppBar': _appBar,
  'NavigationBar': _navigationBar,
  'NavigationRail': _navigationRail,
  'NavigationDrawer': _sideBar,
  'TabBar': _tabBar,
  'Breadcrumb': _breadcrumb,
  'Contents': _contents,
  'Pagination': _pagination,
  'StepProgress': _steps,
  'PageDots': _pageDots,
  'MenuBar': _menuBar,
  'Command': _command,
  'Scaffold': _scaffold,
  'Card': _card,
  'ListTile': _listTile,
  'ListSection': _listSection,
  'SectionHeader': _sectionHeader,
  'Disclosure': _disclosure,
  'Table': _table,
  'DataTable': _dataTable,
  'DataGrid': _dataGrid,
  'Divider': _divider,
  'ScrollArea': _scrollArea,
  'Resizable': _resizable,
  'ReorderableListView': _reorderable,
  'RefreshIndicator': _refresh,
  'TreeView': _tree,
  'Timeline': _timeline,
  'Avatar': _avatar,
  'AvatarGroup': _avatarGroup,
  'Badge': _badge,
  'Tag': _tag,
  'Media': _media,
  'EmptyState': _emptyState,
  'DescriptionList': _descriptionList,
  'Dialog': _dialog,
  'BottomSheet': _bottomSheet,
  'Sheet': _sideSheet,
  'ActionSheet': _actionSheet,
  'Popover': _popover,
  'HoverCard': _hoverCard,
  'Tooltip': _tooltip,
  'Menu': _menu,
  'SnackBar': _snackBar,
  'Banner': _banner,
  'LinearProgressIndicator': _progress,
  'CircularProgressIndicator': _spinner,
  'Skeleton': _skeleton,
  'StatusView': _statusView,
  'Meter': _meter,
  'LineChart': _lineChart,
  'BarChart': _barChart,
  'AreaChart': _areaChart,
  'Sparkline': _sparkline,
};

void _noop() {}

List<T> _moved<T>(List<T> list, int from, int to) {
  final next = [...list];
  final item = next.removeAt(from);
  return next..insert(to, item);
}

/// A value a specimen changes, held while it shows.
class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (v) => setState(() => _value = v));
}

/// A controller a specimen needs, made when it shows and disposed after.
class _Held<C extends ChangeNotifier> extends StatefulWidget {
  const _Held(this.create, this.builder);

  final C Function() create;
  final Widget Function(BuildContext context, C controller) builder;

  @override
  State<_Held<C>> createState() => _HeldState<C>();
}

class _HeldState<C extends ChangeNotifier> extends State<_Held<C>> {
  late final C _c = widget.create();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _c);
}

const _places = [
  TermNavigationDestination(label: Text('runs'), glyph: Text('#')),
  TermNavigationDestination(label: Text('deploys'), glyph: Text('↑')),
  TermNavigationDestination(label: Text('config'), glyph: Text('=')),
];

// Actions

Widget _button(BuildContext context) => const TermButtonGroup(
  children: [
    TermButton(label: Text('cancel'), onPressed: _noop),
    TermButton.filled(label: Text('deploy'), onPressed: _noop),
    TermButton(
      label: Text('delete'),
      isDestructiveAction: true,
      onPressed: _noop,
    ),
    TermButton(label: Text('disabled')),
  ],
);

Widget _iconButton(BuildContext context) => const TermButtonGroup(
  children: [
    TermIconButton(glyph: Text('r'), semanticLabel: 'rerun', onPressed: _noop),
    TermIconButton(glyph: Text('⋯'), semanticLabel: 'more', onPressed: _noop),
  ],
);

Widget _buttonGroup(BuildContext context) => const TermButtonGroup(
  semanticLabel: 'run',
  children: [
    TermButton(label: Text('rerun'), onPressed: _noop),
    TermButton(label: Text('cancel run'), onPressed: _noop),
    TermButton(label: Text('logs'), onPressed: _noop),
  ],
);

Widget _toggleGroup(BuildContext context) => _Live<Set<String>>(
  const {'build', 'test'},
  (context, v, set) => TermToggleGroup<String>(
    options: const ['build', 'test', 'deploy'],
    selected: v,
    multiSelectionEnabled: true,
    emptySelectionAllowed: true,
    labelOf: (s) => s,
    semanticLabel: 'stages',
    onSelectionChanged: set,
  ),
);

Widget _splitButton(BuildContext context) => const TermSplitButton(
  label: Text('deploy'),
  filled: true,
  onPressed: _noop,
  actions: [
    RawSplitAction(label: 'deploy to staging', onPressed: _noop),
    RawSplitAction(label: 'deploy to production', onPressed: _noop),
  ],
);

Widget _link(BuildContext context) =>
    const TermLink(label: Text('view the full log'), onPressed: _noop);

Widget _kbd(BuildContext context) => Wrap(
  spacing: context.termGrid.cellWidth,
  children: const [TermKey('^K'), TermKey('⏎'), TermKey('g h')],
);

// Inputs

Widget _textField(BuildContext context) =>
    const TermTextField(labelText: 'branch', hintText: 'main');

Widget _textArea(BuildContext context) => const TermTextField(
  labelText: 'release notes',
  hintText: 'what changed',
  lines: 4,
);

Widget _searchField(BuildContext context) =>
    const TermTextField(prompt: Text('/'), hintText: 'search runs');

Widget _passwordField(BuildContext context) =>
    const TermPasswordField(labelText: 'deploy token');

Widget _inputGroup(BuildContext context) => const TermTextField(
  labelText: 'preview url',
  prefixText: 'https://',
  suffixText: '.slipway.dev',
);

Widget _inputOtp(BuildContext context) => const TermOtpField();

Widget _numberField(BuildContext context) => _Live<int>(
  3,
  (context, v, set) => TermNumberField(
    value: v,
    onChanged: set,
    semanticLabel: 'replicas',
    min: 1,
    max: 9,
    unit: 'replicas',
  ),
);

Widget _select(BuildContext context) => _Live<String>(
  'staging',
  (context, v, set) => TermSelect<String>(
    labelText: 'environment',
    value: v,
    onChanged: set,
    items: const [
      TermSelectItem(value: 'staging', label: 'staging'),
      TermSelectItem(value: 'production', label: 'production'),
      TermSelectItem(value: 'preview', label: 'preview'),
    ],
  ),
);

Widget _combobox(BuildContext context) => const TermCombobox<String>(
  labelText: 'branch',
  hintText: 'type to filter',
  options: ['main', 'release/2.4', 'fix/cache-key', 'feat/desk'],
);

Widget _multiSelect(BuildContext context) => _Live<List<String>>(
  const ['api'],
  (context, v, set) => TermTagInput<String>(
    labelText: 'services',
    values: v,
    onChanged: set,
    options: const ['api', 'web', 'worker', 'cron'],
  ),
);

Widget _checkbox(BuildContext context) => _Live<bool?>(
  true,
  (context, v, set) => TermCheckbox(
    value: v,
    onChanged: set,
    label: const Text('run the tests first'),
  ),
);

// One Tab stop, the arrows choosing: the radios grouped at the owner of
// their choice.
Widget _radioGroup(BuildContext context) => _Live<String?>(
  'rolling',
  (context, v, set) => RadioGroup<String>(
    groupValue: v,
    onChanged: set,
    child: RawRadioGroupTraversal<String>(
      child: Semantics(
        label: 'strategy',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final s in const ['rolling', 'blue-green', 'all at once'])
              TermRadio<String>(value: s, label: Text(s)),
          ],
        ),
      ),
    ),
  ),
);

Widget _switch(BuildContext context) => _Live<bool>(
  true,
  (context, v, set) => TermSwitch(
    value: v,
    onChanged: set,
    label: const Text('deploy on merge'),
  ),
);

Widget _slider(BuildContext context) => _Live<double>(
  0.4,
  (context, v, set) => TermSlider(
    value: v,
    onChanged: set,
    divisions: 10,
    semanticLabel: 'traffic to canary',
  ),
);

Widget _rangeSlider(BuildContext context) => _Live<RawRangeValues>(
  const RawRangeValues(9, 17),
  (context, v, set) => TermRangeSlider(
    values: v,
    onChanged: set,
    min: 0,
    max: 24,
    divisions: 24,
    startLabel: 'from',
    endLabel: 'to',
  ),
);

Widget _rating(BuildContext context) => _Live<int>(
  3,
  (context, v, set) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TermRating(
        value: v,
        onChanged: set,
        semanticLabel: 'how did the deploy go',
      ),
      const TermRating(
        value: 4,
        onChanged: null,
        semanticLabel: 'the team rated it',
      ),
    ],
  ),
);

Widget _segmented(BuildContext context) => _Live<Set<String>>(
  const {'day'},
  (context, v, set) => TermToggleGroup<String>(
    options: const ['day', 'week', 'month'],
    selected: v,
    labelOf: (s) => s,
    semanticLabel: 'period',
    onSelectionChanged: set,
  ),
);

Widget _chip(BuildContext context) => _Live<bool>(
  true,
  (context, v, set) => Wrap(
    spacing: context.termGrid.cellWidth,
    children: [
      TermChip(label: const Text('failed'), selected: v, onSelected: set),
      TermChip(
        label: const Text('mine'),
        selected: !v,
        onSelected: (x) => set(!x),
      ),
    ],
  ),
);

Widget _fileUpload(BuildContext context) => _Live<List<String>>(
  const ['build.log'],
  (context, v, set) => TermFileField(
    labelText: 'attach logs',
    files: v,
    onBrowse: () => set([...v, 'trace-${v.length}.txt']),
    onRemoved: (i) => set([...v]..removeAt(i)),
  ),
);

final _first = DateTime(2026);
final _last = DateTime(2027, 12, 31);

Widget _datePicker(BuildContext context) => _Live<DateTime?>(
  DateTime(2026, 11, 14),
  (context, v, set) => TermDatePicker(
    labelText: 'release on',
    value: v,
    onChanged: set,
    firstDate: _first,
    lastDate: _last,
  ),
);

Widget _dateRangePicker(BuildContext context) => _Live<RawDateRange?>(
  RawDateRange(DateTime(2026, 11, 9), DateTime(2026, 11, 14)),
  (context, v, set) => TermDateRangePicker(
    labelText: 'runs between',
    value: v,
    onChanged: set,
    firstDate: _first,
    lastDate: _last,
  ),
);

Widget _monthPicker(BuildContext context) => _Live<DateTime>(
  DateTime(2026, 11),
  (context, v, set) => TermDatePicker(
    labelText: 'usage of',
    unit: RawCalendarUnit.month,
    value: v,
    onChanged: set,
    firstDate: _first,
    lastDate: _last,
  ),
);

Widget _timeRangePicker(BuildContext context) => _Live<RawTimeRange?>(
  const RawTimeRange(
    RawTimeOfDay(hour: 22, minute: 0),
    RawTimeOfDay(hour: 6, minute: 0),
  ),
  (context, v, set) => TermTimeRangePicker(
    labelText: 'maintenance window',
    value: v,
    onChanged: set,
  ),
);

Widget _timePicker(BuildContext context) => _Live<TermTime?>(
  const TermTime(hour: 9, minute: 30),
  (context, v, set) =>
      TermTimeField(labelText: 'nightly build at', value: v, onChanged: set),
);

Widget _calendar(BuildContext context) => _Held<RawCalendarController>(
  () => RawCalendarController(
    firstDate: DateTime(2026),
    lastDate: DateTime(2027, 12, 31),
    selectedDate: DateTime(2026, 11, 14),
    currentDate: DateTime(2026, 11, 14),
  ),
  (context, c) => TermCalendar(controller: c),
);

Widget _colorPicker(BuildContext context) => _Held<RawColorController>(
  () => RawColorController(const Color(0xFF3FB8C9)),
  (context, c) => TermColorPicker(controller: c, lines: 6),
);

Widget _formField(BuildContext context) => const TermTextField(
  labelText: 'service name',
  helperText: 'lower case, a-z and -',
  errorText: 'no spaces in a service name',
);

// Navigation

Widget _appBar(BuildContext context) => const TermTopBar(
  title: Text('slipway'),
  subtitle: Text('~/atlas-api'),
  actions: [TermButton.filled(label: Text('deploy'), onPressed: _noop)],
);

Widget _navigationBar(BuildContext context) => _Live<int>(
  0,
  (context, v, set) => TermNavigationBar(
    destinations: _places,
    selectedIndex: v,
    onDestinationSelected: set,
  ),
);

Widget _navigationRail(BuildContext context) => _Live<int>(
  0,
  (context, v, set) => SizedBox(
    height: 200,
    child: TermNavigationRail(
      destinations: _places,
      selectedIndex: v,
      onDestinationSelected: set,
    ),
  ),
);

Widget _sideBar(BuildContext context) => _Live<int>(
  0,
  (context, v, set) => SizedBox(
    height: 200,
    width: 260,
    child: TermSideBar(
      title: const Text('atlas-api'),
      destinations: _places,
      selectedIndex: v,
      onDestinationSelected: set,
    ),
  ),
);

Widget _tabBar(BuildContext context) => _Live<int>(
  0,
  (context, v, set) => TermTabBar(
    tabs: const [Text('steps'), Text('log'), Text('env')],
    selectedIndex: v,
    onTap: set,
  ),
);

Widget _breadcrumb(BuildContext context) => const TermBreadcrumb(
  crumbs: [
    (label: '~', onPressed: _noop),
    (label: 'atlas-api', onPressed: _noop),
    (label: 'runs', onPressed: _noop),
    (label: '#1482', onPressed: null),
  ],
);

Widget _contents(BuildContext context) => const _Contents();

Widget _pagination(BuildContext context) => _Live<int>(
  5,
  (context, v, set) => TermPagination(page: v, pageCount: 21, onChanged: set),
);

Widget _steps(BuildContext context) => const TermSteps(
  steps: [
    (label: 'source', state: TermStepState.done),
    (label: 'build', state: TermStepState.done),
    (label: 'test', state: TermStepState.current),
    (label: 'deploy', state: TermStepState.upcoming),
  ],
);

Widget _pageDots(BuildContext context) => _Live<int>(
  1,
  (context, v, set) => TermPageDots(count: 5, index: v, onChanged: set),
);

Widget _menuBar(BuildContext context) => const TermMenuBar(
  menus: [
    RawMenuEntry(
      label: 'run',
      children: [
        RawMenuEntry(label: 'rerun', shortcut: 'R', onPressed: _noop),
        RawMenuEntry(label: 'cancel', shortcut: '^C', onPressed: _noop),
        RawMenuEntry.divider(),
        RawMenuEntry(
          label: 'delete logs',
          isDestructiveAction: true,
          onPressed: _noop,
        ),
      ],
    ),
    RawMenuEntry(
      label: 'view',
      children: [
        RawMenuEntry(label: 'wrap lines', checked: true, onPressed: _noop),
        RawMenuEntry(label: 'timestamps', checked: false, onPressed: _noop),
      ],
    ),
  ],
);

Widget _command(BuildContext context) => const SizedBox(
  height: 240,
  child: TermCommandPalette(
    commands: [
      RawCommand(label: 'deploy to staging', group: 'deploy', onPressed: _noop),
      RawCommand(
        label: 'open the runs',
        group: 'go',
        shortcut: 'M-2',
        onPressed: _noop,
      ),
      RawCommand(
        label: 'rerun the last run',
        group: 'run',
        shortcut: 'R',
        onPressed: _noop,
      ),
    ],
    maxLines: 5,
  ),
);

Widget _scaffold(BuildContext context) => _Live<int>(
  0,
  (context, v, set) => SizedBox(
    height: 220,
    child: TermScaffold(
      topBar: const TermTopBar(title: Text('slipway')),
      destinations: _places,
      selectedIndex: v,
      onDestinationSelected: set,
      body: Center(child: _places[v].label),
    ),
  ),
);

// Containers

Widget _card(BuildContext context) => const TermPane(
  title: Text('atlas-api'),
  trailing: Text('✓ healthy'),
  child: Text('3 replicas · last deploy 2h ago'),
);

Widget _listTile(BuildContext context) => const TermListTile(
  leading: Text('✓'),
  title: Text('#1482 fix the cache key'),
  subtitle: Text('main · 2m 14s'),
  onTap: _noop,
);

Widget _listSection(BuildContext context) => TermPane.list(
  title: const Text('recent runs'),
  children: const [
    TermListTile(title: Text('#1482 fix the cache key'), onTap: _noop),
    TermListTile(title: Text('#1481 bump the runtime'), onTap: _noop),
    TermListTile(title: Text('#1480 desk: tiled panes'), onTap: _noop),
  ],
);

Widget _sectionHeader(BuildContext context) =>
    const TermSectionHeader(title: Text('environments'), trailing: Text('3'));

Widget _disclosure(BuildContext context) => const TermDisclosure(
  title: Text('environment'),
  initiallyExpanded: true,
  child: Text('NODE_ENV=production\nREGION=eu-west'),
);

Widget _table(BuildContext context) => const TermTable(
  semanticLabel: 'runs',
  columns: [
    TermColumn(label: 'run', cols: 6),
    TermColumn(label: 'branch', cols: 14),
    TermColumn(label: 'took', cols: 7, numeric: true),
  ],
  rows: [
    [Text('#1482'), Text('main'), Text('2m 14s')],
    [Text('#1481'), Text('release/2.4'), Text('3m 02s')],
  ],
);

Widget _dataTable(BuildContext context) =>
    _Held<RawDataTableController<List<String>>>(
      () => RawDataTableController<List<String>>(
        rows: const [
          ['#1482', 'main', '134'],
          ['#1481', 'release/2.4', '182'],
          ['#1480', 'feat/desk', '97'],
        ],
        rowKey: (r) => r.first,
        columns: [
          RawDataColumn<List<String>>(
            id: '0',
            label: 'run',
            sortKey: (r) => r[0],
          ),
          const RawDataColumn<List<String>>(id: '1', label: 'branch'),
          RawDataColumn<List<String>>(
            id: '2',
            label: 'secs',
            numeric: true,
            sortKey: (r) => int.parse(r[2]),
          ),
        ],
      ),
      (context, c) => TermDataTable<List<String>>(
        controller: c,
        widths: const {'0': 6, '2': 5},
        cellBuilder: (context, row, column) => Text(row[int.parse(column.id)]),
      ),
    );

typedef _Run = ({int id, String branch, int seconds, bool isKept});

Widget _dataGrid(BuildContext context) => _Held<RawDataGridController<_Run>>(
  () => RawDataGridController<_Run>(
    rows: [
      for (var i = 0; i < 4000; i++)
        (
          id: 5482 - i,
          branch: const ['main', 'release/2.4', 'feat/desk'][i % 3],
          seconds: 90 + i * 37 % 200,
          isKept: i % 4 == 0,
        ),
    ],
    rowKey: (run) => run.id,
    groupBy: const ['branch'],
    columns: [
      const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'run',
        label: 'run',
        minWidth: 90,
        valueOf: (run) => '#${run.id}',
      ),
      RawDataGridColumn.text(
        id: 'branch',
        label: 'branch',
        width: 126,
        valueOf: (run) => run.branch,
      ),
      RawDataGridColumn.number(
        id: 'seconds',
        label: 'secs',
        width: 90,
        hasTotal: true,
        valueOf: (run) => run.seconds,
      ),
      RawDataGridColumn.yesNo(
        id: 'kept',
        label: 'kept',
        width: 72,
        valueOf: (run) => run.isKept,
        withValue: (run, isKept) => (
          id: run.id,
          branch: run.branch,
          seconds: run.seconds,
          isKept: isKept,
        ),
      ),
    ],
  ),
  (context, runs) => SizedBox(
    height: 384,
    child: TermDataGrid<_Run>(
      controller: runs,
      semanticLabel: 'runs',
      onRowsChanged: (changes) {
        final now = {
          for (final change in changes) change.after.id: change.after,
        };
        runs.rows = [for (final run in runs.rows) now[run.id] ?? run];
      },
    ),
  ),
);

Widget _divider(BuildContext context) => const Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    TermDivider(),
    TermDivider(label: Text('older')),
  ],
);

Widget _scrollArea(BuildContext context) => _Held<ScrollController>(
  ScrollController.new,
  (context, c) => SizedBox(
    height: 144,
    child: TermScrollArea(
      controller: c,
      semanticLabel: 'versions',
      child: ListView(
        controller: c,
        children: [for (var i = 1; i <= 16; i++) Text('v2.4.$i')],
      ),
    ),
  ),
);

Widget _resizable(BuildContext context) => const SizedBox(
  height: 120,
  child: TermSplitView(
    initialFraction: 0.4,
    semanticLabel: 'files and preview',
    first: Center(child: Text('files')),
    second: Center(child: Text('preview')),
  ),
);

Widget _reorderable(BuildContext context) => _Live<List<String>>(
  const ['lint', 'test', 'build', 'deploy'],
  (context, v, set) => TermReorderableList<String>(
    items: v,
    labelOf: (s) => s,
    shrinkWrap: true,
    onReorder: (from, to) => set(_moved(v, from, to)),
  ),
);

Widget _refresh(BuildContext context) => SizedBox(
  height: 144,
  child: TermPullToRefresh(
    onRefresh: () => Future<void>.delayed(const Duration(seconds: 1)),
    child: ListView(
      children: [for (var i = 0; i < 8; i++) Text('#${1482 - i} passed')],
    ),
  ),
);

class _Node {
  const _Node(this.name, [this.children = const []]);

  final String name;
  final List<_Node> children;
}

const _src = _Node('src', [
  _Node('app', [_Node('main.dart'), _Node('routes.dart')]),
  _Node('theme.dart'),
]);

Widget _tree(BuildContext context) => _Held<RawTreeController<_Node>>(
  () => RawTreeController<_Node>(
    roots: const [_src, _Node('pubspec.yaml')],
    childrenOf: (n) => n.children,
    expanded: [_src, _src.children.first],
  ),
  (context, c) => TermTree<_Node>(
    controller: c,
    labelOf: (n) => n.name,
    semanticLabel: 'files',
  ),
);

Widget _timeline(BuildContext context) => const TermTimeline(
  entries: [
    TermTimelineEntry(
      time: '14:02',
      title: Text('build passed'),
      tone: TermTone.success,
    ),
    TermTimelineEntry(
      time: '14:05',
      title: Text('deploy started'),
      detail: 'to staging',
    ),
    TermTimelineEntry(
      time: '14:07',
      title: Text('health check failed'),
      tone: TermTone.error,
    ),
  ],
);

Widget _avatar(BuildContext context) => Wrap(
  spacing: context.termGrid.cellWidth,
  children: const [
    TermAvatar(name: 'Ada Okafor'),
    TermAvatar(name: 'Ben Ito', lines: 2),
  ],
);

Widget _avatarGroup(BuildContext context) => const TermAvatarGroup(
  names: ['Ada Okafor', 'Ben Ito', 'Chen Wu', 'Dara Kim', 'Eli Moss', 'Fay Ng'],
);

Widget _badge(BuildContext context) => Wrap(
  spacing: context.termGrid.cellWidth,
  children: const [
    TermBadge(count: 3, tone: TermTone.error, semanticLabel: 'failed runs'),
    TermBadge(count: 120, semanticLabel: 'queued'),
  ],
);

Widget _tag(BuildContext context) => Wrap(
  spacing: context.termGrid.cellWidth,
  children: const [
    TermTag(label: Text('production'), tone: TermTone.warning),
    TermTag(label: Text('v2.4.1')),
  ],
);

Widget _media(BuildContext context) =>
    const TermMedia(alt: 'the deploy graph', caption: 'graph', lines: 6);

Widget _emptyState(BuildContext context) => const TermEmptyState(
  title: Text('no runs yet'),
  message: Text('push a commit to start one'),
);

Widget _descriptionList(BuildContext context) => const TermDescriptionList(
  items: [('branch', 'main'), ('commit', '4f2a91c'), ('took', '2m 14s')],
);

// Overlays

Widget _dialog(BuildContext context) => const TermDialog(
  title: Text('discard changes'),
  content: Text('the form has edits that are not saved.'),
  actions: [
    TermButton(label: Text('keep'), onPressed: _noop),
    TermButton.filled(label: Text('discard'), onPressed: _noop),
  ],
);

Widget _bottomSheet(BuildContext context) => const TermSheet(
  title: Text('share run'),
  actions: [TermButton.filled(label: Text('copy link'), onPressed: _noop)],
  child: Text('a link anyone on the team can open'),
);

Widget _sideSheet(BuildContext context) => TermButton(
  label: const Text('open details'),
  onPressed: () => showTermSideSheet<void>(
    context: context,
    builder: (context) => const TermSideSheet(
      title: Text('run #1482'),
      child: TermDescriptionList(
        items: [('branch', 'main'), ('took', '2m 14s')],
      ),
    ),
  ),
);

Widget _actionSheet(BuildContext context) => TermActionSheet<String>(
  title: const Text('run #1482'),
  onSelected: (_) {},
  actions: const [
    TermSheetAction(label: Text('rerun'), value: 'rerun'),
    TermSheetAction(
      label: Text('delete logs'),
      value: 'delete',
      isDestructiveAction: true,
    ),
  ],
);

Widget _popover(BuildContext context) => TermPopover(
  title: const Text('filters'),
  anchorBuilder: (context, anchor) =>
      TermButton(label: const Text('filters'), onPressed: anchor.toggle),
  builder: (context) => const Text('status: failed\nbranch: main'),
);

Widget _hoverCard(BuildContext context) => TermHoverCard(
  title: const Text('4f2a91c'),
  builder: (context) => const Text('fix the cache key\nAda Okafor · 2h ago'),
  child: const TermLink(label: Text('4f2a91c'), onPressed: _noop),
);

Widget _tooltip(BuildContext context) => const TermTooltip(
  message: 'rerun (r)',
  child: TermIconButton(
    glyph: Text('r'),
    semanticLabel: 'rerun',
    onPressed: _noop,
  ),
);

// A menu its key opens, and a context menu over a run: a right click, a
// long press, Shift+F10 or the Menu key opens it where it was asked for.
Widget _menu(BuildContext context) => Wrap(
  spacing: context.termGrid.cellWidth,
  runSpacing: context.termGrid.lineHeight,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    TermMenu(
      semanticLabel: 'run actions',
      anchorBuilder: (context, anchor) => TermIconButton(
        glyph: const Text('⋯'),
        semanticLabel: 'more',
        onPressed: anchor.toggle,
      ),
      items: const [
        TermMenuItem(label: Text('rerun'), shortcut: 'r', onPressed: _noop),
        TermMenuItem(label: Text('copy link'), shortcut: 'y', onPressed: _noop),
        TermMenuItem(
          label: Text('delete logs'),
          isDestructiveAction: true,
          onPressed: _noop,
        ),
      ],
    ),
    const TermContextMenu(
      semanticLabel: 'run #1482',
      menuChildren: [
        RawMenuEntry(label: 'rerun', shortcut: 'r', onPressed: _noop),
        RawMenuEntry(label: 'copy link', shortcut: 'y', onPressed: _noop),
        RawMenuEntry(
          label: 'delete logs',
          isDestructiveAction: true,
          onPressed: _noop,
        ),
      ],
      child: TermButton(label: Text('run #1482'), onPressed: _noop),
    ),
  ],
);

Widget _snackBar(BuildContext context) => TermButton(
  label: const Text('show a toast'),
  onPressed: () => showTermToast(
    context,
    message: 'deployed atlas-api to staging',
    tone: TermTone.success,
  ),
);

Widget _banner(BuildContext context) => const TermBanner(
  tone: TermTone.warning,
  title: Text('degraded'),
  message: Text('builds queue longer than usual'),
);

// Feedback

Widget _progress(BuildContext context) =>
    const TermProgressBar(value: 0.62, semanticLabel: 'uploading');

Widget _spinner(BuildContext context) => const TermSpinner();

Widget _skeleton(BuildContext context) => const TermSkeleton(cols: 32);

Widget _statusView(BuildContext context) => const TermStatusView(
  status: TermStatus.error,
  title: Text("couldn't load runs"),
  message: Text('the server did not answer in 30s'),
  action: TermButton(label: Text('retry'), onPressed: _noop),
);

Widget _meter(BuildContext context) =>
    const TermMeter(value: 0.72, label: Text('disk'), reading: Text('72%'));

// Charts

Widget _lineChart(BuildContext context) => const TermLineChart(
  lines: 6,
  xLabels: ('mon', 'sun'),
  series: [
    TermSeries(label: 'p95 ms', values: [120, 135, 128, 160, 142, 150, 131]),
    TermSeries(label: 'p50 ms', values: [60, 64, 58, 71, 66, 69, 62]),
  ],
);

Widget _barChart(BuildContext context) => const TermBarChart(
  unit: 'min',
  bars: [('api', 42), ('web', 18), ('worker', 7)],
);

Widget _areaChart(BuildContext context) => const TermAreaChart(
  lines: 6,
  semanticLabel: 'requests a minute',
  series: [
    TermSeries(label: 'requests', values: [4, 9, 7, 12, 10, 14, 11]),
  ],
);

Widget _sparkline(BuildContext context) => const TermSparkline(
  values: [3, 5, 4, 8, 6, 9, 7, 11],
  semanticLabel: 'build minutes, last 8 runs',
);

/// [termInventory], listed group by group in Terminal's own look: each
/// group a pane-style header with its count, each row its name, its
/// part's class (and the ui_core behaviour it stands on), then the live
/// part or the reason it is left out.

const _guide = [
  ('name', 'sync - copies a folder and keeps both sides alike'),
  (
    'usage',
    'sync [options] <from> <to>. Folders are made where they are missing.',
  ),
  (
    'options',
    '-n shows what would be copied. -d deletes at the other side what is gone here.',
  ),
  (
    'exit codes',
    '0 all copied. 1 some files could not be read. 2 the other side is full.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: TermContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              TermSectionHeader(title: Text(title)),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
