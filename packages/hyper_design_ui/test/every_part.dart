import 'package:hyper_design_ui/hyper_design_ui.dart';

void _none() {}
void _any(Object? value) {}

const _places = [
  HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
  HyperDestination(
    icon: HyperIcon(HyperIcons.checklist),
    label: 'Tasks',
    badge: '3',
  ),
  HyperDestination(icon: HyperIcon(HyperIcons.settings), label: 'Settings'),
];

const _view = [
  HyperSegment(value: 1, label: 'List'),
  HyperSegment(value: 2, label: 'Board'),
];
final _first = DateTime(2020), _last = DateTime(2032);
final _today = DateTime(2026, 6, 16);

/// A part with a controller made for it and disposed with it.
class _Owned<C extends ChangeNotifier> extends StatefulWidget {
  const _Owned({required this.create, required this.builder});

  final C Function() create;
  final Widget Function(C controller) builder;

  @override
  State<_Owned<C>> createState() => _OwnedState<C>();
}

class _OwnedState<C extends ChangeNotifier> extends State<_Owned<C>> {
  late final C _controller = widget.create();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}

/// One of every part, by its name.
final Map<String, Widget Function()> everyPart = {
  ..._largeParts,
  'button': () =>
      const HyperButton(onPressed: _none, child: Text('Move the date')),
  'main button': () => const HyperButton.primary(
    onPressed: _none,
    icon: HyperIcon(HyperIcons.play),
    child: Text('Start the timer'),
  ),
  'text button': () =>
      const HyperButton.text(onPressed: _none, child: Text('Show all')),
  'deleting button': () => const HyperButton(
    isDestructiveAction: true,
    onPressed: _none,
    child: Text('Delete'),
  ),
  'small button': () => const HyperButton.primary(
    size: HyperButtonSize.small,
    onPressed: _none,
    child: Text('Save'),
  ),
  'icon button': () => const HyperIconButton(
    icon: HyperIcon(HyperIcons.star),
    semanticLabel: 'Star',
    onPressed: _none,
  ),
  'chosen icon button': () => const HyperIconButton(
    icon: HyperIcon(HyperIcons.star),
    semanticLabel: 'Star',
    isSelected: true,
    onPressed: _none,
  ),
  'floating button': () => const HyperFloatingActionButton(
    icon: HyperIcon(HyperIcons.add),
    semanticLabel: 'New task',
    onPressed: _none,
  ),
  'link': () => const HyperLink(onPressed: _none, child: Text('Read more')),
  'text field': () => const HyperTextField(
    labelText: 'Name',
    helperText: 'As it stands on the plan.',
  ),
  'wrong field': () => const HyperTextField(
    labelText: 'Email',
    errorText: 'This address is not complete.',
  ),
  'search field': () =>
      const HyperSearchField(hintText: 'Search tasks', showCancel: true),
  'checkbox': () => const HyperCheckbox(
    value: true,
    onChanged: _any,
    label: Text('Send by mail'),
  ),
  'radio': () => const HyperRadio<int>(
    value: 1,
    groupValue: 1,
    onChanged: _any,
    label: Text('Every week'),
  ),
  'radio group': () => HyperRadioGroup<String>(
    labelText: 'Size',
    options: const ['Small', 'Large'],
    groupValue: 'Small',
    labelOf: (size) => size,
    onChanged: _any,
  ),
  'switch': () =>
      const HyperSwitch(value: true, onChanged: _any, label: Text('Reminders')),
  'slider': () =>
      const HyperSlider(value: 0.4, onChanged: _any, semanticLabel: 'Volume'),
  'segments': () => const HyperSegmentedButton<int>(
    semanticLabel: 'Range',
    segments: [
      HyperSegment(value: 1, label: 'Day'),
      HyperSegment(value: 2, label: 'Week'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'tabs': () => const HyperTabBar(
    semanticLabel: 'Task',
    tabs: [
      HyperTab(label: 'Details'),
      HyperTab(label: 'Notes', badge: '2'),
    ],
    selectedIndex: 0,
    onChanged: _any,
  ),
  'chip': () => const HyperChip(
    label: Text('Planning'),
    selected: true,
    onSelected: _any,
  ),
  'card': () => const HyperCard(onTap: _none, child: Text('This week')),
  'rows': () => const HyperListGroup(
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      HyperListTile(
        leading: HyperTile(
          icon: HyperIcon(HyperIcons.bell),
          color: Color(0xFFFF6700),
        ),
        title: Text('Every day'),
        subtitle: Text('The evening before'),
        trailing: Text('18:00'),
        showChevron: true,
        onTap: _none,
      ),
      HyperListTile(
        leading: HyperAvatar(initials: 'SO'),
        title: Text('Sam Okafor'),
        onTap: _none,
      ),
    ],
  ),
  'select': () => const HyperSelect<int>(
    labelText: 'Project',
    items: [
      HyperSelectItem(value: 1, label: 'Open studio'),
      HyperSelectItem(value: 2, label: 'Field guide'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'progress bar': () =>
      const HyperProgressBar(value: 0.6, semanticLabel: 'Upload'),
  'running bar': () =>
      const HyperProgressBar(value: null, semanticLabel: 'Loading'),
  'spinner': () => const HyperSpinner(semanticLabel: 'Loading'),
  'bar': () => const HyperNavigationBar(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: _any,
  ),
  'app bar': () => const HyperAppBar(
    title: Text('Task details'),
    actions: [
      HyperIconButton.plain(
        icon: HyperIcon(HyperIcons.more),
        semanticLabel: 'More',
        onPressed: _none,
      ),
    ],
  ),
  'breadcrumb': () => const HyperBreadcrumb(
    crumbs: [
      HyperCrumb(label: 'Projects', onPressed: _none),
      HyperCrumb(label: 'Open studio'),
    ],
  ),
  'section header': () => const HyperSectionHeader(
    title: Text('This week'),
    trailing: Text('12 of 40'),
  ),
  'tooltip': () => const HyperTooltip(
    message: 'Share',
    child: HyperIconButton.plain(
      icon: HyperIcon(HyperIcons.share),
      semanticLabel: 'Share',
      onPressed: _none,
    ),
  ),
  'button group': () => const HyperButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      HyperButtonGroupItem(label: 'Smaller', onPressed: _none),
      HyperButtonGroupItem(label: 'Larger', onPressed: _none),
    ],
  ),
  'toggle group': () => const HyperToggleGroup<int>(
    semanticLabel: 'View',
    options: _view,
    selected: {1},
    onSelectionChanged: _any,
  ),
  'split button': () => const HyperSplitButton.primary(
    label: 'Send',
    onPressed: _none,
    actions: [HyperSplitAction(label: 'Send later', onPressed: _none)],
  ),
  'toolbar': () => const HyperToolbar(
    semanticLabel: 'Text',
    children: [
      HyperIconButton.plain(
        icon: HyperIcon(HyperIcons.edit),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
      HyperToolbarDivider(),
      HyperIconButton.plain(
        icon: HyperIcon(HyperIcons.trash),
        semanticLabel: 'Delete',
        onPressed: _none,
      ),
    ],
  ),
  'banner': () => const HyperBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [HyperButton(onPressed: _none, child: Text('Choose a plan'))],
    onDismiss: _none,
  ),
  'menu bar': () => const HyperMenuBar(
    semanticLabel: 'Menus',
    menus: [
      HyperMenuEntry(
        label: 'File',
        children: [HyperMenuEntry(label: 'New', onPressed: _none)],
      ),
      HyperMenuEntry(
        label: 'Edit',
        children: [HyperMenuEntry(label: 'Undo', onPressed: _none)],
      ),
    ],
  ),
  'pagination': () =>
      const HyperPagination(page: 4, pageCount: 24, onChanged: _any),
  'page dots': () =>
      const HyperPageDots(pageCount: 5, page: 1, onPageChanged: _any),
  'steps': () => const HyperStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    currentStep: 1,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: HyperNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'side list': () => const SizedBox(
    height: 400,
    child: HyperNavigationRail(
      extended: true,
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'checkbox group': () => HyperCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: _any,
  ),
  'password field': () => const HyperPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const HyperNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: _any,
  ),
  'one-time code': () =>
      const HyperOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => HyperCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: _any,
  ),
  'tag input': () => const HyperTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: _any,
  ),
  'file upload': () => const HyperFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: _none,
    onRemoved: _any,
  ),
  'rating': () => const HyperRating(value: 3, onChanged: _any),
  'range slider': () => const HyperRangeSlider(
    values: HyperRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: _any,
  ),
  'calendar': () => HyperCalendar(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: _any,
  ),
  'range calendar': () => HyperCalendar.range(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedRange: HyperDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: _any,
  ),
  'date picker': () => HyperDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date range picker': () => HyperDateRangePicker(
    labelText: 'Leave',
    value: HyperDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date field': () =>
      const HyperDateField(labelText: 'Born', value: null, onChanged: _any),
  'typed day': () => HyperDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: _any,
  ),
  'time field': () => const HyperTimeField(
    labelText: 'Starts at',
    value: HyperTimeOfDay(hour: 9, minute: 15),
    onChanged: _any,
  ),
  'time range picker': () => const HyperTimeRangePicker(
    labelText: 'Working hours',
    value: RawTimeRange(
      HyperTimeOfDay(hour: 22, minute: 0),
      HyperTimeOfDay(hour: 6, minute: 30),
    ),
    onChanged: _any,
  ),
  'calendar of months': () => HyperCalendar(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2020, 3),
    lastDate: DateTime(2030, 9),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 9),
    onDateChanged: _any,
  ),
  'ruler': () => const HyperRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: _any,
  ),
  'dial': () => const HyperDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: _any,
  ),
  'wheels': () => HyperWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      HyperWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      HyperWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: _any,
  ),
  'colour picker': () => const HyperColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: _any,
  ),
  'accordion': () => const HyperAccordion<String>(
    children: [
      HyperDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      HyperDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => HyperReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: HyperSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => HyperCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => HyperCard(child: Text('Room $index')),
  ),
  'column chart': () => const HyperBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      HyperChartSeries(
        label: 'Hours',
        points: [
          HyperChartPoint(0, 6),
          HyperChartPoint(1, 7),
          HyperChartPoint(2, 5),
        ],
      ),
    ],
  ),
  'heatmap': () => const HyperHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const HyperStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: HyperStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const HyperTimeline(
    entries: [
      HyperTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      HyperTimelineEntry(
        title: Text('On its way'),
        status: HyperTimelineStatus.current,
      ),
      HyperTimelineEntry(
        title: Text('Delivered'),
        status: HyperTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      HyperWorkMark(state: HyperWorkState.working),
      HyperSpinner(),
      SizedBox(
        width: 120,
        child: HyperProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      HyperSkeleton(width: 120, height: 20),
      HyperTag(label: Text('Running'), tone: HyperTone.accent),
      HyperBadge(label: '3'),
    ],
  ),
  'code': () => HyperCodeBlock('flutter pub get', label: 'Terminal'),
  'long code': () => HyperCodeBlock(
    'flutter pub add hyper_design_ui && flutter run --release -d chrome',
  ),
  'sound': () => const HyperSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: _any,
  ),
  'data table': () => _Owned<HyperDataTableController<(String, int)>>(
    create: () => HyperDataTableController(
      columns: [
        HyperDataColumn(id: 'name', label: 'Paper', sortKey: (row) => row.$1),
        HyperDataColumn(
          id: 'count',
          label: 'Sheets',
          numeric: true,
          sortKey: (row) => row.$2,
        ),
      ],
      rows: const [('Matt, heavy', 420), ('Matt, light', 1200), ('Linen', 80)],
    ),
    builder: (papers) => HyperDataTable(
      controller: papers,
      onActivate: _any,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row.$1 : '${row.$2}'),
    ),
  ),
  'table': () => const HyperTable(
    semanticLabel: 'Plans',
    columns: [
      HyperTableColumn(label: Text('Plan'), flex: 2),
      HyperTableColumn(label: Text('People'), numeric: true),
      HyperTableColumn(label: Text('A month'), numeric: true),
    ],
    rows: [
      [Text('Studio'), Text('5'), Text('24')],
      [Text('House'), Text('20'), Text('80')],
    ],
  ),
  'striped table': () => const HyperTable(
    striped: true,
    columns: [
      HyperTableColumn(label: Text('Day'), flex: 2),
      HyperTableColumn(label: Text('Hours'), numeric: true),
    ],
    rows: [
      [Text('Monday'), Text('6:20')],
      [Text('Tuesday'), Text('7:05')],
      [Text('Wednesday'), Text('5:40')],
    ],
  ),
  'swipe actions': () => HyperSwipeActions(
    endActions: const [
      HyperSwipeAction(
        label: 'Later',
        leading: HyperIcon(HyperIcons.clock),
        onPressed: _none,
      ),
      HyperSwipeAction(
        label: 'Delete',
        leading: HyperIcon(HyperIcons.trash),
        isDestructiveAction: true,
        onPressed: _none,
      ),
    ],
    child: HyperListTile(title: const Text('Budget review'), onTap: () {}),
  ),
  'gauge': () => const HyperGauge(
    value: 0.72,
    semanticLabel: 'Storage',
    label: Text('of 512 GB'),
  ),
  'line chart': () => const HyperLineChart(
    semanticLabel: 'Hours a week',
    series: [
      HyperChartSeries(
        label: 'You',
        points: [
          HyperChartPoint(0, 20),
          HyperChartPoint(1, 28),
          HyperChartPoint(2, 24),
          HyperChartPoint(3, 33),
        ],
      ),
      HyperChartSeries(
        label: 'The others',
        points: [
          HyperChartPoint(0, 26),
          HyperChartPoint(1, 22),
          HyperChartPoint(2, 29),
          HyperChartPoint(3, 27),
        ],
      ),
    ],
  ),
  'area chart': () => const HyperAreaChart(
    semanticLabel: 'Visits',
    series: [
      HyperChartSeries(
        label: 'Visits',
        points: [
          HyperChartPoint(0, 20),
          HyperChartPoint(1, 28),
          HyperChartPoint(2, 24),
          HyperChartPoint(3, 33),
        ],
      ),
    ],
  ),
  'scatter chart': () => const HyperScatterChart(
    semanticLabel: 'Size and price',
    series: [
      HyperChartSeries(
        label: 'Rooms',
        points: [
          HyperChartPoint(20, 600),
          HyperChartPoint(34, 820),
          HyperChartPoint(41, 990),
          HyperChartPoint(28, 760),
        ],
      ),
    ],
  ),
  'donut chart': () => const HyperDonutChart(
    semanticLabel: 'Hours by project',
    slices: [
      HyperPieSlice(label: 'Studio map', value: 14),
      HyperPieSlice(label: 'Old town walk', value: 9),
      HyperPieSlice(label: 'Archive', value: 4),
    ],
  ),
  'sparkline': () => const HyperSparkline(
    values: [3, 5, 4, 7, 6, 9],
    semanticLabel: 'Visits this week',
  ),
  'meter': () => const HyperMeter(
    value: 46,
    max: 64,
    high: 56,
    semanticLabel: 'Storage',
    semanticValue: '46 of 64 GB',
  ),
  'skeleton': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      HyperSkeleton.circle(),
      HyperSkeleton.text(width: 160),
      HyperSkeleton(width: 240, height: 60),
    ],
  ),
  'empty page': () => const HyperStatusView(
    icon: HyperIcon(HyperIcons.search),
    title: Text('Nothing found'),
    message: Text('Try another word.'),
    actions: [HyperButton(onPressed: _none, child: Text('Clear the search'))],
  ),
  'tags and badges': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      HyperTag(label: Text('Planning')),
      HyperTag(label: Text('Running'), tone: HyperTone.accent),
      HyperTag(label: Text('Paid'), tone: HyperTone.success),
      HyperTag(label: Text('Late'), tone: HyperTone.danger),
      HyperTag(label: Text('Soon'), tone: HyperTone.warning),
      HyperBadge(label: '3'),
      HyperBadge(label: '12', tone: HyperTone.danger),
      HyperBadge(child: HyperIcon(HyperIcons.bell)),
      HyperKbd('Ctrl'),
      HyperKbd('K'),
    ],
  ),
  'avatar group': () => const HyperAvatarGroup(
    semanticLabel: 'On this project',
    max: 3,
    children: [
      HyperAvatar(initials: 'MP'),
      HyperAvatar(initials: 'TR'),
      HyperAvatar(initials: 'AL'),
      HyperAvatar(initials: 'JW'),
    ],
  ),
  'messages': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      HyperChatBubble(
        side: HyperChatSide.incoming,
        text: 'Are the prints ready?',
      ),
      HyperChatBubble(
        side: HyperChatSide.outgoing,
        text: 'I will bring them on Tuesday.',
        status: HyperChatStatus.sent,
      ),
      HyperChatBubble(
        side: HyperChatSide.outgoing,
        text: 'And the map.',
        status: HyperChatStatus.failed,
        onRetry: _none,
      ),
    ],
  ),
  'details': () => const HyperDescriptionList(
    items: [
      HyperDescription(term: Text('Owner'), details: Text('Mina Park')),
      HyperDescription(term: Text('Due'), details: Text('Thursday, 18 June')),
    ],
  ),
  'picture': () => const HyperMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The studio',
    caption: Text('The studio from the yard'),
  ),
  'arriving text': () => HyperArrivingText('The prints are ready.', done: true),
  'tree': () => _Owned<HyperTreeController<String>>(
    create: () => HyperTreeController(
      roots: const ['Maps', 'Prints'],
      childrenOf: (folder) =>
          folder == 'Maps' ? const ['Old town', 'Harbour'] : const [],
      expanded: const ['Maps'],
    ),
    builder: (folders) => HyperTree(
      semanticLabel: 'Folders',
      controller: folders,
      labelOf: (folder) => folder,
      iconOf: (folder, {required expanded}) =>
          const HyperIcon(HyperIcons.folder),
    ),
  ),
};

