// Each part in each state is drawn and compared, pixel by pixel, with the
// drawing in drawings.dart.

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:mac_os_x_ui/src/parts/menu_surface.dart';

import 'app.dart';
import 'drawings.dart';

final GlobalKey _picture = GlobalKey();

// Where the part begins, with room for its shadow.
const double _at = 8;

/// Draws [part] at [ratio] device pixels and reads the area [of] the window, the
/// mean of the device pixels of each pixel: red, green and blue.
Future<List<List<(int, int, int)>>> _draw(
  WidgetTester tester,
  Widget part,
  Rect of, {
  double ratio = 1,
  Future<void> Function(WidgetTester tester)? act,
}) async {
  tester.view
    ..physicalSize = const Size(400, 300) * ratio
    ..devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    RepaintBoundary(
      key: _picture,
      child: app(
        MacOsXGround(
          child: SizedBox.expand(
            child: Padding(
              padding: const EdgeInsets.all(_at),
              child: Align(alignment: Alignment.topLeft, child: part),
            ),
          ),
        ),
        // The default button stands still, half light.
        reduceMotion: true,
      ),
    ),
  );
  await tester.pump();
  if (act != null) {
    await act(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
  final boundary =
      _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: ratio);
  final bytes = (await tester.runAsync(image.toByteData))!;
  final wide = image.width, block = ratio.round();
  image.dispose();
  int mean(int x, int y, int part) {
    var sum = 0;
    for (var j = 0; j < block; j++) {
      for (var i = 0; i < block; i++) {
        sum += bytes.getUint8(
          ((y * block + j) * wide + x * block + i) * 4 + part,
        );
      }
    }
    return (sum / (block * block)).round();
  }

  return [
    for (var y = of.top.toInt(); y < of.bottom; y++)
      [
        for (var x = of.left.toInt(); x < of.right; x++)
          (mean(x, y, 0), mean(x, y, 1), mean(x, y, 2)),
      ],
  ];
}

String _letters((int, int, int) color) => [
  for (final part in [color.$1, color.$2, color.$3])
    (part / 17).round().toRadixString(16),
].join();

/// How many pixels of [drawn] differ from the drawing [name] by more than
/// [within] of 255.
int _off(List<List<(int, int, int)>> drawn, String name, {int within = 14}) {
  final drawing = drawings[name];
  final now = [for (final row in drawn) row.map(_letters).join()];
  expect(
    drawing,
    isNotNull,
    reason: 'There is no drawing of $name. It is now\n${now.join('\n')}',
  );
  expect(drawing!.length, drawn.length);
  var off = 0;
  for (final (y, row) in drawn.indexed) {
    expect(drawing[y].length, row.length * 3);
    for (final (x, color) in row.indexed) {
      final has = [color.$1, color.$2, color.$3];
      for (var i = 0; i < 3; i++) {
        final is_ = int.parse(drawing[y][x * 3 + i], radix: 16) * 17;
        if ((has[i] - is_).abs() > within) {
          off++;
          break;
        }
      }
    }
  }
  return off;
}

// But for how the numbers are rounded.
void _expectAlike(
  List<List<(int, int, int)>> drawn,
  List<List<(int, int, int)>> other,
) {
  for (final (y, row) in drawn.indexed) {
    for (final (x, (r, g, b)) in row.indexed) {
      final (r1, g1, b1) = other[y][x];
      final off = [r - r1, g - g1, b - b1].map((part) => part.abs());
      expect(off, everyElement(lessThanOrEqualTo(6)), reason: 'at $x, $y');
    }
  }
}

Future<void> _hold(WidgetTester tester, Offset at) async {
  final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  addTearDown(mouse.cancel);
}

Future<void> _focus(WidgetTester tester) =>
    tester.sendKeyEvent(LogicalKeyboardKey.tab);

typedef _Case = ({
  Widget part,
  Rect of,
  Future<void> Function(WidgetTester tester)? act,
});

