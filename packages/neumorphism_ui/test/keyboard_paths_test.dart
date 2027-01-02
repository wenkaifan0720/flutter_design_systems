// Every callback-bearing part must keep a keyboard path. New parts cannot silently
// bypass this table; value models are exercised through their public parent.
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/month_name.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/panel.dart'
    show NeumorphicPanelRowRaise;

import 'support.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

typedef _Build = Widget Function(VoidCallback? hit);

/// What a part's case made for it (a controller), disposed once the test's tree is gone.
final List<VoidCallback> _disposers = [];

T _own<T extends ChangeNotifier>(T value) {
  _disposers.add(value.dispose);
  return value;
}

final _parts = <String, _Build>{
  // A failed message offers its retry, a button of its own.
  'NeumorphicMessageBubble': (hit) => NeumorphicMessageBubble(
    text: 'Not sent',
    outgoing: true,
    status: RawChatStatus.failed,
    onRetry: hit,
  ),
  'NeumorphicRulerPicker': (hit) => NeumorphicRulerPicker(
    value: 72,
    min: 40,
    max: 120,
    label: 'Weight',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicKnob': (hit) => NeumorphicKnob(
    value: .5,
    semanticLabel: 'Volume',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTour': (hit) => NeumorphicTour(
    steps: const [
      NeumorphicTourStep(
        title: 'Welcome',
        description: Text('A short look round.'),
      ),
    ],
    step: 0,
    onStepChanged: (_) => hit?.call(),
    child: const SizedBox(width: 240, height: 160),
  ),
  'NeumorphicDateTimePicker': (hit) => NeumorphicDateTimePicker(
    labelText: 'Call at',
    value: DateTime(2026, 12, 14, 9, 30),
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTimeRangePicker': (hit) => NeumorphicTimeRangePicker(
    labelText: 'Open',
    value: const RawTimeRange(
      RawTimeOfDay(hour: 9, minute: 0),
      RawTimeOfDay(hour: 17, minute: 30),
    ),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicHeatmap': (hit) => NeumorphicHeatmap(
    semanticLabel: 'Commits',
    values: const [
      [1, 0, 4],
      [2, 6, null],
    ],
    rowLabels: const ['Mon', 'Tue'],
    columnLabels: const ['9 AM', '10 AM', '11 AM'],
    onActiveCellChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicScatterChart': (hit) => NeumorphicScatterChart(
    semanticLabel: 'Height and weight',
    series: const [
      RawChartSeries(
        label: 'Cats',
        points: [RawChartPoint(4.0, 4.1), RawChartPoint(2.1, 3.9)],
      ),
    ],
    onActivePointChanged: hit == null ? null : (_) => hit(),
  ),
  // A cluster with a press opens the people behind it: one button, as a lone avatar with a press is.
  'NeumorphicAvatarGroup': (hit) => NeumorphicAvatarGroup(
    const [
      NeumorphicFace('NW', name: 'Nia Walker'),
      NeumorphicFace('AK', name: 'Amir Khan'),
    ],
    semanticLabel: 'People',
    onPressed: hit,
  ),
  // An action of a split button's menu, reached from the button.
  'NeumorphicSplitAction': (hit) => NeumorphicSplitButton(
    label: const Text('Start'),
    onPressed: () {},
    actions: [
      NeumorphicSplitAction(label: const Text('Later'), onPressed: hit),
    ],
  ),
  'NeumorphicBanner': (hit) =>
      NeumorphicBanner(message: const Text('Saved'), onDismiss: hit),
  'NeumorphicDisclosure': (hit) => NeumorphicDisclosure(
    title: const Text('Details'),
    expanded: false,
    onExpansionChanged: hit == null ? null : (_) => hit(),
    child: const Text('More'),
  ),
  'NeumorphicTableRow': (hit) => NeumorphicTable(
    columns: const [NeumorphicTableColumn(label: Text('Name'))],
    rows: [
      NeumorphicTableRow(const ['Room'], onPressed: hit),
    ],
  ),
  'NeumorphicNavigationDrawer': (hit) => NeumorphicNavigationDrawer(
    items: const [
      NeumorphicNavItem(
        label: Text('Home'),
        icon: Icon(NeumorphicGlyphs.house),
      ),
    ],
    onDestinationSelected: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTabBar': (hit) => NeumorphicTabBar(
    tabs: const [Text('Overview'), Text('Activity')],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicContents': (hit) => SizedBox(
    height: 480,
    child: NeumorphicContents(
      onChanged: hit == null ? null : (_) => hit(),
      child: const SingleChildScrollView(
        child: Column(
          children: [
            NeumorphicSectionHeader(title: Text('Arrive')),
            SizedBox(height: 600),
            NeumorphicSectionHeader(title: Text('Leave')),
            SizedBox(height: 600),
          ],
        ),
      ),
    ),
  ),
  'NeumorphicPageDots': (hit) => NeumorphicPageDots(
    count: 1,
    selectedIndex: 0,
    semanticLabel: 'Introduction',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicMonthName': (hit) =>
      NeumorphicMonthName('November 2026', onPressed: hit),
  'NeumorphicDatePicker': (hit) => NeumorphicDatePicker(
    value: DateTime(2026, 11, 6),
    firstDate: DateTime(2026, 11, 6),
    lastDate: DateTime(2026, 11, 6),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTimePicker': (hit) => NeumorphicTimePicker(
    value: const NeumorphicTime(0, 0),
    twentyFour: true,
    minuteStep: 30,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicIconButton': (hit) => NeumorphicIconButton(
    const Icon(NeumorphicGlyphs.plus),
    semanticLabel: 'Add',
    onPressed: hit,
  ),
  'NeumorphicSearchField': (hit) => NeumorphicSearchField(
    hintText: 'Search',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTextArea': (hit) => NeumorphicTextArea(
    labelText: 'Notes',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicInputOtp': (hit) => NeumorphicInputOtp(
    labelText: 'Code',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTextFormField': (hit) => NeumorphicTextFormField(
    labelText: 'Title',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicDateField': (hit) => NeumorphicDateField(
    labelText: 'Started',
    value: null,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicAppShell': (hit) => SizedBox(
    height: 600,
    child: NeumorphicAppShell(
      destinations: const [
        NeumorphicDestination(
          label: Text('Books'),
          icon: Icon(NeumorphicGlyphs.house),
        ),
        NeumorphicDestination(
          label: Text('Settings'),
          icon: Icon(NeumorphicGlyphs.settings),
        ),
      ],
      branches: [(_) => const Text('Books'), (_) => const Text('Settings')],
      onDestinationSelected: hit == null ? null : (_) => hit(),
    ),
  ),
  'NeumorphicSelect': (hit) => NeumorphicSelect<String>(
    labelText: 'Space',
    options: const [NeumorphicMenuItem('room', label: Text('Room'))],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicCheckbox': (hit) => NeumorphicCheckbox(
    value: false,
    semanticLabel: 'Agree',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicCheckRow': (hit) => NeumorphicCheckRow(
    value: false,
    label: const Text('Agree'),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicRadioGroup': (hit) => NeumorphicRadioGroup<String>(
    semanticLabel: 'Space',
    options: const [NeumorphicRadio('room', label: Text('Room'))],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicSegmentedButton': (hit) => NeumorphicSegmentedButton<String>(
    semanticLabel: 'Period',
    segments: const [NeumorphicButtonSegment('day', label: Text('Day'))],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicBottomSheet': (hit) => SizedBox(
    height: 300,
    child: NeumorphicBottomSheet(
      title: const Text('Options'),
      onClose: hit,
      child: const Text('Choose'),
    ),
  ),
  'NeumorphicMenu': (hit) => NeumorphicMenu<String>(
    autofocus: false,
    items: const [NeumorphicMenuItem('copy', label: Text('Copy'))],
    onSelected: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicSnackBar': (hit) => NeumorphicSnackBar(
    message: const Text('Saved'),
    actionLabel: const Text('Undo'),
    onAction: hit,
  ),
  'NeumorphicTap': (hit) =>
      NeumorphicTap(onPressed: hit, child: const Text('Open')),
  'NeumorphicLink': (hit) =>
      NeumorphicLink(onPressed: hit, child: const Text('Open')),
  'NeumorphicRoundButton': (hit) => NeumorphicRoundButton(
    const Icon(LucideIcons.plus),
    semanticLabel: 'Add',
    onPressed: hit,
  ),
  'NeumorphicChip': (hit) =>
      NeumorphicChip(label: const Text('All'), onPressed: hit),
  'NeumorphicLatchGroup': (hit) => NeumorphicLatchGroup(
    options: const [
      NeumorphicLatch(label: Text('Day')),
      NeumorphicLatch(label: Text('Week')),
    ],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTextField': (hit) =>
      NeumorphicTextField(onChanged: hit == null ? null : (_) => hit()),
  'NeumorphicSendButton': (hit) => NeumorphicSendButton(onPressed: hit),
  'NeumorphicSelectField': (hit) =>
      NeumorphicSelectField(value: const Text('Town'), onPressed: hit),
  'NeumorphicChoiceBox': (hit) =>
      NeumorphicChoiceBox(onPressed: hit, child: const Text('One')),
  'NeumorphicChoices': (hit) => NeumorphicChoices(
    options: const [NeumorphicChoice(label: Text('One'))],
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicNumberField': (hit) => NeumorphicNumberField(
    value: 2,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicSwitch': (hit) => NeumorphicSwitch(
    value: false,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicSwitchRow': (hit) => NeumorphicSwitchRow(
    label: const Text('Enabled'),
    value: false,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicSlider': (hit) => NeumorphicSlider(
    semanticLabel: 'Level',
    value: .5,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicListTile': (hit) =>
      NeumorphicListTile(title: const Text('Open'), onPressed: hit),
  'NeumorphicTodoRow': (hit) => NeumorphicTodoRow(
    title: const Text('Task'),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicLevelRow': (hit) => NeumorphicLevelRow(
    icon: const Icon(LucideIcons.lightbulb),
    title: const Text('Lamp'),
    state: const Text('Off'),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicNavigationBar': (hit) => NeumorphicNavigationBar(
    items: const [
      NeumorphicNavItem(label: Text('Home'), icon: Icon(LucideIcons.house)),
    ],
    onDestinationSelected: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicNavItem': (hit) => NeumorphicNavigationBar(
    items: [
      NeumorphicNavItem(
        label: const Text('Home'),
        icon: const Icon(LucideIcons.house),
        onPressed: hit,
      ),
    ],
  ),
  'NeumorphicRailLink': (hit) =>
      NeumorphicRailLink(label: const Text('Home'), onPressed: hit),
  'NeumorphicBackButton': (hit) => NeumorphicBackButton(onPressed: hit),
  'NeumorphicButton': (hit) =>
      NeumorphicButton(onPressed: hit, child: const Text('Save')),
  'NeumorphicPictureCard': (hit) => NeumorphicPictureCard(
    glyph: const Icon(LucideIcons.image),
    title: const Text('Photo'),
    onPressed: hit,
  ),
  'NeumorphicErrorState': (hit) =>
      NeumorphicErrorState(title: const Text('Failed'), onRetry: hit),
  'NeumorphicBay': (hit) => NeumorphicRelief(
    title: 'House',
    courses: [
      NeumorphicCourse('Floor', [NeumorphicBay(name: 'Room', onPressed: hit)]),
    ],
  ),
  'NeumorphicRelief': (hit) =>
      NeumorphicRelief(title: 'House', compact: true, onPressed: hit),
  'NeumorphicTrayEvent': (hit) => NeumorphicDayTray(
    from: 9,
    to: 10,
    events: [
      NeumorphicTrayEvent(
        start: '09:00',
        end: '10:00',
        title: 'Meet',
        onPressed: hit,
      ),
    ],
  ),
  'NeumorphicMonth': (hit) => NeumorphicMonth(
    year: 2026,
    month: 11,
    onDay: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicPush': (hit) => NeumorphicPushGroup(
    items: [
      NeumorphicPush(
        icon: const Icon(LucideIcons.sun),
        label: 'Day',
        onPressed: hit,
      ),
    ],
  ),
  'NeumorphicDial': (hit) => NeumorphicDial(
    value: 40,
    figure: '40',
    compact: true,
    onDecrease: hit,
    onIncrease: hit,
  ),
  'NeumorphicPagination': (hit) => NeumorphicPagination(
    count: 5,
    page: 1,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicCrumb': (hit) => NeumorphicBreadcrumb(
    crumbs: [
      NeumorphicCrumb(label: const Text('Home'), onPressed: hit),
      const NeumorphicCrumb(label: Text('Kitchen')),
    ],
  ),
  'NeumorphicCarouselView': (hit) => NeumorphicCarouselView(
    semanticLabel: 'Rooms',
    height: 80,
    onChanged: hit == null ? null : (_) => hit(),
    children: const [Text('One'), Text('Two'), Text('Three')],
  ),
  'NeumorphicRating': (hit) => NeumorphicRating(
    semanticLabel: 'Rating',
    value: 0,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicButtonGroupItem': (hit) => NeumorphicButtonGroup(
    semanticLabel: 'Days',
    items: [
      NeumorphicButtonGroupItem(label: const Text('Today'), onPressed: hit),
    ],
  ),
  'NeumorphicSplitButton': (hit) => NeumorphicSplitButton(
    label: const Text('Start'),
    onPressed: hit,
    actions: [
      NeumorphicSplitAction(label: const Text('Later'), onPressed: () {}),
    ],
  ),
  'NeumorphicNavigationRail': (hit) => SizedBox(
    height: 300,
    child: NeumorphicNavigationRail(
      items: const [
        NeumorphicNavItem(
          label: Text('Home'),
          icon: Icon(NeumorphicGlyphs.house),
        ),
        NeumorphicNavItem(
          label: Text('Rooms'),
          icon: Icon(NeumorphicGlyphs.lamp),
        ),
      ],
      selectedIndex: 1,
      onDestinationSelected: hit == null ? null : (_) => hit(),
    ),
  ),
  // A side sheet stands the height of the screen it opens on.
  'NeumorphicSheet': (hit) => SizedBox(
    height: 400,
    child: NeumorphicSheet(
      title: const Text('Filters'),
      onClose: hit,
      child: const Text('Warm white'),
    ),
  ),
  'NeumorphicStatusView': (hit) => NeumorphicStatusView(
    status: NeumorphicStatusKind.error,
    title: const Text('Could not load'),
    actionLabel: const Text('Try again'),
    onAction: hit,
  ),
  'NeumorphicActionSheet': (hit) => NeumorphicActionSheet<String>(
    actions: const [],
    onSelected: (_) {},
    onCancel: hit,
  ),
  'NeumorphicPasswordField': (hit) => NeumorphicPasswordField(
    labelText: 'Password',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicInputGroup': (hit) => NeumorphicInputGroup(
    labelText: 'Site',
    prefix: 'https://',
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicCombobox': (hit) => NeumorphicCombobox<String>(
    labelText: 'Room',
    options: const ['Bedroom', 'Study'],
    onSelected: hit == null ? null : (_) => hit(),
  ),
  // The menu over a control: Shift+F10 from the control opens it, its first command lit.
  'NeumorphicContextMenu': (hit) => NeumorphicContextMenu(
    menuChildren: [RawMenuEntry(label: 'Rename', onPressed: hit)],
    child: NeumorphicButton(onPressed: () {}, child: const Text('Hall lamp')),
  ),
  'NeumorphicCommand': (hit) => NeumorphicCommand(
    commands: const [RawCommand(label: 'New scene')],
    onRun: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicRangeSlider': (hit) => NeumorphicRangeSlider(
    labelText: 'Comfort',
    values: const RawRangeValues(.2, .8),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicWheelPicker': (hit) => NeumorphicWheelPicker<int>(
    semanticLabel: 'Lamps',
    items: const [1, 2, 3],
    value: 2,
    rows: 3,
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicResizable': (hit) => SizedBox(
    height: 160,
    child: NeumorphicResizable(
      first: const Text('Rooms'),
      second: const Text('Bedroom'),
      onChanged: hit == null ? null : (_) => hit(),
    ),
  ),
  'NeumorphicCalendar': (hit) => NeumorphicCalendar(
    controller: _own(
      RawCalendarController(
        firstDate: DateTime(2026, 6),
        lastDate: DateTime(2026, 6, 30),
        currentDate: DateTime(2026, 6, 10),
      ),
    ),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicDateRangePicker': (hit) => NeumorphicDateRangePicker(
    controller: _own(
      RawCalendarController(
        firstDate: DateTime(2026, 6),
        lastDate: DateTime(2026, 6, 30),
        mode: RawCalendarMode.range,
        currentDate: DateTime(2026, 6, 10),
      ),
    ),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicColorPicker': (hit) => NeumorphicColorPicker(
    initialColor: const Color(0xFF3F51B5),
    onChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicBoard': (hit) => SizedBox(
    height: 300,
    child: NeumorphicBoard<String>(
      columns: const [
        RawBoardColumn(id: 'todo', label: 'To do', items: ['Paint the hall']),
      ],
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onActivate: hit == null ? null : (_) => hit(),
    ),
  ),
  'NeumorphicThumbnail': (hit) => SizedBox(
    width: 150,
    height: 100,
    child: NeumorphicThumbnail(
      images: [
        RawViewerImage.builder(
          (context) => const SizedBox.expand(),
          size: const Size(300, 200),
          title: 'The hall',
        ),
      ],
      index: 0,
      onPressed: hit,
    ),
  ),
  'NeumorphicMeter': (hit) => NeumorphicMeter.parts(
    const [RawMeterPart('Photos', 84), RawMeterPart('Videos', 61)],
    label: const Text('Storage'),
    onActivePartChanged: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicDataTable': (hit) => NeumorphicDataTable<String>(
    semanticLabel: 'Rooms',
    controller: _own(
      RawDataTableController<String>(
        rows: const ['Bedroom'],
        columns: [const RawDataColumn<String>(id: 'room', label: 'Room')],
      ),
    ),
    cell: (row, column) => row,
    onActivate: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicTreeView': (hit) => NeumorphicTreeView<String>(
    semanticLabel: 'Rooms',
    controller: _own(
      RawTreeController<String>(
        roots: const ['Bedroom'],
        childrenOf: (_) => const [],
      ),
    ),
    labelOf: (node) => node,
    onActivate: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicFileUpload': (hit) => NeumorphicFileUpload(
    onPressed: hit,
    onRemove: hit == null ? null : (_) => hit(),
  ),
  'NeumorphicGauge': (hit) =>
      NeumorphicGauge(value: 40, figure: '40', name: 'Level', onPressed: hit),
  'NeumorphicCodeBlock': (hit) =>
      NeumorphicCodeBlock('dart run', label: 'Terminal', onCopy: hit),
  'NeumorphicSoundBars': (hit) => NeumorphicSoundBars(
    levels: const [.2, .8, .4, .6],
    position: const Duration(seconds: 4),
    duration: const Duration(seconds: 20),
    onSeek: hit == null ? null : (_) => hit(),
  ),
  // The way back stands there once the reader has left the end.
  'NeumorphicFollowEnd': (hit) {
    final scroll = _own(ScrollController());
    return SizedBox(
      height: 240,
      child: NeumorphicFollowEnd(
        controller: scroll,
        onFollowingChanged: (following) {
          if (following) hit?.call();
        },
        child: ListView(
          controller: scroll,
          children: [
            for (var i = 0; i < 40; i++)
              SizedBox(height: 40, child: Text('Row $i')),
          ],
        ),
      ),
    );
  },
};

/// Parts whose keyboard path is ui_core's own rather than a pressable's Enter and Space: after the first Tab, each drive
/// walks its path and checks [count] itself.
typedef _Drive = Future<void> Function(
  WidgetTester tester,
  int Function() count,
);

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Tab along until [key] acts (a month's buttons and a table's head come before the day or row that answers).
_Drive _tabUntil(LogicalKeyboardKey key, {int tabs = 8}) =>
    (tester, count) async {
      for (var i = 0; i < tabs && count() == 0; i++) {
        if (i > 0) await _key(tester, LogicalKeyboardKey.tab);
        await _key(tester, key);
      }
      expect(count(), greaterThanOrEqualTo(1));
    };

Future<void> _typeThenEnter(WidgetTester tester, int Function() count) async {
  expect(
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
    isTrue,
  );
  await tester.enterText(find.byType(EditableText), 'B');
  await tester.pumpAndSettle();
  // Enter on a field reaches it as the keyboard's done action.
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
  expect(count(), 1);
}

final _drives = <String, _Drive>{
  // Enter opens the list; on its second heading it goes there.
  'NeumorphicContents': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.enter);
    final second = find.descendant(
      of: find.byType(RawContentsList),
      matching: find.text('Leave'),
    );
    for (var i = 0; i < 3; i++) {
      if (Focus.of(tester.element(second)).hasPrimaryFocus) break;
      await _key(tester, LogicalKeyboardKey.tab);
    }
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
  },
  // Down on the focused half opens the menu at its first action; Enter runs it.
  'NeumorphicSplitAction': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
  },
  // A choice from the list: words narrow it, Enter takes the highlighted option.
  'NeumorphicCombobox': _typeThenEnter,
  // Its rows are pressed in where the keyboard is, as the look's menus are, rather than lifted.
  'NeumorphicActionSheet': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
    await _key(tester, LogicalKeyboardKey.space);
    expect(count(), 2);
  },
  // Shift+F10 opens the menu at the focused control, its first command lit; Enter runs it.
  'NeumorphicContextMenu': (tester, count) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
  },
  // The bar's one stop is the chosen tab; the arrow chooses the next.
  'NeumorphicTabBar': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(count(), 1);
  },
  // The palette's field has the focus; Enter runs the highlighted command.
  'NeumorphicCommand': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
  },
  // The month's name is the first stop, over the days.
  'NeumorphicDatePicker': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
    await _key(tester, LogicalKeyboardKey.space);
    expect(count(), 2);
  },
  // Handles and wheels move by the arrows.
  'NeumorphicRangeSlider': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicColorPicker': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicWheelPicker': _tabUntil(LogicalKeyboardKey.arrowDown),
  'NeumorphicResizable': _tabUntil(LogicalKeyboardKey.arrowRight),
  // The ruler and the knob step by the arrows; the field's figures do too;
  // a chart's arrows walk its data, each step reported.
  'NeumorphicRulerPicker': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicKnob': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicDateTimePicker': _tabUntil(LogicalKeyboardKey.arrowUp),
  'NeumorphicTimeRangePicker': _tabUntil(LogicalKeyboardKey.arrowUp),
  'NeumorphicHeatmap': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicScatterChart': _tabUntil(LogicalKeyboardKey.arrowRight),
  // The keyboard's day: Enter picks it, and so does Space.
  'NeumorphicCalendar': (tester, count) async {
    await _tabUntil(LogicalKeyboardKey.enter)(tester, count);
    final picked = count();
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.space);
    expect(count(), picked + 1);
  },
  'NeumorphicDateRangePicker': _tabUntil(LogicalKeyboardKey.enter),
  // Enter opens the picker at today; Enter takes the day, and Choose sets it.
  'NeumorphicDateField': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.enter);
    await _key(tester, LogicalKeyboardKey.enter);
    for (var i = 0; i < 4 && count() == 0; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find
              .descendant(
                of: find.byWidget(focused.widget),
                matching: find.text('Choose'),
              )
              .evaluate()
              .isNotEmpty) {
        await _key(tester, LogicalKeyboardKey.enter);
      }
    }
    expect(count(), 1);
  },
  // The bar's one stop is the chosen place; the arrow reaches the next, and
  // Enter goes there.
  'NeumorphicAppShell': (tester, count) async {
    await _key(tester, LogicalKeyboardKey.arrowRight);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(count(), 1);
  },
  // A tour's card takes the focus on its own button; Escape leaves the tour.
  'NeumorphicTour': (tester, count) async {
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.escape);
    expect(count(), 1);
  },
  // A row: Enter opens it (Space chooses it).
  'NeumorphicBoard': _tabUntil(LogicalKeyboardKey.enter),
  'NeumorphicThumbnail': _tabUntil(LogicalKeyboardKey.enter),
  // The arrows go from part to part.
  'NeumorphicMeter': _tabUntil(LogicalKeyboardKey.arrowRight),
  'NeumorphicDataTable': _tabUntil(LogicalKeyboardKey.enter),
  'NeumorphicTreeView': _tabUntil(LogicalKeyboardKey.enter),
  // It copies with no listener too: onCopy only reports it.
  'NeumorphicCodeBlock': (tester, count) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await _tabUntil(LogicalKeyboardKey.enter)(tester, count);
  },
  // The arrows go a second back or on.
  'NeumorphicSoundBars': _tabUntil(LogicalKeyboardKey.arrowRight),
  // Tab reaches the way back, and Enter goes to the newest row.
  'NeumorphicFollowEnd': (tester, count) async {
    await tester.drag(find.byType(ListView), const Offset(0, 160));
    await tester.pumpAndSettle();
    final before = count();
    for (var i = 0; i < 4 && count() == before; i++) {
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
    }
    expect(count(), before + 1);
  },
};

