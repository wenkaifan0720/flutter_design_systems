// Each part in each state is drawn and compared, pixel by pixel, with the
// drawing in drawings.dart.

import 'dart:ui' as ui;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';
import 'drawings.dart';

const Map<String, int> _colors = {
  'w': 0xFFFFFFFF,
  '.': 0xFFC0C0C0,
  's': 0xFF808080,
  'k': 0xFF000000,
  'n': 0xFF000080,
  'b': 0xFF0000FF,
  'y': 0xFFFFFF7F,
  'l': 0xFFDFDFDF,
  'i': 0xFFFFFFE1,
  'x': 0xFF3F3F3F,
  'r': 0xFFFF0000,
};

final GlobalKey _picture = GlobalKey();

// With title bars of one colour: a letter is one colour.
final Win95ThemeData _plain = Win95ThemeData.light().copyWith(
  colors: Win95ThemeData.light().colors.copyWith(
    titleEnd: const Color(0xFF000080),
    inactiveTitleEnd: const Color(0xFF808080),
  ),
);

/// Where the mouse is on a part at the left top corner, [x] and [y] pixels from
/// it.
Future<void> _hover(WidgetTester tester, int x, int y) async {
  final ratio = tester.view.devicePixelRatio, unit = ratio.round() / ratio;
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(Offset((1 + x) * unit, y * unit));
  await tester.pumpAndSettle(const Duration(milliseconds: 700));
}

