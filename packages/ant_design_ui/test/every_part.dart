import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// [made], disposed of when the test that asks for it is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void none() {}
void any(Object? value) {}

const List<Widget> _tasks = [
  AntListItem(title: Text('Proof the studio map'), onPressed: none),
  AntListItem(
    title: Text('Budget review'),
    description: Text('Open studio'),
    leading: AntIcon(AntIcons.folderOutlined),
    extra: Text('2 h'),
    onPressed: none,
  ),
  AntListItem(title: Text('Archive'), enabled: false, onPressed: none),
];

const List<RawFilterField<Object?>> _facts = [
  RawFilterField.text('title', label: 'Title'),
  RawFilterField.date('due', label: 'Due date'),
  RawFilterField.number('hours', label: 'Hours'),
  RawFilterField.yesNo('done', label: 'Done'),
];

const _filter = RawFilterGroup.all([
  RawFilterCondition('title', RawFilterOperator.contains, 'map'),
  RawFilterGroup.any([
    RawFilterCondition('hours', RawFilterOperator.atLeast, 2),
    RawFilterCondition(
      'due',
      RawFilterOperator.before,
      RawFilterDate.weekday(DateTime.friday),
    ),
    RawFilterCondition('done', RawFilterOperator.equalTo, true),
  ]),
]);

const List<AntMenuItem<String>> _places = [
  AntMenuItem(
    value: 'today',
    label: 'Today',
    icon: AntIcon(AntIcons.calendarOutlined),
  ),
  AntMenuItem(
    value: 'projects',
    label: 'Projects',
    icon: AntIcon(AntIcons.folderOutlined),
    children: [
      AntMenuItem(value: 'film', label: 'Harbour film'),
      AntMenuItem(value: 'guide', label: 'Museum guide'),
    ],
  ),
  AntMenuItem.group(
    label: 'Studio',
    children: [
      AntMenuItem(value: 'people', label: 'People'),
      AntMenuItem(value: 'settings', label: 'Settings', enabled: false),
    ],
  ),
];

AntDataTableController<String> _jobs() => _forThisTest(
  AntDataTableController<String>(
      rows: const ['Harbour film', 'Studio map'],
      columns: [
        AntDataColumn(id: 'name', label: 'Project', sortKey: (row) => row),
        AntDataColumn(
          id: 'letters',
          label: 'Letters',
          numeric: true,
          sortKey: (row) => row.length,
        ),
      ],
    )
    ..sort('name')
    ..toggle('Studio map')
    ..toggleExpanded('Harbour film'),
);

RawDataGridController<String> _works() => _forThisTest(
  RawDataGridController(
    rows: const ['Harbour film', 'Studio map'],
    rowKey: (row) => row,
    columns: [
      const RawDataGridColumn.selection(),
      RawDataGridColumn.text(
        id: 'name',
        label: 'Project',
        width: 140,
        valueOf: (row) => row,
        withValue: (row, name) => name,
      ),
      RawDataGridColumn.yesNo(
        id: 'long',
        label: 'Long',
        width: 80,
        valueOf: (row) => row.length > 10,
      ),
      RawDataGridColumn.number(
        id: 'letters',
        label: 'Letters',
        width: 80,
        hasTotal: true,
        valueOf: (row) => row.length,
      ),
    ],
  ),
);

const _week = ['Mon', 'Tue', 'Wed'];
const _visits = AntChartSeries(
  label: 'Visits',
  points: [AntChartPoint(0, 42), AntChartPoint(1, 58), AntChartPoint(2, 51)],
);
const _sales = AntChartSeries(
  label: 'Sales',
  points: [AntChartPoint(0, 20), AntChartPoint(1, 31), AntChartPoint(2, 28)],
);

const _files = [
  AntUploadFile(name: 'Script.pdf', onPressed: none, onRemove: none),
  AntUploadFile(
    name: 'Harbour.mov',
    status: AntUploadStatus.uploading,
    progress: 0.4,
  ),
  AntUploadFile(
    name: 'Budget.xlsx',
    status: AntUploadStatus.error,
    onRemove: none,
  ),
];

Widget _picture(BuildContext context) =>
    const ColoredBox(color: Color(0xFF8AA9D6));

const _pictures = [
  RawViewerImage.builder(_picture, size: Size(300, 200), title: 'Harbour'),
  RawViewerImage.builder(_picture, size: Size(200, 300), title: 'Studio'),
];

