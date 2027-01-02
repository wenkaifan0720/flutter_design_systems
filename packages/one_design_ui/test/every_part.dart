import 'package:one_design_ui/one_design_ui.dart';

void _none() {}
void _any(Object? value) {}

const _places = [
  OneDestination(icon: OneIcon(OneIcons.home), label: 'Today'),
  OneDestination(icon: OneIcon(OneIcons.checklist), label: 'Tasks', badge: '3'),
  OneDestination(icon: OneIcon(OneIcons.settings), label: 'Settings'),
];

const _view = [
  OneSegment(value: 1, label: 'List'),
  OneSegment(value: 2, label: 'Board'),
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
      const OneButton(onPressed: _none, child: Text('Move the date')),
  'main button': () => const OneButton.primary(
    onPressed: _none,
    icon: OneIcon(OneIcons.play),
    child: Text('Start the timer'),
  ),
  'text button': () =>
      const OneButton.text(onPressed: _none, child: Text('Show all')),
  'deleting button': () => const OneButton(
    isDestructiveAction: true,
    onPressed: _none,
    child: Text('Delete'),
  ),
  'small button': () => const OneButton.primary(
    size: OneButtonSize.small,
    onPressed: _none,
    child: Text('Save'),
  ),
  'icon button': () => const OneIconButton(
    icon: OneIcon(OneIcons.star),
    semanticLabel: 'Star',
    onPressed: _none,
  ),
  'chosen icon button': () => const OneIconButton(
    icon: OneIcon(OneIcons.star),
    semanticLabel: 'Star',
    isSelected: true,
    onPressed: _none,
  ),
  'floating button': () => const OneFloatingActionButton(
    icon: OneIcon(OneIcons.add),
    semanticLabel: 'New task',
    onPressed: _none,
  ),
  'link': () => const OneLink(onPressed: _none, child: Text('Read more')),
  'text field': () => const OneTextField(
    labelText: 'Name',
    helperText: 'As it stands on the plan.',
  ),
  'wrong field': () => const OneTextField(
    labelText: 'Email',
    errorText: 'This address is not complete.',
  ),
  'search field': () =>
      const OneSearchField(hintText: 'Search tasks', showCancel: true),
  'checkbox': () => const OneCheckbox(
    value: true,
    onChanged: _any,
    label: Text('Send by mail'),
  ),
  'radio': () => const OneRadio<int>(
    value: 1,
    groupValue: 1,
    onChanged: _any,
    label: Text('Every week'),
  ),
  'radio group': () => OneRadioGroup<String>(
    labelText: 'Size',
    options: const ['Small', 'Large'],
    groupValue: 'Small',
    labelOf: (size) => size,
    onChanged: _any,
  ),
  'switch': () =>
      const OneSwitch(value: true, onChanged: _any, label: Text('Reminders')),
  'slider': () =>
      const OneSlider(value: 0.4, onChanged: _any, semanticLabel: 'Volume'),
  'segments': () => const OneSegmentedButton<int>(
    semanticLabel: 'Range',
    segments: [
      OneSegment(value: 1, label: 'Day'),
      OneSegment(value: 2, label: 'Week'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'tabs': () => const OneTabBar(
    semanticLabel: 'Task',
    tabs: [
      OneTab(label: 'Details'),
      OneTab(label: 'Notes', badge: '2'),
    ],
    selectedIndex: 0,
    onChanged: _any,
  ),
  'chip': () =>
      const OneChip(label: Text('Planning'), selected: true, onSelected: _any),
  'card': () => const OneCard(onTap: _none, child: Text('This week')),
  'rows': () => const OneListGroup(
    header: Text('Reminders'),
    footer: Text('Sent at nine in the morning.'),
    children: [
      OneListTile(
        leading: OneTile(
          icon: OneIcon(OneIcons.bell),
          color: Color(0xFFFF6700),
        ),
        title: Text('Every day'),
        subtitle: Text('The evening before'),
        trailing: Text('18:00'),
        onTap: _none,
      ),
      OneListTile(
        leading: OneAvatar(initials: 'SO'),
        title: Text('Sam Okafor'),
        onTap: _none,
      ),
    ],
  ),
  'select': () => const OneSelect<int>(
    labelText: 'Project',
    items: [
      OneSelectItem(value: 1, label: 'Open studio'),
      OneSelectItem(value: 2, label: 'Field guide'),
    ],
    value: 1,
    onChanged: _any,
  ),
  'progress bar': () =>
      const OneProgressBar(value: 0.6, semanticLabel: 'Upload'),
  'running bar': () =>
      const OneProgressBar(value: null, semanticLabel: 'Loading'),
  'spinner': () => const OneSpinner(semanticLabel: 'Loading'),
  'progress ring': () =>
      const OneProgressRing(value: 0.6, semanticLabel: 'Upload'),
  'bar': () => const OneNavigationBar(
    destinations: _places,
    selectedIndex: 0,
    onDestinationSelected: _any,
  ),
  'app bar': () => const OneAppBar(
    title: Text('Task details'),
    actions: [
      OneIconButton.plain(
        icon: OneIcon(OneIcons.more),
        semanticLabel: 'More',
        onPressed: _none,
      ),
    ],
  ),
  'breadcrumb': () => const OneBreadcrumb(
    crumbs: [
      OneCrumb(label: 'Projects', onPressed: _none),
      OneCrumb(label: 'Open studio'),
    ],
  ),
  'section header': () => const OneSectionHeader(
    title: Text('This week'),
    trailing: Text('12 of 40'),
  ),
  'tooltip': () => const OneTooltip(
    message: 'Share',
    child: OneIconButton.plain(
      icon: OneIcon(OneIcons.share),
      semanticLabel: 'Share',
      onPressed: _none,
    ),
  ),
  'button group': () => const OneButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      OneButtonGroupItem(label: 'Smaller', onPressed: _none),
      OneButtonGroupItem(label: 'Larger', onPressed: _none),
    ],
  ),
  'toggle group': () => const OneToggleGroup<int>(
    semanticLabel: 'View',
    options: _view,
    selected: {1},
    onSelectionChanged: _any,
  ),
  'split button': () => const OneSplitButton.primary(
    label: 'Send',
    onPressed: _none,
    actions: [OneSplitAction(label: 'Send later', onPressed: _none)],
  ),
  'toolbar': () => const OneToolbar(
    semanticLabel: 'Text',
    children: [
      OneIconButton.plain(
        icon: OneIcon(OneIcons.edit),
        semanticLabel: 'Edit',
        onPressed: _none,
      ),
      OneToolbarDivider(),
      OneIconButton.plain(
        icon: OneIcon(OneIcons.trash),
        semanticLabel: 'Delete',
        onPressed: _none,
      ),
    ],
  ),
  'banner': () => const OneBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [OneButton(onPressed: _none, child: Text('Choose a plan'))],
    onDismiss: _none,
  ),
  'menu bar': () => const OneMenuBar(
    semanticLabel: 'Menus',
    menus: [
      OneMenuEntry(
        label: 'File',
        children: [OneMenuEntry(label: 'New', onPressed: _none)],
      ),
      OneMenuEntry(
        label: 'Edit',
        children: [OneMenuEntry(label: 'Undo', onPressed: _none)],
      ),
    ],
  ),
  'pagination': () =>
      const OnePagination(page: 4, pageCount: 24, onChanged: _any),
  'page dots': () =>
      const OnePageDots(pageCount: 5, page: 1, onPageChanged: _any),
  'steps': () => const OneStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    currentStep: 1,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: OneNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'side list': () => const SizedBox(
    height: 400,
    child: OneNavigationRail(
      extended: true,
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
  ),
  'checkbox group': () => OneCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: _any,
  ),
  'password field': () => const OnePasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const OneNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: _any,
  ),
  'one-time code': () =>
      const OneOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => OneCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: _any,
  ),
  'tag input': () => const OneTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: _any,
  ),
  'file upload': () => const OneFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: _none,
    onRemoved: _any,
  ),
  'rating': () => const OneRating(value: 3, onChanged: _any),
  'range slider': () => const OneRangeSlider(
    values: OneRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: _any,
  ),
  'calendar': () => OneCalendar(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: _any,
  ),
  'range calendar': () => OneCalendar.range(
    firstDate: _first,
    lastDate: _last,
    currentDate: _today,
    selectedRange: OneDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: _any,
  ),
  'date picker': () => OneDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date range picker': () => OneDateRangePicker(
    labelText: 'Leave',
    value: OneDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: _first,
    lastDate: _last,
    onChanged: _any,
  ),
  'date field': () =>
      const OneDateField(labelText: 'Born', value: null, onChanged: _any),
  'typed day': () => OneDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: _any,
  ),
  'time field': () => const OneTimeField(
    labelText: 'Starts at',
    value: OneTimeOfDay(hour: 9, minute: 15),
    onChanged: _any,
  ),
  'time range picker': () => const OneTimeRangePicker(
    labelText: 'Working hours',
    value: RawTimeRange(
      OneTimeOfDay(hour: 9, minute: 15),
      OneTimeOfDay(hour: 17, minute: 15),
    ),
    onChanged: _any,
  ),
  'calendar of months': () => OneCalendar(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2020, 3),
    lastDate: DateTime(2030, 9),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 9),
    onDateChanged: _any,
  ),
  'ruler': () =>
      const OneRulerPicker(value: 64, semanticLabel: 'Weight', onChanged: _any),
  'dial': () => const OneDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: _any,
  ),
  'wheels': () => OneWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      OneWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      OneWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: _any,
  ),
  'colour picker': () => const OneColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: _any,
  ),
  'accordion': () => const OneAccordion<String>(
    children: [
      OneDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      OneDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => OneReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: OneSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => OneCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => OneCard(child: Text('Room $index')),
  ),
  'column chart': () => const OneBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      OneChartSeries(
        label: 'Hours',
        points: [OneChartPoint(0, 6), OneChartPoint(1, 7), OneChartPoint(2, 5)],
      ),
    ],
  ),
  'heatmap': () => const OneHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const OneStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: OneStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const OneTimeline(
    entries: [
      OneTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      OneTimelineEntry(
        title: Text('On its way'),
        status: OneTimelineStatus.current,
      ),
      OneTimelineEntry(
        title: Text('Delivered'),
        status: OneTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      OneWorkMark(state: OneWorkState.working),
      OneSpinner(),
      SizedBox(
        width: 120,
        child: OneProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      OneSkeleton(width: 120, height: 20),
      OneTag(label: Text('Running'), tone: OneTone.accent),
      OneBadge(label: '3'),
    ],
  ),
  'code': () => OneCodeBlock('flutter pub get', label: 'Terminal'),
  'long code': () => OneCodeBlock(
    'flutter pub add one_design_ui && flutter run --release -d chrome',
  ),
  'sound': () => const OneSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: _any,
  ),
  'data table': () => _Owned<OneDataTableController<(String, int)>>(
    create: () => OneDataTableController<(String, int)>(
      columns: [
        OneDataColumn(id: 'name', label: 'Paper', sortKey: (row) => row.$1),
        OneDataColumn(
          id: 'count',
          label: 'Sheets',
          numeric: true,
          sortKey: (row) => row.$2,
        ),
      ],
      rows: const [('Matt, heavy', 420), ('Matt, light', 1200), ('Linen', 80)],
    ),
    builder: (controller) => OneDataTable<(String, int)>(
      controller: controller,
      onActivate: _any,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row.$1 : '${row.$2}'),
    ),
  ),
  'table': () => const OneTable(
    semanticLabel: 'Plans',
    columns: [
      OneTableColumn(label: Text('Plan'), flex: 2),
      OneTableColumn(label: Text('People'), numeric: true),
      OneTableColumn(label: Text('A month'), numeric: true),
    ],
    rows: [
      [Text('Studio'), Text('5'), Text('24')],
      [Text('House'), Text('20'), Text('80')],
    ],
  ),
  'striped table': () => const OneTable(
    striped: true,
    columns: [
      OneTableColumn(label: Text('Day'), flex: 2),
      OneTableColumn(label: Text('Hours'), numeric: true),
    ],
    rows: [
      [Text('Monday'), Text('6:20')],
      [Text('Tuesday'), Text('7:05')],
      [Text('Wednesday'), Text('5:40')],
    ],
  ),
  'swipe actions': () => OneSwipeActions(
    endActions: const [
      OneSwipeAction(
        label: 'Later',
        leading: OneIcon(OneIcons.clock),
        onPressed: _none,
      ),
      OneSwipeAction(
        label: 'Delete',
        leading: OneIcon(OneIcons.trash),
        isDestructiveAction: true,
        onPressed: _none,
      ),
    ],
    child: OneListTile(title: const Text('Budget review'), onTap: () {}),
  ),
  'gauge': () => const OneGauge(
    value: 0.72,
    semanticLabel: 'Storage',
    label: Text('of 512 GB'),
  ),
  'line chart': () => const OneLineChart(
    semanticLabel: 'Hours a week',
    series: [
      OneChartSeries(
        label: 'You',
        points: [
          OneChartPoint(0, 20),
          OneChartPoint(1, 28),
          OneChartPoint(2, 24),
          OneChartPoint(3, 33),
        ],
      ),
      OneChartSeries(
        label: 'The others',
        points: [
          OneChartPoint(0, 26),
          OneChartPoint(1, 22),
          OneChartPoint(2, 29),
          OneChartPoint(3, 27),
        ],
      ),
    ],
  ),
  'area chart': () => const OneAreaChart(
    semanticLabel: 'Visits',
    series: [
      OneChartSeries(
        label: 'Visits',
        points: [
          OneChartPoint(0, 20),
          OneChartPoint(1, 28),
          OneChartPoint(2, 24),
          OneChartPoint(3, 33),
        ],
      ),
    ],
  ),
  'scatter chart': () => const OneScatterChart(
    semanticLabel: 'Size and price',
    series: [
      OneChartSeries(
        label: 'Rooms',
        points: [
          OneChartPoint(20, 600),
          OneChartPoint(34, 820),
          OneChartPoint(41, 990),
          OneChartPoint(28, 760),
        ],
      ),
    ],
  ),
  'donut chart': () => const OneDonutChart(
    semanticLabel: 'Hours by project',
    slices: [
      OnePieSlice(label: 'Studio map', value: 14),
      OnePieSlice(label: 'Old town walk', value: 9),
      OnePieSlice(label: 'Archive', value: 4),
    ],
  ),
  'sparkline': () => const OneSparkline(
    values: [3, 5, 4, 7, 6, 9],
    semanticLabel: 'Visits this week',
  ),
  'meter': () => const OneMeter(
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
      OneSkeleton.circle(),
      OneSkeleton.text(width: 160),
      OneSkeleton(width: 240, height: 60),
    ],
  ),
  'empty page': () => const OneStatusView(
    icon: OneIcon(OneIcons.search),
    title: Text('Nothing found'),
    message: Text('Try another word.'),
    actions: [OneButton(onPressed: _none, child: Text('Clear the search'))],
  ),
  'tags and badges': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      OneTag(label: Text('Planning')),
      OneTag(label: Text('Running'), tone: OneTone.accent),
      OneTag(label: Text('Paid'), tone: OneTone.success),
      OneTag(label: Text('Late'), tone: OneTone.danger),
      OneTag(label: Text('Soon'), tone: OneTone.warning),
      OneBadge(label: '3'),
      OneBadge(label: '12', tone: OneTone.danger),
      OneBadge(child: OneIcon(OneIcons.bell)),
      OneKbd('Ctrl'),
      OneKbd('K'),
    ],
  ),
  'avatar group': () => const OneAvatarGroup(
    semanticLabel: 'On this project',
    max: 3,
    children: [
      OneAvatar(initials: 'MP'),
      OneAvatar(initials: 'TR'),
      OneAvatar(initials: 'AL'),
      OneAvatar(initials: 'JW'),
    ],
  ),
  'messages': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      OneChatBubble(side: OneChatSide.incoming, text: 'Are the prints ready?'),
      OneChatBubble(
        side: OneChatSide.outgoing,
        text: 'I will bring them on Tuesday.',
        status: OneChatStatus.sent,
      ),
      OneChatBubble(
        side: OneChatSide.outgoing,
        text: 'And the map.',
        status: OneChatStatus.failed,
        onRetry: _none,
      ),
    ],
  ),
  'details': () => const OneDescriptionList(
    items: [
      OneDescription(term: Text('Owner'), details: Text('Mina Park')),
      OneDescription(term: Text('Due'), details: Text('Thursday, 18 June')),
    ],
  ),
  'picture': () => const OneMedia(
    aspectRatio: 16 / 9,
    semanticLabel: 'The studio',
    caption: Text('The studio from the yard'),
  ),
  'arriving text': () => OneArrivingText('The prints are ready.', done: true),
  'tree': () => _Owned<OneTreeController<String>>(
    create: () => OneTreeController<String>(
      roots: const ['Maps', 'Prints'],
      childrenOf: (folder) =>
          folder == 'Maps' ? const ['Old town', 'Harbour'] : const [],
      expanded: const ['Maps'],
    ),
    builder: (controller) => OneTree<String>(
      semanticLabel: 'Folders',
      controller: controller,
      labelOf: (folder) => folder,
      iconOf: (folder, {required expanded}) => const OneIcon(OneIcons.folder),
    ),
  ),
};