/// Draws [part] in a box as large as the drawing [name] at [ratio] device
/// pixels, and counts the pixels that differ. [at] is where the part is in the
/// window, and [from] where the drawing begins in it, as for a menu below its
/// bar. [act] does something first.
Future<void> _expectDrawn(
  WidgetTester tester,
  String name,
  Widget part, {
  double ratio = 1,
  (int, int) at = (0, 0),
  (int, int) from = (0, 0),
  Future<void> Function(WidgetTester tester)? act,
}) async {
  final drawing = drawings[name]!;
  final width = drawing.first.length, height = drawing.length;
  final block = ratio.round();
  tester.view
    ..physicalSize = Size(width * block + 200, height * block + 200)
    ..devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: tester.view,
        child: Win95Theme(
          data: _plain,
          child: RepaintBoundary(
            key: _picture,
            child: ColoredBox(
              color: const Color(0xFFC0C0C0),
              child: FocusScope(
                autofocus: true,
                child: Localizations(
                  locale: const Locale('en'),
                  delegates: const [DefaultWidgetsLocalizations.delegate],
                  child: Overlay.wrap(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: at.$1 * block / ratio,
                        top: at.$2 * block / ratio,
                      ),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: SizedBox(
                          width: width * block / ratio,
                          height: height * block / ratio,
                          child: part,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 20));
  await act?.call(tester);
  await tester.pump();
  final (left, top) = (at.$1 + from.$1, at.$2 + from.$2);
  final wrong = await tester.runAsync(
    () => _differing(drawing, block, ratio, left * block, top * block),
  );
  expect(wrong, isEmpty, reason: '$name at $ratio: ${wrong!.length} differ');
}

Future<List<String>> _differing(
  List<String> drawing,
  int block,
  double ratio,
  int left,
  int top,
) async {
  final boundary =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: ratio);
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final wrong = <String>[];
  for (var y = 0; y < drawing.length * block; y++) {
    for (var x = 0; x < drawing.first.length * block; x++) {
      final letter = drawing[y ~/ block][x ~/ block];
      final at = data.getUint32(((top + y) * image.width + left + x) * 4);
      final argb = (at >> 8) | 0xFF000000;
      if (argb != _colors[letter]) {
        wrong.add('$x,$y: $letter is ${argb.toRadixString(16)}');
      }
    }
  }
  image.dispose();
  return wrong;
}

Widget _word(String words, int at) =>
    Win95AccessText(words.replaceRange(at, at, '&'));

WidgetStatesController _states(Set<WidgetState> states) {
  final controller = WidgetStatesController(states);
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  const pressed = {WidgetState.pressed}, focused = {WidgetState.focused};
  void press() {}

  final drawn = <String>{};
  void part(
    String name,
    Widget Function() build, {
    // Not at the corner of the window: a part's dots are counted from its own.
    (int, int) at = (1, 0),
    (int, int) from = (0, 0),
    Future<void> Function(WidgetTester tester)? act,
  }) {
    drawn.add(name);
    for (final ratio in [1.0, 1.25, 1.5, 2.0, 3.0]) {
      testWidgets('$name at $ratio', (tester) async {
        await _expectDrawn(
          tester,
          name,
          build(),
          ratio: ratio,
          at: at,
          from: from,
          act: act,
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
    }
  }

  part(
    'button.rest',
    () => Win95Button(onPressed: press, child: const Text('Cancel')),
  );
  part(
    'button.default',
    () =>
        Win95Button(isDefault: true, onPressed: press, child: const Text('OK')),
  );
  part(
    'button.default.focus',
    () => Win95Button(
      isDefault: true,
      onPressed: press,
      statesController: _states(focused),
      child: _word('Yes', 0),
    ),
  );
  part(
    'button.pressed',
    () => Win95Button(
      onPressed: press,
      statesController: _states(pressed),
      child: const Text('Cancel'),
    ),
  );
  part(
    'button.off',
    () => Win95Button(onPressed: null, child: _word('Apply', 0)),
  );

  Widget check(
    String label, {
    int? key,
    bool value = false,
    bool enabled = true,
    Set<WidgetState> states = const {},
  }) => Align(
    alignment: Alignment.topLeft,
    child: Win95Checkbox(
      value: value,
      onChanged: enabled ? (_) {} : null,
      statesController: states.isEmpty ? null : _states(states),
      label: key == null ? Text(label) : _word(label, key),
    ),
  );
  part('check.off', () => check('Use FilterKeys', key: 4));
  part('check.focus', () => check('Use StickyKeys', key: 0, states: focused));
  part('check.on', () => check('Show names', value: true));
  part(
    'check.pressed',
    () => check('Show names', value: true, states: pressed),
  );
  part(
    'check.disabled',
    () => check('Show names', value: true, enabled: false),
  );
  part(
    'check.mixed',
    () => Win95Checkbox(
      value: null,
      tristate: true,
      onChanged: (_) {},
      label: const Text('Show names'),
    ),
  );

  Widget radio(
    String label, {
    int? key,
    bool chosen = false,
    bool enabled = true,
    Set<WidgetState> states = const {},
  }) => Align(
    alignment: Alignment.topLeft,
    child: Win95Radio<bool>(
      value: true,
      groupValue: chosen,
      onChanged: enabled ? (_) {} : null,
      statesController: states.isEmpty ? null : _states(states),
      label: key == null ? Text(label) : _word(label, key),
    ),
  );
  part('radio.on', () => radio('Standard', key: 4, chosen: true));
  part('radio.off', () => radio('Thorough', key: 0));
  part('radio.focus', () => radio('Weekly', chosen: true, states: focused));
  part('radio.pressed', () => radio('Weekly', states: pressed));
  part('radio.disabled', () => radio('Weekly', chosen: true, enabled: false));

  Widget field(String words, {bool enabled = true, bool chosen = false}) {
    final controller = TextEditingController(text: words);
    addTearDown(controller.dispose);
    if (chosen) {
      controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: words.length,
      );
    }
    return Win95TextField(
      controller: controller,
      enabled: enabled,
      autofocus: chosen,
    );
  }

  part('field.rest', () => field('Ada Reyes'));
  part('field.chosen', () => field('control access.cpl', chosen: true));
  part('field.disabled', () => field('Ada Reyes', enabled: false));

  part(
    'combobox.rest',
    () => const Win95Combobox<String>(
      options: ['notepad', 'scandskw'],
      value: 'notepad',
    ),
  );
  Widget select(String? value, {bool enabled = true, bool focus = false}) {
    FocusNode? node;
    if (focus) {
      node = FocusNode();
      addTearDown(node.dispose);
      WidgetsBinding.instance.focusManager.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => WidgetsBinding.instance.focusManager.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => node!.requestFocus());
    }
    return Win95Select<String>(
      items: const [
        Win95SelectItem(value: 'a', label: 'Desktop'),
        Win95SelectItem(value: 'b', label: 'Windows Standard'),
      ],
      value: value,
      focusNode: node,
      onChanged: enabled ? (_) {} : null,
    );
  }

  part('select.rest', () => select('a'));
  part('select.focus', () => select('b', focus: true));
  part('select.disabled', () => select(null, enabled: false));

  // The open lists, below their fields of 21 pixels.
  const commands = ['control access.cpl', 'notepad', 'scandskw', 'regedit'];
  Widget above(Widget field) =>
      Align(alignment: Alignment.topLeft, child: field);
  Future<void> open(WidgetTester tester) async {
    final field = tester.getRect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Win95Select<String> || widget is Win95Combobox<String>,
      ),
    );
    await tester.tapAt(
      field.centerRight - const Offset(8, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  part(
    'list.focus',
    () => above(
      Win95Select<String>(
        items: [
          for (final name in commands)
            Win95SelectItem(value: name, label: name),
        ],
        value: commands.first,
        onChanged: (_) {},
      ),
    ),
    from: (0, 21),
    act: open,
  );
  part(
    'list',
    () => above(
      Win95Combobox<String>(
        options: commands,
        value: commands.first,
        onSelected: (_) {},
      ),
    ),
    from: (0, 21),
    act: open,
  );

  part(
    'combobox.chosen',
    () => above(
      Win95Combobox<String>(
        options: commands,
        value: commands.first,
        onSelected: (_) {},
      ),
    ),
    act: (tester) async {
      FocusManager.instance.primaryFocus!.nextFocus();
      await tester.pump();
    },
  );
  part(
    'label.disabled',
    () => const OverflowBox(
      alignment: Alignment.topLeft,
      maxWidth: 100,
      maxHeight: 100,
      child: Win95Field(labelText: 'Si&ze:', enabled: false, child: SizedBox()),
    ),
  );

  part('spin.rest', () => Win95NumberField(value: 12, onChanged: (_) {}));
  part(
    'spin.disabled',
    () => const Win95NumberField(value: null, onChanged: null),
  );

  Widget date({bool enabled = true}) => Win95DateField(
    value: DateTime(2026, 10, 3),
    onChanged: enabled ? (_) {} : null,
  );
  part('date.rest', date);
  part('date.off', () => date(enabled: false));
  part(
    'date.focus',
    date,
    act: (tester) => tester.tap(find.text('3'), kind: PointerDeviceKind.mouse),
  );

  // The calendar begins 4 pixels from the start of its field, over its last
  // line.
  void calendar(
    String name,
    DateTime value,
    DateTime today, {
    Future<void> Function(WidgetTester tester)? act,
  }) => part(
    name,
    () => above(
      Win95DateField(value: value, currentDate: today, onChanged: (_) {}),
    ),
    from: (4, 20),
    act: (tester) async {
      await tester.tap(
        find.bySemanticsLabel('Select date'),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await act?.call(tester);
    },
  );
  final newYear = DateTime(2027);
  calendar('calendar', DateTime(2026, 10, 3), DateTime(2026, 10, 16));
  calendar(
    'calendar.year',
    DateTime(2026, 5, 3),
    newYear,
    act: (tester) => tester.tap(find.text('2026').last),
  );
  Future<void> Function(WidgetTester tester) pressOn(Finder Function() part) =>
      (tester) async {
        final mouse = await tester.startGesture(
          tester.getCenter(part()),
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(mouse.cancel);
        await tester.pump();
      };
  calendar(
    'calendar.held',
    DateTime(2026, 11, 3),
    newYear,
    act: pressOn(() => find.text('12')),
  );
  calendar(
    'calendar.next',
    DateTime(2026, 10, 3),
    newYear,
    act: pressOn(() => find.bySemanticsLabel('Next month')),
  );

  Widget bar(List<Win95MenuEntry> menus) => Align(
    alignment: Alignment.topLeft,
    child: Win95MenuBar(menus: menus),
  );
  const command = Win95MenuEntry(label: 'New');
  for (final year in Win95Year.values) {
    part(
      year == Win95Year.y1995 ? 'menubar.1995' : 'menubar',
      () => Win95Theme(
        data: _plain.copyWith(year: year),
        child: bar(const [
          Win95MenuEntry(label: '&File', children: [command]),
          Win95MenuEntry(label: '&Edit', children: [command]),
          Win95MenuEntry(label: '&Search', children: [command]),
          Win95MenuEntry(label: '&Help', children: [command]),
        ]),
      ),
      act: (tester) => tester.tap(find.text('Edit')),
    );
  }
  part(
    'menu',
    () => bar([
      Win95MenuEntry(
        label: '&Edit',
        children: [
          Win95MenuEntry(label: '&Undo', shortcut: 'Ctrl+Z', onPressed: press),
          const Win95MenuEntry.divider(),
          const Win95MenuEntry(label: 'Cu&t', shortcut: 'Ctrl+X'),
          const Win95MenuEntry(label: '&Copy', shortcut: 'Ctrl+C'),
          const Win95MenuEntry(label: '&Paste', shortcut: 'Ctrl+V'),
          const Win95MenuEntry(label: 'De&lete', shortcut: 'Del'),
          const Win95MenuEntry.divider(),
          Win95MenuEntry(label: 'Select &All', onPressed: press),
          Win95MenuEntry(label: 'Time/&Date', shortcut: 'F5', onPressed: press),
          const Win95MenuEntry.divider(),
          Win95MenuEntry(label: '&Word Wrap', onPressed: press),
          Win95MenuEntry(label: 'Set &Font...', onPressed: press),
        ],
      ),
    ]),
    from: (0, 18),
    act: (tester) async {
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    },
  );
  part(
    'menu.marks',
    () => bar([
      Win95MenuEntry(
        label: '&View',
        children: [
          Win95MenuEntry(label: '&Bold', checked: true, onPressed: press),
          const Win95MenuEntry(label: 'Sub&menu', children: [command]),
          const Win95MenuEntry.divider(),
          const Win95MenuEntry(label: '&Off', checked: true),
          Win95MenuEntry(
            label: '&List',
            checked: true,
            isRadio: true,
            onPressed: press,
          ),
        ],
      ),
    ]),
    from: (0, 18),
    act: (tester) async {
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
    },
  );

  Widget tabs(int chosen, String last) => Win95Tabs(
    tabs: [
      const Win95Tab(label: 'Keyboard'),
      const Win95Tab(label: 'Sound'),
      const Win95Tab(label: 'Display'),
      Win95Tab(label: last),
    ],
    selectedIndex: chosen,
    onChanged: (_) {},
    child: const SizedBox.expand(),
  );
  part('tabs', () => tabs(1, 'Mouse'));
  part('tabs.first', () => tabs(0, 'Web'));
  part(
    'group',
    () => const Win95GroupBox(
      label: Text('StickyKeys'),
      child: SizedBox.expand(),
    ),
  );

  // A bar beside a view of [viewport] pixels on [content] pixels.
  Widget scrollbar(Axis axis, int viewport, int content) => Builder(
    builder: (context) {
      final grid = Win95Grid.of(context);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      return Flex(
        direction: flipAxis(axis),
        children: [
          Win95Scrollbar(controller: controller, axis: axis),
          Expanded(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: grid.size(axis == Axis.horizontal ? viewport : 9),
              maxHeight: grid.size(axis == Axis.vertical ? viewport : 9),
              child: SingleChildScrollView(
                controller: controller,
                scrollDirection: axis,
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width: axis == Axis.horizontal ? grid.size(content) : null,
                  height: axis == Axis.vertical ? grid.size(content) : null,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
  part('bar.vertical', () => scrollbar(Axis.vertical, 227, 418));
  part('bar.horizontal', () => scrollbar(Axis.horizontal, 267, 421));
  part('bar.vertical.disabled', () => scrollbar(Axis.vertical, 90, 90));
  part('bar.horizontal.disabled', () => scrollbar(Axis.horizontal, 90, 90));

  Future<void> tab(WidgetTester tester) async {
    FocusManager.instance.primaryFocus!.nextFocus();
    await tester.pump();
  }

  part(
    'listbox',
    () => Win95ListBox<String>(
      items: const ['None', 'Blue Rivets', 'Forest', 'Waves'],
      labelOf: (name) => name,
      selected: const {'Blue Rivets'},
      onSelected: (_) {},
    ),
    act: tab,
  );
  Widget table(List<(String, String, String)> rows, int chosen, int columns) =>
      Win95Table<(String, String, String)>(
        columns: [
          Win95TableColumn(label: 'Name', textOf: (row) => row.$1, width: 110),
          Win95TableColumn(
            label: 'Size',
            textOf: (row) => row.$2,
            width: 60,
            numeric: true,
          ),
          if (columns == 3)
            Win95TableColumn(label: 'Type', textOf: (row) => row.$3, width: 60),
        ],
        rows: rows,
        selected: {rows[chosen]},
        onSelected: (_) {},
      );
  // Without the keyboard it shows no chosen row.
  for (final away in [false, true]) {
    part(
      away ? 'table.away' : 'table',
      () => table(
        const [
          ('Autoexec', '3KB', 'Batch File'),
          ('Bootlog', '29KB', 'Text'),
          ('Detlog', '71KB', 'Old'),
        ],
        1,
        3,
      ),
      act: away ? null : tab,
    );
  }
  part(
    'table.scrolled',
    () => table(
      const [
        ('Autoexec', '3KB', ''),
        ('Bootlog', '29KB', ''),
        ('Detlog', '71KB', ''),
        ('Setup', '9KB', ''),
      ],
      0,
      2,
    ),
    act: tab,
  );
  Widget tree() {
    final folders = Win95TreeController<String>(
      roots: const ['Mail'],
      childrenOf: (folder) => switch (folder) {
        'Mail' => const ['Inbox', 'Sent'],
        'Inbox' => const ['Today', 'Later'],
        'Sent' => const ['Old'],
        _ => const [],
      },
      expanded: const ['Mail', 'Inbox'],
    )..select('Inbox');
    addTearDown(folders.dispose);
    return Win95Tree<String>(
      controller: folders,
      labelOf: (folder) => folder,
      iconOf: (folder, {required expanded}) => const SizedBox(),
    );
  }

  part(
    'table.checks',
    () => Win95Table<(String, String)>(
      columns: [
        Win95TableColumn(label: 'Task', textOf: (row) => row.$1, width: 150),
        Win95TableColumn(label: 'Project', textOf: (row) => row.$2, width: 90),
      ],
      rows: const [
        ('Proof the map', 'Studio'),
        ('Edit the route', 'Guide'),
        ('Print sheets', 'Series'),
      ],
      selected: const {},
      onSelected: (_) {},
      isBold: (row) => row.$2 == 'Studio',
      isChecked: (row) => row.$2 == 'Series',
      onChecked: (_, _) {},
    ),
  );
  part(
    'table.checks.flat',
    () => Win95Table<(String, String)>(
      columns: [
        Win95TableColumn(label: 'Task', textOf: (row) => row.$1, width: 150),
        Win95TableColumn(label: 'Project', textOf: (row) => row.$2, width: 90),
      ],
      rows: const [
        ('Proof the map', 'Studio'),
        ('Edit the route', 'Guide'),
        ('Print sheets', 'Series'),
      ],
      selected: const {},
      onSelected: (_) {},
      isChecked: (row) => row.$2 == 'Series',
      onChecked: (_, _) {},
      flatCheckboxes: true,
    ),
  );
  part('tree.counts', () {
    final folders = Win95TreeController<String>(
      roots: const ['Tasks', 'Projects', 'Chats'],
      childrenOf: (folder) => switch (folder) {
        'Projects' => const ['Field guide', 'Studio'],
        'Chats' => const ['Noor'],
        _ => const [],
      },
      expanded: const ['Projects'],
    );
    addTearDown(folders.dispose);
    return Win95Tree<String>(
      controller: folders,
      labelOf: (folder) => folder,
      iconOf: (folder, {required expanded}) => const SizedBox(),
      isBold: (folder) => folder == 'Field guide',
      countOf: (folder) => switch (folder) {
        'Field guide' => 2,
        'Studio' => 1,
        _ => null,
      },
    );
  });
  part('tree', tree, act: tab);
  part('tree.away', tree);

  part(
    'button.default.off',
    () =>
        const Win95Button(isDefault: true, onPressed: null, child: Text('OK')),
  );
  part('tabs.focus', () => tabs(1, 'Mouse'), act: tab);

  Widget time() => Win95TimeField(
    value: const RawTimeOfDay(hour: 9, minute: 30),
    onChanged: (_) {},
  );
  part('time.rest', time);
  part('time.focus', time, act: tab);
  part(
    'time.focus.minute',
    time,
    act: (tester) async {
      await tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
    },
  );

  for (final up in [true, false]) {
    part(
      up ? 'spin.up' : 'spin.down',
      () => Win95NumberField(value: 12, onChanged: (_) {}),
      act: (tester) async {
        final box = tester.getRect(find.byType(Win95NumberField));
        final press = await tester.startGesture(
          Offset(box.right - 8, up ? box.top + 5 : box.bottom - 5),
        );
        await tester.pump(const Duration(milliseconds: 20));
        addTearDown(press.up);
      },
    );
  }
  part(
    'listbox.away',
    () => Win95ListBox<String>(
      items: const ['None', 'Blue Rivets', 'Forest', 'Waves'],
      labelOf: (name) => name,
      selected: const {'Blue Rivets'},
      onSelected: (_) {},
    ),
  );

  Widget window({required bool isActive}) => Win95Window(
    title: const Text('Notes'),
    isActive: isActive,
    buttons: [
      Win95TitleButton.minimize(onPressed: press),
      Win95TitleButton.maximize(onPressed: press),
      Win95TitleButton.close(onPressed: press),
    ],
    menuBar: const Win95MenuBar(
      menus: [
        Win95MenuEntry(label: '&File', children: [command]),
        Win95MenuEntry(label: '&Edit', children: [command]),
      ],
    ),
    statusBar: const Win95StatusBar(
      hasSizeGrip: true,
      panes: [
        Win95StatusPane(Text('3 notes'), width: 100),
        Win95StatusPane(SizedBox()),
      ],
    ),
    child: const SizedBox.expand(),
  );
  part('window', () => window(isActive: true));
  part('window.back', () => window(isActive: false));
  part(
    'dialog',
    () => Win95Dialog(
      title: const Text('Options'),
      onHelp: press,
      actions: [
        Win95Button(isDefault: true, onPressed: press, child: const Text('OK')),
        Win95Button(onPressed: press, child: const Text('Cancel')),
      ],
      child: const Text('Nothing to choose.'),
    ),
    act: (tester) => tester.pump(),
  );
  part(
    'message',
    () => Win95MessageBox(
      title: const Text('Notes'),
      icon: const ColoredBox(color: Color(0xFF000080)),
      message: const Text(
        'The text in the Untitled file has changed.\n\n'
        'Do you want to save the changes?',
      ),
      actions: [
        Win95Button(
          isDefault: true,
          onPressed: press,
          child: const Text('Yes'),
        ),
        Win95Button(onPressed: press, child: const Text('No')),
        Win95Button(onPressed: press, child: const Text('Cancel')),
      ],
    ),
    act: (tester) => tester.pump(),
  );

  // Two buttons beside each other, two pixels apart.
  Widget boxes(Widget first, Widget second) => ColoredBox(
    color: const Color(0xFF000080),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [first, second],
    ),
  );
  Future<void> hold(WidgetTester tester, int index) async {
    final press = await tester.startGesture(
      tester.getCenter(find.byType(Win95TitleButton).at(index)),
    );
    await tester.pump(const Duration(milliseconds: 20));
    addTearDown(press.up);
  }

  part(
    'title.pressed',
    () => boxes(
      Win95TitleButton.help(onPressed: press),
      Win95TitleButton.close(onPressed: press),
    ),
    act: (tester) => hold(tester, 0),
  );
  part(
    'title.off',
    () => boxes(
      const Win95TitleButton.maximize(onPressed: null),
      Win95TitleButton.close(onPressed: press),
    ),
    act: (tester) => hold(tester, 1),
  );

  part('progress', () => const Win95ProgressBar(value: 120 / 196));
  part('progress.low', () => const Win95ProgressBar(value: 38 / 96));
  Widget status({required bool grip}) => Win95StatusBar(
    hasSizeGrip: grip,
    panes: const [
      Win95StatusPane(Text('12 tasks'), width: 90),
      Win95StatusPane(Text('3 done')),
    ],
  );
  part('status', () => status(grip: false));
  part('status.grip', () => status(grip: true));
  part(
    'tooltip',
    () => const Win95Tooltip(message: 'Bold', child: SizedBox.expand()),
    from: (5, 26),
    act: (tester) => _hover(tester, 5, 5),
  );

  Widget slider(double at, {bool enabled = true}) =>
      Win95Slider(value: at / 126, onChanged: enabled ? (_) {} : null);
  part('slider', () => slider(63));
  part('slider.off', () => slider(63, enabled: false));
  part(
    'slider.held',
    () => slider(96),
    act: (tester) async {
      final ratio = tester.view.devicePixelRatio, unit = ratio.round() / ratio;
      final press = await tester.startGesture(
        Offset(110 * unit, 10 * unit),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 20));
      addTearDown(press.up);
    },
  );

  Widget tool(String words, {Set<WidgetState>? states, bool? on}) =>
      Win95ToolButton(
        icon: const ColoredBox(color: Color(0xFF000080)),
        onPressed: press,
        isSelected: on,
        statesController: states == null ? null : _states(states),
        child: Text(words),
      );
  part(
    'toolbar',
    () => Win95Toolbar(
      children: [
        tool('New'),
        tool('Done'),
        const Win95Divider(axis: Axis.vertical),
        tool('Find'),
      ],
    ),
  );
  part('tool.hover', () => tool('Find', states: {WidgetState.hovered}));
  part('tool.pressed', () => tool('Find', states: pressed));
  part('tool.on', () => tool('Find', on: true));

  // Its menu lies below, and the mouse has pressed it.
  part(
    'button.open',
    () => Win95Menu(
      entries: const [command],
      builder: (context, anchor) =>
          Win95Button(onPressed: anchor.toggle, child: const Text('More')),
    ),
    act: (tester) async {
      await tester.tapAt(
        tester.getCenter(find.text('More')),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
    },
  );

  test('every drawing is compared', () {
    expect(drawn, drawings.keys.toSet());
  });

  for (final year in Win95Year.values) {
    testWidgets(
      'a title bar goes from one colour to the other, and not in 1995: ${year.name}',
      (tester) async {
        // The colours of some columns in a bar of 360 pixels with two buttons: each
        // step is a whole number of 65536ths, rounded down.
        final bar = GlobalKey();
        tester.view
          ..physicalSize = const Size(366, 100)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          app(
            year: year,
            RepaintBoundary(
              key: bar,
              child: Win95Dialog(
                width: 366,
                title: const SizedBox(),
                onHelp: press,
                child: const SizedBox(height: 20),
              ),
            ),
          ),
        );
        final colors = await tester.runAsync(() async {
          final boundary =
              bar.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final row = [
            for (final x in const [0, 1, 81, 162, 243, 323, 324, 341])
              (data.getUint32((3 * image.width + 3 + x) * 4) >> 8)
                  .toRadixString(16)
                  .padLeft(6, '0'),
          ];
          image.dispose();
          return row;
        });
        expect(
          colors,
          year == Win95Year.y1995
              ? List.filled(8, '000080')
              : [
                  '000080',
                  '000080',
                  '032093',
                  '0741a7',
                  '0b62bb',
                  '0f83cf',
                  '0f83cf',
                  '1084d0',
                ],
        );
      },
    );
  }
}