void main() {
  Future<void> press(WidgetTester tester) =>
      _hold(tester, const Offset(_at + 6, _at + 6));

  Widget button({bool isDefault = false, bool enabled = true}) => SizedBox(
    width: 90,
    child: MacOsXButton(
      isDefault: isDefault,
      onPressed: enabled ? () {} : null,
      child: const SizedBox(),
    ),
  );
  Widget box(bool? value, {bool enabled = true}) => MacOsXCheckbox(
    value: value,
    tristate: true,
    onChanged: enabled ? (_) {} : null,
  );
  Widget radio({required bool chosen, bool enabled = true}) => MacOsXRadio<int>(
    value: 1,
    groupValue: chosen ? 1 : 0,
    onChanged: enabled ? (_) {} : null,
  );
  Widget select({bool enabled = true}) => SizedBox(
    width: 120,
    child: MacOsXSelect<int>(
      items: const [MacOsXSelectItem(value: 1, label: '')],
      value: 1,
      onChanged: enabled ? (_) {} : null,
    ),
  );
  Widget field({bool enabled = true}) =>
      SizedBox(width: 80, child: MacOsXTextField(enabled: enabled));
  final number = SizedBox(
    width: 80,
    child: MacOsXNumberField(value: null, onChanged: (_) {}),
  );
  final slider = SizedBox(
    width: 97,
    child: MacOsXSlider(value: 0, divisions: 4, onChanged: (_) {}),
  );
  final tabs = SizedBox(
    width: 200,
    height: 60,
    child: MacOsXTabs(
      tabs: const [
        MacOsXTab(label: ' '),
        MacOsXTab(label: ' '),
      ],
      selectedIndex: 0,
      onChanged: (_) {},
      child: const SizedBox(),
    ),
  );

  Widget row(Set<WidgetState> states, {bool isSubmenu = false}) =>
      MacOsXMenuRow(
        label: '',
        isChecked: true,
        isSubmenu: isSubmenu,
        states: states,
      );
  final menu = MacOsXMenuSurface(
    minWidth: 50,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(const {}, isSubmenu: true),
        row(const {WidgetState.hovered}, isSubmenu: true),
        row(const {WidgetState.disabled}),
      ],
    ),
  );
  final bar = SizedBox(
    width: 60,
    child: MacOsXMenuBar(
      menus: [
        MacOsXMenuEntry(
          label: '',
          children: [MacOsXMenuEntry(label: '', onPressed: () {})],
        ),
      ],
    ),
  );
  // Taller than its frame, and wider, so that it has both bars.
  final table = SizedBox(
    width: 100,
    height: 120,
    child: MacOsXTable<int>(
      columns: [
        MacOsXTableColumn(label: '', textOf: (_) => '', width: 30),
        MacOsXTableColumn(label: '', textOf: (_) => '', width: 80),
      ],
      rows: const [0, 1, 2, 3, 4, 5, 6, 7],
      selected: const {1},
      onSelected: (_) {},
      sortColumn: 0,
      onSort: (_, _) {},
    ),
  );
  const head0 = Rect.fromLTWH(_at - 1, _at - 1, 50, 24);
  const down0 = Rect.fromLTWH(_at + 80, _at + 14, 20, 90);
  const across0 = Rect.fromLTWH(_at, _at + 100, 88, 20);

  Widget window({bool? isActive}) => SizedBox(
    width: 160,
    height: 110,
    child: MacOsXWindow(
      title: const SizedBox(),
      isActive: isActive,
      onClose: () {},
      onMinimize: () {},
      place: Rect.zero,
      onPlaceChanged: (_) {},
      toolbar: MacOsXToolbar(
        items: [
          const MacOsXToolbarItem.divider(),
          MacOsXToolbarItem(
            label: '',
            icon: const MacOsXIcon(MacOsXIcons.home),
            onPressed: () {},
          ),
        ],
      ),
      child: const SizedBox.expand(),
    ),
  );
  final segments = MacOsXSegmentedControl<int>(
    segments: [
      for (final (value, sign) in const [
        (0, MacOsXIcons.pictureView),
        (1, MacOsXIcons.listView),
        (2, MacOsXIcons.columnView),
      ])
        MacOsXSegment(
          value: value,
          semanticLabel: '$value',
          child: MacOsXIcon(sign),
        ),
    ],
    selected: 1,
    onChanged: (_) {},
  );
  final round = MacOsXIconButton(
    semanticLabel: 'Back',
    onPressed: () {},
    child: const MacOsXIcon(MacOsXIcons.back),
  );
  const disclosure = MacOsXDisclosure(title: SizedBox(), child: SizedBox());
  Widget drawer({bool isAtStart = false}) => SizedBox(
    width: 384,
    height: 110,
    child: MacOsXDrawer(
      isOpen: true,
      width: 24,
      isAtStart: isAtStart,
      window: const MacOsXWindow(title: SizedBox(), child: SizedBox.expand()),
      child: const SizedBox.expand(),
    ),
  );
  final listed = SizedBox(
    width: 160,
    height: 150,
    child: MacOsXWindow(
      title: const SizedBox(),
      place: Rect.zero,
      onPlaceChanged: (_) {},
      child: MacOsXList<int>(
        items: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        labelOf: (_) => '',
        selected: const {1},
        onSelected: (_) {},
        isFramed: false,
      ),
    ),
  );
  const note = MacOsXTooltip(
    message: ' ',
    child: SizedBox(width: 40, height: 20),
  );
  Future<void> hover(WidgetTester tester, Offset at) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: at);
    addTearDown(mouse.removePointer);
  }

  // Its start with two of the round buttons, the line of dots and a picture.
  const window0 = Rect.fromLTWH(_at - 8, _at - 4, 76, 90);
  const window1 = Rect.fromLTWH(_at + 124, _at - 4, 46, 30);
  const window2 = Rect.fromLTWH(_at + 138, _at + 88, 32, 40);
  const gems0 = Rect.fromLTWH(_at + 4, _at, 70, 22);

  // Its left end, with the shadow under it.
  const button0 = Rect.fromLTWH(_at - 4, _at - 4, 22, 30);
  const mark0 = Rect.fromLTWH(_at - 4, _at - 4, 24, 24);
  const arrows0 = Rect.fromLTWH(_at + 64, _at - 2, 20, 28);
  const knob0 = Rect.fromLTWH(_at - 2, _at - 2, 24, 30);
  final cases = <String, _Case>{
    'the ground': (
      part: const SizedBox(),
      of: const Rect.fromLTWH(0, 0, 2, 8),
      act: null,
    ),
    'button': (part: button(), of: button0, act: null),
    'button, pressed': (part: button(), of: button0, act: press),
    'button, off': (part: button(enabled: false), of: button0, act: null),
    'button, with the focus': (part: button(), of: button0, act: _focus),
    'default button': (part: button(isDefault: true), of: button0, act: null),
    'default button, pressed': (
      part: button(isDefault: true),
      of: button0,
      act: press,
    ),
    'checkbox': (part: box(false), of: mark0, act: null),
    'checkbox, pressed': (part: box(false), of: mark0, act: press),
    'checkbox, with the focus': (part: box(false), of: mark0, act: _focus),
    'checkbox, checked': (part: box(true), of: mark0, act: null),
    'checkbox, checked and pressed': (part: box(true), of: mark0, act: press),
    'checkbox, checked and off': (
      part: box(true, enabled: false),
      of: mark0,
      act: null,
    ),
    'checkbox, partly checked': (part: box(null), of: mark0, act: null),
    'radio button': (part: radio(chosen: false), of: mark0, act: null),
    'radio button, pressed': (
      part: radio(chosen: false),
      of: mark0,
      act: press,
    ),
    'radio button, chosen': (part: radio(chosen: true), of: mark0, act: null),
    'radio button, chosen and pressed': (
      part: radio(chosen: true),
      of: mark0,
      act: press,
    ),
    'radio button, chosen and off': (
      part: radio(chosen: true, enabled: false),
      of: mark0,
      act: null,
    ),
    'pop-up button, its start': (part: select(), of: button0, act: null),
    'pop-up button, its end': (
      part: select(),
      of: const Rect.fromLTWH(_at + 94, _at - 4, 32, 30),
      act: null,
    ),
    'pop-up button, its end when off': (
      part: select(enabled: false),
      of: const Rect.fromLTWH(_at + 94, _at - 4, 32, 30),
      act: null,
    ),
    'text field': (part: field(), of: button0, act: null),
    'text field, off': (part: field(enabled: false), of: button0, act: null),
    'text field, with the focus': (part: field(), of: button0, act: _focus),
    'little arrows': (part: number, of: arrows0, act: null),
    'little arrows, up': (
      part: number,
      of: arrows0,
      act: (tester) => _hold(tester, const Offset(_at + 74, _at + 6)),
    ),
    'little arrows, down': (
      part: number,
      of: arrows0,
      act: (tester) => _hold(tester, const Offset(_at + 74, _at + 17)),
    ),
    'slider': (part: slider, of: knob0, act: null),
    'slider, pressed': (
      part: slider,
      of: knob0,
      act: (tester) => _hold(tester, const Offset(_at + 9, _at + 6)),
    ),
    'menu': (
      part: menu,
      of: const Rect.fromLTWH(_at - 8, _at - 8, 68, 88),
      act: null,
    ),
    'menu bar, with an open menu': (
      part: bar,
      of: const Rect.fromLTWH(_at - 4, _at - 4, 50, 34),
      act: (tester) => _hold(tester, const Offset(_at + 16, _at + 10)),
    ),
    'table, its head': (part: table, of: head0, act: null),
    'table, its head pressed': (
      part: table,
      of: head0,
      act: (tester) => _hold(tester, const Offset(_at + 10, _at + 10)),
    ),
    'table, its other head pressed': (
      part: table,
      of: head0,
      act: (tester) => _hold(tester, const Offset(_at + 44, _at + 10)),
    ),
    'table, its rows': (
      part: table,
      of: const Rect.fromLTWH(_at - 1, _at + 32, 10, 24),
      act: null,
    ),
    'scroll bar': (part: table, of: down0, act: null),
    'scroll bar, pressed': (
      part: table,
      of: down0,
      act: (tester) async {
        await _hold(tester, const Offset(_at + 92, _at + 98));
        await tester.pump();
      },
    ),
    'scroll bar, sideways': (part: table, of: across0, act: null),
    'scroll bar with nothing to scroll': (
      part: SizedBox(
        width: 60,
        height: 60,
        child: MacOsXScrollArea(
          alwaysShown: true,
          child: ListView(children: const [SizedBox(height: 20)]),
        ),
      ),
      of: const Rect.fromLTWH(_at + 44, _at - 1, 17, 62),
      act: null,
    ),
    'progress bar': (
      part: const SizedBox(width: 60, child: MacOsXProgressBar(value: .5)),
      of: const Rect.fromLTWH(_at - 2, _at - 2, 64, 16),
      act: null,
    ),
    'progress bar without a value': (
      part: const SizedBox(width: 60, child: MacOsXProgressBar()),
      of: const Rect.fromLTWH(_at - 2, _at - 2, 64, 16),
      act: null,
    ),
    'tabs and the corner of their page': (
      part: tabs,
      of: const Rect.fromLTWH(_at + 70, _at - 2, 60, 38),
      act: null,
    ),
    'window, its start': (part: window(), of: window0, act: null),
    'window, its end': (part: window(), of: window1, act: null),
    'window, its corner': (part: window(), of: window2, act: null),
    'window behind, its start': (
      part: window(isActive: false),
      of: window0,
      act: null,
    ),
    'window behind, its end': (
      part: window(isActive: false),
      of: window1,
      act: null,
    ),
    'window, its buttons under the pointer': (
      part: window(),
      of: gems0,
      act: (tester) => hover(tester, const Offset(_at + 15, _at + 10)),
    ),
    'window, its first button pressed': (
      part: window(),
      of: gems0,
      act: (tester) => _hold(tester, const Offset(_at + 15, _at + 10)),
    ),
    'window, its pill pressed': (
      part: window(),
      of: window1,
      act: (tester) => _hold(tester, const Offset(_at + 141, _at + 10)),
    ),
    'segments': (
      part: segments,
      of: const Rect.fromLTWH(_at - 3, _at - 3, 76, 28),
      act: null,
    ),
    'segments, one pressed': (
      part: segments,
      of: const Rect.fromLTWH(_at - 3, _at - 3, 76, 28),
      act: press,
    ),
    'round button': (part: round, of: button0, act: null),
    'round button, pressed': (part: round, of: button0, act: press),
    'disclosure': (
      part: disclosure,
      of: const Rect.fromLTWH(_at, _at, 16, 16),
      act: null,
    ),
    'disclosure, open': (
      part: disclosure,
      of: const Rect.fromLTWH(_at, _at, 16, 16),
      act: (tester) => tester.tapAt(
        const Offset(_at + 6, _at + 6),
        kind: PointerDeviceKind.mouse,
      ),
    ),
    'scroll bars, the corner between them': (
      part: table,
      of: const Rect.fromLTWH(_at + 80, _at + 100, 20, 20),
      act: null,
    ),
    'list to the edges of its window': (
      part: listed,
      of: const Rect.fromLTWH(_at, _at + 20, 12, 40),
      act: null,
    ),
    'scroll bar over the corner of a window': (
      part: listed,
      of: const Rect.fromLTWH(_at + 140, _at + 96, 20, 54),
      act: null,
    ),
    // Under the edge of its window.
    'drawer, its top': (
      part: drawer(),
      of: const Rect.fromLTWH(_at + 350, _at + 14, 42, 24),
      act: null,
    ),
    'drawer, its foot': (
      part: drawer(),
      of: const Rect.fromLTWH(_at + 350, _at + 80, 42, 40),
      act: null,
    ),
    'drawer at the start, its top': (
      part: drawer(isAtStart: true),
      of: const Rect.fromLTWH(_at - 8, _at + 14, 42, 24),
      act: null,
    ),
    'help tag': (
      part: note,
      of: const Rect.fromLTWH(_at, _at + 18, 34, 42),
      act: (tester) async {
        await hover(tester, const Offset(_at + 8, _at + 8));
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pump();
      },
    ),
  };

  testWidgets('from right to left it is turned round, but not the tick', (
    tester,
  ) async {
    Widget turned(Widget part) =>
        Directionality(textDirection: TextDirection.rtl, child: part);
    List<List<(int, int, int)>> back(List<List<(int, int, int)>> drawn) => [
      for (final row in drawn) row.reversed.toList(),
    ];
    _expectAlike(
      back(
        await _draw(
          tester,
          turned(select()),
          const Rect.fromLTWH(_at - 6, _at - 4, 32, 30),
        ),
      ),
      await _draw(
        tester,
        select(),
        const Rect.fromLTWH(_at + 94, _at - 4, 32, 30),
      ),
    );
    _expectAlike(
      await _draw(tester, turned(box(true)), mark0),
      await _draw(tester, box(true), mark0),
    );
  }, variant: desktop);

  for (final MapEntry(key: name, value: (:part, :of, :act)) in cases.entries) {
    testWidgets(name, (tester) async {
      expect(_off(await _draw(tester, part, of, act: act), name), 0);
    }, variant: desktop);

    // The mean of the pixels is the same picture, but for the edges.
    for (final ratio in const [2.0, 3.0]) {
      testWidgets('$name at ${ratio.round()} device pixels', (tester) async {
        final drawn = await _draw(tester, part, of, act: act, ratio: ratio);
        expect(
          _off(drawn, name, within: 40),
          lessThanOrEqualTo(of.width * of.height * .02),
        );
      }, variant: desktop);
    }
  }
}