/// What opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showOneDialog<void>(
    context: context,
    builder: (context) => OneDialog(
      title: const Text('Rename'),
      content: const OneTextField(labelText: 'Name'),
      actions: [
        OneButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        OneButton.primary(
          onPressed: () => Navigator.pop(context),
          child: const Text('Save'),
        ),
      ],
    ),
  ),
  'sheet': (context) => showOneBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [OneButton.primary(onPressed: _none, child: Text('Add'))],
    builder: (context) => const OneTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showOneSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    builder: (context) => const OneTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showOneCommandPalette(
    context,
    commands: const [
      OneCommand(label: 'New task', group: 'Tasks', onPressed: _none),
      OneCommand(label: 'Go to reports', group: 'Places', onPressed: _none),
      OneCommand(label: 'Go to settings', group: 'Places', onPressed: _none),
    ],
  ),
  'action sheet': (context) => showOneActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      OneSheetAction('Open', onPressed: _none),
      OneSheetAction('Delete', onPressed: _none, isDestructiveAction: true),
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
      const OneSlideToConfirm(label: 'Slide to pay', onConfirm: _none),
  'hold to confirm': () => const OneHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: _none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => OneMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: OneTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => OneTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: OneThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: OneBoard<String>(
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
  'data table with more': () => _Owned<OneDataTableController<String>>(
    create: () => OneDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [OneDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => OneDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const OneMeter.parts(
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
