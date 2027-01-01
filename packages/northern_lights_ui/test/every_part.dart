import 'package:northern_lights_ui/northern_lights_ui.dart';

void none() {}
void any(Object? value) {}

const places = [
  AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Today'),
  AuroraDestination(
    icon: AuroraIcon(AuroraIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  AuroraDestination(icon: AuroraIcon(AuroraIcons.chart), label: 'Reports'),
];
const view = [
  AuroraSegment(value: 1, label: 'List'),
  AuroraSegment(value: 2, label: 'Board'),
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
      AuroraButton.primary(onPressed: none, child: Text('Save')),
      AuroraButton(onPressed: none, child: Text('Add to today')),
      AuroraButton.text(onPressed: none, child: Text('Later')),
      AuroraButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const AuroraButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      AuroraButtonGroupItem(label: 'Smaller', onPressed: none),
      AuroraButtonGroupItem(label: 'Larger', onPressed: none),
    ],
  ),
  'toggle group': () => const AuroraToggleGroup<int>(
    semanticLabel: 'View',
    options: view,
    selected: {1},
    onSelectionChanged: any,
  ),
  'split button': () => const AuroraSplitButton.primary(
    label: 'Send',
    onPressed: none,
    actions: [AuroraSplitAction(label: 'Send later', onPressed: none)],
  ),
  'toolbar': () => const AuroraToolbar(
    semanticLabel: 'Text',
    children: [
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.edit),
        semanticLabel: 'Edit',
        onPressed: none,
      ),
      AuroraToolbarDivider(),
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.trash),
        semanticLabel: 'Delete',
        onPressed: none,
      ),
    ],
  ),
  'floating button': () => const AuroraFloatingActionButton(
    icon: AuroraIcon(AuroraIcons.add),
    label: Text('Write'),
    onPressed: none,
  ),
  'link': () =>
      const AuroraLink(onPressed: none, child: Text('How hours are counted')),
  'banner': () => const AuroraBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [AuroraButton(onPressed: none, child: Text('Choose a plan'))],
    onDismiss: none,
  ),
  'app bar': () => const AuroraAppBar(
    title: Text('Studio map'),
    actions: [
      AuroraIconButton.plain(
        icon: AuroraIcon(AuroraIcons.more),
        semanticLabel: 'More',
        onPressed: none,
      ),
    ],
  ),
  'breadcrumb': () => const AuroraBreadcrumb(
    crumbs: [
      AuroraCrumb(label: 'Projects', onPressed: none),
      AuroraCrumb(label: 'Old town walk', onPressed: none),
      AuroraCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const AuroraMenuBar(
    semanticLabel: 'Menus',
    menus: [
      AuroraMenuEntry(
        label: 'File',
        children: [AuroraMenuEntry(label: 'New', onPressed: none)],
      ),
      AuroraMenuEntry(
        label: 'Edit',
        children: [AuroraMenuEntry(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'pagination': () =>
      const AuroraPagination(page: 4, pageCount: 24, onChanged: any),
  'page dots': () =>
      const AuroraPageDots(pageCount: 5, page: 1, onPageChanged: any),
  'steps': () => const AuroraStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    currentStep: 1,
  ),
  'navigation bar': () => const AuroraNavigationBar(
    destinations: places,
    selectedIndex: 0,
    onDestinationSelected: any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: AuroraNavigationRail(
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: AuroraNavigationRail(
      extended: true,
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'checkbox group': () => AuroraCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'search field': () => const AuroraSearchField(hintText: 'Search tasks'),
  'password field': () => const AuroraPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const AuroraNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: any,
  ),
  'one-time code': () =>
      const AuroraOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => AuroraCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: any,
  ),
  'tag input': () => const AuroraTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: any,
  ),
  'file upload': () => const AuroraFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: none,
    onRemoved: any,
  ),
  'rating': () => const AuroraRating(value: 3, onChanged: any),
  'range slider': () => const AuroraRangeSlider(
    values: AuroraRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: any,
  ),
  'calendar': () => AuroraCalendar(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: any,
  ),
  'range calendar': () => AuroraCalendar.range(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedRange: AuroraDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: any,
  ),
  'date picker': () => AuroraDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date range picker': () => AuroraDateRangePicker(
    labelText: 'Leave',
    value: AuroraDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date field': () =>
      const AuroraDateField(labelText: 'Born', value: null, onChanged: any),
  'typed day': () => AuroraDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: any,
  ),
  'time field': () => const AuroraTimeField(
    labelText: 'Starts at',
    value: AuroraTimeOfDay(hour: 9, minute: 15),
    onChanged: any,
  ),
  'time range picker': () => const AuroraTimeRangePicker(
    labelText: 'Working hours',
    value: RawTimeRange(
      AuroraTimeOfDay(hour: 22, minute: 0),
      AuroraTimeOfDay(hour: 6, minute: 30),
    ),
    onChanged: any,
  ),
  'calendar of months': () => AuroraCalendar(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2020, 3),
    lastDate: DateTime(2030, 9),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 9),
    onDateChanged: any,
  ),
  'ruler': () => const AuroraRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: any,
  ),
  'dial': () => const AuroraDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'wheels': () => AuroraWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      AuroraWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      AuroraWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: any,
  ),
  'colour picker': () => const AuroraColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      AuroraCheckbox(value: true, onChanged: any, label: Text('Email')),
      AuroraCheckbox(value: false, onChanged: any, label: Text('Post')),
      AuroraSwitch(value: false, onChanged: any, label: Text('Reminders')),
      AuroraSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'radio group': () => AuroraRadioGroup<int>(
    labelText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented button': () => const AuroraSegmentedButton<int>(
    semanticLabel: 'View',
    segments: view,
    value: 1,
    onChanged: any,
  ),
  'chips': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      AuroraChip(label: Text('Saved'), selected: true, onSelected: any),
      AuroraChip(label: Text('Unread'), selected: false, onSelected: any),
    ],
  ),
  'slider': () =>
      const AuroraSlider(value: 0.4, semanticLabel: 'Volume', onChanged: any),
  'text field': () =>
      const AuroraTextField(labelText: 'Name', hintText: 'As on the passport'),
  'select': () => const AuroraSelect<String>(
    labelText: 'Paper',
    items: [
      AuroraSelectItem(value: 'A4', label: 'A4'),
      AuroraSelectItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'list group': () => const AuroraListGroup(
    divided: true,
    header: Text('Reminders'),
    children: [
      AuroraListTile(title: Text('Every day'), onTap: none),
      AuroraListTile(title: Text('Every week'), selected: true, onTap: none),
    ],
  ),
  'card': () => const AuroraCard(onTap: none, child: Text('Studio map')),
  'accordion': () => const AuroraAccordion<String>(
    children: [
      AuroraDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      AuroraDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => AuroraReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: AuroraSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => AuroraCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => AuroraCard(child: Text('Room $index')),
  ),
  'column chart': () => const AuroraBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      AuroraChartSeries(
        label: 'Hours',
        points: [
          AuroraChartPoint(0, 6),
          AuroraChartPoint(1, 7),
          AuroraChartPoint(2, 5),
        ],
      ),
    ],
  ),
  'heatmap': () => const AuroraHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const AuroraStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: AuroraStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const AuroraTimeline(
    entries: [
      AuroraTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      AuroraTimelineEntry(
        title: Text('On its way'),
        status: AuroraTimelineStatus.current,
      ),
      AuroraTimelineEntry(
        title: Text('Delivered'),
        status: AuroraTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      AuroraWorkMark(state: AuroraWorkState.working),
      AuroraSpinner(),
      SizedBox(
        width: 120,
        child: AuroraProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      AuroraSkeleton(width: 120, height: 20),
      AuroraTag(label: Text('Running'), active: true),
      AuroraBadge(label: '3'),
    ],
  ),
  'code': () => AuroraCodeBlock('flutter pub get', label: 'Terminal'),
  'long code': () => AuroraCodeBlock(
    'flutter pub add northern_lights_ui && flutter run --release -d chrome',
  ),
  'sound': () => const AuroraSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: any,
  ),
};

/// What opens, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showAuroraDialog<void>(
    context: context,
    builder: (context) => const AuroraDialog(
      title: Text('Rename'),
      content: AuroraTextField(labelText: 'Name'),
      actions: [
        AuroraButton.text(onPressed: none, child: Text('Cancel')),
        AuroraButton.primary(onPressed: none, child: Text('Save')),
      ],
    ),
  ),
  'bottom sheet': (context) => showAuroraBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [AuroraButton.primary(onPressed: none, child: Text('Add'))],
    builder: (context) => const AuroraTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showAuroraSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    actions: const [
      AuroraButton.primary(onPressed: none, child: Text('Apply')),
    ],
    builder: (context) => const AuroraTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showAuroraCommandPalette(
    context,
    commands: const [
      AuroraCommand(label: 'New task', group: 'Tasks', onPressed: none),
      AuroraCommand(label: 'Go to reports', group: 'Places', onPressed: none),
      AuroraCommand(label: 'Go to settings', group: 'Places', onPressed: none),
    ],
  ),
  'action sheet': (context) => showAuroraActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      AuroraSheetAction('Open', onPressed: none),
      AuroraSheetAction('Delete', onPressed: none, isDestructiveAction: true),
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
      const AuroraSlideToConfirm(label: 'Slide to pay', onConfirm: none),
  'hold to confirm': () => const AuroraHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => AuroraMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: AuroraTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => AuroraTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: AuroraThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: AuroraBoard<String>(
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
  'data table with more': () => _Owned<AuroraDataTableController<String>>(
    create: () => AuroraDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [AuroraDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => AuroraDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const AuroraMeter.parts(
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