/// Parts with no pressable target of their own: a handle, a wheel, a groove between panes.
// No pressable of their own: rating_test and number_field_test hold their targets and hover.
const _noPressable = {
  'NeumorphicRating',
  'NeumorphicNumberField',
  'NeumorphicRangeSlider',
  'NeumorphicColorPicker',
  'NeumorphicWheelPicker',
  'NeumorphicResizable',
  'NeumorphicRulerPicker',
  'NeumorphicKnob',
  'NeumorphicHeatmap',
  'NeumorphicScatterChart',
  'NeumorphicSoundBars',
  // The way back comes only once the reader has left the end.
  'NeumorphicFollowEnd',
  // Its card's buttons are the look's buttons, held to the floor as they are.
  'NeumorphicTour',
  // The arrows go from card to card and from part to part.
  'NeumorphicBoard',
  'NeumorphicMeter',
};

Set<String> _interactive() {
  final cls = RegExp(
    r'^class (Neumorphic\w+)[^{]*\{(.*?)^\}',
    multiLine: true,
    dotAll: true,
  );
  final callback = RegExp(
    r'final (?:VoidCallback|ValueChanged<[^>]+>|void Function\([^)]*\))\? \w+',
  );
  return {
    for (final file in Directory(
      'lib/src/neumorphism',
    ).listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart'))
        for (final match in cls.allMatches(file.readAsStringSync()))
          if (callback.hasMatch(match[2]!)) match[1]!,
  };
}

void main() {
  setUpAll(loadNeumorphicFonts);
  tearDown(() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
  });
  test('every callback-bearing part is covered by the interaction table', () {
    expect(_interactive(), _parts.keys.toSet());
  });
  test('raw gestures only read control positions or handle sheet drag', () {
    for (final file in Directory(
      'lib/src/neumorphism',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final count = 'GestureDetector('
          .allMatches(file.readAsStringSync())
          .length;
      expect(
        count,
        // The number field's figure takes a text field's own gestures (TextSelectionGestureDetectorBuilder); the key
        // that takes suggested words leaves the focus in its field, where Tab does the same.
        file.path.endsWith('/controls.dart')
            ? 3
            // Compact page dots use tap position to move backward or forward;
            // their enclosing NeumorphicTap still owns focus and keyboard input.
            : file.path.endsWith('/moves.dart')
            ? 1
            // A tap on the veil beside a sheet narrower than the screen closes it, as one above it does, and a tap on the
            // sheet stays its own: ui_core's sheet route holds the whole width for the slab's drag. The tooltip's hold
            // is Flutter's (RawTooltip).
            : file.path.endsWith('/raised.dart')
            ? 2
            // A press on a field's padding, off its text, focuses the text, as a Material field's decorator does.
            : file.path.endsWith('/text_entry.dart')
            ? 1
            : 0,
        reason: file.path,
      );
    }
  });
  for (final MapEntry(key: name, value: build) in _parts.entries) {
    final text = {
      'NeumorphicTextField',
      'NeumorphicTextFormField',
      'NeumorphicSearchField',
      'NeumorphicTextArea',
      'NeumorphicInputOtp',
      'NeumorphicPasswordField',
      'NeumorphicInputGroup',
    }.contains(name);
    // A field is the target of these two: what they offer opens from typing.
    final typed =
        text || {'NeumorphicCombobox', 'NeumorphicCommand'}.contains(name);
    testWidgets('$name is reachable and activates from the keyboard', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var count = 0;
      await tester.pumpWidget(
        neumorphicApp(
          SingleChildScrollView(
            child: SizedBox(width: 350, child: build(() => count++)),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final drive = _drives[name];
      if (drive != null) {
        await drive(tester, () => count);
      } else if (text) {
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
        );
        await tester.enterText(
          find.byType(EditableText),
          name == 'NeumorphicInputOtp' ? '123' : 'Written',
        );
        expect(count, 1);
      } else {
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.byWidgetPredicate(
            (w) => switch (name) {
              // A field stays a hollow: the number field's groove and a
              // select's well deepen (`_CastPainter.focus`), never rise.
              'NeumorphicNumberField' ||
              'NeumorphicSelect' ||
              'NeumorphicSelectField' ||
              // A checkbox's box and a radio's socket are hollows too.
              'NeumorphicCheckbox' ||
              'NeumorphicCheckRow' ||
              'NeumorphicRadioGroup' =>
                w is CustomPaint &&
                    w.painter.runtimeType.toString() == '_CastPainter' &&
                    ((w.painter as dynamic).focus as double) > 0,
              // A switch lifts its thumb inside its slot, and the slot
              // deepens; nothing rises round it.
              'NeumorphicSwitch' ||
              'NeumorphicSwitchRow' ||
              'NeumorphicLevelRow' =>
                w is CustomPaint &&
                    w.painter.runtimeType.toString() == '_SwitchPainter' &&
                    ((w.painter as dynamic).focus as double) > 0,
              // A menu's row the keys reach sinks a little deeper into the
              // panel, the chosen one under its wash too.
              'NeumorphicMenu' =>
                w is CustomPaint &&
                    [w.painter, w.foregroundPainter].any(
                      (p) =>
                          p is NeumorphicPanelRowRaise &&
                          (p.focus || p.shadingOnly),
                    ),
              // The slider lifts its thumb, the raised part that moves (its
              // groove stays a hollow), and the rating its row of stars; the
              // parts on ui_core's behaviours lift their region
              // (`neumorphicFocusLift`).
              _ =>
                w is CustomPaint &&
                    {
                      '_FocusLift',
                      '_ThumbLift',
                      '_RatingRisePainter',
                      '_Lift',
                    }.contains(w.foregroundPainter.runtimeType.toString()),
            },
          ),
          findsOneWidget,
        );
        // The slider, the rating and the number field (one stop each on ui_core) step by the arrows.
        if (name == 'NeumorphicSlider' ||
            name == 'NeumorphicRating' ||
            name == 'NeumorphicNumberField') {
          await tester.sendKeyEvent(
            name == 'NeumorphicNumberField'
                ? LogicalKeyboardKey.arrowUp
                : LogicalKeyboardKey.arrowRight,
          );
          await tester.pump();
          expect(count, 1);
        } else if (name == 'NeumorphicCarouselView') {
          // The lifted strip turns by the arrows; onChanged reports the item that settles.
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(count, 1);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(count, 2);
        } else if (name == 'NeumorphicSelect') {
          for (var i = 1; i <= 2; i++) {
            await tester.sendKeyEvent(
              i == 1 ? LogicalKeyboardKey.enter : LogicalKeyboardKey.space,
            );
            await tester.pumpAndSettle();
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
            await tester.pumpAndSettle();
            expect(count, i);
          }
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(count, 1);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
          await tester.pump();
          expect(count, 2);
        }
      }
      expect(tester.takeException(), isNull);
    });
    // A text field remains editable without an onChanged listener; Back defaults
    // to Navigator.maybePop. These are supported actions, not disabled controls.
    // A carousel moves by its dots with no listener; onChanged only reports.
    // The driven parts work on their controller without a listener: their callback only reports.
    // A split button with no act keeps its menu half: only the act is out.
    if (!text &&
        !_drives.containsKey(name) &&
        name != 'NeumorphicBackButton' &&
        name != 'NeumorphicCarouselView' &&
        name != 'NeumorphicSplitButton') {
      testWidgets('$name with no callback cannot focus or activate', (
        tester,
      ) async {
        await tester.pumpWidget(
          neumorphicApp(
            SingleChildScrollView(
              child: SizedBox(width: 350, child: build(null)),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        for (final press in tester.stateList<RawButtonState>(
          find.byType(RawButton),
        )) {
          expect(press.states.contains(WidgetState.focused), isFalse);
        }
        expect(tester.takeException(), isNull);
      });
    }
    if (!typed && !_noPressable.contains(name)) {
      testWidgets('$name exposes hover and a touch target', (tester) async {
        await tester.pumpWidget(
          neumorphicApp(
            SingleChildScrollView(
              child: SizedBox(width: 350, child: build(() {})),
            ),
          ),
        );
        // A month's first key can be out of use (the earliest month has no way back).
        final target =
            {
              'NeumorphicDatePicker',
              'NeumorphicCalendar',
              'NeumorphicDateRangePicker',
            }.contains(name)
            ? find
                  .byWidgetPredicate(
                    (w) => w is RawButton && w.onPressed != null,
                  )
                  .first
            // A radio group's options are radios.
            : find
                  .byWidgetPredicate((w) => w is RawButton || w is RawRadio)
                  .first;
        Set<WidgetState> states() => switch (tester.state(target)) {
          final RawButtonState button => button.states,
          final ToggleableStateMixin radio => radio.states,
          final other => throw StateError('No states on $other'),
        };
        // A desktop's pointer: Flutter's radios show hover while focus
        // highlights are traditional, as on a desktop.
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );
        // A face that stands in a reach of its own (a trail's link in its chip group) is pressed through that reach:
        // the target is the reach round it.
        final face = tester.getRect(target);
        var rect = face;
        final reaches = find.ancestor(
          of: target,
          matching: find.byType(RawTapTargetPadding),
        );
        if (reaches.evaluate().isNotEmpty &&
            find
                    .descendant(
                      of: reaches.first,
                      matching: find.byWidgetPredicate((w) => w is RawButton),
                    )
                    .evaluate()
                    .length ==
                1) {
          rect = tester.getRect(reaches.first);
        }
        // A trail's link is as wide as its words, so that its chevrons stand even.
        if (name != 'NeumorphicCrumb') {
          expect(rect.width, greaterThanOrEqualTo(40));
        }
        expect(rect.height, greaterThanOrEqualTo(40));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(face.center);
        await tester.pumpAndSettle();
        expect(states(), contains(WidgetState.hovered));
        await mouse.removePointer();
        await tester.pumpAndSettle();
        expect(states(), isNot(contains(WidgetState.hovered)));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