const _commands = [
  AntCommand(
    label: 'New task',
    group: 'Tasks',
    icon: AntIcon(AntIcons.plusOutlined),
    shortcut: 'N',
    onPressed: none,
  ),
  AntCommand(label: 'Archive', group: 'Tasks', onPressed: null),
];

AntTreeController<String> _folders() => _forThisTest(
  AntTreeController<String>(
    roots: const ['Films', 'Guides'],
    childrenOf: (node) =>
        node == 'Films' ? const ['Harbour', 'Studio'] : const [],
  )..expandAll(),
);

/// Every part by its name, as an app would have it on a page.
final Map<String, Widget Function()> everyPart = {
  for (final type in AntButtonType.values)
    '${type.name} button': () => AntButton(
      type: type,
      onPressed: none,
      icon: const AntIcon(AntIcons.plusOutlined),
      child: const Text('New task'),
    ),
  'dangerous button': () => const AntButton(
    type: AntButtonType.primary,
    danger: true,
    onPressed: none,
    child: Text('Delete'),
  ),
  'loading button': () =>
      const AntButton(loading: true, onPressed: none, child: Text('Publish')),
  'icon button': () => const AntButton.icon(
    onPressed: none,
    icon: AntIcon(AntIcons.editOutlined),
    semanticLabel: 'Edit',
  ),
  'input': () => const AntInput(
    labelText: 'Name',
    hintText: 'As on the passport',
    helperText: 'Only the team reads it',
  ),
  'input in error': () => const AntInput(
    labelText: 'Email',
    required: true,
    errorText: 'Add the part after the @',
  ),
  for (final variant in AntFieldVariant.values)
    '${variant.name} input': () => AntInput(
      semanticLabel: 'Budget',
      variant: variant,
      prefix: const AntIcon(AntIcons.userOutlined),
      suffix: const Text('EUR'),
    ),
  'text area': () => const AntInput(
    labelText: 'Notes',
    minLines: 3,
    maxLines: 6,
    maxLength: 200,
    showCount: true,
  ),
  'search': () => const AntSearch(hintText: 'Search tasks'),
  'search with a button': () =>
      const AntSearch(hintText: 'Search tasks', enterButton: true),
  'phone field': () => const AntPhoneField(
    labelText: 'Phone',
    value: RawPhoneNumber('+442079460018'),
    onChanged: any,
  ),
  'money field': () => const AntMoneyField(
    labelText: 'Budget',
    value: RawMoney(123450, 'EUR'),
    onChanged: any,
  ),
  'money field with currencies': () => const AntMoneyField(
    labelText: 'Rate',
    value: RawMoney(8500, 'EUR'),
    currencies: ['EUR', 'USD'],
    onChanged: any,
  ),
  'select': () => const AntSelect<String>(
    labelText: 'Stage',
    value: 'Design',
    onChanged: any,
    options: [
      AntSelectOption(value: 'Research', label: 'Research'),
      AntSelectOption(value: 'Design', label: 'Design'),
    ],
  ),
  'form': () => const AntForm(
    children: [
      AntInput(labelText: 'Title'),
      AntInput(labelText: 'Client', helperText: 'Shown on the invoice'),
      AntSelect<String>(
        labelText: 'Stage',
        hintText: 'Choose a stage',
        value: null,
        onChanged: any,
        options: [AntSelectOption(value: 'Design', label: 'Design')],
      ),
    ],
  ),
  'choices': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      AntCheckbox(value: true, onChanged: any, label: Text('Email')),
      AntCheckbox(value: false, onChanged: any, label: Text('Post')),
      AntSwitch(value: false, onChanged: any, semanticLabel: 'Reminders'),
      AntSwitch(
        value: true,
        onChanged: any,
        semanticLabel: 'Sounds',
        checkedChild: Text('On'),
        uncheckedChild: Text('Off'),
      ),
    ],
  ),
  'radio group': () => AntRadioGroup<String>(
    options: const ['Daily', 'Weekly', 'Monthly'],
    labelOf: (value) => value,
    groupValue: 'Weekly',
    onChanged: any,
  ),
  'segmented': () => const AntSegmented<String>(
    value: 'Week',
    onChanged: any,
    segments: [
      AntSegment(value: 'Day', label: 'Day'),
      AntSegment(value: 'Week', label: 'Week'),
      AntSegment(value: 'Month', label: 'Month'),
    ],
  ),
  for (final type in AntTabsType.values)
    '${type.name} tabs': () => AntTabs(
      type: type,
      selectedIndex: 0,
      onChanged: any,
      tabs: const [
        AntTab(label: 'Overview'),
        AntTab(label: 'Files', icon: AntIcon(AntIcons.folderOutlined)),
        AntTab(label: 'Comments'),
      ],
    ),
  'menu': () =>
      const AntMenu<String>(items: _places, value: 'film', onChanged: any),
  'dark menu': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    dark: true,
    onChanged: any,
  ),
  'collapsed menu': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    collapsed: true,
    onChanged: any,
  ),
  'menu along the top': () => const AntMenu<String>(
    items: _places,
    value: 'today',
    mode: AntMenuMode.horizontal,
    onChanged: any,
  ),
  'dropdown': () => AntDropdown(
    builder: (context, list) =>
        AntButton(onPressed: list.toggle, child: const Text('More')),
    items: const [
      AntDropdownItem(label: 'Copy', onPressed: none),
      AntDropdownItem.divider(),
      AntDropdownItem(label: 'Delete', danger: true, onPressed: none),
    ],
  ),
  'card': () => const AntCard(
    title: Text('Harbour film'),
    extra: Text('Open'),
    actions: [
      AntButton.icon(
        type: AntButtonType.text,
        onPressed: none,
        icon: AntIcon(AntIcons.editOutlined),
        semanticLabel: 'Edit',
      ),
    ],
    child: Text('Six minutes, for the museum'),
  ),
  'card that opens': () => const AntCard(
    onPressed: none,
    child: Text('Six minutes, for the museum'),
  ),
  'list': () => const AntList(
    header: Text('Today'),
    footer: Text('Three tasks'),
    children: _tasks,
  ),
  'list in a box': () =>
      const AntList(bordered: true, inset: true, children: _tasks),
  'tags': () => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final variant in AntTagVariant.values) ...[
        for (final status in AntStatus.values)
          AntTag(status: status, variant: variant, child: const Text('Late')),
        for (final hue in AntHue.values)
          AntTag(hue: hue, variant: variant, child: const Text('Film')),
      ],
      const AntTag(onClose: none, child: Text('Draft')),
      const AntCheckableTag(checked: true, onChanged: any, child: Text('Mine')),
      const AntCheckableTag(checked: false, onChanged: any, child: Text('All')),
    ],
  ),
  'badges': () => Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      const AntBadge(count: 120, child: AntIcon(AntIcons.homeOutlined)),
      const AntBadge.dot(child: AntIcon(AntIcons.homeOutlined)),
      for (final status in AntStatus.values)
        AntBadge.status(status: status, label: Text(status.name)),
    ],
  ),
  'spinner': () => const AntSpin(),
  'nav bar': () => const AntNavBar(
    title: Text('Tasks'),
    actions: [
      AntNavBarAction(
        icon: AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'New',
        onPressed: none,
      ),
    ],
  ),
  'tab bar': () => const AntTabBar(
    selectedIndex: 0,
    onChanged: any,
    items: [
      AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
      AntTabBarItem(
        label: 'Tasks',
        icon: AntIcon(AntIcons.checkCircleFilled),
        badge: AntBadge(count: 5),
      ),
      AntTabBarItem(label: 'Chats', icon: AntIcon(AntIcons.userOutlined)),
    ],
  ),
  'picker': () => AntPicker(
    semanticLabel: 'Hour',
    selection: const [1],
    onChanged: any,
    columns: [AntPickerColumn(itemCount: 24, itemLabel: (hour) => '$hour')],
  ),
  'swiped row': () => const AntSwipeAction(
    endActions: [
      AntSwipeButton(label: 'Done', primary: true, onPressed: none),
      AntSwipeButton(label: 'Delete', danger: true, onPressed: none),
    ],
    child: AntListItem(title: Text('Budget review'), onPressed: none),
  ),
  'link': () => const AntLink(onPressed: none, child: Text('Open')),
  'divider': () => const Column(
    children: [
      AntDivider(),
      AntDivider(child: Text('Earlier')),
      AntDivider(dashed: true, align: AntDividerAlign.start, child: Text('A')),
    ],
  ),
  'avatars': () => const AntAvatarGroup(
    max: 2,
    children: [
      AntAvatar(initials: 'AL', hue: AntHue.purple),
      AntAvatar(initials: 'M'),
      AntAvatar(),
    ],
  ),
  'tooltip': () => const AntTooltip(
    message: 'Change the words',
    child: AntButton(onPressed: none, child: Text('Edit')),
  ),
  'popover': () => AntPopover(
    title: const Text('Filter'),
    builder: (context, anchor) =>
        AntButton(onPressed: anchor.toggle, child: const Text('Filter')),
    content: (context, close) => const Text('Only open tasks'),
  ),
  for (final status in AntStatus.values)
    '${status.name} alert': () => AntAlert(
      status: status,
      title: const Text('Your trial ends on Friday'),
      description: const Text('Choose a plan to keep the reports.'),
      onClose: none,
    ),
  'progress': () => const Column(
    children: [
      AntProgress(value: 0.4),
      AntProgress(value: 0.5, steps: 5),
      AntProgress.circle(value: 1),
      AntProgress.dashboard(value: 0.75),
    ],
  ),
  'kbd': () => const AntKbd('⌘K'),
  'skeleton': () => const Column(
    children: [
      AntSkeleton(avatar: true, semanticLabel: 'Loading'),
      AntSkeleton.block(),
      AntSkeleton.button(),
      AntSkeleton.input(),
      AntSkeleton.text(width: 80),
    ],
  ),
  'empty': () => const AntEmpty(
    description: Text('No projects yet'),
    child: AntButton(onPressed: none, child: Text('Create one')),
  ),
  'result': () => const AntResult(
    status: AntStatus.success,
    title: Text('The film is published'),
    subtitle: Text('Everyone with the link can watch it.'),
    actions: [AntButton(onPressed: none, child: Text('Open it'))],
  ),
  'anchor': () => SizedBox(
    height: 300,
    child: AntAnchor(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final title in const ['Account', 'Display', 'Billing']) ...[
              RawContentsHeading(label: title, child: Text(title)),
              const SizedBox(height: 300),
            ],
          ],
        ),
      ),
    ),
  ),
  'breadcrumb': () => const AntBreadcrumb(
    items: [
      AntBreadcrumbItem(label: 'Projects', onPressed: none),
      AntBreadcrumbItem(
        label: 'Films',
        menu: [AntDropdownItem(label: 'Guides', onPressed: none)],
      ),
      AntBreadcrumbItem(label: 'Harbour film'),
    ],
  ),
  for (final ghost in const [false, true])
    ghost ? 'collapse without a ground' : 'collapse': () => AntCollapse<String>(
      ghost: ghost,
      initiallyExpanded: const {'hours'},
      panels: const [
        AntCollapsePanel(
          value: 'hours',
          title: Text('Hours'),
          child: Text('They are counted by the quarter.'),
        ),
        AntCollapsePanel(
          value: 'invoices',
          title: Text('Invoices'),
          child: Text('They go out on the first of the month.'),
        ),
      ],
    ),
  for (final bordered in const [false, true])
    bordered ? 'descriptions with lines' : 'descriptions': () =>
        AntDescriptions(
          title: const Text('Harbour film'),
          extra: const AntLink(onPressed: none, child: Text('Edit')),
          bordered: bordered,
          items: const [
            AntDescription(label: Text('Client'), child: Text('City museum')),
            AntDescription(label: Text('Budget'), child: Text('240 h')),
            AntDescription(label: Text('Ends'), child: Text('12 March')),
          ],
        ),
  for (final controls in AntNumberControls.values)
    'number with ${controls.name}': () => AntInputNumber(
      labelText: 'Hours',
      value: 12,
      suffix: const Text('h'),
      controls: controls,
      onChanged: any,
    ),
  'password': () => const AntPassword(labelText: 'Password'),
  'code': () => const AntOtp(labelText: 'Code from your mail'),
  'auto complete': () => const AntAutoComplete<String>(
    labelText: 'City',
    options: ['Lisbon', 'London'],
    onSelected: any,
  ),
  'multi select': () => const AntMultiSelect<String>(
    labelText: 'Labels',
    values: ['Design', 'Research'],
    options: ['Design', 'Research', 'Writing'],
    onChanged: any,
  ),
  'filter editor': () =>
      const AntFilterEditor(fields: _facts, filter: _filter, onChanged: any),
  'filter panel': () => const AntFilterEditor.panel(
    fields: _facts,
    filter: _filter,
    onChanged: any,
  ),
  'checkbox group': () => AntCheckboxGroup<String>(
    labelText: 'Send me',
    selectAllLabel: 'Everything',
    options: const ['Comments', 'Reminders'],
    labelOf: (value) => value,
    value: const {'Comments'},
    onChanged: any,
  ),
  'radio buttons': () => AntRadioGroup<String>.buttons(
    options: const ['Day', 'Week', 'Month'],
    labelOf: (value) => value,
    groupValue: 'Week',
    onChanged: any,
  ),
  'joined controls': () => const AntCompact(
    children: [
      Expanded(child: AntInput(semanticLabel: 'Address')),
      AntButton(onPressed: none, child: Text('Copy')),
    ],
  ),
  'calendar': () => AntCalendar(
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    selectedDate: DateTime(2026, 12, 15),
    currentDate: DateTime(2026, 12, 27),
    onDateChanged: any,
  ),
  'date picker': () => AntDatePicker(
    labelText: 'Due',
    value: DateTime(2026, 12, 15, 9),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    showTime: true,
    onChanged: any,
  ),
  'date range picker': () => AntDateRangePicker(
    labelText: 'Leave',
    value: AntDateRange(
      start: DateTime(2026, 12, 15),
      end: DateTime(2027, 1, 5),
    ),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'week picker': () => AntDatePicker(
    labelText: 'Sprint',
    unit: RawCalendarUnit.week,
    value: DateTime(2026, 12, 15),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'month range picker': () => AntDateRangePicker(
    labelText: 'Report',
    unit: RawCalendarUnit.month,
    value: AntDateRange(start: DateTime(2026, 10), end: DateTime(2026, 12, 31)),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: any,
  ),
  'time range picker': () => const AntTimeRangePicker(
    labelText: 'Night shift',
    value: RawTimeRange(
      AntTimeOfDay(hour: 22, minute: 0),
      AntTimeOfDay(hour: 6, minute: 0),
    ),
    onChanged: any,
  ),
  'time picker': () => const AntTimePicker(
    labelText: 'Starts at',
    value: AntTimeOfDay(hour: 14, minute: 5),
    onChanged: any,
  ),
  'slider': () => const AntSlider(
    value: 40,
    semanticLabel: 'Volume',
    marks: [AntSliderMark(0, '0 h'), AntSliderMark(60, '60 h')],
    onChanged: any,
  ),
  'range slider': () => const AntRangeSlider(
    values: AntRangeValues(20, 60),
    divisions: 10,
    showTicks: true,
    onChanged: any,
  ),
  'rate': () => const AntRate(value: 3, allowHalf: true, onChanged: any),
  for (final direction in Axis.values)
    '${direction.name} steps': () => AntSteps(
      direction: direction,
      current: 1,
      onChanged: any,
      steps: const [
        AntStep(title: 'Account', description: 'Your name'),
        AntStep(title: 'Studio', description: 'Its people'),
        AntStep(title: 'Plan', status: AntStepStatus.error),
      ],
    ),
  'timeline': () => const AntTimeline(
    items: [
      AntTimelineItem(label: Text('9 Dec'), child: Text('Script agreed')),
      AntTimelineItem(
        label: Text('12 Dec'),
        icon: AntIcon(AntIcons.cameraOutlined),
        child: Text('Filmed at the harbour'),
      ),
      AntTimelineItem(loading: true, child: Text('Being cut')),
    ],
  ),
  'pagination': () =>
      const AntPagination(page: 3, pageCount: 12, onChanged: any),
  'page indicator': () =>
      const AntPageIndicator(pageCount: 4, page: 1, onPageChanged: any),
  'statistic': () => const AntStatistic(
    title: 'Hours this week',
    value: '1,128',
    suffix: Text('h'),
    change: '12 %',
    trend: AntTrend.up,
    comparison: 'than last week',
  ),
  for (final bordered in const [false, true])
    bordered ? 'table with lines' : 'table': () => AntTable(
      bordered: bordered,
      columns: const [
        AntTableColumn(title: Text('Project')),
        AntTableColumn(title: Text('Hours'), numeric: true),
      ],
      rows: const [
        [Text('Harbour film'), Text('24')],
        [Text('Studio map'), Text('8')],
      ],
    ),
  'data table': () => AntDataTable<String>(
    controller: _jobs(),
    detailBuilder: (context, row) => const Text('Cut by hand'),
    cellBuilder: (context, row, column) =>
        Text(column.id == 'name' ? row : '${row.length}'),
  ),
  // Without headings to drag and check boxes to change: a press beside those
  // pulls the edge of the column, or chooses the cell, while a screen reader has
  // the whole heading or cell. The grid's own tests have both.
  'data grid': () => SizedBox(
    height: 200,
    child: AntDataGrid<String>(
      controller: _works(),
      semanticLabel: 'Projects',
      onRowsChanged: any,
    ),
  ),
  'tree': () => AntTree<String>(
    controller: _folders(),
    labelOf: (node) => node,
    checked: const {'Harbour'},
    onCheckedChanged: any,
    showLine: true,
  ),
  'menu bar': () => const AntMenuBar(
    menus: [
      AntDropdownItem(
        label: 'File',
        children: [AntDropdownItem(label: 'New', onPressed: none)],
      ),
      AntDropdownItem(
        label: 'Edit',
        children: [AntDropdownItem(label: 'Undo', onPressed: none)],
      ),
    ],
  ),
  'context menu': () => const AntContextMenu(
    items: [AntDropdownItem(label: 'Rename', onPressed: none)],
    child: Text('Harbour film'),
  ),
  'drawer': () => const SizedBox(
    height: 480,
    child: AntDrawer(
      title: Text('Harbour film'),
      extra: AntButton(onPressed: none, child: Text('Save')),
      footer: Text('Saved a minute ago'),
      onClose: none,
      child: Text('Cut by hand'),
    ),
  ),
  'command palette': () => const AntCommandPalette(commands: _commands),
  'splitter': () => const SizedBox(
    height: 120,
    child: AntSplitter(first: Text('Folders'), second: Text('Files')),
  ),
  'float button': () => const AntFloatButton(
    icon: AntIcon(AntIcons.plusOutlined),
    semanticLabel: 'New task',
    onPressed: none,
  ),
  'square float button with a word': () => const AntFloatButton(
    icon: AntIcon(AntIcons.editOutlined),
    label: 'Write',
    square: true,
    onPressed: none,
  ),
  for (final dark in const [true, false])
    dark ? 'dark side' : 'side': () => SizedBox(
      height: 320,
      child: Row(
        children: [
          AntSider(
            dark: dark,
            onCollapsed: any,
            child: AntMenu<String>(
              dark: dark,
              items: const [
                AntMenuItem(
                  value: 'today',
                  label: 'Today',
                  icon: AntIcon(AntIcons.calendarOutlined),
                ),
              ],
              value: 'today',
              onChanged: any,
            ),
          ),
        ],
      ),
    ),
  'layout': () => const SizedBox(
    height: 480,
    child: AntLayout(
      header: ColoredBox(color: Color(0xFFFFFFFF)),
      sider: AntSider(child: SizedBox()),
      footer: Text('Open studio'),
      navBar: AntNavBar(title: Text('Projects')),
      child: Text('Harbour film'),
    ),
  ),
  'reorderable list': () => AntReorderableList<String>(
    items: const ['Order paper', 'Print the map'],
    labelOf: (item) => item,
    onReorder: (from, to) {},
  ),
  'board': () => SizedBox(
    height: 400,
    child: AntBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
        RawBoardColumn(id: 'done', label: 'Done', items: ['Print the map']),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onMove: any,
    ),
  ),
  'schedule': () => SizedBox(
    height: 600,
    child: AntSchedule<int>(
      controller: _forThisTest(
        RawScheduleController(date: DateTime(2027, 1, 5)),
      ),
      events: const [9],
      slotOf: (hour) => RawScheduleSlot(
        DateTime(2027, 1, 5, hour),
        DateTime(2027, 1, 5, hour + 1),
      ),
      labelOf: (_) => 'Review',
      onEventPressed: any,
    ),
  ),
  for (final arrows in const [true, false])
    arrows ? 'carousel with arrows' : 'carousel': () => AntCarousel(
      itemCount: 3,
      height: 160,
      showArrows: arrows,
      itemBuilder: (context, index) => Center(child: Text('$index')),
    ),
  'image': () => const SizedBox(
    height: 120,
    child: AntImage(images: _pictures, coverText: 'Open'),
  ),
  'refresh indicator': () => SizedBox(
    height: 200,
    child: AntRefreshIndicator(
      onRefresh: () async {},
      child: ListView(children: const [Text('Harbour film')]),
    ),
  ),
  'animated rows': () => AntAnimatedRows<String>(
    items: const ['Order paper', 'Print the map'],
    itemBuilder: (context, item) => Text(item),
  ),
  'swap': () => AntSwap<bool>(
    value: true,
    builder: (context, copied) => Text(copied ? 'Copied' : 'Copy'),
  ),
  'counter': () => const AntCounter(value: 128),
  'toolbar': () => const AntToolbar(
    semanticLabel: 'Format',
    children: [
      AntButton.icon(
        type: AntButtonType.text,
        icon: AntIcon(AntIcons.editOutlined),
        semanticLabel: 'Edit',
        onPressed: none,
      ),
      AntToolbarDivider(),
      AntButton.icon(
        type: AntButtonType.text,
        icon: AntIcon(AntIcons.deleteOutlined),
        semanticLabel: 'Delete',
        onPressed: none,
      ),
    ],
  ),
  'scroll area': () {
    final scroll = _forThisTest(ScrollController());
    return SizedBox(
      height: 160,
      child: AntScrollArea(
        controller: scroll,
        child: SingleChildScrollView(
          controller: scroll,
          child: const SizedBox(height: 600, child: Text('Harbour film')),
        ),
      ),
    );
  },
  'mentions': () => AntMentions(
    triggers: const [
      RawMentionTrigger(
        '@',
        label: 'People',
        options: [RawMentionOption('@Ada Lovelace')],
      ),
    ],
    child: AntInput(
      labelText: 'Comment',
      controller: _forThisTest(RawMentionsController(text: 'Ask ')),
    ),
  ),
  'upload zone': () => const AntUploadZone(
    title: 'Click or drag a file here',
    hint: 'Up to 20 MB each',
    onPressed: none,
  ),
  'upload list': () => const AntUploadList(files: _files),
  'upload pictures': () =>
      const AntUploadPictures(files: _files, onAdd: none, addLabel: 'Upload'),
  'color picker': () => const AntColorPicker(
    value: Color(0xFF1677FF),
    showText: true,
    semanticLabel: 'Colour',
    onChanged: any,
  ),
  'color panel': () => const AntColorPanel(
    value: Color(0xFF1677FF),
    presets: {'Blue': Color(0xFF1677FF), 'Gold': Color(0xFFFAAD14)},
    onChanged: any,
  ),
  for (final series in const [
    [_visits],
    [_visits, _sales],
  ]) ...{
    '${series.length} line chart': () => AntLineChart(
      height: 200,
      semanticLabel: 'Visits',
      categories: _week,
      series: series,
    ),
    '${series.length} area chart': () => AntAreaChart(
      height: 200,
      semanticLabel: 'Visits',
      categories: _week,
      series: series,
    ),
    '${series.length} column chart': () => AntBarChart(
      height: 200,
      semanticLabel: 'Visits',
      categories: _week,
      highlighted: const AntChartPointRef(0, 1),
      series: series,
    ),
    '${series.length} row chart': () => AntBarChart(
      horizontal: true,
      semanticLabel: 'Visits',
      categories: _week,
      series: series,
    ),
  },
  'scatter chart': () => const AntScatterChart(
    height: 200,
    semanticLabel: 'Visits',
    series: [_visits],
  ),
  'pie chart': () => const AntPieChart(
    semanticLabel: 'Spending',
    slices: [
      AntPieSlice(label: 'Rent', value: 1200),
      AntPieSlice(label: 'Food', value: 430),
    ],
  ),
  'ring chart': () => const AntPieChart(
    semanticLabel: 'Spending',
    innerRadius: 0.6,
    center: Text('1,630'),
    highlighted: 0,
    slices: [
      AntPieSlice(label: 'Rent', value: 1200),
      AntPieSlice(label: 'Food', value: 430),
    ],
  ),
  'gauge': () => const AntGauge(
    value: 0.72,
    semanticLabel: 'Storage',
    label: Text('of 512 GB'),
  ),
  'heatmap': () => const AntHeatmap(
    semanticLabel: 'Visits by day and hour',
    rowLabels: ['Mon', 'Tue'],
    columnLabels: ['9', '12', '15'],
    showLegend: true,
    values: [
      [2, 8, 6],
      [4, null, 7],
    ],
  ),
  for (final filled in const [false, true])
    filled ? 'filled sparkline' : 'sparkline': () => AntSparkline(
      values: const [12, 14, 13, 18],
      filled: filled,
      semanticLabel: 'Visits, rising',
    ),
  for (final side in AntChatSide.values)
    '${side.name} chat bubble': () => AntChatBubble(
      side: side,
      text: 'I will bring the prints on Tuesday.',
      sender: 'Ada',
      time: DateTime(2026, 12, 15, 14, 5),
      status: side == AntChatSide.outgoing ? AntChatStatus.failed : null,
      onRetry: side == AntChatSide.outgoing ? none : null,
    ),
  for (final generating in const [false, true])
    generating ? 'sender that waits' : 'sender': () => AntSender(
      hintText: 'Ask about the film',
      sendLabel: 'Send',
      stopLabel: 'Stop',
      onSubmitted: any,
      onStop: none,
      isGenerating: generating,
    ),
  'sender with buttons': () => const AntSender(
    hintText: 'Ask about the film',
    sendLabel: 'Send',
    onSubmitted: any,
    attachments: Text('Script.pdf'),
    actions: [
      AntButton.icon(
        icon: AntIcon(AntIcons.paperClipOutlined),
        semanticLabel: 'Add a file',
        onPressed: none,
      ),
    ],
  ),
  'arriving text': () => AntArrivingText('The first train leaves', done: true),
  'follow end': () {
    final scroll = _forThisTest(ScrollController());
    return SizedBox(
      height: 160,
      child: AntFollowEnd(
        controller: scroll,
        newCount: 3,
        child: ListView(
          controller: scroll,
          children: const [SizedBox(height: 600, child: Text('Harbour film'))],
        ),
      ),
    );
  },
  for (final state in AntWorkState.values)
    '${state.name} work mark': () => AntWorkMark(state: state),
  'code block': () =>
      AntCodeBlock('flutter pub add ant_design_ui', label: 'Terminal'),
  'change': () => const AntCodeBlock.lines([
    AntCodeLine('final a = 1;', change: AntLineChange.removed),
    AntCodeLine('final a = 2;', change: AntLineChange.added),
  ], lineNumbers: true),
  'sound bars': () => const SizedBox(
    height: 32,
    child: AntSoundBars(
      levels: [0.2, 0.7, 0.4],
      position: Duration(seconds: 4),
      duration: Duration(seconds: 21),
      onSeek: any,
    ),
  ),
  'action bar': () => SizedBox(
    height: 200,
    child: AntActionBar(
      count: 2,
      label: (count) => '$count chosen',
      onClear: none,
      actions: const [AntButton(onPressed: none, child: Text('Move'))],
      child: const SizedBox.expand(),
    ),
  ),
  for (final danger in const [false, true]) ...{
    danger ? 'red slide to confirm' : 'slide to confirm': () =>
        AntSlideToConfirm(
          label: 'Slide to pay',
          isDestructiveAction: danger,
          onConfirm: () async {},
        ),
    danger ? 'red hold to confirm' : 'hold to confirm': () => AntHoldToConfirm(
      label: 'Hold to delete',
      isDestructiveAction: danger,
      icon: const AntIcon(AntIcons.deleteOutlined),
      onConfirm: () async {},
    ),
  },
  'ruler picker': () => const AntRulerPicker(
    value: 62.5,
    min: 40,
    max: 140,
    step: 0.5,
    semanticLabel: 'Weight',
    onChanged: any,
  ),
  'dial picker': () => const AntDialPicker(
    value: 21,
    min: 16,
    max: 28,
    semanticLabel: 'Warmth',
    onChanged: any,
  ),
  'meter': () => const AntMeter(
    [
      RawMeterPart('Photos', 84.2),
      RawMeterPart('Videos', 61),
      RawMeterPart('Apps', 20),
    ],
    labelText: 'Storage',
    total: 256,
    freeLabel: 'Free',
  ),
};

