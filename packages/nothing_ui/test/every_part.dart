import 'package:nothing_ui/nothing_ui.dart';

void none() {}
void any(Object? value) {}

const places = [
  NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Today'),
  NothingDestination(
    icon: NothingIcon(NothingIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  NothingDestination(icon: NothingIcon(NothingIcons.chart), label: 'Reports'),
];
const view = [
  NothingSegment(value: 1, label: 'List'),
  NothingSegment(value: 2, label: 'Board'),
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
      NothingButton.primary(onPressed: none, child: Text('Save')),
      NothingButton(onPressed: none, child: Text('Add to today')),
      NothingButton.text(onPressed: none, child: Text('Later')),
      NothingButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'button group': () => const NothingButtonGroup(
    semanticLabel: 'Zoom',
    items: [
      NothingButtonGroupItem(label: 'Smaller', onPressed: none),
      NothingButtonGroupItem(label: 'Larger', onPressed: none),
    ],
  ),
  'toggle group': () => const NothingToggleGroup<int>(
    semanticLabel: 'View',
    options: view,
    selected: {1},
    onSelectionChanged: any,
  ),
  'split button': () => const NothingSplitButton.primary(
    label: 'Send',
    onPressed: none,
    actions: [NothingSplitAction(label: 'Send later', onPressed: none)],
  ),
  'toolbar': () => const NothingToolbar(
    semanticLabel: 'Text',
    children: [
      NothingIconButton.plain(
        icon: NothingIcon(NothingIcons.edit),
        semanticLabel: 'Edit',
        onPressed: none,
      ),
      NothingToolbarDivider(),
      NothingIconButton.plain(
        icon: NothingIcon(NothingIcons.trash),
        semanticLabel: 'Delete',
        onPressed: none,
      ),
    ],
  ),
  'floating button': () => const NothingFloatingActionButton(
    icon: NothingIcon(NothingIcons.add),
    label: Text('Write'),
    onPressed: none,
  ),
  'link': () =>
      const NothingLink(onPressed: none, child: Text('How hours are counted')),
  'banner': () => const NothingBanner(
    title: Text('Your trial ends on Friday'),
    message: Text('Choose a plan to keep the reports.'),
    actions: [NothingButton(onPressed: none, child: Text('Choose a plan'))],
    onDismiss: none,
  ),
  'app bar': () => const NothingAppBar(
    title: Text('Studio map'),
    actions: [
      NothingIconButton.plain(
        icon: NothingIcon(NothingIcons.more),
        semanticLabel: 'More',
        onPressed: none,
      ),
    ],
  ),
  'breadcrumb': () => const NothingBreadcrumb(
    crumbs: [
      NothingCrumb(label: 'Projects', onPressed: none),
      NothingCrumb(label: 'Old town walk', onPressed: none),
      NothingCrumb(label: 'Studio map'),
    ],
  ),
  'menu bar': () => const NothingMenuBar(
    semanticLabel: 'Menus',
    menus: [
      NothingMenuEntry(
        label: 'File',
        children: [NothingMenuEntry(label: 'New', onPressed: none)],
      ),
      NothingMenuEntry(
        label: 'Edit',
        children: [NothingMenuEntry(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'pagination': () =>
      const NothingPagination(page: 4, pageCount: 24, onChanged: any),
  'page dots': () =>
      const NothingPageDots(pageCount: 5, page: 1, onPageChanged: any),
  'steps': () => const NothingStepProgress(
    steps: ['Account', 'Workspace', 'People'],
    currentStep: 1,
  ),
  'navigation bar': () => const NothingNavigationBar(
    destinations: places,
    selectedIndex: 0,
    onDestinationSelected: any,
  ),
  'navigation rail': () => const SizedBox(
    height: 400,
    child: NothingNavigationRail(
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'sidebar': () => const SizedBox(
    height: 400,
    child: NothingNavigationRail(
      extended: true,
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
    ),
  ),
  'checkbox group': () => NothingCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'search field': () => const NothingSearchField(hintText: 'Search tasks'),
  'password field': () => const NothingPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'number field': () => const NothingNumberField(
    labelText: 'Copies',
    value: 3,
    suffixText: 'sheets',
    onChanged: any,
  ),
  'one-time code': () =>
      const NothingOtpField(labelText: 'Code', errorText: 'It is too old.'),
  'combobox': () => NothingCombobox<String>(
    labelText: 'City',
    options: const ['Beirut', 'Berlin'],
    displayStringForOption: (city) => city,
    onSelected: any,
  ),
  'tag input': () => const NothingTagInput<String>(
    labelText: 'Labels',
    values: ['Research', 'Field work in the old town'],
    onChanged: any,
  ),
  'file upload': () => const NothingFileUpload(
    labelText: 'Receipts',
    message: 'Drop files here, or',
    buttonLabel: 'Choose files',
    files: ['Map of the old studio, second proof.pdf'],
    onPressed: none,
    onRemoved: any,
  ),
  'rating': () => const NothingRating(value: 3, onChanged: any),
  'range slider': () => const NothingRangeSlider(
    values: NothingRangeValues(0.2, 0.7),
    startLabel: 'From',
    endLabel: 'To',
    onChanged: any,
  ),
  'calendar': () => NothingCalendar(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedDate: DateTime(2026, 6, 18),
    onDateChanged: any,
  ),
  'range calendar': () => NothingCalendar.range(
    firstDate: first,
    lastDate: last,
    currentDate: today,
    selectedRange: NothingDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: any,
  ),
  'date picker': () => NothingDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date range picker': () => NothingDateRangePicker(
    labelText: 'Leave',
    value: NothingDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: first,
    lastDate: last,
    onChanged: any,
  ),
  'date field': () =>
      const NothingDateField(labelText: 'Born', value: null, onChanged: any),
  'typed day': () => NothingDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: any,
  ),
  'time field': () => const NothingTimeField(
    labelText: 'Starts at',
    value: NothingTimeOfDay(hour: 9, minute: 15),
    onChanged: any,
  ),
  'time range picker': () => const NothingTimeRangePicker(
    labelText: 'Working hours',
    value: RawTimeRange(
      NothingTimeOfDay(hour: 22, minute: 0),
      NothingTimeOfDay(hour: 6, minute: 30),
    ),
    onChanged: any,
  ),
  'calendar of months': () => NothingCalendar(
    unit: RawCalendarUnit.month,
    firstDate: DateTime(2020, 3),
    lastDate: DateTime(2030, 9),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 9),
    onDateChanged: any,
  ),
  'ruler': () => const NothingRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: any,
  ),
  'dial': () => const NothingDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'wheels': () => NothingWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      NothingWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      NothingWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: any,
  ),
  'colour picker': () => const NothingColorPicker(
    value: Color(0xFF3F8F8A),
    showAlpha: true,
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      NothingCheckbox(value: true, onChanged: any, label: Text('Email')),
      NothingCheckbox(value: false, onChanged: any, label: Text('Post')),
      NothingSwitch(value: false, onChanged: any, label: Text('Reminders')),
      NothingSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'radio group': () => NothingRadioGroup<int>(
    labelText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented button': () => const NothingSegmentedButton<int>(
    semanticLabel: 'View',
    segments: view,
    value: 1,
    onChanged: any,
  ),
  'chips': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      NothingChip(label: Text('Saved'), selected: true, onSelected: any),
      NothingChip(label: Text('Unread'), selected: false, onSelected: any),
    ],
  ),
  'slider': () =>
      const NothingSlider(value: 0.4, semanticLabel: 'Volume', onChanged: any),
  'text field': () =>
      const NothingTextField(labelText: 'Name', hintText: 'As on the passport'),
  'select': () => const NothingSelect<String>(
    labelText: 'Paper',
    items: [
      NothingSelectItem(value: 'A4', label: 'A4'),
      NothingSelectItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'list group': () => const NothingListGroup(
    header: Text('Reminders'),
    children: [
      NothingListTile(title: Text('Every day'), onTap: none),
      NothingListTile(title: Text('Every week'), selected: true, onTap: none),
    ],
  ),
  'card': () => const NothingCard(onTap: none, child: Text('Studio map')),
  'accordion': () => const NothingAccordion<String>(
    children: [
      NothingDisclosure(
        value: 'returns',
        title: Text('Can I send it back?'),
        child: Text('Within thirty days.'),
      ),
      NothingDisclosure(
        value: 'repairs',
        title: Text('Do you repair it?'),
        child: Text('Bring it to the workshop.'),
      ),
    ],
  ),
  'reorderable list': () => NothingReorderableList<String>(
    items: const ['Lisbon', 'Porto'],
    labelOf: (stop) => stop,
    shrinkWrap: true,
    onReorder: (_, _) {},
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: NothingSplitView(
      semanticLabel: 'Width of the list',
      minFirst: 60,
      minSecond: 60,
      first: Text('List'),
      second: Text('File'),
    ),
  ),
  'carousel': () => NothingCarousel(
    itemCount: 3,
    height: 120,
    semanticLabel: 'Rooms',
    itemBuilder: (context, index) => NothingCard(child: Text('Room $index')),
  ),
  'column chart': () => const NothingBarChart(
    semanticLabel: 'Hours this week',
    categories: ['Mon', 'Tue', 'Wed'],
    series: [
      NothingChartSeries(
        label: 'Hours',
        points: [
          NothingChartPoint(0, 6),
          NothingChartPoint(1, 7),
          NothingChartPoint(2, 5),
        ],
      ),
    ],
  ),
  'heatmap': () => const NothingHeatmap(
    semanticLabel: 'Visits',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  'stat': () => const NothingStat(
    label: 'Revenue',
    value: '12 400',
    change: '12%',
    trend: NothingStatTrend.up,
    comparison: 'vs last month',
  ),
  'timeline': () => const NothingTimeline(
    entries: [
      NothingTimelineEntry(title: Text('Packed'), time: Text('09:10')),
      NothingTimelineEntry(
        title: Text('On its way'),
        status: NothingTimelineStatus.current,
      ),
      NothingTimelineEntry(
        title: Text('Delivered'),
        status: NothingTimelineStatus.upcoming,
      ),
    ],
  ),
  'work': () => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      NothingWorkMark(state: NothingWorkState.working),
      NothingSpinner(),
      SizedBox(
        width: 120,
        child: NothingProgressBar(value: 0.4, semanticLabel: 'Sending'),
      ),
      NothingSkeleton(width: 120, height: 20),
      NothingTag(label: Text('Running'), active: true),
      NothingBadge(label: '3'),
    ],
  ),
  'code': () => NothingCodeBlock('flutter pub get', label: 'Terminal'),
  'long code': () => NothingCodeBlock(
    'flutter pub add nothing_ui && flutter run --release -d chrome',
  ),
  'sound': () => const NothingSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: any,
  ),
};

/// What opens, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showNothingDialog<void>(
    context: context,
    builder: (context) => const NothingDialog(
      title: Text('Rename'),
      content: NothingTextField(labelText: 'Name'),
      actions: [
        NothingButton.text(onPressed: none, child: Text('Cancel')),
        NothingButton.primary(onPressed: none, child: Text('Save')),
      ],
    ),
  ),
  'bottom sheet': (context) => showNothingBottomSheet<void>(
    context: context,
    title: const Text('New task'),
    actions: const [NothingButton.primary(onPressed: none, child: Text('Add'))],
    builder: (context) => const NothingTextField(labelText: 'Name'),
  ),
  'side sheet': (context) => showNothingSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    actions: const [
      NothingButton.primary(onPressed: none, child: Text('Apply')),
    ],
    builder: (context) => const NothingTextField(labelText: 'Name'),
  ),
  'command palette': (context) => showNothingCommandPalette(
    context,
    commands: const [
      NothingCommand(label: 'New task', group: 'Tasks', onPressed: none),
      NothingCommand(label: 'Go to reports', group: 'Places', onPressed: none),
      NothingCommand(label: 'Go to settings', group: 'Places', onPressed: none),
    ],
  ),
  'action sheet': (context) => showNothingActionSheet(
    context: context,
    title: const Text('Studio map'),
    actions: const [
      NothingSheetAction('Open', onPressed: none),
      NothingSheetAction('Delete', onPressed: none, isDestructiveAction: true),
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
      const NothingSlideToConfirm(label: 'Slide to pay', onConfirm: none),
  'hold to confirm': () => const NothingHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: none,
  ),
  'mentions': () => _Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => NothingMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: NothingTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => _Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => NothingTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: NothingThumbnail(images: _pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: NothingBoard<String>(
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
  'data table with more': () => _Owned<NothingDataTableController<String>>(
    create: () => NothingDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [NothingDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => NothingDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'meter of parts': () => const NothingMeter.parts(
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
