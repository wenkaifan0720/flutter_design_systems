// Every interactive part, each built with a press callback: the inventory the reach and keyboard tests walk.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../example/lib/demo_art.dart';

final retroDesktopInteractiveSamples = <String, Widget Function(VoidCallback?)>{
  'RetroDesktopPressable': (hit) =>
      RetroDesktopPressable(onPressed: hit, child: const Text('Press')),
  'RetroDesktopButton (isDefaultAction)': (hit) => RetroDesktopButton(
    const Text('Save'),
    isDefaultAction: true,
    onPressed: hit,
  ),
  'RetroDesktopButton': (hit) =>
      RetroDesktopButton(const Text('Back'), onPressed: hit),
  'RetroDesktopButton (wide)': (hit) =>
      RetroDesktopButton(const Text('Go'), wide: true, onPressed: hit),
  'RetroDesktopIconButton': (hit) => RetroDesktopIconButton(
    const Icon(LucideIcons.tag),
    semanticLabel: 'Tag',
    onPressed: hit,
  ),
  'RetroDesktopPopupButton': (hit) =>
      RetroDesktopPopupButton(const Text('Pick one'), onPressed: hit),
  'RetroDesktopTextField': (hit) => RetroDesktopTextField(
    hintText: 'Search',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDateField': (hit) => RetroDesktopDateField(
    labelText: 'Started',
    hintText: 'Not yet',
    value: null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDateRangeField': (hit) => RetroDesktopDateRangeField(
    labelText: 'Away',
    value: null,
    firstDate: DateTime(2026),
    lastDate: DateTime(2027, 12, 31),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopTimeField': (hit) => RetroDesktopTimeField(
    labelText: 'Reminder',
    hintText: 'None',
    value: null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopCheckbox': (hit) => RetroDesktopCheckbox(
    value: true,
    onChanged: hit == null ? null : (_) => hit(),
    semanticLabel: 'Option',
  ),
  'RetroDesktopRadioGroup': (hit) => RetroDesktopRadioGroup<int>(
    labelText: 'Choice',
    options: const [
      RetroDesktopRadio<int>(1, 'First'),
      RetroDesktopRadio<int>(2, 'Second'),
    ],
    value: 1,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopCheckRow': (hit) => RetroDesktopCheckRow(
    label: const Text('Before something is due'),
    value: true,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopChip': (hit) =>
      RetroDesktopChip(const Text('All'), onPressed: hit),
  'RetroDesktopDisclosure': (hit) => RetroDesktopDisclosure(
    enabled: hit != null,
    onExpansionChanged: hit == null ? null : (_) => hit(),
    subtitle: const Text('12'),
    title: const Text('Versions'),
    child: const Text('Inside'),
  ),
  'RetroDesktopChoiceBox': (hit) => RetroDesktopChoiceBox(
    onPressed: hit,
    selected: true,
    child: const Text('Today'),
  ),
  'RetroDesktopChoices': (hit) => RetroDesktopChoices(
    options: const [
      RetroDesktopChoice('Every day', subtitle: 'At nine'),
      RetroDesktopChoice('Every week', subtitle: 'On Monday'),
      RetroDesktopChoice('Never'),
    ],
    onChanged: hit == null ? null : (_) => hit(),
    value: 'Every week',
  ),
  'RetroDesktopNumberField': (hit) => RetroDesktopNumberField(
    value: 2,
    unit: 'a day',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopTabBar': (hit) => RetroDesktopTabBar(
    tabs: const [Text('Today'), Text('Soon'), Text('Later')],
    onChanged: hit == null ? null : (_) => hit(),
    selectedIndex: 0,
    counts: const ['3', '4', '5'],
    child: const RetroDesktopWell(child: Text('One row')),
  ),
  'RetroDesktopWindow': (hit) => RetroDesktopWindow(
    title: const Text('A window'),
    onClose: hit,
    child: const Text('Inside'),
  ),
  'RetroDesktopWindowShade': (hit) => RetroDesktopWindowShade(
    title: const Text('Inbox, 4 new'),
    icon: const Icon(LucideIcons.inbox),
    onPressed: hit,
  ),
  'RetroDesktopListTile': (hit) => RetroDesktopListTile(
    title: const Text('A row'),
    subtitle: const Text('Under it'),
    onPressed: hit,
  ),
  'RetroDesktopTaskRow': (hit) => RetroDesktopTaskRow(
    title: const Text('The first thing'),
    subtitle: const Text('First folder'),
    onPressed: hit,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopMonthHead': (hit) => RetroDesktopMonthHead(
    const Text('March 2026'),
    onPrevious: hit,
    onToday: hit,
    onNext: hit,
  ),
  'RetroDesktopMonthGrid': (hit) => RetroDesktopMonthGrid(
    year: 2026,
    month: 3,
    today: 14,
    onDay: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopListTableRow': (hit) => RetroDesktopListTable(
    columns: const [
      RetroDesktopListTableColumn('Name'),
      RetroDesktopListTableColumn('Edited', width: 90),
    ],
    rows: [
      RetroDesktopListTableRow(
        title: 'One',
        cells: [('09:14', 'today')],
        onPressed: hit,
      ),
      RetroDesktopListTableRow(
        title: 'Two',
        cells: [('18:05', 'yesterday')],
        onPressed: hit,
      ),
    ],
  ),
  // The table as one control: a row is chosen and opened through the table.
  'RetroDesktopListTable': (hit) => RetroDesktopListTable(
    columns: const [
      RetroDesktopListTableColumn('Name'),
      RetroDesktopListTableColumn('Edited', width: 90),
    ],
    rows: const [
      RetroDesktopListTableRow(title: 'One', cells: [('09:14', 'today')]),
      RetroDesktopListTableRow(title: 'Two', cells: [('18:05', 'yesterday')]),
    ],
    onSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDeskIcon': (hit) => RetroDesktopDeskIcon(
    'Documents',
    art: const RetroDesktopSystemMark(size: 40),
    onPressed: hit,
  ),
  'RetroDesktopFolder': (hit) => RetroDesktopFolderGrid(
    items: [
      RetroDesktopFolder(
        'First',
        subtitle: '6 things',
        onPressed: hit,
        art: const RetroDesktopFolderArt(selected: false, icon: null),
      ),
      RetroDesktopFolder(
        'Second',
        subtitle: '4 things',
        onPressed: hit,
        art: const RetroDesktopFolderArt(selected: false, icon: null),
      ),
      RetroDesktopFolder(
        'Third',
        subtitle: '2 things',
        onPressed: hit,
        art: const RetroDesktopFolderArt(selected: false, icon: null),
      ),
    ],
  ),
  'RetroDesktopFile': (hit) => RetroDesktopFileGrid(
    items: [
      RetroDesktopFile(
        'a.pdf',
        kind: 'PDF',
        onPressed: hit,
        art: const RetroDesktopFilePageArt(
          kind: RetroDesktopFileArt.text,
          selected: false,
        ),
      ),
      RetroDesktopFile(
        'b.csv',
        kind: 'CSV',
        onPressed: hit,
        art: const RetroDesktopFilePageArt(
          kind: RetroDesktopFileArt.text,
          selected: false,
        ),
      ),
      RetroDesktopFile(
        'c.svg',
        kind: 'SVG',
        onPressed: hit,
        art: const RetroDesktopFilePageArt(
          kind: RetroDesktopFileArt.text,
          selected: false,
        ),
      ),
    ],
  ),
  'RetroDesktopCheckItem': (hit) => RetroDesktopChecklist(
    title: const Text('Checklist'),
    items: [
      RetroDesktopCheckItem(
        'The first step',
        value: true,
        onChanged: hit == null ? null : (_) => hit(),
      ),
      RetroDesktopCheckItem(
        'The next step',
        isCurrent: true,
        onChanged: hit == null ? null : (_) => hit(),
      ),
      RetroDesktopCheckItem(
        'The last step',
        onChanged: hit == null ? null : (_) => hit(),
      ),
    ],
  ),
  'RetroDesktopPictureCard': (hit) => RetroDesktopPictureCard(
    art: const RetroDesktopObjectArt(RetroDesktopObject.folder),
    title: const Text('One thing'),
    onPressed: hit,
  ),
  'RetroDesktopErrorState': (hit) => RetroDesktopErrorState(
    title: const Text('That did not load'),
    message: const Text('Try again.'),
    onRetry: hit,
  ),
  'RetroDesktopBackButton': (hit) => RetroDesktopBackButton(onPressed: hit),
  'RetroDesktopNavItem': (hit) => RetroDesktopNavigationBar(
    items: [
      RetroDesktopNavItem(
        label: 'Today',
        short: 'Today',
        icon: const Icon(LucideIcons.house),
        onPressed: hit,
      ),
      RetroDesktopNavItem(
        label: 'Places',
        short: 'Places',
        icon: const Icon(LucideIcons.compass),
        onPressed: hit,
      ),
      RetroDesktopNavItem(
        label: 'You',
        short: 'You',
        icon: const Icon(LucideIcons.user),
        onPressed: hit,
      ),
    ],
  ),
  'RetroDesktopButton.text': (hit) =>
      RetroDesktopButton.text(const Text('More'), onPressed: hit),
  'RetroDesktopButton (isDestructiveAction)': (hit) => RetroDesktopButton(
    const Text('Delete'),
    isDefaultAction: true,
    isDestructiveAction: true,
    onPressed: hit,
  ),
  'RetroDesktopLink': (hit) =>
      RetroDesktopLink(const Text('Help'), onPressed: hit),
  'RetroDesktopSearchField': (hit) => RetroDesktopSearchField(
    hintText: 'Search',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopInputOtp': (hit) => RetroDesktopInputOtp(
    labelText: 'Code',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSelect': (hit) => RetroDesktopSelect<String>(
    labelText: 'Destination',
    options: const [RetroDesktopOption('local', 'Local')],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSwitch': (hit) => RetroDesktopSwitch(
    value: true,
    semanticLabel: 'Sync',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSwitchRow': (hit) => RetroDesktopSwitchRow(
    value: true,
    label: const Text('Sync'),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSegmentedButton': (hit) => RetroDesktopSegmentedButton<String>(
    label: const Text('View'),
    value: 'list',
    segments: const [
      RetroDesktopButtonSegment('list', 'List'),
      RetroDesktopButtonSegment('grid', 'Grid'),
    ],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSlider': (hit) => RetroDesktopSlider(
    label: const Text('Volume'),
    value: .5,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDatePicker': (hit) => RetroDesktopDatePicker(
    value: DateTime(2026, 11, 6),
    firstDate: DateTime(2026, 11, 6),
    lastDate: DateTime(2026, 11, 6),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopTimePicker': (hit) => RetroDesktopTimePicker(
    value: const RetroDesktopTime(12, 30),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopTimeRangePicker': (hit) => RetroDesktopTimeRangePicker(
    labelText: 'Doors',
    value: const RawTimeRange(
      RawTimeOfDay(hour: 9, minute: 0),
      RawTimeOfDay(hour: 17, minute: 0),
    ),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopBottomSheet': (hit) => RetroDesktopBottomSheet(
    title: const Text('Folder'),
    onClose: hit,
    child: const Text('Contents'),
  ),
  'RetroDesktopDialogAction': (hit) => RetroDesktopDialogAction<void>(
    const Text('Close'),
    enabled: hit != null,
    onPressed: hit,
  ),
  'RetroDesktopMenu': (hit) => RetroDesktopMenu<String>(
    semanticLabel: 'Commands',
    items: const [RetroDesktopMenuItem('open', 'Open')],
    onSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopMenuAnchor': (hit) => RetroDesktopMenuAnchor<String>(
    items: const [RetroDesktopMenuItem('open', 'Open')],
    onSelected: hit == null ? null : (_) => hit(),
    builder: (context, open) =>
        RetroDesktopButton(const Text('Commands'), onPressed: open),
  ),
  'RetroDesktopNavigationBar': (hit) => RetroDesktopNavigationBar(
    items: const [
      RetroDesktopNavItem(
        label: 'Files',
        short: 'Files',
        icon: Icon(RetroDesktopGlyphs.fileText),
      ),
    ],
    onDestinationSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopNavigationDrawer': (hit) => RetroDesktopNavigationDrawer(
    items: const [
      RetroDesktopNavItem(
        label: 'Files',
        short: 'Files',
        icon: Icon(RetroDesktopGlyphs.fileText),
      ),
    ],
    onDestinationSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopNavigationRail': (hit) => RetroDesktopNavigationRail(
    items: const [
      RetroDesktopNavItem(
        label: 'Files',
        short: 'Files',
        icon: Icon(RetroDesktopGlyphs.fileText),
      ),
    ],
    onDestinationSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopPageDots': (hit) => RetroDesktopPageDots(
    count: 3,
    selectedIndex: 0,
    semanticLabel: 'Pages',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopContents': (hit) => SizedBox(
    height: 480,
    child: RetroDesktopContents(
      onChanged: hit == null ? null : (_) => hit(),
      child: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RetroDesktopSectionHeader(Text('Before you cook')),
            // So far that the next one is not in a picture of the screen.
            SizedBox(height: 1200),
            RetroDesktopSectionHeader(Text('Dough')),
            SizedBox(height: 600),
          ],
        ),
      ),
    ),
  ),
  'RetroDesktopBreadcrumbItem': (hit) => RetroDesktopBreadcrumb(
    items: [
      RetroDesktopBreadcrumbItem('Home', onPressed: hit),
      const RetroDesktopBreadcrumbItem('Notes'),
    ],
  ),
  'RetroDesktopPagination': (hit) => RetroDesktopPagination(
    count: 5,
    page: 1,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopRating': (hit) => RetroDesktopRating(
    semanticLabel: 'Rating',
    value: 3,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopFileUpload': (hit) => RetroDesktopFileUpload(
    semanticLabel: 'Attachments',
    onChoose: hit,
    files: const ['notes.txt'],
    onRemove: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopBanner': (hit) =>
      RetroDesktopBanner(title: const Text('Saved'), onDismissed: hit),
  'RetroDesktopSnackBar': (hit) => RetroDesktopSnackBar(
    const Text('Saved'),
    actionLabel: const Text('Undo'),
    onAction: hit,
  ),
  'RetroDesktopSurface': (hit) => RetroDesktopSurface(
    semanticLabel: 'Open',
    onPressed: hit,
    child: const Text('Contents'),
  ),
  // Grouped actions, pickers, containers and raised parts.
  'RetroDesktopButtonGroupItem': (hit) => RetroDesktopButtonGroup(
    semanticLabel: 'Steps',
    items: [RetroDesktopButtonGroupItem(label: 'Next', onPressed: hit)],
  ),
  'RetroDesktopSplitButton': (hit) => RetroDesktopSplitButton(
    label: const Text('Save'),
    onPressed: hit,
    actions: [RawSplitAction(label: 'Save as', onPressed: () {})],
  ),
  'RetroDesktopTextArea': (hit) => RetroDesktopTextArea(
    hintText: 'Notes',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopPasswordField': (hit) => RetroDesktopPasswordField(
    labelText: 'Password',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopInputGroup': (hit) => RetroDesktopInputGroup(
    labelText: 'Site',
    prefix: 'https://',
    enabled: hit != null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopCombobox': (hit) => RetroDesktopCombobox<String>(
    labelText: 'Country',
    options: const ['Austria', 'Belgium'],
    enabled: hit != null,
    onSelected: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopRangeSlider': (hit) => RetroDesktopRangeSlider(
    label: const Text('Price'),
    values: const RawRangeValues(20, 80),
    max: 100,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopCalendar': (hit) => RetroDesktopCalendar(
    controller: _owned(
      RawCalendarController(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        currentDate: DateTime(2026, 6, 10),
      ),
    ),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopColorPicker': (hit) => RetroDesktopColorPicker(
    value: const Color(0xFF3366FF),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDateRangePicker': (hit) => RetroDesktopDateRangePicker(
    labelText: 'Stay',
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    initialMonth: DateTime(2026, 6),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDataTable': (hit) => RetroDesktopDataTable<String>(
    controller: _owned(
      RawDataTableController<String>(
        rows: const ['Ada', 'Grace'],
        columns: [
          RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (r) => r),
        ],
      ),
    ),
    cellText: (row, column) => row,
    onActivate: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopResizable': (hit) => SizedBox(
    height: 200,
    child: RetroDesktopResizable(
      first: const Text('Folders'),
      second: const Text('Files'),
      onChanged: hit == null ? null : (_) => hit(),
    ),
  ),
  'RetroDesktopTreeView': (hit) => RetroDesktopTreeView<String>(
    controller: _owned(
      RawTreeController<String>(
        roots: const ['Documents'],
        childrenOf: (node) => const [],
      ),
    ),
    labelOf: (node) => node,
    onActivate: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopSheet': (hit) => RetroDesktopSheet(
    title: const Text('Filters'),
    onClose: hit,
    child: const Text('Contents'),
  ),
  'RetroDesktopActionSheet': (hit) => RetroDesktopActionSheet(
    actions: const [],
    cancelLabel: const Text('Cancel'),
    onCancel: hit,
  ),
  'RetroDesktopStatusView': (hit) => RetroDesktopStatusView(
    status: RetroDesktopStatus.error,
    title: const Text('Could not load'),
    onRetry: hit,
  ),
  'RetroDesktopMessageBubble': (hit) => RetroDesktopMessageBubble(
    text: 'Not sent',
    outgoing: true,
    status: RawChatStatus.failed,
    onRetry: hit,
  ),
  // Its press is the copy key; with nothing to copy it has none.
  'RetroDesktopCodeBlock': (hit) =>
      RetroDesktopCodeBlock('dir *.txt', copyable: hit != null, onCopy: hit),
  // The rows are the app's; its own button comes when the list is scrolled up.
  'RetroDesktopFollowEnd': (hit) => SizedBox(
    height: 160,
    child: Builder(
      builder: (context) {
        final lines = _owned(ScrollController());
        return RetroDesktopFollowEnd(
          controller: lines,
          onFollowingChanged: (_) {},
          child: ListView(
            controller: lines,
            children: [
              RetroDesktopListTile(
                title: const Text('Read me'),
                onPressed: hit,
              ),
            ],
          ),
        );
      },
    ),
  ),
  'RetroDesktopMeter': (hit) => RetroDesktopMeter.parts(
    const [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
    label: const Text('Storage'),
    total: 256,
    freeLabel: 'Free',
    onActivePartChanged: hit == null ? null : (_) => hit(),
  ),
  // Without a press of the app's own it opens the image viewer.
  'RetroDesktopThumbnail': (hit) => AspectRatio(
    aspectRatio: 3 / 2,
    child: RetroDesktopThumbnail(
      images: [
        RawViewerImage.builder(
          (context) => const ColoredBox(color: Color(0xFF446688)),
          size: const Size(300, 200),
          title: 'A path through birch trees',
        ),
      ],
      index: 0,
      onPressed: hit,
    ),
  ),
  'RetroDesktopBoard': (hit) => SizedBox(
    height: 320,
    child: RetroDesktopBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Order paper']),
        RawBoardColumn(id: 'done', label: 'Done', items: []),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Row(
        children: [
          Expanded(child: Text(item)),
          RetroDesktopIconButton(
            const Icon(LucideIcons.ellipsis),
            onPressed: hit,
            semanticLabel: 'More',
          ),
        ],
      ),
      onMove: (_) => hit?.call(),
    ),
  ),
  'RetroDesktopSoundBars': (hit) => RetroDesktopSoundBars(
    levels: const [.3, .8, .5, .9],
    position: const Duration(seconds: 3),
    duration: const Duration(seconds: 9),
    onSeek: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopRulerPicker': (hit) => RetroDesktopRulerPicker(
    value: 72,
    min: 40,
    max: 120,
    label: 'Weight',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDialPicker': (hit) => RetroDesktopDialPicker(
    value: 21,
    min: 10,
    max: 30,
    step: .5,
    label: 'Thermostat',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopDateTimePicker': (hit) => RetroDesktopDateTimePicker(
    labelText: 'Call at',
    value: DateTime(2026, 12, 14, 9, 30),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopTour': (hit) => RetroDesktopTour(
    steps: const [
      RetroDesktopTourStep(
        title: 'Welcome',
        description: Text('A short look round.'),
      ),
    ],
    step: null,
    onStepChanged: (_) => hit?.call(),
    child: RetroDesktopButton(const Text('Take the tour'), onPressed: hit),
  ),
  'RetroDesktopHeatmap': (hit) => RetroDesktopHeatmap(
    semanticLabel: 'Commits',
    values: const [
      [1, 0, 4],
      [2, 6, null],
    ],
    rowLabels: const ['Mon', 'Tue'],
    columnLabels: const ['9 AM', '10 AM', '11 AM'],
    onActiveCellChanged: hit == null ? null : (_) => hit(),
  ),
  'RetroDesktopScatterChart': (hit) => RetroDesktopScatterChart(
    semanticLabel: 'Height and weight',
    series: const [
      RawChartSeries(
        label: 'Cats',
        points: [RawChartPoint(4.0, 4.1), RawChartPoint(2.1, 3.9)],
      ),
    ],
    onActivePointChanged: hit == null ? null : (_) => hit(),
  ),
};

/// [controller], disposed when the test that built it ends.
C _owned<C extends ChangeNotifier>(C controller) {
  addTearDown(controller.dispose);
  return controller;
}
