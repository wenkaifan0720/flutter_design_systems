// The parts the behaviour law (behaviour_law.dart) runs over, shared by its two files: behaviour_test.dart takes every
// other part from the first, behaviour_more_test.dart the rest, so neither sets the run's floor.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/nav_rows.dart';
import 'package:flutter_test/flutter_test.dart';

import 'behaviour_law.dart';

const _nav = [
  Fluent2NavItem(Fluent2Icon(Fluent2Icons.home), 'Home'),
  Fluent2NavItem(Fluent2Icon(Fluent2Icons.folder), 'Files'),
];

const _options = [Fluent2Option('a', 'First'), Fluent2Option('b', 'Second')];

Widget _tall(Widget child) => SizedBox(height: 480, child: child);

/// [made], disposed of when the test that asks for it is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

RawDataTableController<String> _table() => _forThisTest(
  RawDataTableController<String>(
    rows: const ['One', 'Two'],
    columns: [RawDataColumn<String>(id: 'n', label: 'Name', sortKey: (s) => s)],
  ),
);

final _photos = [
  RawViewerImage.builder(
    (context) => const ColoredBox(color: Color(0xFF406080)),
    size: const Size(300, 200),
    title: 'Lake',
  ),
];

RawCalendarController _range() => _forThisTest(
  RawCalendarController(
    firstDate: DateTime(2026, 6),
    lastDate: DateTime(2026, 7, 31),
    mode: RawCalendarMode.range,
    currentDate: DateTime(2026, 6, 10),
  ),
);