/// What opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showHyperDialog<void>(
    context: context,
    builder: (context) => HyperDialog(
      title: const Text('Rename'),
      content: const HyperTextField(labelText: 'Name'),
      actions: [
        HyperButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        HyperButton.primary(
          onPressed: () => Navigator.pop(context),
          child: const Text('Save'),
        ),
      ],
    ),
  ),
  'sheet': (context) => showHyperBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [HyperButton.primary(onPressed: _none, child: Text('Add'))],
    builder: (context) => const HyperTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showHyperSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    builder: (context) => const HyperTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showHyperCommandPalette(
    context,
    commands: const [
      HyperCommand(label: 'New task', group: 'Tasks', onPressed: _none),
      HyperCommand(label: 'Go to reports', group: 'Places', onPressed: _none),
      HyperCommand(label: 'Go to settings', group: 'Places', onPressed: _none),
    ],
  ),
  'action sheet': (context) => showHyperActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      HyperSheetAction('Open', onPressed: _none),
      HyperSheetAction('Delete', onPressed: _none, isDestructiveAction: true),
    ],
  ),
};

Widget _picture(BuildContext context) =>
    const ColoredBox(color: Color(0xFFB05A3C));

const _pictures = [
  RawViewerImage.builder(
    _picture,
    size: Size(1200, 800),
    title: 'The old studio',
  ),
  RawViewerImage.builder(
    _picture,
    size: Size(1200, 800),
    title: 'The new studio',
  ),
];

// The parts that hold a piece of work: the large ones.
final Map<String, Widget Function()> _largeParts = {
  'slide to confirm': () =>
      const HyperSlideToConfirm(label: 'Slide to pay', onConfirm: _none),
  'hold to confirm': () => const HyperHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: _none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => HyperMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: HyperTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => HyperTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: HyperThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: HyperBoard<String>(
      columns: const [
        RawBoardColumn(
          id: 'todo',
          label: 'To do',
          items: ['Write the text', 'Book a room'],
        ),
        RawBoardColumn(id: 'done', label: 'Done', items: ['Order paper']),
      ],
      labelOf: (item) => item,
      onMove: (move) {},
      itemBuilder: (context, item) => Text(item),
    ),
  ),
  'data table with more': () => _Owned<HyperDataTableController<String>>(
    create: () => HyperDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [HyperDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => HyperDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const HyperMeter.parts(
    [
      RawMeterPart('Photos', 84),
      RawMeterPart('Videos', 61),
      RawMeterPart('Other', 9),
    ],
    total: 256,
    freeLabel: 'Free',
    semanticLabel: 'Storage',
  ),
};
