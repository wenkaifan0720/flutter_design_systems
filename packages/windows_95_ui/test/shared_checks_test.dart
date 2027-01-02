// The checks that every design system on ui_core goes through.
import 'dart:async';

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:ui_core_test/action_sheet.dart';
import 'package:ui_core_test/arrows_heard.dart';
import 'package:ui_core_test/click_focus.dart';
import 'package:ui_core_test/error_heard.dart';
import 'package:ui_core_test/escape.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/list_keys.dart';
import 'package:ui_core_test/loops_rest.dart';
import 'package:ui_core_test/menu_roles.dart';
import 'package:ui_core_test/menu_tab.dart';
import 'package:ui_core_test/month_swipe.dart';
import 'package:ui_core_test/navigation_keys.dart';
import 'package:ui_core_test/open_closed.dart';
import 'package:ui_core_test/opens_heard.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/select_keys.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/status_bar.dart';
import 'package:ui_core_test/switch_drag.dart';
import 'package:ui_core_test/text_leading.dart';
import 'package:ui_core_test/toast.dart';
import 'package:ui_core_test/toolbar_keys.dart';
import 'package:ui_core_test/typed_letters.dart';
import 'package:ui_core_test/whole_numbers.dart';

import 'app.dart';

Win95Select<String> _select(
  List<String> options,
  String value,
  ValueChanged<String> onChanged,
) => Win95Select<String>(
  items: [
    for (final option in options) Win95SelectItem(value: option, label: option),
  ],
  value: value,
  onChanged: onChanged,
  semanticLabel: 'Place',
);

Widget _place() => _select(const ['Hall', 'Garden'], 'Hall', (_) {});

Widget _menu() => Win95Menu(
  entries: [
    Win95MenuEntry(label: 'Rename', shortcut: 'Ctrl+R', onPressed: () {}),
    Win95MenuEntry(label: 'Delete', onPressed: () {}),
  ],
  builder: (context, anchor) =>
      Win95Button(onPressed: anchor.toggle, child: const Text('More')),
);

Widget _bar() => Win95MenuBar(
  menus: [
    Win95MenuEntry(
      label: 'File',
      children: [
        Win95MenuEntry(label: 'New', onPressed: () {}),
        Win95MenuEntry(label: 'Close', onPressed: () {}),
      ],
    ),
  ],
);

