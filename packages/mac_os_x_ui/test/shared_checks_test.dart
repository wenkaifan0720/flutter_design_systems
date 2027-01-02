// The checks that every design system on ui_core goes through.
import 'dart:async';

import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:ui_core_test/arrows_heard.dart';
import 'package:ui_core_test/click_focus.dart';
import 'package:ui_core_test/closing.dart';
import 'package:ui_core_test/escape.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/list_keys.dart';
import 'package:ui_core_test/loops_rest.dart';
import 'package:ui_core_test/menu_roles.dart';
import 'package:ui_core_test/menu_tab.dart';
import 'package:ui_core_test/month_swipe.dart';
import 'package:ui_core_test/navigation_keys.dart';
import 'package:ui_core_test/open_closed.dart';
import 'package:ui_core_test/opens_heard.dart';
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
import 'package:ui_core_test/tooltip.dart';
import 'package:ui_core_test/typed_letters.dart';
import 'package:ui_core_test/whole_numbers.dart';

import 'app.dart';

MacOsXSelect<String> _select(
  List<String> options,
  String value,
  ValueChanged<String> onChanged,
) => MacOsXSelect<String>(
  items: [
    for (final option in options)
      MacOsXSelectItem(value: option, label: option),
  ],
  value: value,
  onChanged: onChanged,
  semanticLabel: 'Place',
);

Widget _place() => _select(const ['Hall', 'Garden'], 'Hall', (_) {});

Widget _menu() => MacOsXMenu(
  entries: [
    MacOsXMenuEntry(label: 'Rename', shortcut: '⌘R', onPressed: () {}),
    MacOsXMenuEntry(label: 'Delete', onPressed: () {}),
  ],
  builder: (context, anchor) =>
      MacOsXButton(onPressed: anchor.toggle, child: const Text('More')),
);