/// Every part in the library that takes a callback, but the page patterns and the sign-in buttons, which the package
/// leaves out: each built with a callback that counts its presses ([LawPart]).
final behaviourParts = <String, LawPart>{
  'Fluent2Accordion': LawPart(
    (hit) => Fluent2Accordion(
      items: const [
        Fluent2AccordionItem(
          value: 'a',
          title: 'Advanced',
          child: Text('More'),
        ),
      ],
      onExpansionChanged: hit == null ? null : (_, _) => hit(),
    ),
    disables: false,
  ),
  'Fluent2ActionSheet': LawPart(
    (hit) => Fluent2ActionSheet<String>(
      actions: const [Fluent2ActionSheetAction('a', 'Share')],
      onSelected: (_) => hit?.call(),
    ),
    disables: false,
  ),
  'Fluent2Avatar': LawPart((hit) => Fluent2Avatar(name: 'Sam', onPressed: hit)),
  'Fluent2AvatarGroup': LawPart(
    (hit) => Fluent2AvatarGroup(
      people: const [Fluent2AvatarPerson('Sam Lee')],
      onPressed: hit,
    ),
  ),
  // With no callback a back goes back a page, as Flutter's BackButton.
  'Fluent2Back': LawPart((hit) => Fluent2Back(onPressed: hit), disables: false),
  // It reports the cell it picks; Tab reaches it, the arrows move in it.
  'Fluent2Heatmap': LawPart(
    (hit) => Fluent2Heatmap(
      semanticLabel: 'Commits',
      rowLabels: const ['Mon'],
      columnLabels: const ['9 AM', '11 AM'],
      values: const [
        [1, 2],
      ],
      onActiveCellChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2MessageBar': LawPart(
    (hit) =>
        Fluent2MessageBar(body: const Text('A new version'), onDismiss: hit),
  ),
  'Fluent2BarChart': LawPart(
    (hit) => Fluent2BarChart(
      bars: const [Fluent2Bar('Mon', 3), Fluent2Bar('Tue', 5)],
      onHighlight: lawOn(hit),
    ),
    keys: false,
    focus: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2BottomActionBar': LawPart(
    (hit) => Fluent2BottomActionBar(
      primaryLabel: const Text('Pay'),
      onPrimaryPressed: hit,
    ),
  ),
  'Fluent2BottomSheet': LawPart(
    (hit) => Fluent2BottomSheet(
      title: const Text('Share'),
      onClose: hit,
      child: const Text('Anyone'),
    ),
  ),
  'Fluent2TitleBar': LawPart(
    (hit) => Fluent2TitleBar(title: const Text('Mail'), onBack: hit),
    disables: false,
  ),
  'Fluent2BreadcrumbItem': LawPart(
    (hit) => Fluent2Breadcrumb(
      items: [
        Fluent2BreadcrumbItem('Home', onPressed: hit),
        const Fluent2BreadcrumbItem('Now'),
      ],
    ),
  ),
  'Fluent2Button': LawPart(
    (hit) => Fluent2Button(onPressed: hit, child: const Text('Go')),
  ),
  'Fluent2Calendar': LawPart(
    (hit) =>
        Fluent2Calendar(value: DateTime(2026, 6, 14), onChanged: lawOn(hit)),
    keys: false,
    disables: false,
  ),
  'Fluent2Card': LawPart(
    (hit) => Fluent2Card(
      onPressed: hit,
      semanticLabel: 'Budget',
      children: const [Text('Budget')],
    ),
  ),
  'Fluent2CarouselView': LawPart(
    (hit) => Fluent2CarouselView(
      semanticLabel: 'Highlights',
      onChanged: lawOn(hit),
      children: const [Text('One'), Text('Two')],
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2Checkbox': LawPart(
    (hit) => Fluent2Checkbox(
      value: false,
      label: const Text('A'),
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2InteractionTag': LawPart(
    (hit) => Fluent2InteractionTag(const Text('Shared'), onPressed: hit),
  ),
  'Fluent2Combobox': LawPart(
    (hit) => Fluent2Combobox<String>(
      semanticLabel: 'Size',
      value: 'a',
      options: _options,
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2CompletionCheck': LawPart(
    (hit) => Fluent2CompletionCheck(
      value: false,
      semanticLabel: 'Done',
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2Composer': lawText((hit) => Fluent2Composer(onSend: lawOn(hit))),
  'Fluent2CompoundButton': LawPart(
    (hit) => Fluent2CompoundButton(
      secondary: const Text('Now'),
      onPressed: hit,
      child: const Text('Go'),
    ),
  ),
  // On a phone its first stop is the button that opens the list: the callback
  // tells the section that is read, which opening the list doesn't change.
  'Fluent2Contents': LawPart(
    (hit) => _tall(
      Fluent2Contents(
        onChanged: lawOn(hit),
        child: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RawContentsHeading(label: 'Arrive', child: Text('Arrive')),
              SizedBox(height: 600),
              RawContentsHeading(label: 'Leave', child: Text('Leave')),
              SizedBox(height: 600),
            ],
          ),
        ),
      ),
    ),
    keys: false,
    disables: false,
  ),
  'Fluent2DataGrid': LawPart(
    (hit) => Fluent2DataGrid<String>(
      controller: _table(),
      cell: (row, _) => row,
      onActivate: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2DatePicker': LawPart(
    (hit) => Fluent2DatePicker(
      semanticLabel: 'Due',
      value: DateTime(2026, 6, 14),
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2DateRangePicker': LawPart(
    (hit) =>
        Fluent2DateRangePicker(controller: _range(), onChanged: lawOn(hit)),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2DescriptionItem': LawPart(
    (hit) => Fluent2DescriptionList(
      properties: [Fluent2DescriptionItem('Owner', 'Sam', onPressed: hit)],
    ),
  ),
  'Fluent2EmptyState': LawPart(
    (hit) => Fluent2EmptyState(
      title: const Text('Nothing'),
      actionLabel: const Text('Add'),
      onAction: hit,
    ),
  ),
  'Fluent2ErrorState': LawPart(
    (hit) => Fluent2ErrorState(title: const Text('Failed'), onRetry: hit),
  ),
  'Fluent2FileUpload': LawPart(
    (hit) => Fluent2FileUpload(label: const Text('Files'), onPressed: hit),
  ),
  'Fluent2FilterEditor': LawPart(
    (hit) => Fluent2FilterEditor(
      fields: const [RawFilterField.text('title', label: 'Title')],
      filter: const RawFilterGroup.all([]),
      onChanged: lawOn(hit),
    ),
    // Its button opens the list of fields.
    keys: false,
  ),
  'Fluent2FloatingActionButton': LawPart(
    (hit) => Fluent2FloatingActionButton(
      icon: const Fluent2Icon(Fluent2Icons.add),
      label: const Text('New'),
      onPressed: hit,
    ),
  ),
  'Fluent2IconButton': LawPart(
    (hit) => Fluent2IconButton(
      const Fluent2Icon(Fluent2Icons.share),
      semanticLabel: 'Share',
      onPressed: hit,
    ),
  ),
  'Fluent2InputGroup': lawText(
    (hit) => Fluent2InputGroup(semanticLabel: 'Site', onChanged: lawOn(hit)),
  ),
  'Fluent2Link': LawPart(
    (hit) => Fluent2Link(const Text('Read'), onPressed: hit),
  ),
  'Fluent2ListItem': LawPart(
    (hit) => Fluent2ListItem(title: const Text('Budget'), onTap: hit),
  ),
  'Fluent2MenuButton': LawPart(
    (hit) => Fluent2MenuButton(onPressed: hit, child: const Text('Sort')),
  ),
  'Fluent2NavigationDrawer': LawPart(
    (hit) => _tall(
      Fluent2NavigationDrawer(
        items: _nav,
        selectedIndex: 0,
        onDestinationSelected: (_) => hit?.call(),
        onToggle: hit,
      ),
    ),
    disables: false,
  ),
  // The rows and the tabs that the navigation shares.
  'Fluent2NavRows': LawPart(
    (hit) => _tall(
      Fluent2NavRows(
        items: _nav,
        selectedIndex: 0,
        onSelected: lawOn(hit),
        collapsed: false,
      ),
    ),
  ),
  'Fluent2NavTabs': LawPart(
    (hit) => SizedBox(
      width: 400,
      height: 64,
      child: Fluent2NavTabs(
        items: _nav,
        selectedIndex: 0,
        onSelected: lawOn(hit),
        scale: 1,
      ),
    ),
  ),
  'Fluent2NavigationDrawerItem': LawPart(
    (hit) => Fluent2NavigationDrawerItem(
      icon: const Fluent2Icon(Fluent2Icons.home),
      label: 'Home',
      selected: false,
      onPressed: hit,
    ),
  ),
  'Fluent2Form': lawText(
    (hit) => Fluent2Form(
      onSubmitted: hit,
      child: const Fluent2TextFormField(labelText: 'Title'),
    ),
  ),
  // It reports the point it picks; Tab reaches it, the arrows move in it.
  'Fluent2Scatter': LawPart(
    (hit) => Fluent2Scatter(
      semanticLabel: 'Age and weight',
      series: const [
        RawChartSeries(
          label: 'Cats',
          points: [RawChartPoint(1, 3), RawChartPoint(2, 4)],
        ),
      ],
      onActivePointChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2TextFormField': lawText(
    (hit) => Fluent2TextFormField(labelText: 'Title', onChanged: lawOn(hit)),
  ),
  'Fluent2AppShell': LawPart(
    (hit) => _tall(
      Fluent2AppShell(
        destinations: _nav,
        selectedIndex: 0,
        onDestinationSelected: lawOn(hit),
        body: const SizedBox.expand(),
      ),
    ),
  ),
  'Fluent2NavigationRail': LawPart(
    (hit) => _tall(
      Fluent2NavigationRail(
        items: _nav,
        selectedIndex: 0,
        onDestinationSelected: lawOn(hit),
      ),
    ),
  ),
  'Fluent2SpinButton': LawPart(
    (hit) => Fluent2SpinButton(
      semanticLabel: 'Copies',
      value: 2,
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2PageDots': LawPart(
    (hit) => Fluent2PageDots(
      count: 3,
      selectedIndex: 0,
      semanticLabel: 'Page 1 of 3',
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2Pagination': LawPart(
    (hit) => Fluent2Pagination(page: 2, pages: 5, onChanged: lawOn(hit)),
  ),
  'Fluent2MoneyField': lawText(
    (hit) => Fluent2MoneyField(
      semanticLabel: 'Rate',
      value: const RawMoney(8500, 'EUR'),
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2MoneyFormField': lawText(
    (hit) => Fluent2MoneyFormField(
      currencies: const ['EUR'],
      labelText: 'Rate',
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2PhoneField': lawText(
    (hit) => Fluent2PhoneField(
      semanticLabel: 'Phone',
      value: null,
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2PhoneFormField': lawText(
    (hit) => Fluent2PhoneFormField(labelText: 'Phone', onChanged: lawOn(hit)),
  ),
  'Fluent2PasswordField': lawText(
    (hit) =>
        Fluent2PasswordField(semanticLabel: 'Password', onChanged: lawOn(hit)),
  ),
  'Fluent2Pressable': LawPart(
    (hit) => Fluent2Pressable(
      onPressed: hit,
      semanticLabel: 'A tile',
      builder: (context, states) => const Text('A tile'),
    ),
  ),
  'Fluent2RadioGroup': LawPart(
    (hit) => Fluent2RadioGroup<String>(
      value: 'a',
      options: const [
        Fluent2Radio('a', Text('First')),
        Fluent2Radio('b', Text('Second')),
      ],
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2RangeSlider': LawPart(
    (hit) => Fluent2RangeSlider(
      semanticLabel: 'Pages',
      values: const RawRangeValues(20, 60),
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2Rating': LawPart(
    (hit) =>
        Fluent2Rating(value: 3, semanticLabel: 'Rating', onChanged: lawOn(hit)),
    keys: false,
    pressable: false,
  ),
  'Fluent2Resizable': LawPart(
    (hit) => SizedBox(
      height: 200,
      child: Fluent2Resizable(
        first: const Text('Files'),
        second: const Text('Details'),
        onChanged: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2SearchEntry': LawPart((hit) => Fluent2SearchEntry(onPressed: hit)),
  'Fluent2SearchBox': lawText((hit) => Fluent2SearchBox(onChanged: lawOn(hit))),
  'Fluent2SegmentedButton': LawPart(
    (hit) => Fluent2SegmentedButton<String>(
      semanticLabel: 'View',
      value: 'a',
      segments: const [
        Fluent2ButtonSegment('a', 'List'),
        Fluent2ButtonSegment('b', 'Board'),
      ],
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2Select': LawPart(
    (hit) => Fluent2Select<String>(
      semanticLabel: 'Size',
      value: 'a',
      options: _options,
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2Sheet': LawPart(
    (hit) => _tall(
      Fluent2Sheet(
        title: const Text('Details'),
        onClose: hit,
        child: const Text('Body'),
      ),
    ),
    // With no onClose the dismiss pops the sheet's route, so it stays live.
    disables: false,
  ),
  'Fluent2RulerPicker': LawPart(
    (hit) => SizedBox(
      width: 320,
      child: Fluent2RulerPicker(
        value: 68,
        min: 30,
        max: 200,
        semanticLabel: 'Weight',
        onChanged: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2DialPicker': LawPart(
    (hit) => Fluent2DialPicker(
      value: 21,
      min: 10,
      max: 30,
      label: 'Living room',
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2DateTimePicker': LawPart(
    (hit) => SizedBox(
      width: 360,
      child: Fluent2DateTimePicker(
        semanticLabel: 'Call starts',
        value: DateTime(2026, 11, 12, 9),
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2Slider': LawPart(
    (hit) => Fluent2Slider(
      value: 40,
      semanticLabel: 'Volume',
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  'Fluent2Toast': LawPart(
    (hit) => Fluent2Toast(
      const Text('Saved'),
      actionLabel: const Text('Undo'),
      onAction: hit,
    ),
  ),
  'Fluent2SplitButton': LawPart(
    (hit) => Fluent2SplitButton(
      onPressed: hit,
      actions: [
        if (hit != null) Fluent2SplitAction('Schedule', onPressed: hit),
      ],
      child: const Text('Publish'),
    ),
  ),
  // Its press is the Try again button under a message that was not sent.
  'Fluent2MessageBubble': LawPart(
    (hit) => Fluent2MessageBubble(
      side: RawChatSide.outgoing,
      text: 'Draft',
      status: RawChatStatus.failed,
      onRetry: hit,
    ),
  ),
  'Fluent2Stat': LawPart(
    (hit) => Fluent2Stat(
      label: const Text('Files'),
      value: const Text('12'),
      onPressed: hit,
    ),
  ),
  'Fluent2StatusView': LawPart(
    (hit) =>
        Fluent2StatusView.error(title: const Text('Failed'), onAction: hit),
  ),
  'Fluent2Switch': LawPart(
    (hit) => Fluent2Switch(
      value: false,
      label: const Text('Sync'),
      onChanged: lawOn(hit),
    ),
  ),
  'Fluent2TabList': LawPart(
    (hit) => Fluent2TabList(
      tabs: const [Text('One'), Text('Two')],
      selectedIndex: 0,
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2TabView': LawPart(
    (hit) => Fluent2TabView<String>(
      tabs: const [
        Fluent2TabViewItem('a', 'Plan'),
        Fluent2TabViewItem('b', 'Route'),
      ],
      selected: 'a',
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2Table': LawPart(
    (hit) => Fluent2Table(
      columns: const [Fluent2TableColumn('Name', sortable: true)],
      rows: const [
        Fluent2TableRow(cells: [Fluent2TableCell('Budget')]),
      ],
      onSort: lawOn(hit),
    ),
  ),
  'Fluent2TableRow': LawPart(
    (hit) => Fluent2Table(
      columns: const [Fluent2TableColumn('Name')],
      rows: [
        Fluent2TableRow(
          cells: const [Fluent2TableCell('Budget')],
          onPressed: hit,
        ),
      ],
    ),
  ),
  'Fluent2Schedule': LawPart(
    (hit) => _tall(
      Fluent2Schedule<int>(
        events: const [9],
        slotOf: (hour) => RawScheduleSlot(
          DateTime(2027, 1, 5, hour),
          DateTime(2027, 1, 5, hour + 1),
        ),
        labelOf: (_) => 'Review',
        controller: _forThisTest(
          RawScheduleController(date: DateTime(2027, 1, 5)),
        ),
        onEventPressed: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2TableView': LawPart(
    (hit) => _tall(
      Fluent2TableView<String>(
        controller: _forThisTest(
          RawDataGridController<String>(
            rows: const ['Ink', 'Pen'],
            rowKey: (name) => name,
            columns: [
              RawDataGridColumn.text(
                id: 'name',
                label: 'Name',
                valueOf: (name) => name,
                withValue: (_, name) => name,
              ),
            ],
          ),
        ),
        semanticLabel: 'Supplies',
        onRowsChanged: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2Tag': LawPart(
    (hit) => Fluent2Tag(const Text('Draft'), onDeleted: hit),
  ),
  'Fluent2TagGroup': LawPart(
    (hit) => Fluent2TagGroup<String>(
      semanticLabel: 'Tags',
      items: const [Fluent2TagItem('a', 'Draft')],
      onDeleted: lawOn(hit),
    ),
  ),
  'Fluent2TeachingPopover': LawPart(
    (hit) => Fluent2TeachingPopover(
      title: const Text('New'),
      body: const Text('A new place for files'),
      onPrimaryPressed: hit,
    ),
    disables: false,
  ),
  // Done ends the one step's tour.
  'Fluent2Tour': LawPart(
    (hit) => Fluent2Tour(
      steps: const [
        Fluent2TourStep(title: 'All set', body: 'Take the tour from Help.'),
      ],
      step: 0,
      onStepChanged: (_) => hit?.call(),
      child: const SizedBox(),
    ),
    disables: false,
  ),
  'Fluent2TextArea': lawText(
    (hit) => Fluent2TextArea(semanticLabel: 'Note', onChanged: lawOn(hit)),
  ),
  'Fluent2TextField': lawText(
    (hit) => Fluent2TextField(semanticLabel: 'Name', onChanged: lawOn(hit)),
  ),
  'Fluent2TimePicker': LawPart(
    (hit) => Fluent2TimePicker(semanticLabel: 'Start', onChanged: lawOn(hit)),
    keys: false,
  ),
  'Fluent2TimeRangePicker': LawPart(
    (hit) => Fluent2TimeRangePicker(
      semanticLabel: 'Hours',
      value: null,
      onChanged: lawOn(hit),
    ),
    keys: false,
  ),
  'Fluent2ToggleButton': LawPart(
    (hit) => Fluent2ToggleButton(
      value: false,
      onChanged: lawOn(hit),
      child: const Text('Bold'),
    ),
  ),
  'Fluent2ToolbarItem': LawPart(
    (hit) => Fluent2Toolbar(
      items: [
        Fluent2ToolbarItem.button(
          icon: const Fluent2Icon(Fluent2Icons.share),
          label: 'Share',
          onPressed: hit,
        ),
      ],
    ),
  ),
  'Fluent2Tree': LawPart(
    (hit) => Fluent2Tree<String>(
      semanticLabel: 'Files',
      items: const [Fluent2TreeItem('a', 'Reports')],
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  'Fluent2WeekStrip': LawPart(
    (hit) =>
        Fluent2WeekStrip(value: DateTime(2026, 6, 14), onChanged: lawOn(hit)),
    keys: false,
  ),
  'Fluent2WheelPicker': LawPart(
    (hit) => Fluent2WheelPicker<String>(
      semanticLabel: 'Size',
      items: const ['Small', 'Large'],
      value: 'Small',
      rows: 3,
      onChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // Tab reaches its copy button.
  'Fluent2CodeBlock': LawPart(
    (hit) => Fluent2CodeBlock('let a = 1;', onCopy: hit),
    keys: false,
    disables: false,
  ),
  // The list's own rows take the focus; the way back stands only while the
  // reader is away from the end.
  'Fluent2FollowEnd': LawPart(
    (hit) {
      final chat = _forThisTest(ScrollController());
      return SizedBox(
        height: 100,
        child: Fluent2FollowEnd(
          controller: chat,
          onFollowingChanged: lawOn(hit),
          child: ListView(controller: chat, children: const [Text('One')]),
        ),
      );
    },
    keys: false,
    focus: false,
    pressable: false,
    disables: false,
  ),
  // The arrow keys move through it.
  'Fluent2SoundBars': LawPart(
    (hit) => Fluent2SoundBars(
      levels: const [.4, .8, .3],
      position: const Duration(seconds: 1),
      duration: const Duration(seconds: 4),
      onSeek: lawOn(hit),
    ),
    keys: false,
    pressable: false,
  ),
  // A card takes the focus; the arrow keys move it.
  'Fluent2Board': LawPart(
    (hit) => SizedBox(
      height: 240,
      child: Fluent2Board<String>(
        columns: const [
          RawBoardColumn(id: 'todo', label: 'To do', items: ['Call Ana']),
        ],
        labelOf: (item) => item,
        itemBuilder: (context, item) => Text(item),
        onActivate: lawOn(hit),
      ),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
  // With no callback of its own a press opens the viewer.
  'Fluent2Thumbnail': LawPart(
    (hit) => SizedBox.square(
      dimension: 80,
      child: Fluent2Thumbnail(images: _photos, index: 0, onPressed: hit),
    ),
    disables: false,
  ),
  // The arrow keys pick a part.
  'Fluent2SegmentBar': LawPart(
    (hit) => Fluent2SegmentBar(
      semanticLabel: 'Storage',
      segments: const [Fluent2SegmentBarPart('Photos', 2)],
      onActivePartChanged: lawOn(hit),
    ),
    keys: false,
    pressable: false,
    disables: false,
  ),
};
