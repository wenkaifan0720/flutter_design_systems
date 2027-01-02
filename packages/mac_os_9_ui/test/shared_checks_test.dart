// The checks that every design system on ui_core goes through.
import 'dart:async';

import 'package:mac_os_9_ui/mac_os_9_ui.dart';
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

MacOs9Select<String> _select(
  List<String> options,
  String value,
  ValueChanged<String> onChanged,
) => MacOs9Select<String>(
  items: [
    for (final option in options)
      MacOs9SelectItem(value: option, label: option),
  ],
  value: value,
  onChanged: onChanged,
  semanticLabel: 'Place',
);

Widget _place() => _select(const ['Hall', 'Garden'], 'Hall', (_) {});

Widget _menu() => MacOs9Menu(
  entries: [
    MacOs9MenuEntry(label: 'Rename', shortcut: 'Ctrl+R', onPressed: () {}),
    MacOs9MenuEntry(label: 'Delete', onPressed: () {}),
  ],
  builder: (context, anchor) =>
      MacOs9Button(onPressed: anchor.toggle, child: const Text('More')),
);

Widget _bar() => MacOs9MenuBar(
  menus: [
    MacOs9MenuEntry(
      label: 'File',
      children: [
        MacOs9MenuEntry(label: 'New', onPressed: () {}),
        MacOs9MenuEntry(label: 'Close', onPressed: () {}),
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
  builder: (context) => MacOs9Button(
    onPressed: () => unawaited(
      show(
        context: context,
        builder: (context) => MacOs9Alert(
          title: const Text('Save the note?'),
          message: const Text('It has changed.'),
          actions: [
            MacOs9Button(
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
}) => showMacOs9BottomSheet<void>(
  context: context,
  title: const Text('Choose a day'),
  builder: builder,
);

Future<void> _showSideSheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showMacOs9SideSheet<void>(
  context: context,
  title: const Text('File details'),
  builder: builder,
);

Widget _split() => MacOs9SplitButton(
  label: 'Save',
  onPressed: () {},
  actions: [MacOs9SplitAction(label: 'Save as...', onPressed: () {})],
);

Widget _popover() => MacOs9Popover(
  semanticLabel: 'Sharing details',
  builder: (context, anchor) =>
      MacOs9Button(onPressed: anchor.toggle, child: const Text('Sharing')),
  content: (context, close) => const Text('Only invited people.'),
);

Widget _actions() => Builder(
  builder: (context) => MacOs9Button(
    onPressed: () => unawaited(
      showMacOs9ActionSheet(
        context: context,
        title: const Text('Lisbon.pdf'),
        actions: [
          MacOs9SheetAction('Rename', onPressed: () {}),
          MacOs9SheetAction('Delete', isDestructive: true, onPressed: () {}),
        ],
      ),
    ),
    child: const Text('More'),
  ),
);

Widget _date() => MacOs9DateField(
  value: DateTime(2026, 5, 6),
  onChanged: (_) {},
  semanticLabel: 'Due',
);

Widget _calendar() =>
    MacOs9Calendar(selectedDate: DateTime(2026, 5, 6), onDateChanged: (_) {});

Widget _navigation(List<String> labels, int selected, ValueChanged<int> go) =>
    MacOs9NavigationBar(
      destinations: [
        for (final label in labels)
          MacOs9Destination(
            icon: const MacOs9Icon(MacOs9Icons.add),
            label: label,
          ),
      ],
      selectedIndex: selected,
      onDestinationSelected: go,
    );

Widget _app(Brightness brightness, Widget home) =>
    MacOs9App(brightness: brightness, home: home);

Widget _dialog() => _opener(showMacOs9Dialog<void>);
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
  builder: (context) => MacOs9Button(
    onPressed: () => unawaited(
      show(context: context, builder: (context) => const Text('Next week')),
    ),
    child: const Text('Details'),
  ),
);

void main() {
  testPeriodPickers(
    app: (child, direction) => MacOs9App(
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
      home: child,
    ),
    picker: (tested) => MacOs9DatePicker(
      labelText: 'Period:',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: (day) => tested.onChanged(day!),
    ),
    rangePicker: (tested) => MacOs9DateRangePicker(
      labelText: 'Periods:',
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: switch (tested.value) {
        null => null,
        final range => MacOs9DateRange(start: range.start, end: range.end!),
      },
      onChanged: (range) =>
          tested.onChanged(RawDateRange(range.start, range.end)),
    ),
  );

  testOpensHeard(
    app: page,
    opens: {
      'a dialog': (_dialog, 'Save the note?'),
      'a side sheet': (_sideSheet, 'File details'),
      'an action sheet': (_actions, 'Lisbon.pdf'),
      'a popover': (_popover, 'Sharing details'),
      'a bottom sheet': (_bottomSheet, 'Choose a day'),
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
    },
  );
  testToolbarKeys(
    app: page,
    toolbar: (children) => MacOs9Toolbar(children: children),
    button: (label, onPressed) =>
        MacOs9BevelButton(onPressed: onPressed, child: Text(label)),
    controls: {
      'a text field': const SizedBox(width: 120, child: MacOs9TextField()),
      'segments': MacOs9SegmentedControl<int>(
        segments: const [
          MacOs9Segment(value: 0, label: 'Day'),
          MacOs9Segment(value: 1, label: 'Week'),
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
    menu: (items, onChosen) => MacOs9Menu(
      entries: [
        for (final item in items)
          MacOs9MenuEntry(label: item, onPressed: () => onChosen(item)),
      ],
      builder: (context, anchor) =>
          MacOs9Button(onPressed: anchor.toggle, child: const Text('Sort')),
    ),
  );
  testListKeys(
    app: page,
    list: (items, selected, onSelected) => MacOs9ListBox<String>(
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
          MacOs9ProgressBar(value: value, semanticLabel: label),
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
    slider: (value, onChanged) => MacOs9Slider(
      value: value,
      max: 100,
      divisions: 20,
      onChanged: onChanged,
      semanticLabel: 'Speed',
    ),
  );
  testSliderEscape(
    app: page,
    slider: (value, onChanged, onChangeEnd) => MacOs9Slider(
      value: value,
      max: 100,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      semanticLabel: 'Speed',
    ),
  );

  // A checkbox and a radio button keep the dots of the focus after a click, as
  // in the system that this package is drawn after.
  testClickHidesFocus(
    app: page,
    controls: {
      'a button': () =>
          MacOs9Button(onPressed: () {}, child: const Text('Print')),
      'an icon button': () => MacOs9IconButton(
        semanticLabel: 'Back',
        onPressed: () {},
        icon: const MacOs9Icon(MacOs9Icons.back),
      ),
      'a tool bar': () => MacOs9Toolbar(
        children: [
          MacOs9BevelButton(onPressed: () {}, child: const Text('New')),
        ],
      ),
      'pages': () => MacOs9Pagination(page: 0, pageCount: 3, onChanged: (_) {}),
      'segments': () => MacOs9SegmentedControl<String>(
        segments: const [
          MacOs9Segment(value: 'week', label: 'Week'),
          MacOs9Segment(value: 'month', label: 'Month'),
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
          MacOs9TextField(labelText: 'City:', errorText: error),
      'a field without a label': (error) =>
          MacOs9TextField(semanticLabel: 'City', errorText: error),
      'a password field': (error) =>
          MacOs9PasswordField(labelText: 'Password:', errorText: error),
      'a number field': (error) => MacOs9NumberField(
        value: 2,
        onChanged: (_) {},
        labelText: 'Copies:',
        errorText: error,
      ),
      'a drop-down list': (error) => MacOs9Select<String>(
        items: const [MacOs9SelectItem(value: 'Hall', label: 'Hall')],
        value: null,
        onChanged: (_) {},
        labelText: 'Place:',
        errorText: error,
      ),
      'a combobox': (error) => MacOs9Combobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        labelText: 'Place:',
        errorText: error,
      ),
      'a date field': (error) => MacOs9DateField(
        value: null,
        onChanged: (_) {},
        labelText: 'Due:',
        errorText: error,
      ),
      'a time field': (error) => MacOs9TimeField(
        value: null,
        onChanged: (_) {},
        labelText: 'Start:',
        errorText: error,
      ),
      'checkboxes': (error) => MacOs9CheckboxGroup<String>(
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
    loadFonts: macOs9LoadFonts,
    app: page,
    breadcrumb: (words) => MacOs9Breadcrumbs(
      crumbs: [
        for (final (i, word) in words.indexed)
          MacOs9Crumb(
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
      showMacOs9ActionSheet(
        context: context,
        title: const Text('Move to'),
        actions: [
          for (final row in rows) MacOs9SheetAction(row, onPressed: () {}),
        ],
      ),
    ),
  );

  testFieldLine(
    // The letters stand a pixel over the middle.
    within: 1.2,
    loadFonts: macOs9LoadFonts,
    app: page,
    fields: {
      'a text field': (words, mark) =>
          MacOs9TextField(controller: words, trailing: mark),
    },
  );
  // A pop-up button and a date field have heights of their own.
  testFieldHeight(
    loadFonts: macOs9LoadFonts,
    app: page,
    fields: {
      'a text field': () => const MacOs9TextField(),
      'a text field with a picture': () =>
          const MacOs9TextField(leading: SizedBox.square(dimension: 12)),
    },
    ownStart: const {'a text field with a picture'},
  );
  testWholeNumbers(
    loadFonts: macOs9LoadFonts,
    app: page,
    fields: {
      'a number field': (value, max) =>
          MacOs9NumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
  testLeading(
    app: page,
    field: (hint, lines) =>
        MacOs9TextField(hintText: hint, minLines: lines, maxLines: lines),
  );

  testLoopsRest(
    app: page,
    parts: {
      'a progress bar without a value': () =>
          const MacOs9ProgressBar(value: null),
    },
  );

  testMonthSwipe(app: page, calendar: _calendar);
  testSwitchDrag(
    app: page,
    control: (value, onChanged) => MacOs9Switch(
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
  testStatusBar(
    app: _app,
    pages: {
      'a page with a title bar': (context) => const Column(
        children: [
          MacOs9AppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
  testToast(
    app: (home) => MacOs9App(home: home),
    show: (context, message, action) => showMacOs9Toast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showMacOs9Toast(context, Text(message)),
  );
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => MacOs9App(
        brightness: brightness,
        locale: locale,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: [locale],
        home: child,
      ),
      // The theme makes the letters and signs larger, not each part.
      workMark: (state, _) => Builder(
        builder: (context) => MacOs9Theme(
          data: MacOs9Theme.of(context),
          child: MacOs9WorkMark(state: state),
        ),
      ),
    ),
    loadFonts: macOs9LoadFonts,
  );
  testStatesRead(
    loadFonts: macOs9LoadFonts,
    apps: {
      for (final brightness in Brightness.values)
        brightness.name: (child) => _app(
          brightness,
          Builder(
            builder: (context) => ColoredBox(
              color: MacOs9Theme.of(context).colors.face,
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
            MacOs9Chip(
              label: Text(selected ? 'Mine' : 'All'),
              selected: selected,
              onSelected: (_) {},
            ),
        ],
      ),
      'a switch': () => MacOs9Switch(
        value: true,
        onChanged: (_) {},
        label: const Text('Remind me'),
      ),
      'a link': () =>
          MacOs9Link(onPressed: () {}, child: const Text('Read more')),
      'rows': () => SizedBox(
        width: 360,
        child: MacOs9Card(
          title: const Text('Plan'),
          child: MacOs9List(
            children: [
              for (final selected in const [true, false])
                MacOs9ListTile(
                  title: const Text('Hang the signs'),
                  description: const Text('Open studio'),
                  isSelected: selected,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      ),
      'pages': () => MacOs9Pagination(page: 3, pageCount: 9, onChanged: (_) {}),
      'segments': () => MacOs9SegmentedControl<String>(
        segments: const [
          MacOs9Segment(value: 'week', label: 'Week'),
          MacOs9Segment(value: 'month', label: 'Month'),
        ],
        value: 'week',
        onChanged: (_) {},
      ),
      'a path': () => MacOs9Breadcrumbs(
        crumbs: [
          MacOs9Crumb(label: 'Files', onPressed: () {}),
          const MacOs9Crumb(label: 'Drafts'),
        ],
      ),
      'tags': () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tone in MacOs9Tone.values)
            MacOs9Tag(tone: tone, child: Text(tone.name)),
        ],
      ),
      'messages of every tone': () => SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final tone in MacOs9Tone.values)
              MacOs9Banner(
                tone: tone,
                message: const Text('Saved.'),
                onDismiss: () {},
              ),
          ],
        ),
      ),
      'a split button': _split,
      'a list of facts': () => const SizedBox(
        width: 300,
        child: MacOs9DescriptionList(
          entries: [MacOs9Description(label: 'Room', value: Text('Hall'))],
        ),
      ),
      'the navigation bar': () =>
          _navigation(const ['Today', 'Tasks'], 0, (_) {}),
      'messages': () => SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final side in MacOs9ChatSide.values)
              MacOs9ChatBubble(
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