Widget _opener(
  Future<void> Function({
    required BuildContext context,
    required WidgetBuilder builder,
  })
  show,
) => Builder(
  builder: (context) => Win95Button(
    onPressed: () => unawaited(
      show(
        context: context,
        builder: (context) => Win95MessageBox(
          title: const Text('Save the note?'),
          message: const Text('It has changed.'),
          actions: [
            Win95Button(
              isDefault: true,
              onPressed: () => Navigator.pop(context),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    ),
    child: const Text('Close'),
  ),
);

Future<void> _showBottomSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showWin95BottomSheet<void>(
  context: context,
  title: const Text('Choose a day'),
  builder: builder,
);

Future<void> _showSideSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showWin95SideSheet<void>(
  context: context,
  title: const Text('File details'),
  builder: builder,
);

Widget _split() => Win95SplitButton(
  label: 'Save',
  onPressed: () {},
  actions: [Win95SplitAction(label: 'Save as...', onPressed: () {})],
);

Widget _popover() => Win95Popover(
  semanticLabel: 'Sharing details',
  builder: (context, anchor) =>
      Win95Button(onPressed: anchor.toggle, child: const Text('Sharing')),
  content: (context, close) => const Text('Only invited people.'),
);

Widget _actions() => Builder(
  builder: (context) => Win95Button(
    onPressed: () => unawaited(
      showWin95ActionSheet(
        context: context,
        title: const Text('Lisbon.pdf'),
        actions: [
          Win95SheetAction('Rename', onPressed: () {}),
          Win95SheetAction('Delete', isDestructive: true, onPressed: () {}),
        ],
      ),
    ),
    child: const Text('More'),
  ),
);

Widget _date() => Win95DateField(
  value: DateTime(2026, 5, 6),
  onChanged: (_) {},
  semanticLabel: 'Due',
);

Widget _calendar() =>
    Win95Calendar(selectedDate: DateTime(2026, 5, 6), onDateChanged: (_) {});

Widget _navigation(List<String> labels, int selected, ValueChanged<int> go) =>
    Win95NavigationBar(
      destinations: _places(labels),
      selectedIndex: selected,
      onDestinationSelected: go,
    );

List<Win95Destination> _places(List<String> labels) => [
  for (final label in labels)
    Win95Destination(icon: const Win95Icon(Win95Icons.add), label: label),
];

Widget _app(Brightness brightness, Widget home) =>
    Win95App(brightness: brightness, home: home);

Widget _dialog() => _opener(showWin95Dialog<void>);
Widget _bottomSheet() => _sheet(_showBottomSheet);
Widget _sideSheet() => _sheet(_showSideSheet);

// A sheet, whose title names it.
Widget _sheet(
  Future<void> Function({
    required BuildContext context,
    required WidgetBuilder builder,
  })
  show,
) => Builder(
  builder: (context) => Win95Button(
    onPressed: () => unawaited(
      show(context: context, builder: (context) => const Text('Next week')),
    ),
    child: const Text('Details'),
  ),
);

Widget _palette() => Builder(
  builder: (context) => Win95Button(
    onPressed: () => unawaited(
      showWin95CommandPalette(
        context,
        commands: [
          Win95Command(label: 'New task', onPressed: () {}),
          Win95Command(label: 'Open the calendar', onPressed: () {}),
        ],
      ),
    ),
    child: const Text('Commands'),
  ),
);

Widget _dateTime() => Win95DatePicker(
  value: DateTime(2026, 5, 6, 9, 30),
  firstDate: DateTime(2020),
  lastDate: DateTime(2030),
  showTime: true,
  onChanged: (_) {},
  semanticLabel: 'Leaves',
);

Widget _dates() => Win95DateRangePicker(
  value: Win95DateRange(start: DateTime(2026, 5, 6), end: DateTime(2026, 5, 9)),
  firstDate: DateTime(2020),
  lastDate: DateTime(2030),
  namedRanges: const [RawNamedDateRange.thisMonth()],
  onChanged: (_) {},
  semanticLabel: 'Away',
);

void main() {
  testPeriodPickers(
    app: (child, direction) => Win95App(
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    picker: (tested) => Win95DatePicker(
      labelText: 'Period',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => Win95DateRangePicker(
      labelText: 'Periods',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => Win95DateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
    // As in Windows 98: the month opens a menu, and Alt with the down arrow the
    // calendar. See period_test.dart.
    hasWiderPages: false,
    opensByTab: false,
  );

  testOpensHeard(
    app: page,
    opens: {
      'a dialog': (_dialog, 'Save the note?'),
      'a side sheet': (_sideSheet, 'File details'),
      'an action sheet': (_actions, 'Lisbon.pdf'),
      'a popover': (_popover, 'Sharing details'),
      'a bottom sheet': (_bottomSheet, 'Choose a day'),
      'a list of commands': (_palette, 'Commands'),
    },
  );
  testEscapeCloses(
    app: page,
    parts: {
      'a drop-down list': _place,
      'a menu': _menu,
      'a dialog': _dialog,
      'a side sheet': _sideSheet,
      'an action sheet': _actions,
      'a popover': _popover,
      'a split button': _split,
      'a bottom sheet': _bottomSheet,
      'a list of commands': _palette,
    },
  );
  testToolbarKeys(
    app: page,
    toolbar: (children) => Win95Toolbar(children: children),
    button: (label, onPressed) =>
        Win95ToolButton(onPressed: onPressed, child: Text(label)),
    controls: {
      'a text field': const SizedBox(width: 120, child: Win95TextField()),
      'segments': Win95SegmentedControl<int>(
        segments: const [
          Win95Segment(value: 0, label: 'Day'),
          Win95Segment(value: 1, label: 'Week'),
        ],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
  testMenuRoles(
    app: page,
    menus: {
      'a drop-down list': (_place, const ['Hall', 'Garden']),
      'a menu': (_menu, const ['Rename', 'Delete']),
      'a menu bar': (_bar, const ['New', 'Close']),
      'a split button': (_split, const ['Save as...']),
    },
    actions: const {'a menu', 'a menu bar', 'a split button'},
  );
  testTabLeavesMenu(app: page, menus: {'a menu': _menu});
  testTypedLetters(
    app: page,
    menu: (items, onChosen) => Win95Menu(
      entries: [
        for (final item in items)
          Win95MenuEntry(label: item, onPressed: () => onChosen(item)),
      ],
      builder: (context, anchor) =>
          Win95Button(onPressed: anchor.toggle, child: const Text('Sort')),
    ),
  );
  testTreeLetters(
    app: page,
    tree: (folder, inside) {
      final folders = Win95TreeController<String>(
        roots: [folder],
        childrenOf: (node) => node == folder ? inside : const [],
      );
      addTearDown(folders.dispose);
      return Win95Tree<String>(controller: folders, labelOf: (node) => node);
    },
  );
  testListKeys(
    app: page,
    list: (items, selected, onSelected) => Win95ListBox<String>(
      items: items,
      labelOf: (item) => item,
      selected: {?selected},
      onSelected: (items) => onSelected(items.single),
    ),
  );
  testProgressBars(
    app: page,
    bars: {
      'a progress bar': (value, label) =>
          Win95ProgressBar(value: value, semanticLabel: label),
    },
  );

  testSelectKeys(app: page, select: _select);
  testArrowsHeard(
    app: page,
    lists: {
      'a drop-down list': (_place, const ['Hall', 'Garden']),
    },
  );
  testOpenAndClosed(
    app: page,
    parts: {'a drop-down list': _place, 'a menu': _menu, 'a popover': _popover},
  );

  testSliderKeys(
    app: page,
    slider: (value, onChanged) => Win95Slider(
      value: value,
      max: 100,
      divisions: 20,
      onChanged: onChanged,
      semanticLabel: 'Speed',
    ),
  );
  testSliderEscape(
    app: page,
    slider: (value, onChanged, onChangeEnd) => Win95Slider(
      value: value,
      max: 100,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      semanticLabel: 'Speed',
    ),
  );

  // A checkbox and a radio button keep the dots of the focus after a click, as
  // in Windows 95.
  testClickHidesFocus(
    app: page,
    controls: {
      'a button': () =>
          Win95Button(onPressed: () {}, child: const Text('Print')),
      'an icon button': () => Win95IconButton(
        semanticLabel: 'Back',
        onPressed: () {},
        icon: const Win95Icon(Win95Icons.back),
      ),
      'a tool bar': () => Win95Toolbar(
        children: [Win95ToolButton(onPressed: () {}, child: const Text('New'))],
      ),
      'pages': () => Win95Pagination(page: 0, pageCount: 3, onChanged: (_) {}),
      'segments': () => Win95SegmentedControl<String>(
        segments: const [
          Win95Segment(value: 'week', label: 'Week'),
          Win95Segment(value: 'month', label: 'Month'),
        ],
        value: 'week',
        onChanged: (_) {},
      ),
    },
  );

  testErrorHeard(
    app: page,
    fields: {
      'a text field': (error) =>
          Win95TextField(labelText: 'City:', errorText: error),
      'a field without a label': (error) =>
          Win95TextField(semanticLabel: 'City', errorText: error),
      'a password field': (error) =>
          Win95PasswordField(labelText: 'Password:', errorText: error),
      'a number field': (error) => Win95NumberField(
        value: 2,
        onChanged: (_) {},
        labelText: 'Copies:',
        errorText: error,
      ),
      'a drop-down list': (error) => Win95Select<String>(
        items: const [Win95SelectItem(value: 'Hall', label: 'Hall')],
        value: null,
        onChanged: (_) {},
        labelText: 'Place:',
        errorText: error,
      ),
      'a combobox': (error) => Win95Combobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        labelText: 'Place:',
        errorText: error,
      ),
      'a date field': (error) => Win95DateField(
        value: null,
        onChanged: (_) {},
        labelText: 'Due:',
        errorText: error,
      ),
      'a time field': (error) => Win95TimeField(
        value: null,
        onChanged: (_) {},
        labelText: 'Start:',
        errorText: error,
      ),
      'a date and a time': (error) => Win95DatePicker(
        value: null,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        showTime: true,
        onChanged: (_) {},
        labelText: 'Leaves:',
        errorText: error,
      ),
      'dates': (error) => Win95DateRangePicker(
        value: null,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        onChanged: (_) {},
        labelText: 'Away:',
        errorText: error,
      ),
      'a code': (error) => Win95OtpField(labelText: 'Code:', errorText: error),
      'tags': (error) => Win95TagInput<String>(
        values: const ['Garden'],
        onChanged: (_) {},
        labelText: 'Labels:',
        errorText: error,
      ),
      'checkboxes': (error) => Win95CheckboxGroup<String>(
        labelText: 'Alerts:',
        options: const ['Mail', 'Calls'],
        labelOf: (option) => option,
        value: const {},
        onChanged: (_) {},
        errorText: error,
      ),
    },
  );
  testCrumbGaps(
    loadFonts: win95LoadFonts,
    app: page,
    breadcrumb: (words) => Win95Breadcrumbs(
      crumbs: [
        for (final (i, word) in words.indexed)
          Win95Crumb(
            label: word,
            onPressed: i == words.length - 1 ? null : () {},
          ),
      ],
    ),
  );
  testActionSheet(
    app: page,
    cancel: null,
    open: (context, rows) => unawaited(
      showWin95ActionSheet(
        context: context,
        title: const Text('Move to'),
        actions: [
          for (final row in rows) Win95SheetAction(row, onPressed: () {}),
        ],
      ),
    ),
  );

  testFieldLine(
    // Windows 95 puts the letters a pixel over the middle.
    within: 1.2,
    loadFonts: win95LoadFonts,
    app: page,
    fields: {
      'a text field': (words, mark) =>
          Win95TextField(controller: words, trailing: mark),
    },
  );
  testFieldHeight(
    loadFonts: win95LoadFonts,
    app: page,
    fields: {
      'a text field': () => const Win95TextField(),
      'a text field with a picture': () =>
          const Win95TextField(leading: SizedBox.square(dimension: 12)),
      'a drop-down list': _place,
      'a date field': _date,
    },
    ownStart: const {
      'a drop-down list',
      'a text field with a picture',
      'a date field',
    },
  );
  testWholeNumbers(
    loadFonts: win95LoadFonts,
    app: page,
    fields: {
      'a number field': (value, max) =>
          Win95NumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
  testLeading(
    app: page,
    field: (hint, lines) =>
        Win95TextField(hintText: hint, minLines: lines, maxLines: lines),
  );

  testLoopsRest(
    app: page,
    parts: {
      'a progress bar without a value': () =>
          const Win95ProgressBar(value: null),
      'a circle without a value': () => const Win95CircularProgressIndicator(),
    },
  );

  testMonthSwipe(app: page, calendar: _calendar);
  testSwitchDrag(
    app: page,
    control: (value, onChanged) => Win95Switch(
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Remind me',
    ),
  );
  testNavigationKeys(
    'the navigation bar',
    axis: Axis.horizontal,
    size: const Size(402, 874),
    app: (labels, selected, onSelected) => page(
      Align(
        alignment: Alignment.bottomCenter,
        child: _navigation(labels, selected, onSelected),
      ),
    ),
  );
  testNavigationKeys(
    'the navigation rail',
    axis: Axis.vertical,
    size: const Size(900, 700),
    app: (labels, selected, onSelected) => page(
      Row(
        children: [
          Win95NavigationRail(
            destinations: _places(labels),
            selectedIndex: selected,
            onDestinationSelected: onSelected,
          ),
        ],
      ),
    ),
  );
  testNavigationKeys(
    'the navigation drawer',
    axis: Axis.vertical,
    size: const Size(900, 700),
    app: (labels, selected, onSelected) => page(
      Row(
        children: [
          Win95NavigationDrawer(
            sections: [Win95NavigationSection(destinations: _places(labels))],
            selectedIndex: selected,
            onDestinationSelected: onSelected,
          ),
        ],
      ),
    ),
  );
  testStatusBar(
    app: _app,
    pages: {
      'a page with a title bar': (context) => const Column(
        children: [
          Win95AppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
  testToast(
    app: (home) => Win95App(home: home),
    show: (context, message, action) => showWin95Toast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showWin95Toast(context, Text(message)),
  );
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => Win95App(
        brightness: brightness,
        locale: locale,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: [locale],
        home: child,
      ),
      // The theme makes the letters and signs larger, not each part.
      workMark: (state, _) => Builder(
        builder: (context) => Win95Theme(
          data: Win95Theme.of(context),
          child: Win95WorkMark(state: state),
        ),
      ),
      codeBlock: (lines, label) =>
          Win95CodeBlock.lines(lines, label: label, lineNumbers: true),
      swap: (value, builder) => Win95Swap(value: value, builder: builder),
      animatedRows: (items, builder) =>
          Win95AnimatedRows(items: items, itemBuilder: builder),
      counter: (value) => Win95Counter(value: value),
      arrivingText: (text, done) => Win95ArrivingText(text, done: done),
      followEnd: (controller, newCount, child) => Win95FollowEnd(
        controller: controller,
        newCount: newCount,
        child: child,
      ),
      followEndAt: (controller, alignment, child) => Win95FollowEnd(
        controller: controller,
        alignment: alignment,
        child: child,
      ),
      soundBars: (levels, position, duration, onSeek) => Win95SoundBars(
        levels: levels,
        position: position,
        duration: duration,
        onSeek: onSeek,
      ),
      recording: Win95SoundBars.recording,
      surfaces: {
        'card': (child) => Win95Card(title: const Text('Plan'), child: child),
        'group box': (child) =>
            Win95GroupBox(label: const Text('Names'), child: child),
        'list row': (child) => Win95ListTile(title: child),
      },
      textField: () => const Win95TextField(labelText: 'Name'),
    ),
    loadFonts: win95LoadFonts,
  );
  testStatesRead(
    loadFonts: win95LoadFonts,
    apps: {
      for (final brightness in Brightness.values)
        brightness.name: (child) => _app(
          brightness,
          Builder(
            builder: (context) => ColoredBox(
              color: Win95Theme.of(context).colors.face,
              child: Center(child: child),
            ),
          ),
        ),
    },
    parts: {
      'a drop-down list': _place,
      'a menu': _menu,
      'a date field': () => SizedBox(width: 200, child: _date()),
      'a calendar': _calendar,
      'chips': () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final selected in const [true, false])
            Win95Chip(
              label: Text(selected ? 'Mine' : 'All'),
              selected: selected,
              onSelected: (_) {},
            ),
        ],
      ),
      'a switch': () => Win95Switch(
        value: true,
        onChanged: (_) {},
        label: const Text('Remind me'),
      ),
      'a link': () =>
          Win95Link(onPressed: () {}, child: const Text('Read more')),
      'rows': () => SizedBox(
        width: 360,
        child: Win95Card(
          title: const Text('Plan'),
          trailing: const Text('1 of 2'),
          child: Win95List(
            children: [
              for (final selected in const [true, false])
                Win95ListTile(
                  title: const Text('Hang the signs'),
                  description: const Text('Open studio'),
                  isSelected: selected,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      ),
      'pages': () => Win95Pagination(page: 3, pageCount: 9, onChanged: (_) {}),
      'a rail': () => Win95NavigationRail(
        destinations: _places(const ['Today', 'Plans']),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      'a drawer': () => Win95NavigationDrawer(
        sections: [
          Win95NavigationSection(
            title: const Text('Work'),
            destinations: _places(const ['Today', 'Plans']),
          ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      'swipe actions': () => SizedBox(
        width: 360,
        child: Win95SwipeActions(
          initiallyOpen: true,
          endActions: [
            Win95SwipeAction(
              label: 'Delete',
              isDestructiveAction: true,
              onPressed: () {},
            ),
          ],
          child: const Win95ListTile(title: Text('Hang the signs')),
        ),
      ),
      'stats': () => const Win95Stat(
        label: 'Tasks done',
        value: '148',
        change: '12 %',
        trend: Win95StatTrend.down,
        comparison: 'than in May',
        footnote: 'Without the rent',
      ),
      'parts of a whole': () => const SizedBox(
        width: 240,
        child: Win95Meter.parts(
          [RawMeterPart('Pictures', 32), RawMeterPart('Letters', 12)],
          total: 100,
          freeLabel: 'Free',
          label: 'Disk',
        ),
      ),
      'segments': () => Win95SegmentedControl<String>(
        segments: const [
          Win95Segment(value: 'week', label: 'Week'),
          Win95Segment(value: 'month', label: 'Month'),
        ],
        value: 'week',
        onChanged: (_) {},
      ),
      'a path': () => Win95Breadcrumbs(
        crumbs: [
          Win95Crumb(label: 'Files', onPressed: () {}),
          const Win95Crumb(label: 'Drafts'),
        ],
      ),
      'tags': () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tone in Win95Tone.values)
            Win95Tag(tone: tone, child: Text(tone.name)),
        ],
      ),
      'messages of every tone': () => SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final tone in Win95Tone.values)
              Win95Banner(
                tone: tone,
                message: const Text('Saved.'),
                onDismiss: () {},
              ),
          ],
        ),
      ),
      'a split button': _split,
      'a date and a time': () => SizedBox(width: 240, child: _dateTime()),
      'dates': () => SizedBox(width: 240, child: _dates()),
      'a code': () => const Win95OtpField(semanticLabel: 'Code'),
      'labels': () => SizedBox(
        width: 240,
        child: Win95TagInput<String>(
          values: const ['Garden', 'Kitchen'],
          onChanged: (_) {},
        ),
      ),
      'a slide': () => SizedBox(
        width: 260,
        child: Win95SlideToConfirm(label: 'Slide to send', onConfirm: () {}),
      ),
      'a hold': () => Win95HoldToConfirm(
        label: 'Hold to erase',
        isDestructiveAction: true,
        onConfirm: () {},
      ),
      'commands': () => SizedBox(
        width: 300,
        height: 220,
        child: Win95CommandPalette(
          commands: [
            Win95Command(
              label: 'New task',
              group: 'Tasks',
              shortcut: 'Ctrl+N',
              onPressed: () {},
            ),
            const Win95Command(label: 'Undo', onPressed: null),
          ],
        ),
      ),
      'a timeline': () => Win95Timeline(
        entries: [
          for (final status in Win95TimelineStatus.values)
            Win95TimelineEntry(
              title: Text(status.name),
              time: const Text('Today'),
              status: status,
            ),
        ],
      ),
      'code': () => const SizedBox(
        width: 300,
        child: Win95CodeBlock.lines([
          Win95CodeLine('return day;'),
          Win95CodeLine('open();', change: Win95LineChange.removed),
          Win95CodeLine('close();', change: Win95LineChange.added),
        ], label: 'notes.dart'),
      ),
      'a wheel': () => SizedBox(
        width: 200,
        child: Win95WheelPicker(
          columns: [
            Win95WheelColumn(itemCount: 3, itemLabel: (i) => 'Room ${i + 1}'),
          ],
          selection: const [1],
          onChanged: (_) {},
        ),
      ),
      'a ruler': () => SizedBox(
        width: 260,
        child: Win95RulerPicker(value: 72, onChanged: (_) {}),
      ),
      'a dial': () => Win95DialPicker(value: 21, max: 30, onChanged: (_) {}),
      'a place for files': () =>
          const Win95DropZone(isDropTarget: true, child: Text('Drop a file')),
      'a list of facts': () => const SizedBox(
        width: 300,
        child: Win95DescriptionList(
          entries: [Win95Description(label: 'Room', value: Text('Hall'))],
        ),
      ),
      'the navigation bar': () =>
          _navigation(const ['Today', 'Tasks'], 0, (_) {}),
      'messages': () => SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final side in Win95ChatSide.values)
              Win95ChatBubble(
                side: side,
                sender: 'Quill',
                text: 'Three plants have a newer name.',
                time: DateTime(2026, 11, 20, 9, 14),
              ),
          ],
        ),
      ),
    },
  );
}
