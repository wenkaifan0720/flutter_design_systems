import 'package:we_design_ui/we_design_ui.dart';

void none() {}
void any(Object? value) {}

const places = [
  WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
  WeDestination(icon: WeIcon(WeIcons.folder), label: 'Projects', badge: '3'),
  WeDestination(icon: WeIcon(WeIcons.chart), label: 'Reports'),
];
const view = [
  WeSegment(value: 1, label: 'List'),
  WeSegment(value: 2, label: 'Board'),
];
final first = DateTime(2020), last = DateTime(2032);
final today = DateTime(2026, 6, 16);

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

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> everyPart = {
  ..._largeParts,
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      WeButton.primary(onPressed: none, child: Text('Save')),
      WeButton(onPressed: none, child: Text('Add to today')),
      WeButton.text(onPressed: none, child: Text('Later')),
      WeButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const WeButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      WeButtonGroupItem(label: 'Smaller', onPressed: none),
      WeButtonGroupItem(label: 'Larger', onPressed: none),
    ],
  ),
  'toggle group': () => const WeToggleGroup<int>(
    semanticLabel: 'View',
    options: view,
    selected: {1},
    onSelectionChanged: any,
  ),
  'split button': () => const WeSplitButton.primary(
    label: 'Send',
    onPressed: none,
    actions: [WeSplitAction(label: 'Send later', onPressed: none)],
  ),
  'toolbar': () => const WeToolbar(
    semanticLabel: 'Text',
    children: [
      WeIconButton(
        icon: WeIcon(WeIcons.pencil),
        semanticLabel: 'Edit',
        onPressed: none,
      ),
      WeToolbarDivider(),
      WeIconButton(
        icon: WeIcon(WeIcons.delete),
        semanticLabel: 'Delete',
        onPressed: none,
      ),
    ],
  ),
  'floating button': () => const WeFloatingActionButton(
    icon: WeIcon(WeIcons.add),
    label: Text('Write'),
    onPressed: none,
  ),
  'link': () =>
      const WeLink(onPressed: none, child: Text('How hours are counted')),
  'banner': () => const WeBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [WeButton(onPressed: none, child: Text('Choose a plan'))],
    onDismiss: none,
  ),
  'app bar': () => const WeAppBar(
    title: Text('Studio map'),
    actions: [
      WeIconButton(
        icon: WeIcon(WeIcons.more),
        semanticLabel: 'More',
        onPressed: none,
      ),
    ],
  ),
  'breadcrumb': () => const WeBreadcrumb(
    crumbs: [
      WeCrumb(label: 'Projects', onPressed: none),
      WeCrumb(label: 'Old town walk', onPressed: none),
      WeCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const WeMenuBar(
    semanticLabel: 'Menus',
    menus: [
      WeMenuEntry(
        label: 'File',
        children: [WeMenuEntry(label: 'New', onPressed: none)],
      ),
      WeMenuEntry(
        label: 'Edit',
        children: [WeMenuEntry(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'pagination': () =>
      const WePagination(page: 4, pageCount: 24, onChanged: any),
  'page dots': () =>
      const WePageDots(pageCount: 5, page: 1, onPageChanged: any),
  'steps': () => const WeStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    currentStep: 1,
  ),
  'navigation bar': () => const WeNavigationBar(
    destinations: places,
    selectedIndex: 0,
    onDestinationSelected: any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: WeNavigationRail(
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: WeNavigationRail(
      extended: true,
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'checkbox group': () => WeCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'search field': () => const WeSearchField(hintText: 'Search tasks'),
  'password field': () => const WePasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const WeNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: any,
  ),
  'one-time code': () =>
      const WeOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'a form with a fault': () => const WeListGroup(
    header: Text('Payment'),
    children: [
      WeTextField(labelText: 'Name', hintText: 'As on the card'),
      WeTextField(labelText: 'Amount', errorText: 'At most 8 figures'),
      WeTextField(
        labelText: 'Note',
        hintText: 'What it is for',
        helperText: 'Only you see it.',
      ),
      WeListTile(title: Text('Receipts'), onTap: none),
    ],
  ),
  'combobox': () => WeCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: any,
  ),
  'tag input': () => const WeTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: any,
  ),
  'file upload': () => const WeFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: none,
    onRemoved: any,
  ),
  'rating': () => const WeRating(value: 3, onChanged: any),
  'range slider': () => const WeRangeSlider(
    values: WeRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: any,
  ),
  'calendar': () => WeCalendar(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: any,
  ),
  'range calendar': () => WeCalendar.range(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedRange: WeDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: any,
  ),
  'date picker': () => WeDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date range picker': () => WeDateRangePicker(
    labelText: 'Leave',
    value: WeDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'ranges with a name': () => WeCalendar.range(
    firstDate: first,
    lastDate: last,
    currentDate: DateTime(2026, 6, 18),
    selectedRange: WeDateRange(
      start: DateTime(2026, 6, 12),
      end: DateTime(2026, 6, 18),
    ),
    onRangeChanged: any,
    namedRanges: [
      const RawNamedDateRange.today('Today'),
      RawNamedDateRange.lastDays(7, 'Last 7 days'),
      RawNamedDateRange.lastDays(14, 'Last 14 days'),
      const RawNamedDateRange.thisMonth('This month'),
      const RawNamedDateRange.lastMonth('Last month'),
    ],
  ),
  'date field': () =>
      const WeDateField(labelText: 'Born', value: null, onChanged: any),
  'typed day': () => WeDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: any,
  ),
  'time field': () => const WeTimeField(
    labelText: 'Starts at',
    value: WeTimeOfDay(hour: 9, minute: 15),
    onChanged: any,
  ),
  'time range picker': () => const WeTimeRangePicker(
    labelText: 'Working hours',
    value: RawTimeRange(
      WeTimeOfDay(hour: 22, minute: 0),
      WeTimeOfDay(hour: 6, minute: 30),
    ),
    onChanged: any,
  ),
  'calendar of months': () => WeCalendar(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2020, 3),
    lastDate: DateTime(2030, 9),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 9),
    onDateChanged: any,
  ),
  'ruler': () =>
      const WeRulerPicker(value: 64, semanticLabel: 'Weight', onChanged: any),
  'dial': () => const WeDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'wheels': () => WeWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      WeWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      WeWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: any,
  ),
  'colour picker': () => const WeColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      WeCheckbox(value: true, onChanged: any, label: Text('Email')),
      WeCheckbox(value: false, onChanged: any, label: Text('Post')),
      WeSwitch(value: false, onChanged: any, label: Text('Reminders')),
      WeSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'radio group': () => WeRadioGroup<int>(
    labelText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented button': () => const WeSegmentedButton<int>(
    semanticLabel: 'View',
    segments: view,
    value: 1,
    onChanged: any,
  ),
  'chips': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      WeChip(label: Text('Saved'), selected: true, onSelected: any),
      WeChip(label: Text('Unread'), selected: false, onSelected: any),
    ],
  ),
  'slider': () =>
      const WeSlider(value: 0.4, semanticLabel: 'Volume', onChanged: any),
  'text field': () =>
      const WeTextField(labelText: 'Name', hintText: 'As on the passport'),
  'select': () => const WeSelect<String>(
    labelText: 'Paper',
    items: [
      WeSelectItem(value: 'A4', label: 'A4'),
      WeSelectItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'list group': () => const WeListGroup(
    header: Text('Reminders'),
    children: [
      WeListTile(title: Text('Every day'), onTap: none),
      WeListTile(title: Text('Every week'), selected: true, onTap: none),
    ],
  ),
  'card': () => const WeCard(onTap: none, child: Text('Studio map')),
  'accordion': () => const WeAccordion<String>(
    children: [
      WeDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      WeDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => WeReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: WeSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => WeCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => WeCard(child: Text('Room $index')),
  ),
  'column chart': () => const WeBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      WeChartSeries(
        label: 'Hours',
        points: [WeChartPoint(0, 6), WeChartPoint(1, 7), WeChartPoint(2, 5)],
      ),
    ],
  ),
  'heatmap': () => const WeHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const WeStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: WeStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const WeTimeline(
    entries: [
      WeTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      WeTimelineEntry(
        title: Text('On its way'),
        status: WeTimelineStatus.current,
      ),
      WeTimelineEntry(
        title: Text('Delivered'),
        status: WeTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      WeTaskMark(state: WeTaskState.working),
      WeSpinner(),
      SizedBox(
        width: 120,
        child: WeProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      WeSkeleton(width: 120, height: 20),
      WeTag(label: Text('Running'), tone: WeTone.success),
      WeBadge(label: '3'),
    ],
  ),
  'code': () => WeCodeBlock('flutter pub get', label: 'Terminal'),
  'long code': () => WeCodeBlock(
    'flutter pub add we_design_ui && flutter run --release -d chrome',
  ),
  'sound': () => const WeSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: any,
  ),
};

/// What opens, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showWeDialog<void>(
    context: context,
    builder: (context) => const WeDialog(
      title: Text('Rename'),
      content: WeTextField(labelText: 'Name'),
      actions: [
        WeButton.text(onPressed: none, child: Text('Cancel')),
        WeButton.primary(onPressed: none, child: Text('Save')),
      ],
    ),
  ),
  'bottom sheet': (context) => showWeBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [WeButton.primary(onPressed: none, child: Text('Add'))],
    builder: (context) => const WeTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showWeSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    actions: const [WeButton.primary(onPressed: none, child: Text('Apply'))],
    builder: (context) => const WeTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showWeCommandPalette(
    context,
    commands: const [
      WeCommand(label: 'New task', group: 'Tasks', onPressed: none),
      WeCommand(label: 'Go to reports', group: 'Places', onPressed: none),
      WeCommand(label: 'Go to settings', group: 'Places', onPressed: none),
    ],
  ),
  'action sheet': (context) => showWeActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      WeSheetAction('Open', onPressed: none),
      WeSheetAction('Delete', onPressed: none, isDestructiveAction: true),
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
      const WeSlideToConfirm(label: 'Slide to pay', onConfirm: none),
  'hold to confirm': () => const WeHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => WeMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: WeTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => WeTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: WeThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: WeBoard<String>(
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
  'data table with more': () => _Owned<WeDataTableController<String>>(
    create: () => WeDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [WeDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => WeDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const WeMeter.parts(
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
