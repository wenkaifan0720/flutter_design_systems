// Each part in each state is drawn and compared, pixel by pixel, with the
// drawing in drawings.dart.

import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

import 'drawings.dart';

int _colorOf(String letter) => switch (letter) {
  '.' => 0xFFDDDDDD,
  'L' => 0xFFCCCCFF,
  'B' => 0xFF9999FF,
  'D' => 0xFF6666CC,
  'E' => 0xFF333399,
  'H' => 0xFF000088,
  'G' => 0xFF000055,
  'R' => 0xFFFFCCCC,
  'S' => 0xFFFF9999,
  'T' => 0xFFFF6666,
  'U' => 0xFFCC3333,
  'V' => 0xFF990000,
  'W' => 0xFF660000,
  _ => 0xFF000000 | int.parse(letter, radix: 16) * 0x111111,
};

final GlobalKey _picture = GlobalKey();

/// Draws [part] at [at] in a window as large as the drawing [name] at [ratio]
/// device pixels for a logical one, and counts the pixels that differ. [act]
/// does something first.
Future<void> _expectDrawn(
  WidgetTester tester,
  String name,
  Widget part, {
  required double ratio,
  required (int, int) at,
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
        child: MacOs9Theme(
          data: MacOs9ThemeData.light(),
          child: RepaintBoundary(
            key: _picture,
            child: ColoredBox(
              color: const Color(0xFFDDDDDD),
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
                      child: Align(alignment: Alignment.topLeft, child: part),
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
  final wrong = await tester.runAsync(() => _differing(drawing, block, ratio));
  expect(wrong, isEmpty, reason: '$name at $ratio: ${wrong!.length} differ');
}

Future<List<String>> _differing(
  List<String> drawing,
  int block,
  double ratio,
) async {
  final boundary =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: ratio);
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final wrong = <String>[];
  for (var y = 0; y < drawing.length * block; y++) {
    for (var x = 0; x < drawing.first.length * block; x++) {
      final letter = drawing[y ~/ block][x ~/ block];
      final argb =
          (data.getUint32((y * image.width + x) * 4) >> 8) | 0xFF000000;
      if (argb != _colorOf(letter)) {
        wrong.add('$x,$y: $letter is ${argb.toRadixString(16)}');
      }
    }
  }
  image.dispose();
  return wrong;
}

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
    (int, int) at,
    Widget Function() build, {
    Future<void> Function(WidgetTester tester)? act,
  }) {
    drawn.add(name);
    for (final ratio in [1.0, 1.25, 1.5, 2.0, 3.0]) {
      testWidgets(
        '$name at $ratio',
        (tester) async {
          await _expectDrawn(
            tester,
            name,
            build(),
            ratio: ratio,
            at: at,
            act: act,
          );
          // With a screen reader the default button has the focus, and its lines.
        },
        semanticsEnabled: false,
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  void button(
    String name,
    String words, {
    bool isDefault = false,
    bool enabled = true,
    Set<WidgetState> states = const {},
  }) => part(
    name,
    (4, 4),
    () => MacOs9Button(
      isDefault: isDefault,
      onPressed: enabled ? press : null,
      statesController: states.isEmpty ? null : _states(states),
      child: Text(words),
    ),
  );
  button('button.rest', 'Cancel');
  button('button.long', 'Set Time Zone…');
  button('button.default', 'OK', isDefault: true);
  button('button.pressed', 'Cancel', states: pressed);
  button('button.default.pressed', 'OK', isDefault: true, states: pressed);
  button('button.off', 'Cancel', enabled: false);
  button('button.focus', 'Cancel', states: focused);
  button('button.default.focus', 'OK', isDefault: true, states: focused);

  void check(
    String name, {
    bool? value = false,
    bool enabled = true,
    Set<WidgetState> states = const {},
  }) => part(
    name,
    (3, 3),
    () => MacOs9Checkbox(
      value: value,
      tristate: value == null,
      onChanged: enabled ? (_) {} : null,
      statesController: states.isEmpty ? null : _states(states),
      label: const Text('Mount'),
    ),
  );
  check('check.off');
  check('check.on', value: true);
  check('check.pressed', states: pressed);
  check('check.on.pressed', value: true, states: pressed);
  check('check.disabled', enabled: false);
  check('check.focus', states: focused);

  void radio(
    String name, {
    bool chosen = false,
    Set<WidgetState> states = const {},
  }) => part(
    name,
    (3, 3),
    () => MacOs9Radio<bool>(
      value: true,
      groupValue: chosen,
      onChanged: (_) {},
      statesController: states.isEmpty ? null : _states(states),
      label: Text(chosen ? 'On' : 'Off'),
    ),
  );
  radio('radio.off');
  radio('radio.on', chosen: true);
  radio('radio.pressed', states: pressed);
  radio('radio.on.pressed', chosen: true, states: pressed);
  radio('radio.focus', chosen: true, states: focused);

  void field(String name, {bool enabled = true, bool chosen = false}) =>
      part(name, (2, 2), () {
        const words = 'Ada Reyes';
        final controller = TextEditingController(text: words);
        addTearDown(controller.dispose);
        if (chosen) {
          controller.selection = const TextSelection(
            baseOffset: 0,
            extentOffset: words.length,
          );
        }
        return Builder(
          builder: (context) => SizedBox(
            width: MacOs9Grid.of(context).size(104),
            child: MacOs9TextField(
              controller: controller,
              enabled: enabled,
              autofocus: chosen,
            ),
          ),
        );
      });
  field('field.rest');
  field('field.chosen', chosen: true);
  field('field.disabled', enabled: false);

  void number(String name, {bool autofocus = false, double y = 0}) => part(
    name,
    (2, 2),
    () => Builder(
      builder: (context) => SizedBox(
        width: MacOs9Grid.of(context).size(104),
        child: MacOs9NumberField(
          value: 12,
          autofocus: autofocus,
          onChanged: (_) {},
        ),
      ),
    ),
    act: y == 0
        ? null
        : (tester) async {
            final unit = MacOs9Grid.of(
              tester.element(find.byType(MacOs9NumberField)),
            ).unit;
            // With a finger the field doesn't take the focus.
            final finger = await tester.startGesture(
              Offset(100 * unit, y * unit),
            );
            addTearDown(finger.up);
            await tester.pump(const Duration(milliseconds: 100));
          },
  );
  number('number.rest');
  number('number.focus', autofocus: true);
  number('number.up', y: 8);
  number('number.down', y: 20);

  Widget box(int w, int h, Widget child) => Builder(
    builder: (context) => SizedBox(
      width: MacOs9Grid.of(context).size(w),
      height: MacOs9Grid.of(context).size(h),
      child: child,
    ),
  );
  part(
    'group.label',
    (0, 0),
    () => box(
      160,
      60,
      const MacOs9GroupBox(label: Text('Key Repeat'), child: SizedBox.expand()),
    ),
  );
  part('group.plain', (
    0,
    0,
  ), () => box(120, 40, const MacOs9GroupBox(child: SizedBox.expand())));
  part(
    'group.inner',
    (0, 0),
    () => box(
      140,
      70,
      const MacOs9GroupBox(
        label: Text('Outer'),
        child: MacOs9GroupBox(child: SizedBox.expand()),
      ),
    ),
  );

  // Moves a mouse to [x], [y] in pixels, and presses [button] unless it is 0.
  Future<void> Function(WidgetTester) mouse(List<(num, num, int)> steps) =>
      (tester) async {
        final block = tester.view.devicePixelRatio.round();
        final unit = block / tester.view.devicePixelRatio;
        final pointer = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          buttons: steps.first.$3 == 2 ? kSecondaryButton : kPrimaryButton,
        );
        await pointer.addPointer(location: const Offset(-10, -10));
        addTearDown(pointer.removePointer);
        for (final (x, y, button) in steps) {
          final at = Offset((x + .1) * unit, (y + .1) * unit);
          await pointer.moveTo(at);
          await tester.pump();
          if (button > 0) {
            await pointer.down(at);
            await tester.pump();
            await pointer.up();
          }
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
        }
      };
  Widget menuBar() => box(
    300,
    20,
    MacOs9MenuBar(
      trailing: const Text('9:41 AM'),
      menus: [
        MacOs9MenuEntry(
          label: 'File',
          children: [
            MacOs9MenuEntry(
              label: 'New Task',
              shortcut: '⌘N',
              onPressed: press,
            ),
            MacOs9MenuEntry(label: 'Open…', shortcut: '⌘ O', onPressed: press),
            const MacOs9MenuEntry.divider(),
            const MacOs9MenuEntry(label: 'Print…', shortcut: '⌘P'),
            MacOs9MenuEntry(label: 'Quit', shortcut: '⌘Q', onPressed: press),
          ],
        ),
        MacOs9MenuEntry(
          label: 'View',
          children: [
            MacOs9MenuEntry(label: 'as List', checked: true, onPressed: press),
            MacOs9MenuEntry(label: 'as Days', onPressed: press),
            const MacOs9MenuEntry.divider(),
            MacOs9MenuEntry(
              label: 'Arrange',
              children: [
                MacOs9MenuEntry(label: 'by Name', onPressed: press),
                MacOs9MenuEntry(
                  label: 'by Date',
                  checked: true,
                  onPressed: press,
                ),
              ],
            ),
            const MacOs9MenuEntry(label: 'Hide Notes'),
          ],
        ),
      ],
    ),
  );
  part('menu.bar', (0, 0), menuBar);
  part('menu.open', (0, 0), menuBar, act: mouse([(20, 8, 1)]));
  part('menu.chosen', (0, 0), menuBar, act: mouse([(20, 8, 1), (40, 45, 0)]));

  part('menu.sub', (0, 0), menuBar, act: mouse([(60, 8, 1), (80, 65, 0)]));
  part(
    'menu.icons',
    (0, 0),
    () => MacOs9ContextMenu(
      entries: [
        for (final name in ['Field Guide', 'Workshop'])
          MacOs9MenuEntry(
            label: name,
            icon: const ColoredBox(color: Color(0xFF888888)),
            onPressed: press,
          ),
        const MacOs9MenuEntry.divider(),
        MacOs9MenuEntry(label: 'New Project…', onPressed: press),
      ],
      child: box(160, 70, const ColoredBox(color: Color(0xFFDDDDDD))),
    ),
    act: mouse([(4, 4, kSecondaryButton), (40, 30, 0)]),
  );

  const names = ['Ada', 'Workshop', 'Field Guide'];
  Widget select({bool enabled = true, Set<WidgetState> states = const {}}) =>
      Builder(
        builder: (context) => SizedBox(
          width: MacOs9Grid.of(context).size(130),
          child: MacOs9Select<String>(
            items: [
              for (final name in names)
                MacOs9SelectItem(value: name, label: name),
            ],
            value: 'Workshop',
            onChanged: enabled ? (_) {} : null,
            statesController: states.isEmpty ? null : _states(states),
          ),
        ),
      );
  part('select.rest', (4, 4), select);
  part('select.off', (4, 4), () => select(enabled: false));
  part('select.focus', (4, 4), () => select(states: focused));
  part('select.open', (4, 24), select, act: mouse([(50, 34, 1)]));
  part(
    'combo.rest',
    (2, 2),
    () => Builder(
      builder: (context) => SizedBox(
        width: MacOs9Grid.of(context).size(130),
        child: const MacOs9Combobox<String>(
          options: ['9', '12', '14'],
          value: '12',
        ),
      ),
    ),
  );

  // Holds the mouse at [x], [y].
  Future<void> Function(WidgetTester) held(num x, num y) => (tester) async {
    final block = tester.view.devicePixelRatio.round();
    final unit = block / tester.view.devicePixelRatio;
    final pointer = await tester.startGesture(
      Offset((x + .5) * unit, (y + .5) * unit),
      kind: PointerDeviceKind.mouse,
    );
    addTearDown(pointer.up);
    await tester.pump();
  };
  Widget bar(int offset, {int length = 363, Axis axis = Axis.vertical}) =>
      _Bar(offset: offset, length: length, axis: axis);
  part('scroll.top', (0, 0), () => bar(0));
  part('scroll.middle', (0, 0), () => bar(120));
  part('scroll.none', (0, 0), () => bar(0, length: 100));
  part('scroll.back', (0, 0), () => bar(136), act: held(8, 97));
  part('scroll.forward', (0, 0), () => bar(104), act: held(8, 112));
  part('scroll.thumb', (0, 0), () => bar(120), act: held(8, 45));
  part('scroll.across', (0, 0), () => bar(120, axis: Axis.horizontal));

  Widget tabs(int chosen, {bool enabled = true}) => Builder(
    builder: (context) {
      final grid = MacOs9Grid.of(context);
      return SizedBox(
        width: grid.size(262),
        height: grid.size(52),
        child: MacOs9Tabs(
          tabs: [
            const MacOs9Tab(label: 'General'),
            const MacOs9Tab(label: 'Sound'),
            MacOs9Tab(label: 'Notes', enabled: enabled),
          ],
          selectedIndex: chosen,
          onChanged: (_) {},
          child: const SizedBox.expand(),
        ),
      );
    },
  );
  part('tabs.rest', (4, 4), () => tabs(1));
  part('tabs.first', (4, 4), () => tabs(0, enabled: false));
  part('tabs.pressed', (4, 4), () => tabs(1), act: held(40, 14));
  part(
    'tabs.focus',
    (4, 4),
    () => tabs(1),
    act: (tester) async {
      FocusManager.instance.primaryFocus!.nextFocus();
      await tester.pump();
    },
  );

  // A box of [w] by [h] pixels.
  Widget sized(int w, int h, Widget child) => Builder(
    builder: (context) => SizedBox(
      width: MacOs9Grid.of(context).size(w),
      height: MacOs9Grid.of(context).size(h),
      child: child,
    ),
  );
  const patterns = ['None', 'Stripes', 'Forest', 'Paper', 'Bricks'];
  Widget listBox(List<String> items, String chosen, {bool autofocus = false}) =>
      sized(
        150,
        62,
        MacOs9ListBox<String>(
          items: items,
          labelOf: (item) => item,
          selected: {chosen},
          onSelected: (_) {},
          autofocus: autofocus,
        ),
      );
  part('list.rest', (4, 4), () => listBox(patterns, 'Stripes'));
  part('list.focus', (
    4,
    4,
  ), () => listBox(patterns, 'Stripes', autofocus: true));
  part('list.short', (4, 4), () => listBox(patterns.sublist(0, 3), 'None'));

  const files = [
    ('Field Guide', 'Dec 30, 9:12 AM', '24 K'),
    ('Workshop', 'Dec 28, 4:05 PM', '8 K'),
    ('Open Studio', 'Dec 27, 1:40 PM', '112 K'),
    ('Paper', 'Dec 2, 8:00 AM', '3 K'),
    ('Letters', 'Nov 9, 2:30 PM', '41 K'),
  ];
  final columns = [
    MacOs9TableColumn<(String, String, String)>(
      label: 'Name',
      textOf: (file) => file.$1,
      width: 130,
    ),
    MacOs9TableColumn<(String, String, String)>(
      label: 'Modified',
      textOf: (file) => file.$2,
      width: 110,
    ),
    MacOs9TableColumn<(String, String, String)>(
      label: 'Size',
      textOf: (file) => file.$3,
      width: 60,
      numeric: true,
    ),
  ];
  Widget icon() => const ColoredBox(color: Color(0xFF888888));
  part(
    'table.rest',
    (4, 4),
    () => sized(
      340,
      124,
      MacOs9Table(
        columns: columns,
        rows: files,
        selected: {files[1]},
        onSelected: (_) {},
        sortColumnIndex: 0,
        onSort: (_, _) {},
        iconOf: (_) => icon(),
      ),
    ),
  );
  part(
    'table.sorted',
    (4, 4),
    () => sized(
      260,
      90,
      MacOs9Table(
        columns: columns,
        rows: files,
        selected: const <(String, String, String)>{},
        onSelected: (_) {},
        sortColumnIndex: 1,
        sortAscending: false,
      ),
    ),
  );
  part(
    'table.checks',
    (4, 4),
    () => sized(
      180,
      90,
      MacOs9Table(
        columns: columns.sublist(0, 1),
        rows: files.sublist(0, 3),
        selected: {files[0]},
        onSelected: (_) {},
        isChecked: (file) => file != files[1],
        onChecked: (_, _) {},
      ),
    ),
  );
  MacOs9TreeController<String> projects(String chosen) {
    final controller = MacOs9TreeController<String>(
      roots: const ['Workshop', 'Garden'],
      childrenOf: (item) => switch (item) {
        'Workshop' => const ['Signs', 'Prints'],
        'Garden' || 'Prints' => const ['Posters'],
        _ => const [],
      },
      expanded: const ['Workshop'],
    )..select(chosen);
    addTearDown(controller.dispose);
    return controller;
  }

  part(
    'table.tree',
    (4, 4),
    () => sized(
      250,
      110,
      MacOs9Table<String>.tree(
        controller: projects('Signs'),
        columns: [
          MacOs9TableColumn(label: 'Name', textOf: (item) => item, width: 130),
          MacOs9TableColumn(
            label: 'Modified',
            textOf: (item) => switch (item) {
              'Workshop' => 'Dec 28',
              'Signs' => 'Dec 27',
              'Prints' => 'Dec 26',
              _ => 'Dec 2',
            },
            width: 80,
          ),
        ],
        sortColumnIndex: 0,
        iconOf: (_) => icon(),
      ),
    ),
  );
  part(
    'tree.rest',
    (4, 4),
    () => sized(
      150,
      84,
      MacOs9Tree<String>(
        controller: projects('Garden'),
        labelOf: (item) => item,
      ),
    ),
  );

  Future<void> hold(WidgetTester tester, Offset at) async {
    final mouse = await tester.startGesture(
      at *
              (tester.view.devicePixelRatio.round() /
                  tester.view.devicePixelRatio) +
          const Offset(.5, .5),
      kind: PointerDeviceKind.mouse,
    );
    addTearDown(() async {
      await mouse.cancel();
      await mouse.removePointer();
    });
    // Longer than a click takes to become a double one.
    await tester.pump(const Duration(milliseconds: 50));
  }

  Widget window({
    bool isActive = true,
    bool isCollapsed = false,
    bool resizes = true,
  }) => sized(
    200,
    90,
    MacOs9Window(
      title: const Text('Notes'),
      isActive: isActive,
      isCollapsed: isCollapsed,
      onClose: press,
      onZoom: resizes ? press : null,
      onCollapsedChanged: (_) {},
      place: Rect.zero,
      onPlaceChanged: (_) {},
      isResizable: resizes,
      child: const SizedBox.expand(),
    ),
  );
  part('window.rest', (4, 4), window);
  part('window.fixed', (4, 4), () => window(resizes: false));
  part('window.back', (4, 4), () => window(isActive: false, resizes: false));
  part('window.collapsed', (4, 4), () => window(isCollapsed: true));
  for (final (name, x) in [('close', 14), ('zoom', 177), ('collapse', 193)]) {
    part(
      'window.$name',
      (4, 4),
      window,
      act: (tester) => hold(tester, Offset(x.toDouble(), 14)),
    );
  }
  part(
    'window.dragged',
    (4, 4),
    window,
    act: (tester) => hold(tester, const Offset(50, 14)),
  );
  final answers = [
    MacOs9Button(isCancel: true, onPressed: press, child: const Text('Cancel')),
    MacOs9Button(isDefault: true, onPressed: press, child: const Text('OK')),
  ];
  part(
    'dialog.rest',
    (4, 4),
    () => sized(
      240,
      97,
      MacOs9Dialog(
        title: const Text('Options'),
        actions: answers,
        child: const Text('Save the changes?'),
      ),
    ),
  );
  part(
    'alert.rest',
    (4, 4),
    () => MacOs9Alert(
      message: const Text('Delete the three notes?'),
      actions: answers,
    ),
  );

  part('progress.some', (
    4,
    4,
  ), () => sized(188, 14, const MacOs9ProgressBar(value: 68 / 184)));
  part('progress.unknown', (
    4,
    4,
  ), () => sized(188, 14, const MacOs9ProgressBar(value: null)));
  for (final (name, states) in [('rest', null), ('pressed', pressed)]) {
    part(
      'slider.$name',
      (4, 4),
      () => sized(
        96,
        24,
        MacOs9Slider(
          value: .5,
          divisions: 4,
          onChanged: (_) {},
          statesController: states == null ? null : _states(states),
        ),
      ),
    );
  }
  part('help.rest', (4, 4), () => MacOs9HelpButton(onPressed: press));
  part('help.off', (4, 4), () => const MacOs9HelpButton(onPressed: null));
  part('divider.rest', (4, 4), () => sized(60, 2, const MacOs9Divider()));
  part(
    'balloon.rest',
    (4, 4),
    () => MacOs9Tooltip(
      message: 'Stops the timer.',
      child: sized(40, 20, const ColoredBox(color: Color(0xFF888888))),
    ),
    act: (tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(const Offset(20, 14));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    },
  );
  for (final (name, focuses) in [('rest', false), ('focus', true)]) {
    part(
      'date.$name',
      (2, 2),
      () => sized(
        124,
        25,
        MacOs9DateField(
          value: DateTime(2026, 12, 31),
          onChanged: (_) {},
          autofocus: focuses,
        ),
      ),
    );
  }
  for (final (name, isOpen) in [('closed', false), ('open', true)]) {
    part(
      'disclosure.$name',
      (4, 4),
      () => MacOs9Disclosure(
        label: const Text('More Options'),
        initiallyExpanded: isOpen,
        child: const SizedBox(),
      ),
    );
  }

  test('every drawing is compared', () {
    expect(drawn, drawings.keys.toSet());
  });
}

// A scroll bar for a view of 121 pixels.
class _Bar extends StatefulWidget {
  const _Bar({required this.offset, required this.length, required this.axis});

  final int offset, length;
  final Axis axis;

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final vertical = widget.axis == Axis.vertical;
    final controller = _controller ??= ScrollController(
      initialScrollOffset: grid.size(widget.offset),
    );
    final view = SizedBox(
      width: grid.size(vertical ? 10 : 121),
      height: grid.size(vertical ? 121 : 10),
      child: SingleChildScrollView(
        controller: controller,
        scrollDirection: widget.axis,
        child: SizedBox(
          width: vertical ? null : grid.size(widget.length),
          height: vertical ? grid.size(widget.length) : null,
        ),
      ),
    );
    final bar = SizedBox(
      width: vertical ? null : grid.size(121),
      height: vertical ? grid.size(121) : null,
      child: MacOs9Scrollbar(controller: controller, axis: widget.axis),
    );
    return Flex(
      direction: vertical ? Axis.horizontal : Axis.vertical,
      mainAxisSize: MainAxisSize.min,
      children: [bar, view],
    );
  }
}