/// Each part that opens over the page, by its name.
final Map<String, void Function(BuildContext context)> everyOpened = {
  'modal': (context) => showAntModal<void>(
    context: context,
    builder: (context) => AntModal(
      title: const Text('Share the film'),
      actions: [
        AntButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const AntButton(
          type: AntButtonType.primary,
          onPressed: none,
          child: Text('Share'),
        ),
      ],
      child: const Text('Everyone with the link can watch it.'),
    ),
  ),
  'drawer': (context) => showAntDrawer<void>(
    context: context,
    title: const Text('Harbour film'),
    builder: (context) => const Text('Cut by hand'),
  ),
  'command palette': (context) =>
      showAntCommandPalette(context: context, commands: _commands),
  'image viewer': (context) =>
      showAntImageViewer(context: context, images: _pictures),
  'question': (context) => showAntConfirm(
    context: context,
    title: const Text('Delete the film?'),
    content: const Text('Its comments and versions go with it.'),
    okLabel: 'Delete',
    danger: true,
  ),
  'action sheet': (context) => showAntActionSheet(
    context: context,
    extra: const Text('Harbour film'),
    actions: const [
      AntAction('Duplicate', onPressed: none),
      AntAction('Delete', danger: true, onPressed: none),
    ],
  ),
  'popup': (context) => showAntPopup<void>(
    context: context,
    semanticLabel: 'Filters',
    builder: (context) => const Padding(
      padding: EdgeInsets.all(24),
      child: AntSearch(hintText: 'Search tasks'),
    ),
  ),
  'picker panel': (context) => showAntPicker(
    context: context,
    title: const Text('Stage'),
    selection: const [1],
    columns: [
      AntPickerColumn(
        itemCount: 3,
        itemLabel: (i) => const ['Research', 'Design', 'Review'][i],
      ),
    ],
  ),
};
