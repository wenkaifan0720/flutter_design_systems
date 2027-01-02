import 'package:spectrum_ui/spectrum_ui.dart';

void none() {}
void any(Object? value) {}

const hoursSeries = SpectrumChartSeries(
  label: 'Hours',
  points: [
    SpectrumChartPoint(0, 6),
    SpectrumChartPoint(1, 7.5),
    SpectrumChartPoint(2, 5),
    SpectrumChartPoint(3, 8),
    SpectrumChartPoint(4, 4),
  ],
);

const plannedSeries = SpectrumChartSeries(
  label: 'Planned',
  points: [
    SpectrumChartPoint(0, 5),
    SpectrumChartPoint(1, 6),
    SpectrumChartPoint(2, 6),
    SpectrumChartPoint(3, 7),
    SpectrumChartPoint(4, 6),
  ],
);

Widget _picture(BuildContext context) =>
    const ColoredBox(color: Color(0xFFB05A3C));

const List<RawViewerImage> pictures = [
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

const List<SpectrumDestination> places = [
  SpectrumDestination(icon: SpectrumIcon(SpectrumIcons.home), label: 'Home'),
  SpectrumDestination(
    icon: SpectrumIcon(SpectrumIcons.folder),
    label: 'Projects',
    badge: '3',
  ),
  SpectrumDestination(
    icon: SpectrumIcon(SpectrumIcons.calendar),
    label: 'Calendar',
  ),
];

const _facts = <RawFilterField<Object?>>[
  RawFilterField.number('hours', label: 'Hours'),
  RawFilterField.date('due', label: 'Due date'),
  RawFilterField.choice(
    'project',
    label: 'Project',
    options: [RawFilterOption('guide', 'Field guide')],
  ),
  RawFilterField.yesNo('done', label: 'Done'),
];

const _filter = RawFilterGroup.all([
  RawFilterCondition('hours', RawFilterOperator.greaterThan, 2),
  RawFilterCondition(
    'due',
    RawFilterOperator.before,
    RawFilterDate.weekday(DateTime.friday),
  ),
  RawFilterCondition('project', RawFilterOperator.anyOf, {'guide'}),
  RawFilterCondition('done', RawFilterOperator.equalTo, true),
]);

/// Each part by its name, as an app writes it.
final Map<String, Widget Function()> everyPart = {
  'buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.accent,
        child: Text('Publish'),
      ),
      SpectrumButton(onPressed: none, child: Text('Save')),
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.secondary,
        child: Text('Later'),
      ),
      SpectrumButton(
        onPressed: none,
        variant: SpectrumButtonVariant.negative,
        child: Text('Delete'),
      ),
      SpectrumButton(
        onPressed: none,
        fillStyle: SpectrumFillStyle.outline,
        icon: SpectrumIcon(SpectrumIcons.add),
        child: Text('New project'),
      ),
      SpectrumButton(onPressed: null, child: Text('Off')),
    ],
  ),
  'action buttons': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      SpectrumActionButton(onPressed: none, child: Text('Edit')),
      SpectrumActionButton(onPressed: none, quiet: true, child: Text('Copy')),
      SpectrumActionButton.icon(
        onPressed: none,
        icon: SpectrumIcon(SpectrumIcons.edit),
        semanticLabel: 'Edit',
      ),
      SpectrumToggleButton(
        isSelected: true,
        onChanged: any,
        child: Text('Pinned'),
      ),
      SpectrumCloseButton(onPressed: none),
    ],
  ),
  'action button group': () => const SpectrumActionButtonGroup(
    density: SpectrumGroupDensity.compact,
    children: [
      SpectrumActionButton(onPressed: none, child: Text('Cut')),
      SpectrumActionButton(onPressed: none, child: Text('Copy')),
    ],
  ),
  'toggle button group': () => const SpectrumToggleButtonGroup<int>(
    semanticLabel: 'Text',
    options: [
      SpectrumToggleOption(value: 1, label: 'Bold'),
      SpectrumToggleOption(value: 2, label: 'Italic'),
    ],
    selected: {1},
    onSelectionChanged: any,
  ),
  'text field': () => const SpectrumTextField(
    labelText: 'Name',
    hintText: 'As on the passport',
  ),
  'text field in error': () => const SpectrumTextField(
    labelText: 'Email',
    required: true,
    errorText: 'Add the part after the @',
  ),
  'text area': () => const SpectrumTextField(
    labelText: 'Notes',
    helperText: 'Only the team reads them',
    minLines: 3,
    maxLines: null,
  ),
  'search field': () => const SpectrumSearchField(hintText: 'Search tasks'),
  'picker': () => const SpectrumPicker<String>(
    labelText: 'Paper',
    items: [
      SpectrumPickerItem(value: 'A4', label: 'A4'),
      SpectrumPickerItem(value: 'A3', label: 'A3'),
    ],
    value: 'A4',
    onChanged: any,
  ),
  'quiet picker': () => const SpectrumPicker<String>(
    semanticLabel: 'Sort by',
    quiet: true,
    items: [
      SpectrumPickerItem(value: 'name', label: 'Name'),
      SpectrumPickerItem(value: 'date', label: 'Date changed'),
    ],
    value: 'name',
    onChanged: any,
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      SpectrumCheckbox(value: true, onChanged: any, label: Text('Email')),
      SpectrumCheckbox(value: false, onChanged: any, label: Text('Post')),
      SpectrumSwitch(value: false, onChanged: any, label: Text('Reminders')),
      SpectrumSwitch(value: true, onChanged: any, label: Text('Sounds')),
    ],
  ),
  'checkbox group': () => SpectrumCheckboxGroup<int>(
    labelText: 'Days at the studio',
    selectAllLabel: 'All days',
    options: const [1, 2],
    labelOf: (day) => 'Day $day',
    value: const {1},
    onChanged: any,
  ),
  'radio group': () => SpectrumRadioGroup<int>(
    labelText: 'Delivery',
    options: const [1, 2],
    labelOf: (way) => 'Way $way',
    groupValue: 1,
    onChanged: any,
  ),
  'segmented control': () => const SpectrumSegmentedControl<int>(
    semanticLabel: 'View',
    segments: [
      SpectrumSegment(value: 1, label: 'List'),
      SpectrumSegment(value: 2, label: 'Board'),
    ],
    value: 1,
    onChanged: any,
  ),
  'tabs': () => const SpectrumTabs(
    tabs: [
      SpectrumTab(label: 'Tasks'),
      SpectrumTab(label: 'Files'),
      SpectrumTab(label: 'Comments'),
    ],
    selectedIndex: 0,
    onChanged: any,
  ),
  'tabs in a column': () => const SpectrumTabs(
    direction: Axis.vertical,
    tabs: [
      SpectrumTab(label: 'Tasks'),
      SpectrumTab(label: 'Files'),
    ],
    selectedIndex: 0,
    onChanged: any,
  ),
  'card': () => const SpectrumCard(
    title: Text('Harbour film'),
    description: Text('Six minutes, for the museum'),
    onPressed: none,
  ),
  'chosen card': () => const SpectrumCard(
    preview: ColoredBox(color: Color(0xFF8AA9D6)),
    title: Text('Harbour film'),
    isSelected: true,
    onSelectedChanged: any,
  ),
  'list': () => const SpectrumList(
    children: [
      SpectrumListTile(title: Text('Research'), onPressed: none),
      SpectrumListTile(
        title: Text('Design'),
        description: Text('Three files'),
        leading: SpectrumIcon(SpectrumIcons.folder),
        onPressed: none,
      ),
      SpectrumListTile(
        title: Text('Review'),
        isSelected: true,
        onSelectedChanged: any,
      ),
    ],
  ),
  'progress': () => const Column(
    spacing: 12,
    children: [
      SpectrumProgressBar(value: 0.4, labelText: 'Uploading'),
      SpectrumProgressCircle(value: 0.4, semanticLabel: 'Uploading'),
      SpectrumProgressCircle(),
    ],
  ),
  'links': () => const Wrap(
    spacing: 16,
    children: [
      SpectrumLink(onPressed: none, child: Text('Read the guide')),
      SpectrumLink(
        onPressed: none,
        quiet: true,
        secondary: true,
        child: Text('All projects'),
      ),
    ],
  ),
  'badges': () => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final fill in SpectrumBadgeFill.values)
        for (final tone in SpectrumTone.values)
          SpectrumBadge(tone: tone, fillStyle: fill, child: const Text('Late')),
      const SpectrumStatusLight(
        tone: SpectrumTone.positive,
        child: Text('On time'),
      ),
      const SpectrumStatusLight(child: Text('Paused')),
      const SpectrumNotificationBadge(
        count: 12,
        child: SpectrumIcon(SpectrumIcons.bell),
      ),
    ],
  ),
  'avatars': () => const SpectrumAvatarGroup(
    max: 2,
    size: 32,
    labelText: 'Four people',
    children: [
      SpectrumAvatar(initials: 'AL', size: 32),
      SpectrumAvatar(initials: 'MK', size: 32, hue: SpectrumHue.purple),
      SpectrumAvatar(size: 32),
      SpectrumAvatar(size: 32),
    ],
  ),
  'tags': () => const SpectrumTagGroup(
    labelText: 'Kinds',
    helperText: 'Used by the search',
    children: [
      SpectrumTag(label: Text('Film'), selected: true, onSelected: any),
      SpectrumTag(label: Text('Print'), selected: false, onSelected: any),
      SpectrumTag(label: Text('Web'), onRemoved: none),
      SpectrumTag(label: Text('Map'), selected: true, onRemoved: none),
      SpectrumTag(label: Text('Sound')),
    ],
  ),
  'meter': () => const SpectrumMeter(
    labelText: 'Storage',
    value: 0.82,
    high: 0.8,
    optimum: 0,
  ),
  'tooltip': () => const SpectrumTooltip(
    message: 'Change the words',
    child: SpectrumActionButton.icon(
      onPressed: none,
      icon: SpectrumIcon(SpectrumIcons.edit),
      semanticLabel: 'Edit',
    ),
  ),
  'phone field': () => const SpectrumPhoneField(
    labelText: 'Phone',
    value: RawPhoneNumber('+442079460018'),
    onChanged: any,
  ),
  'money field': () => const SpectrumMoneyField(
    labelText: 'Budget',
    value: RawMoney(123450, 'EUR'),
    onChanged: any,
  ),
  'money field with currencies': () => const SpectrumMoneyField(
    labelText: 'Rate',
    value: RawMoney(8500, 'EUR'),
    currencies: ['EUR', 'USD'],
    onChanged: any,
  ),
  'number field': () => const SpectrumNumberField(
    labelText: 'Hours',
    value: 12,
    suffix: Text('h'),
    onChanged: any,
  ),
  'combo box': () => const SpectrumComboBox<String>(
    labelText: 'City',
    options: ['Lisbon', 'Lyon', 'Turin'],
    value: 'Lyon',
    onSelected: any,
  ),
  'password field': () => const SpectrumPasswordField(
    labelText: 'Password',
    helperText: 'At least twelve letters.',
  ),
  'inline alerts': () => Column(
    spacing: 12,
    children: [
      for (final fill in SpectrumAlertFill.values)
        for (final tone in SpectrumTone.values)
          SpectrumInlineAlert(
            tone: tone,
            fillStyle: fill,
            title: const Text('Your trial ends on Friday'),
            message: const Text('Choose a plan to keep the reports.'),
            onDismiss: tone == SpectrumTone.neutral ? none : null,
          ),
    ],
  ),
  'keys and dividers': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      SpectrumKbd('⌘K'),
      SpectrumDivider(),
      SpectrumDivider(size: SpectrumDividerSize.l),
    ],
  ),
  'accordion': () => const SpectrumAccordion<int>(
    initiallyExpanded: {1},
    children: [
      SpectrumDisclosure(
        value: 1,
        title: Text('Hours'),
        trailing: SpectrumActionButton(
          onPressed: none,
          size: SpectrumSize.s,
          child: Text('Edit'),
        ),
        child: Text('They are counted by the quarter.'),
      ),
      SpectrumDisclosure(
        value: 2,
        title: Text('Invoices'),
        child: Text('They go out on the first of the month.'),
      ),
    ],
  ),
  'contents': () => SizedBox(
    height: 300,
    child: SpectrumContents(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final title in const ['Account', 'Display', 'Billing']) ...[
              SpectrumSectionHeader(title: Text(title)),
              const SizedBox(height: 300),
            ],
          ],
        ),
      ),
    ),
  ),
  'breadcrumbs': () => const SpectrumBreadcrumbs(
    crumbs: [
      SpectrumCrumb(label: 'Projects', onPressed: none),
      SpectrumCrumb(label: 'City museum', onPressed: none),
      SpectrumCrumb(label: 'Harbour film', onPressed: none),
      SpectrumCrumb(label: 'Second cut'),
    ],
  ),
  'select boxes': () => const SpectrumSelectBoxes<int>(
    semanticLabel: 'What for',
    boxes: [
      SpectrumSelectBox(
        value: 1,
        label: 'Travel',
        illustration: SpectrumIllustration(SpectrumIllustrations.paperairplane),
      ),
      SpectrumSelectBox(value: 2, label: 'Office'),
    ],
    value: 1,
    onChanged: any,
  ),
  'several select boxes': () => const SpectrumSelectBoxes<int>.multiple(
    semanticLabel: 'What for',
    direction: Axis.horizontal,
    boxes: [
      SpectrumSelectBox(
        value: 1,
        label: 'Travel',
        description: 'Trains, hotels and meals on the way',
        illustration: SpectrumIllustration(SpectrumIllustrations.paperairplane),
      ),
      SpectrumSelectBox(value: 2, label: 'Office'),
    ],
    selected: {1},
    onSelectionChanged: any,
  ),
  'illustrated message': () => const SpectrumIllustratedMessage(
    illustration: SpectrumIllustration(SpectrumIllustrations.noSearchResults),
    title: Text('Nothing found'),
    message: Text('Try another word.'),
    actions: [SpectrumButton(onPressed: none, child: Text('Show all'))],
  ),
  'drop zone': () => const SpectrumDropZone(
    child: SpectrumIllustratedMessage(
      illustration: SpectrumIllustration(SpectrumIllustrations.cloudUpload),
      title: Text('Drop your receipts'),
      actions: [SpectrumButton(onPressed: none, child: Text('Choose files'))],
    ),
  ),
  'skeleton': () => const Column(
    spacing: 8,
    children: [
      SpectrumSkeleton(semanticLabel: 'Loading'),
      SpectrumSkeleton.text(),
      SpectrumSkeleton.circle(),
    ],
  ),
  'contextual help': () => const SpectrumContextualHelp(
    title: Text('How hours are counted'),
    message: Text('By the quarter, from the first note of the day.'),
  ),
  'popover': () => SpectrumPopover(
    semanticLabel: 'Filter',
    builder: (context, anchor) => SpectrumActionButton(
      onPressed: anchor.toggle,
      child: const Text('Filter'),
    ),
    content: (context, close) => const Text('Only open tasks'),
  ),
  'counter and media': () => const Column(
    children: [
      SpectrumCounter(value: 1204),
      SpectrumMedia(aspectRatio: 2, caption: Text('The harbour at six')),
    ],
  ),
  'date field': () => SpectrumDateField(
    labelText: 'Born',
    value: DateTime(2026, 6, 18),
    onChanged: any,
  ),
  'time field': () => const SpectrumTimeField(
    labelText: 'Starts at',
    value: null,
    onChanged: any,
  ),
  'date picker': () => SpectrumDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 6, 18, 9, 15),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    showTime: true,
    onChanged: any,
  ),
  'week picker': () => SpectrumDatePicker(
    labelText: 'Sprint',
    unit: RawCalendarUnit.week,
    value: DateTime(2026, 12, 15),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'month range picker': () => SpectrumDateRangePicker(
    labelText: 'Report',
    unit: RawCalendarUnit.month,
    value: SpectrumDateRange(
      start: DateTime(2026, 10),
      end: DateTime(2026, 12, 31),
    ),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'time range picker': () => const SpectrumTimeRangePicker(
    labelText: 'Night shift',
    value: RawTimeRange(
      SpectrumTimeOfDay(hour: 22, minute: 0),
      SpectrumTimeOfDay(hour: 6, minute: 0),
    ),
    onChanged: any,
  ),
  'filter editor': () => const SpectrumFilterEditor(
    fields: _facts,
    filter: _filter,
    onChanged: any,
  ),
  'filter panel': () => const SpectrumFilterEditor.panel(
    fields: _facts,
    filter: _filter,
    onChanged: any,
  ),
  'date range picker': () => SpectrumDateRangePicker(
    labelText: 'Leave',
    value: SpectrumDateRange(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 19),
    ),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'calendar': () => SpectrumCalendar(
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    currentDate: DateTime(2026, 6, 10),
    selectedDate: DateTime(2026, 6, 18),
    selectableDayPredicate: (day) => day.weekday < 6,
    onDateChanged: any,
  ),
  'range calendar': () => SpectrumCalendar.range(
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    currentDate: DateTime(2026, 6, 10),
    selectedRange: SpectrumDateRange(
      start: DateTime(2026, 6, 10),
      end: DateTime(2026, 6, 19),
    ),
    onRangeChanged: any,
  ),
  'sliders': () => const Column(
    children: [
      SpectrumSlider(
        labelText: 'Volume',
        valueText: '40 %',
        value: 0.4,
        onChanged: any,
      ),
      SpectrumSlider(
        labelText: 'Zoom',
        valueText: '60 %',
        value: 0.6,
        isThick: true,
        isPrecise: true,
        emphasized: true,
        onChanged: any,
      ),
    ],
  ),
  'range slider': () => const SpectrumRangeSlider(
    labelText: 'Price',
    valueText: '40 to 120',
    max: 200,
    values: SpectrumRangeValues(40, 120),
    onChanged: any,
  ),
  'color picker': () => const SpectrumColorPicker(
    value: Color(0x803F8F8A),
    showAlpha: true,
    hueLabel: 'Hue',
    alphaLabel: 'Clear',
    numberLabel: 'Number',
    onChanged: any,
  ),
  'color swatches': () => const SpectrumColorSwatches(
    semanticLabel: 'Colour of the project',
    colors: {'Blue': Color(0xFF3B63FB), 'Red': Color(0xFFD73220)},
    value: Color(0xFF3B63FB),
    onChanged: any,
  ),
  'table': () => const SpectrumTable(
    semanticLabel: 'Hours by stage',
    columns: [
      SpectrumTableColumn(label: Text('Stage')),
      SpectrumTableColumn(label: Text('Hours'), numeric: true),
    ],
    rows: [
      [Text('Research'), Text('24')],
      [Text('Design'), Text('8')],
    ],
  ),
  'data table': () => const DataTableSample(),
  'tree': () => const TreeSample(),
  'timeline': () => const SpectrumTimeline(
    entries: [
      SpectrumTimelineEntry(title: Text('Sent'), time: Text('9:15')),
      SpectrumTimelineEntry(
        title: Text('Being read'),
        details: Text('By the museum'),
        status: SpectrumTimelineStatus.current,
      ),
      SpectrumTimelineEntry(
        title: Text('Refused'),
        status: SpectrumTimelineStatus.error,
      ),
      SpectrumTimelineEntry(
        title: Text('Paid'),
        status: SpectrumTimelineStatus.upcoming,
      ),
    ],
  ),
  'stat': () => const SpectrumStat(
    label: 'Hours this week',
    value: '32.5 h',
    change: '12 %',
    trend: SpectrumStatTrend.up,
    comparison: 'than last week',
    history: [3, 5, 4, 8, 7, 9],
    historySummary: 'Rising since Monday',
    footnote: 'Counted by the quarter',
  ),
  'sparkline': () => const SpectrumSparkline(
    values: [3, 5, 4, 8, 7, 9],
    semanticLabel: 'Rising since Monday',
  ),
  'step progress': () => const SpectrumStepProgress(
    steps: ['Client', 'Hours', 'Send'],
    currentStep: 1,
  ),
  'pagination': () =>
      const SpectrumPagination(page: 4, pageCount: 24, onChanged: any),
  'page dots': () =>
      const SpectrumPageDots(pageCount: 4, page: 1, onPageChanged: any),
  'rating': () => const SpectrumRating(
    value: 3,
    onChanged: any,
    semanticLabel: 'Your rating',
  ),
  'toolbar': () => const SpectrumToolbar(
    semanticLabel: 'Text',
    children: [
      SpectrumActionButton.icon(
        onPressed: none,
        quiet: true,
        icon: SpectrumIcon(SpectrumIcons.textBold),
        semanticLabel: 'Bold',
      ),
      SpectrumActionButton.icon(
        onPressed: none,
        quiet: true,
        icon: SpectrumIcon(SpectrumIcons.textItalic),
        semanticLabel: 'Italic',
      ),
      SpectrumToolbarDivider(),
      SpectrumActionButton.icon(
        onPressed: none,
        quiet: true,
        icon: SpectrumIcon(SpectrumIcons.link),
        semanticLabel: 'Link',
      ),
    ],
  ),
  'split button': () => const Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      SpectrumSplitButton(
        label: 'Export',
        onPressed: none,
        variant: SpectrumButtonVariant.accent,
        actions: [SpectrumSplitAction(label: 'As a table', onPressed: none)],
      ),
      SpectrumSplitButton(
        label: 'Save',
        onPressed: none,
        fillStyle: SpectrumFillStyle.outline,
        actions: [SpectrumSplitAction(label: 'As a copy', onPressed: none)],
      ),
    ],
  ),
  'split view': () => const SizedBox(
    height: 120,
    child: SpectrumSplitView(
      semanticLabel: 'Width of the list',
      first: Center(child: Text('List')),
      second: Center(child: Text('Page')),
    ),
  ),
  'section header and labeled value': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SpectrumSectionHeader(
        title: Text('Details'),
        trailing: SpectrumLink(onPressed: none, child: Text('Edit')),
      ),
      SpectrumLabeledValue(labelText: 'Client', child: Text('City museum')),
    ],
  ),
  'command palette': () => const SpectrumCommandPalette(
    commands: [
      SpectrumCommand(
        label: 'New project',
        onPressed: none,
        icon: SpectrumIcon(SpectrumIcons.add),
        shortcut: '⌘N',
        group: 'Projects',
      ),
      SpectrumCommand(label: 'Open the calendar', onPressed: none),
    ],
  ),
  'menu bar': () => const SpectrumMenuBar(
    semanticLabel: 'Film',
    menus: [
      SpectrumMenuEntry(
        label: 'File',
        children: [
          SpectrumMenuEntry(label: 'New', onPressed: none, shortcut: '⌘N'),
          SpectrumMenuEntry(label: 'Open', onPressed: none),
        ],
      ),
      SpectrumMenuEntry(
        label: 'Edit',
        children: [SpectrumMenuEntry(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'context menu': () => const SpectrumContextMenu(
    entries: [SpectrumMenuEntry(label: 'Rename', onPressed: none)],
    child: SpectrumCard(title: Text('Harbour film'), onPressed: none),
  ),
  'swipe actions': () => const SpectrumSwipeActions(
    endActions: [
      SpectrumSwipeAction(
        label: 'Delete',
        isDestructiveAction: true,
        onPressed: none,
        leading: SpectrumIcon(SpectrumIcons.delete),
      ),
    ],
    child: SpectrumListTile(title: Text('Swipe me')),
  ),
  'reorderable list': () => SpectrumReorderableList<String>(
    items: const ['Research', 'Design', 'Review'],
    labelOf: (item) => item,
    onReorder: (from, to) {},
  ),
  'carousel': () => SizedBox(
    height: 200,
    child: SpectrumCarousel(
      semanticLabel: 'Pictures',
      itemCount: 3,
      itemBuilder: (context, index) => ColoredBox(
        color: const Color(0xFF8AA9D6),
        child: Center(
          child: Text(
            'Picture ${index + 1}',
            style: const TextStyle(color: Color(0xFF000000)),
          ),
        ),
      ),
    ),
  ),
  'code field': () => const SpectrumOtpField(
    labelText: 'Code',
    helperText: 'We sent it by email',
  ),
  'tag input': () => const SpectrumTagInput<String>(
    labelText: 'Kinds',
    values: ['Film', 'Print'],
    options: ['Web', 'Map'],
    onChanged: any,
  ),
  'swap and rows': () => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SpectrumSwap<int>(value: 1, builder: (context, value) => Text('$value')),
      SpectrumAnimatedRows<String>(
        items: const ['Reading', 'Writing'],
        itemBuilder: (context, item) => Text(item),
      ),
    ],
  ),
  'navigation bar': () => const SpectrumNavigationBar(
    destinations: places,
    selectedIndex: 0,
    onDestinationSelected: any,
  ),
  'side navigation': () => const SizedBox(
    height: 260,
    child: SpectrumSideNavigation(
      destinations: places,
      selectedIndex: 1,
      onDestinationSelected: any,
      header: Padding(
        padding: EdgeInsetsDirectional.only(start: 12),
        child: Text('Stint'),
      ),
      footer: Text('Ada Lovelace'),
    ),
  ),
  'collapsed side navigation': () => const SizedBox(
    height: 200,
    child: SpectrumSideNavigation(
      destinations: places,
      selectedIndex: 1,
      isCollapsed: true,
      onDestinationSelected: any,
    ),
  ),
  'app bar': () => const SpectrumAppBar(
    title: Text('Harbour film'),
    actions: [
      SpectrumActionButton.icon(
        onPressed: none,
        quiet: true,
        icon: SpectrumIcon(SpectrumIcons.more),
        semanticLabel: 'More',
      ),
    ],
  ),
  'floating action buttons': () => const Wrap(
    spacing: 12,
    children: [
      SpectrumFloatingActionButton(
        icon: SpectrumIcon(SpectrumIcons.add),
        onPressed: none,
        semanticLabel: 'New project',
      ),
      SpectrumFloatingActionButton(
        icon: SpectrumIcon(SpectrumIcons.add),
        label: Text('New project'),
        onPressed: none,
      ),
    ],
  ),
  'sheets': () => const Column(
    spacing: 16,
    children: [
      SpectrumSheet(
        title: Text('Filter'),
        onClose: none,
        actions: [SpectrumButton(onPressed: none, child: Text('Show 12'))],
        child: Text('Only what is open'),
      ),
      SizedBox(
        height: 220,
        child: SpectrumSideSheet(
          title: Text('Details'),
          onClose: none,
          child: Text('Six minutes, for the museum'),
        ),
      ),
    ],
  ),
  'line chart': () => const SpectrumLineChart(
    semanticLabel: 'Hours this week',
    height: 200,
    categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    series: [hoursSeries, plannedSeries],
  ),
  'one line': () => const SpectrumLineChart(
    semanticLabel: 'Hours this week',
    height: 200,
    categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    highlighted: SpectrumChartPointRef(0, 2),
    series: [hoursSeries],
  ),
  'area chart': () => const SpectrumAreaChart(
    semanticLabel: 'Hours this week',
    height: 200,
    categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    series: [hoursSeries],
  ),
  'bar chart': () => const SpectrumBarChart(
    semanticLabel: 'Hours this week',
    height: 200,
    categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    series: [hoursSeries, plannedSeries],
  ),
  'horizontal bar chart': () => const SpectrumBarChart(
    semanticLabel: 'Hours by client',
    horizontal: true,
    categories: ['City museum', 'Harbour', 'Library', 'Zoo', 'Theatre'],
    highlighted: SpectrumChartPointRef(0, 1),
    series: [hoursSeries],
  ),
  'scatter chart': () => const SpectrumScatterChart(
    semanticLabel: 'Hours and pages',
    height: 200,
    series: [hoursSeries, plannedSeries],
  ),
  'donut chart': () => const SpectrumDonutChart(
    semanticLabel: 'Hours by client',
    center: Text('64 h'),
    slices: [
      SpectrumPieSlice(label: 'Museum', value: 32),
      SpectrumPieSlice(label: 'Harbour', value: 18),
      SpectrumPieSlice(label: 'Library', value: 14),
    ],
  ),
  'gauge': () => const SpectrumGauge(
    value: 0.72,
    high: 0.8,
    optimum: 0,
    semanticLabel: 'Storage',
    label: Text('of 512 GB'),
  ),
  'heatmap': () => const SpectrumHeatmap(
    semanticLabel: 'Visits by day and hour',
    rowLabels: ['Mon', 'Tue', 'Wed'],
    columnLabels: ['9', '12', '15', '18'],
    highlighted: SpectrumHeatmapCell(0, 1),
    values: [
      [2, 8, 6, 3],
      [4, 9, 7, 5],
      [1, 6, null, 2],
    ],
  ),
  'work marks': () => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final state in SpectrumWorkState.values)
        SpectrumWorkMark(state: state),
      for (final state in SpectrumWorkState.values)
        SpectrumWorkMark(state: state, size: 32),
    ],
  ),
  'pixel loader': () => const Wrap(
    spacing: 16,
    runSpacing: 12,
    children: [
      SpectrumPixelLoader(isPlaying: false),
      SpectrumPixelLoader(
        picture: SpectrumPixelPicture.pencil,
        isPlaying: false,
      ),
      SpectrumPixelLoader(
        picture: SpectrumPixelPicture.magnifier,
        isPlaying: false,
        size: 42,
      ),
      SpectrumPixelLoader(
        picture: SpectrumPixelPicture.image,
        semanticLabel: 'Paints a picture',
      ),
    ],
  ),
  'chat': () => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SpectrumChatBubble(
        side: SpectrumChatSide.outgoing,
        text: 'Which cut did the museum approve?',
        time: DateTime(2026, 6, 16, 9, 41),
      ),
      SpectrumChatBubble(
        side: SpectrumChatSide.incoming,
        sender: 'Mia',
        text: 'The second one, with the shorter opening.',
        time: DateTime(2026, 6, 16, 9, 42),
      ),
      const SpectrumChatBubble(
        side: SpectrumChatSide.outgoing,
        text: 'Then I send it today.',
        status: SpectrumChatStatus.failed,
        onRetry: none,
      ),
    ],
  ),
  'arriving text': () => SpectrumArrivingText(
    'The second cut has a shorter opening and the new sound.',
    done: true,
  ),
  'code': () => SpectrumCodeBlock('flutter pub get', label: 'Terminal'),
  'changed code': () => const SpectrumCodeBlock.lines(
    [
      SpectrumCodeLine('final film = Film('),
      SpectrumCodeLine(
        "  title: 'Harbour',",
        change: SpectrumLineChange.removed,
      ),
      SpectrumCodeLine(
        "  title: 'The harbour',",
        change: SpectrumLineChange.added,
      ),
      SpectrumCodeLine(');'),
    ],
    lineNumbers: true,
    label: 'film.dart',
  ),
  'sound': () => const SpectrumSoundBars(
    levels: [0.2, 0.7, 0.4, 0.9, 0.5, 0.3, 0.8, 0.6, 0.2, 0.5],
    position: Duration(seconds: 2),
    duration: Duration(seconds: 9),
    onSeek: any,
  ),
  'prompt field': () => const SpectrumPromptField(
    hintText: 'Ask about the film',
    sendLabel: 'Send',
    onSubmitted: any,
    leading: SpectrumPixelLoader(isPlaying: false),
    actions: [
      SpectrumActionButton.icon(
        onPressed: none,
        quiet: true,
        icon: SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add a file',
      ),
    ],
  ),
  'busy prompt field': () => const SpectrumPromptField(
    hintText: 'Ask about the film',
    sendLabel: 'Send',
    stopLabel: 'Stop',
    onStop: none,
    onSubmitted: any,
    isGenerating: true,
  ),
  'small prompt field': () => const SpectrumPromptField(
    hintText: 'Ask about the film',
    sendLabel: 'Send',
    onSubmitted: any,
    isCompact: true,
  ),
  'ruler': () => const SpectrumRulerPicker(
    value: 64,
    semanticLabel: 'Weight',
    onChanged: any,
  ),
  'dial': () => const SpectrumDialPicker(
    value: 21,
    max: 40,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'wheels': () => SpectrumWheelPicker(
    semanticLabel: 'Remind me at',
    columns: [
      SpectrumWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
      SpectrumWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
    ],
    selection: const [8, 30],
    onChanged: any,
  ),
  'action bar': () => SizedBox(
    height: 200,
    child: SpectrumActionBar(
      count: 3,
      label: (count) => '$count chosen',
      onClear: none,
      actions: const [
        SpectrumActionButton.icon(
          onPressed: none,
          icon: SpectrumIcon(SpectrumIcons.edit),
          semanticLabel: 'Edit',
        ),
        SpectrumActionButton(onPressed: none, child: Text('Move')),
      ],
      child: const SizedBox.expand(),
    ),
  ),
  'strong action bar': () => SizedBox(
    height: 120,
    child: SpectrumActionBar(
      count: 3,
      emphasized: true,
      label: (count) => '$count chosen',
      onClear: none,
      actions: const [
        SpectrumActionButton(onPressed: none, child: Text('Move')),
      ],
      child: const SizedBox.expand(),
    ),
  ),
  'slide to confirm': () =>
      const SpectrumSlideToConfirm(label: 'Slide to pay', onConfirm: none),
  'hold to confirm': () => const SpectrumHoldToConfirm(
    label: 'Hold to delete',
    isDestructiveAction: true,
    onConfirm: none,
  ),
  'mentions': () => Owned<RawMentionsController>(
    create: () => RawMentionsController(
      text: '@Ana Lee can look at it',
      mentions: const [RawMention(start: 0, text: '@Ana Lee')],
    ),
    builder: (note) => SpectrumMentions(
      triggers: const [
        RawMentionTrigger(
          '@',
          label: 'People',
          options: [RawMentionOption('@Ana Lee')],
        ),
      ],
      child: SpectrumTextField(labelText: 'Comment', controller: note),
    ),
  ),
  'suggested text': () => Owned<TextEditingController>(
    create: () => TextEditingController(text: 'Thank you'),
    builder: (reply) => SpectrumTextField(
      labelText: 'Reply',
      controller: reply,
      suggestion: ' for the photos.',
    ),
  ),
  'small picture': () => const SizedBox(
    width: 160,
    height: 110,
    child: SpectrumThumbnail(images: pictures, index: 0),
  ),
  'board': () => SizedBox(
    height: 420,
    child: SpectrumBoard<String>(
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
  'data table with more': () => Owned<SpectrumDataTableController<String>>(
    create: () => SpectrumDataTableController(
      rows: const ['Ink', 'Paper'],
      rowKey: (item) => item,
      columns: const [SpectrumDataColumn(id: 'item', label: 'Item')],
    )..toggleExpanded('Ink'),
    builder: (stock) => SpectrumDataTable(
      controller: stock,
      cellBuilder: (context, item, column) => Text(item),
      detailBuilder: (context, item) => Text('$item is on its way.'),
    ),
  ),
  'data grid': () => Owned<RawDataGridController<String>>(
    create: () => RawDataGridController(
      rows: const ['Ink', 'Pen'],
      rowKey: (item) => item,
      groupBy: const ['length'],
      columns: [
        const RawDataGridColumn.selection(),
        RawDataGridColumn.text(
          id: 'item',
          label: 'Item',
          valueOf: (item) => item,
          withValue: (_, item) => item,
        ),
        RawDataGridColumn.number(
          id: 'length',
          label: 'Length',
          hasTotal: true,
          valueOf: (item) => item.length,
        ),
      ],
    ),
    builder: (stock) => SizedBox(
      height: 360,
      child: SpectrumDataGrid(
        controller: stock,
        semanticLabel: 'Stock',
        onRowsChanged: any,
      ),
    ),
  ),
  'meter of parts': () => const SpectrumMeter.parts(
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

/// Each part that opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'dialog': (context) => showSpectrumDialog<void>(
    context: context,
    builder: (context) => SpectrumDialog(
      title: const Text('Share the film'),
      content: const Text('Everyone with the link can watch it.'),
      actions: [
        SpectrumButton(
          onPressed: () => Navigator.pop(context),
          variant: SpectrumButtonVariant.secondary,
          child: const Text('Cancel'),
        ),
        const SpectrumButton(
          onPressed: none,
          variant: SpectrumButtonVariant.accent,
          child: Text('Share'),
        ),
      ],
    ),
  ),
  'alert': (context) => showSpectrumAlert(
    context: context,
    builder: (context) => const SpectrumAlertDialog(
      variant: SpectrumAlertVariant.destructive,
      title: Text('Delete the film?'),
      content: Text('Its comments and versions go with it.'),
      cancelLabel: 'Cancel',
      actionLabel: 'Delete',
    ),
  ),
};

class DataTableSample extends StatefulWidget {
  const DataTableSample({super.key});

  @override
  State<DataTableSample> createState() => _DataTableSampleState();
}

class _DataTableSampleState extends State<DataTableSample> {
  final SpectrumDataTableController<(String, int)> _rows =
      SpectrumDataTableController(
        rows: const [('Harbour film', 24), ('Map', 8), ('Posters', 12)],
        columns: [
          SpectrumDataColumn(
            id: 'name',
            label: 'Name',
            sortKey: (row) => row.$1,
          ),
          SpectrumDataColumn(
            id: 'hours',
            label: 'Hours',
            numeric: true,
            sortKey: (row) => row.$2,
          ),
        ],
        rowKey: (row) => row.$1,
      );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SpectrumDataTable<(String, int)>(
    controller: _rows,
    cellBuilder: (context, row, column) =>
        Text(column.id == 'name' ? row.$1 : '${row.$2}'),
  );
}

class TreeSample extends StatefulWidget {
  const TreeSample({super.key});

  @override
  State<TreeSample> createState() => _TreeSampleState();
}

class _TreeSampleState extends State<TreeSample> {
  final SpectrumTreeController<String> _nodes = SpectrumTreeController(
    roots: const ['Films', 'Maps'],
    childrenOf: (node) => switch (node) {
      'Films' => const ['Harbour', 'Bridge'],
      'Maps' => const ['North'],
      _ => const [],
    },
    expanded: const ['Films'],
  );

  @override
  void dispose() {
    _nodes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SpectrumTree<String>(
    controller: _nodes,
    labelOf: (node) => node,
    iconOf: (node, {required expanded}) => node == 'Films' || node == 'Maps'
        ? const SpectrumIcon(SpectrumIcons.folder)
        : null,
  );
}

/// A part with a controller made for it and disposed with it.
class Owned<C extends ChangeNotifier> extends StatefulWidget {
  const Owned({super.key, required this.create, required this.builder});

  final C Function() create;
  final Widget Function(C controller) builder;

  @override
  State<Owned<C>> createState() => _OwnedState<C>();
}

class _OwnedState<C extends ChangeNotifier> extends State<Owned<C>> {
  late final C _controller = widget.create();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_controller);
}