Widget _bar() => MacOsXMenuBar(
  menus: [
    MacOsXMenuEntry(
      label: 'File',
      children: [
        MacOsXMenuEntry(label: 'New', onPressed: () {}),
        MacOsXMenuEntry(label: 'Close', onPressed: () {}),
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
  builder: (context) => MacOsXButton(
    onPressed: () => unawaited(
      show(
        context: context,
        builder: (context) => MacOsXAlert(
          title: const Text('Save the note?'),
          actions: [
            MacOsXButton(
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
}) => showMacOsXBottomSheet<void>(
  context: context,
  title: 'Choose a day',
  builder: builder,
);

Widget _date() => MacOsXDateField(
  value: DateTime(2026, 5, 6),
  onChanged: (_) {},
  semanticLabel: 'Due',
);

Widget _calendar() =>
    MacOsXCalendar(selectedDate: DateTime(2026, 5, 6), onDateChanged: (_) {});

Widget _navigation(List<String> labels, int selected, ValueChanged<int> go) =>
    MacOsXNavigationBar(
      destinations: [
        for (final label in labels)
          MacOsXDestination(
            icon: const MacOsXIcon(MacOsXIcons.home),
            label: label,
          ),
      ],
      selectedIndex: selected,
      onDestinationSelected: go,
    );

Widget _app(Brightness brightness, Widget home) =>
    MacOsXApp(brightness: brightness, home: home);

Widget _dialog() => _opener(showMacOsXDialog<void>);
Widget _bottomSheet() => _opener(_showBottomSheet);
Widget _sheet() => _opener(showMacOsXSheet<void>);

void main() {
  testOpensHeard(
    app: page,
    opens: {
      'a dialog': (_dialog, 'Save the note?'),
      'a sheet': (_sheet, 'Save the note?'),
      'a bottom sheet': (_bottomSheet, 'Choose a day'),
    },
  );
  testEscapeCloses(
    app: page,
    parts: {
      'a pop-up button': _place,
      'a menu': _menu,
      'a dialog': _dialog,
      'a sheet': _sheet,
      'a bottom sheet': _bottomSheet,
    },
  );
  testToolbarKeys(
    app: page,
    toolbar: (children) => MacOsXToolbar(
      items: [
        for (final child in children)
          MacOsXToolbarItem.control(label: '', control: child),
      ],
    ),
    button: (label, onPressed) =>
        MacOsXButton(onPressed: onPressed, child: Text(label)),
    controls: {
      'a text field': const SizedBox(width: 120, child: MacOsXTextField()),
      'segments': MacOsXSegmentedControl<int>(
        segments: const [
          MacOsXSegment(value: 0, child: Text('Day')),
          MacOsXSegment(value: 1, child: Text('Week')),
        ],
        selected: 0,
        onChanged: (_) {},
      ),
    },
  );
  testTooltip(
    app: page,
    tooltip: (message, child) => MacOsXTooltip(message: message, child: child),
    iconButton: (name) => MacOsXTooltip(
      message: name,
      child: MacOsXIconButton(
        semanticLabel: name,
        onPressed: () {},
        child: const MacOsXIcon(MacOsXIcons.back),
      ),
    ),
  );
  testMenuRoles(
    app: page,
    menus: {
      'a pop-up button': (_place, const ['Hall', 'Garden']),
      'a menu': (_menu, const ['Rename', 'Delete']),
      'a menu bar': (_bar, const ['New', 'Close']),
    },
    actions: const {'a menu', 'a menu bar'},
  );
  testTabLeavesMenu(app: page, menus: {'a menu': _menu});
  testTypedLetters(
    app: page,
    menu: (items, onChosen) => MacOsXMenu(
      entries: [
        for (final item in items)
          MacOsXMenuEntry(label: item, onPressed: () => onChosen(item)),
      ],
      builder: (context, anchor) =>
          MacOsXButton(onPressed: anchor.toggle, child: const Text('Sort')),
    ),
  );
  testListKeys(
    app: page,
    list: (items, selected, onSelected) => MacOsXList<String>(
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
          MacOsXProgressBar(value: value, semanticLabel: label),
    },
  );

  testSelectKeys(app: page, select: _select);
  testArrowsHeard(
    app: page,
    lists: {
      'a pop-up button': (_place, const ['Hall', 'Garden']),
    },
  );
  testOpenAndClosed(
    app: page,
    parts: {'a pop-up button': _place, 'a menu': _menu},
  );
  testClosing(
    app: page,
    parts: {'a pop-up button': _place, 'a menu': _menu, 'a menu bar': _bar},
  );

  testSliderKeys(
    app: page,
    slider: (value, onChanged) => MacOsXSlider(
      value: value,
      max: 100,
      divisions: 20,
      onChanged: onChanged,
      semanticLabel: 'Speed',
    ),
  );
  testSliderEscape(
    app: page,
    slider: (value, onChanged, onChangeEnd) => MacOsXSlider(
      value: value,
      max: 100,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      semanticLabel: 'Speed',
    ),
  );

  testClickHidesFocus(
    app: page,
    controls: {
      'a button': () =>
          MacOsXButton(onPressed: () {}, child: const Text('Print')),
      'radio buttons': () => MacOsXRadioGroup<String>(
        options: const ['Week', 'Month'],
        groupValue: 'Week',
        labelOf: (option) => option,
        onChanged: (_) {},
      ),
      'a checkbox': () => MacOsXCheckbox(
        value: true,
        onChanged: (_) {},
        label: const Text('Show names'),
      ),
      'a round button': () => MacOsXIconButton(
        semanticLabel: 'Back',
        onPressed: () {},
        child: const MacOsXIcon(MacOsXIcons.back),
      ),
      'a tool bar': () => MacOsXToolbar(
        items: [
          MacOsXToolbarItem(
            label: 'New',
            icon: const MacOsXIcon(MacOsXIcons.compose),
            onPressed: () {},
          ),
        ],
      ),
    },
  );

  testFieldMenu(
    app: page,
    field: (controller) => MacOsXTextField(controller: controller),
  );
  testFieldLine(
    loadFonts: macOsXLoadFonts,
    app: page,
    fields: {
      'a text field': (words, mark) =>
          MacOsXTextField(controller: words, trailing: mark),
    },
    // Linux rounds the height of these letters up by a third of a pixel at twice their size.
    within: .7,
  );
  testFieldHeight(
    loadFonts: macOsXLoadFonts,
    app: page,
    fields: {
      'a text field': () => const MacOsXTextField(),
      'a text field with a picture': () =>
          const MacOsXTextField(leading: SizedBox.square(dimension: 12)),
      'a pop-up button': _place,
      'a date field': _date,
    },
    ownStart: const {
      'a pop-up button',
      'a text field with a picture',
      'a date field',
    },
    // Its shadow counts as a part of it.
    onEdge: const {'a pop-up button', 'a date field'},
  );
  testWholeNumbers(
    loadFonts: macOsXLoadFonts,
    app: page,
    fields: {
      'a number field': (value, max) =>
          MacOsXNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
  testLeading(
    app: page,
    field: (hint, lines) =>
        MacOsXTextField(hintText: hint, minLines: lines, maxLines: lines),
  );

  testLoopsRest(
    app: page,
    parts: {
      'a default button': () => MacOsXButton(
        isDefault: true,
        onPressed: () {},
        child: const Text('OK'),
      ),
      'a progress bar': () => const MacOsXProgressBar(value: .5),
      'a progress bar without a value': () => const MacOsXProgressBar(),
      'a sign for work': () =>
          const MacOsXWorkMark(state: MacOsXWorkState.working),
    },
  );

  testMonthSwipe(app: page, calendar: _calendar);
  testSwitchDrag(
    app: page,
    control: (value, onChanged) => MacOsXSwitch(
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
          MacOsXAppBar(title: Text('Today')),
          Expanded(child: SizedBox.expand()),
        ],
      ),
    },
  );
  testToast(
    app: (home) => MacOsXApp(home: home),
    show: (context, message, action) => showMacOsXToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
    showWithoutAction: (context, message) =>
        showMacOsXToast(context, Text(message)),
  );
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) => MacOsXApp(
        brightness: brightness,
        locale: locale,
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        supportedLocales: [locale],
        home: child,
      ),
      workMark: (state, _) => MacOsXWorkMark(state: state),
    ),
    loadFonts: macOsXLoadFonts,
  );
  testStatesRead(
    loadFonts: macOsXLoadFonts,
    apps: {
      for (final brightness in Brightness.values)
        brightness.name: (child) =>
            _app(brightness, MacOsXGround(child: Center(child: child))),
    },
    parts: {
      'a pop-up button': _place,
      'a menu': _menu,
      'a date field': () => SizedBox(width: 200, child: _date()),
      'a calendar': _calendar,
      'chips': () => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final selected in const [true, false])
            MacOsXChip(
              label: Text(selected ? 'Mine' : 'All'),
              selected: selected,
              onSelected: (_) {},
            ),
        ],
      ),
      'a switch': () => MacOsXSwitch(
        value: true,
        onChanged: (_) {},
        label: const Text('Remind me'),
      ),
      'a link': () =>
          MacOsXLink(onPressed: () {}, child: const Text('Read more')),
      'rows': () => SizedBox(
        width: 360,
        child: MacOsXCard.rows(
          title: const Text('Plan'),
          trailing: const Text('1 of 2'),
          children: [
            for (final selected in const [true, false])
              MacOsXListTile(
                title: const Text('Hang the signs'),
                description: const Text('Open studio'),
                detail: const Text('Today'),
                isSelected: selected,
                onPressed: () {},
              ),
          ],
        ),
      ),
      'the navigation bar': () =>
          _navigation(const ['Today', 'Tasks'], 0, (_) {}),
      'messages': () => SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final side in MacOsXChatSide.values)
              MacOsXChatBubble(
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
