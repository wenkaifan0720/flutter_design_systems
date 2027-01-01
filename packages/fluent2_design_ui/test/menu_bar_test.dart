// The menus of an app in a row, and the menus that open from it: on Windows
// with WinUI's sizes (MenuBar, MenuFlyoutItem, RadioMenuFlyoutItem).
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/menu/menu.dart'
    show Fluent2MenuRowSurface;
import 'package:fluent2_design_ui/src/fluent2_design/parts/key_tip.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/menu_surface.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/windows.dart'
    show Fluent2WinColors;

final List<String> _did = [];

RawMenuEntry _entry(
  String label, {
  String? shortcut,
  bool? checked,
  bool isRadio = false,
  List<RawMenuEntry>? children,
}) => RawMenuEntry(
  label: label,
  shortcut: shortcut,
  checked: checked,
  isRadio: isRadio,
  children: children,
  onPressed: children == null ? () => _did.add(label) : null,
);

List<RawMenuEntry> get _menus => [
  RawMenuEntry(
    label: 'File',
    accessKey: 'F',
    children: [
      _entry('New', children: [_entry('Plain text'), _entry('Rich text')]),
      _entry('Save', shortcut: 'Ctrl+S'),
      const RawMenuEntry.divider(),
      _entry('Exit'),
    ],
  ),
  RawMenuEntry(
    label: 'View',
    children: [
      _entry('Small', checked: false, isRadio: true),
      _entry('Large', checked: true, isRadio: true),
      const RawMenuEntry.divider(),
      _entry('Status bar', checked: true),
      const RawMenuEntry(label: 'Full screen'),
    ],
  ),
  const RawMenuEntry(label: 'Help'),
];

Future<void> _pump(
  WidgetTester tester, {
  Fluent2Device device = Fluent2Device.windows,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  List<RawMenuEntry>? menus,
  Size window = const Size(1000, 600),
  double scale = 1,
  Fluent2Style? style,
  Fluent2ComponentThemes components = const Fluent2ComponentThemes(),
}) async {
  _did.clear();
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      home: Builder(
        builder: (context) => Fluent2Theme(
          data: context.fluent2Theme.copyWith(components: components),
          child: Directionality(
            textDirection: direction,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Fluent2MenuBar(menus: menus ?? _menus, style: style),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(900, 590));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _open(WidgetTester tester, String name) async {
  await tester.tap(find.text(name), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

/// The box of a name in the bar or of a row's background.
Finder _face(String label) => find
    .ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (w) => w is Container && w.decoration is BoxDecoration,
      ),
    )
    .first;

/// Where that background is drawn, without the room round it.
Rect _fill(WidgetTester tester, String label) => tester.getRect(
  find
      .descendant(
        of: _face(label),
        matching: find.byType(DecoratedBox),
        matchRoot: true,
      )
      .first,
);

Color? _fillOf(WidgetTester tester, String label) =>
    (tester.widget<Container>(_face(label)).decoration! as BoxDecoration).color;

Color? _ink(WidgetTester tester, String label) => tester
    .renderObject<RenderParagraph>(
      find.descendant(of: find.text(label), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

/// The panel of the menu that [row] is in; the one round it is an ancestor too.
Finder _panel(String row) => find
    .ancestor(of: find.text(row), matching: find.byType(Fluent2MenuSurface))
    .first;

Fluent2MenuRowSurface _row(WidgetTester tester, String label) => tester.widget(
  find.ancestor(
    of: find.text(label),
    matching: find.byType(Fluent2MenuRowSurface),
  ),
);

void main() {
  testWidgets('has the sizes of Windows', (tester) async {
    await _pump(tester);
    expect(tester.getSize(find.byType(Fluent2MenuBar)).height, 40);
    final file = tester.getRect(_face('File'));
    expect(file.topLeft, const Offset(4, 4));
    expect(file.height, 32);
    expect(tester.getRect(find.text('File')).left, file.left + 10);
    expect(tester.getRect(_face('View')).left, file.right + 8);

    await _open(tester, 'File');
    final menu = tester.getRect(_panel('Save'));
    expect(menu.topLeft, file.bottomLeft);
    final save = _fill(tester, 'Save');
    expect(save.height, 28);
    expect(save.left, menu.left + 1 + 4);
    expect(save.right, menu.right - 1 - 4);
    expect(tester.getRect(find.text('Save')).left, save.left + 11);
    expect(save.top - _fill(tester, 'New').top, 32);
    // A line of 1 with 1 over and under it.
    expect(_fill(tester, 'Exit').top - save.top, 32 + 3);

    await tester.tap(find.text('New'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    final sub = tester.getRect(_panel('Plain text'));
    expect(menu.right - sub.left, 4);
  });

  testWidgets('a submenu covers the edge of its menu right to left', (
    tester,
  ) async {
    await _pump(tester, direction: TextDirection.rtl);
    final file = tester.getRect(_face('File'));
    expect(file.topRight, const Offset(996, 4));
    await _open(tester, 'File');
    await _open(tester, 'New');
    final menu = tester.getRect(_panel('Save'));
    expect(menu.topRight, file.bottomRight);
    expect(tester.getRect(_panel('Plain text')).right - menu.left, 4);
  });

  testWidgets('a narrow menu is 96 wide and a wide one 456 at most', (
    tester,
  ) async {
    Future<double> width(String label) async {
      await tester.pumpWidget(
        Fluent2App(
          key: UniqueKey(),
          device: Fluent2Device.windows,
          home: Align(
            alignment: Alignment.topLeft,
            child: Fluent2MenuBar(
              menus: [
                RawMenuEntry(label: 'File', children: [_entry(label)]),
              ],
            ),
          ),
        ),
      );
      await _open(tester, 'File');
      return tester.getSize(_panel(label)).width;
    }

    expect(await width('Go'), 96);
    expect(await width('A long name ' * 20), 456);
  });

  testWidgets('the mouse opens a menu as it goes down and moves on to the '
      'next one', (tester) async {
    await _pump(tester);
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.text('View')));
    await tester.pumpAndSettle();
    expect(find.text('Large'), findsNothing);
    await mouse.moveTo(tester.getCenter(find.text('File')));
    await mouse.down(tester.getCenter(find.text('File')));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);

    await mouse.moveTo(tester.getCenter(find.text('View')));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
    expect(find.text('Large'), findsOneWidget);
    // Nothing opens from a name without a menu.
    await mouse.moveTo(tester.getCenter(find.text('Help')));
    await tester.pumpAndSettle();
    expect(_did, isEmpty);

    await mouse.moveTo(tester.getCenter(find.text('View')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Small'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_did, ['Small']);
    expect(find.text('Large'), findsNothing);
  });

  testWidgets('a submenu opens under the mouse and its command closes all', (
    tester,
  ) async {
    await _pump(tester);
    final mouse = await _mouse(tester);
    await _open(tester, 'File');
    await mouse.moveTo(tester.getCenter(find.text('New')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Rich text'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Rich text')));
    await tester.pumpAndSettle();
    await mouse.down(tester.getCenter(find.text('Rich text')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_did, ['Rich text']);
    expect(find.text('New'), findsNothing);
  });

  testWidgets('works with the keys', (tester) async {
    await _pump(tester);
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.tab);
    expect(
      find.descendant(
        of: find.byType(Fluent2MenuBar),
        matching: find.byType(Fluent2FocusRing),
      ),
      findsOneWidget,
    );
    await press(LogicalKeyboardKey.arrowDown);
    expect(find.text('Save'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowRight);
    expect(find.text('Plain text'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowLeft);
    expect(find.text('Plain text'), findsNothing);
    expect(find.text('Save'), findsOneWidget);
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.arrowRight);
    expect(find.text('Large'), findsOneWidget);
    await press(LogicalKeyboardKey.escape);
    expect(find.text('Large'), findsNothing);
    await press(LogicalKeyboardKey.enter);
    await press(LogicalKeyboardKey.keyL);
    await press(LogicalKeyboardKey.enter);
    expect(_did, ['Large']);
  });

  testWidgets('Alt and its letter open a menu on Windows', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await _pump(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final direction in TextDirection.values) {
    testWidgets('the letters are shown with Alt, those of the open menu alone, '
        '${direction.name}', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      RawMenuEntry keyed(
        String label, [
        List<RawMenuEntry>? menu,
        bool on = true,
      ]) => RawMenuEntry(
        label: label,
        accessKey: label[0].toLowerCase(),
        onPressed: menu == null && on ? () {} : null,
        children: menu,
      );
      await _pump(
        tester,
        direction: direction,
        menus: [
          keyed('File', [
            keyed('New', [keyed('Plain text')]),
            keyed('Save'),
            keyed('Close', null, false),
          ]),
          keyed('Edit', [keyed('Undo')]),
          _entry('Help'),
        ],
      );
      final ltr = direction == TextDirection.ltr;
      // The background of the letter on the name or the row.
      Rect tip(String letter) => tester.getRect(
        find.ancestor(
          of: find.text(letter),
          matching: find.byWidgetPredicate(
            (w) => w is ColoredBox && w.color == const Color(0xFF767676),
          ),
        ),
      );
      Rect holder(String label) => tester.getRect(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(Fluent2KeyTip),
            )
            .first,
      );
      Set<String> shown() => {
        for (final letter in 'CEFHNPSU'.split(''))
          if (find.text(letter).evaluate().isNotEmpty) letter,
      };
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      expect(shown(), isEmpty);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(shown(), {'F', 'E'});
      expect(_ink(tester, 'F'), const Color(0xFFFFFFFF));
      // 12 on 16 with 4 round it, 1 under the middle of the name.
      expect(tip('F').height, 24);
      expect(tip('F').top, holder('File').bottom + 1);
      expect(tip('F').center.dx, holder('File').center.dx);

      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await press(LogicalKeyboardKey.keyF);
      // At the window's edge there is no room before the menu.
      expect(shown(), {'N', 'S'});
      expect(tip('S').center.dy, holder('Save').center.dy);
      if (ltr) {
        expect(tip('S').left, holder('Save').right + 1);
      } else {
        expect(tip('S').right, holder('Save').left - 1);
      }

      await press(LogicalKeyboardKey.keyN);
      expect(shown(), {'P'});
      if (ltr) {
        expect(tip('P').left, holder('Plain text').right + 1);
      } else {
        expect(tip('P').right, holder('Plain text').left - 1);
      }
      await press(LogicalKeyboardKey.escape);
      expect(shown(), {'N', 'S'});
      await press(LogicalKeyboardKey.escape);
      expect(shown(), {'F', 'E'});

      await press(LogicalKeyboardKey.keyE);
      expect(shown(), {'U'});
      if (ltr) {
        expect(tip('U').right, holder('Undo').left - 1);
      } else {
        expect(tip('U').left, holder('Undo').right + 1);
      }
      await press(LogicalKeyboardKey.keyU);
      expect(shown(), isEmpty);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the letters stay in the window', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await _pump(tester, window: const Size(1000, 40));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('F')).bottom, 35);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the one chosen has a dot on Windows, another entry that is on '
      'a check mark', (tester) async {
    await _pump(tester);
    await _open(tester, 'View');
    final dot = find.descendant(
      of: find.byWidget(_row(tester, 'Large')),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(tester.getSize(dot), const Size(6, 6));
    final check = find.descendant(
      of: find.byWidget(_row(tester, 'Status bar')),
      matching: find.byIcon(Fluent2Icons.checkmark16),
    );
    expect(tester.getSize(check), const Size(12, 12));
    expect(tester.getCenter(dot).dx, tester.getCenter(check).dx);
    // All words start 28 after the signs, also where there is no sign.
    for (final name in ['Small', 'Large', 'Status bar', 'Full screen']) {
      expect(
        tester.getRect(find.text(name)).left,
        _fill(tester, name).left + 11 + 28,
        reason: name,
      );
      // The sign alone says which is on.
      expect(_fillOf(tester, name), _fillOf(tester, 'Small'), reason: name);
    }
  });

  for (final device in [Fluent2Device.web, Fluent2Device.mobile]) {
    testWidgets('the one chosen has a check mark, ${device.name}', (
      tester,
    ) async {
      await _pump(tester, device: device);
      await _open(tester, 'View');
      for (final name in ['Large', 'Status bar']) {
        expect(
          find.descendant(
            of: find.byWidget(_row(tester, name)),
            matching: find.byType(Icon),
          ),
          findsOneWidget,
          reason: name,
        );
      }
      expect(
        find.descendant(
          of: find.byWidget(_row(tester, 'Small')),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('the words keep their colour on Windows, ${brightness.name}', (
      tester,
    ) async {
      await _pump(tester, brightness: brightness);
      final colors = Fluent2WinColors.of(
        tester.element(find.byType(Fluent2MenuBar)).fluent2Theme,
      );
      final mouse = await _mouse(tester);
      expect(_ink(tester, 'File'), colors.textFillColorPrimary);
      expect(_ink(tester, 'Help'), colors.textFillColorDisabled);
      expect(_fillOf(tester, 'File')?.a, 0);
      await mouse.moveTo(tester.getCenter(find.text('File')));
      await tester.pumpAndSettle();
      expect(_ink(tester, 'File'), colors.textFillColorPrimary);
      expect(_fillOf(tester, 'File'), colors.subtleFillColorSecondary);
      await mouse.down(tester.getCenter(find.text('File')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(_ink(tester, 'File'), colors.textFillColorPrimary);
      expect(_fillOf(tester, 'File'), colors.subtleFillColorTertiary);

      await mouse.moveTo(tester.getCenter(find.text('Save')));
      await tester.pumpAndSettle();
      expect(_ink(tester, 'Save'), colors.textFillColorPrimary);
      expect(_ink(tester, 'Ctrl+S'), colors.textFillColorSecondary);
      expect(_fillOf(tester, 'Save'), colors.subtleFillColorSecondary);
    });
  }

  testWidgets(
    'a phone draws no line round a menu, whose rows reach its sides',
    (tester) async {
      await _pump(
        tester,
        device: Fluent2Device.mobile,
        brightness: Brightness.dark,
      );
      await _open(tester, 'File');
      final panel = tester.getRect(_panel('Save'));
      final row = tester.getRect(_face('Save'));
      expect((row.left, row.right), (panel.left, panel.right));
      final theme = tester.element(find.byType(Fluent2MenuBar)).fluent2Theme;
      expect(
        find.descendant(
          of: _panel('Save'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                switch (w.decoration) {
                  BoxDecoration(:final Border border) =>
                    border.top.color == theme.colors.neutralStroke2,
                  ShapeDecoration(:final OutlinedBorder shape) =>
                    shape.side.color == theme.colors.neutralStroke2,
                  _ => false,
                },
          ),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('goes on in a second line in a narrow window and with large '
      'text', (tester) async {
    for (final device in Fluent2Device.values) {
      await _pump(
        tester,
        device: device,
        window: const Size(150, 600),
        scale: 2,
      );
      final bar = tester.getRect(find.byType(Fluent2MenuBar));
      for (final name in ['File', 'View', 'Help']) {
        final face = tester.getRect(_face(name));
        expect(bar.contains(face.topLeft), isTrue, reason: name);
        expect(face.right, lessThanOrEqualTo(150), reason: name);
      }
      expect(
        tester.getRect(_face('Help')).top,
        greaterThan(tester.getRect(_face('File')).top),
      );
      expect(tester.takeException(), isNull, reason: device.name);
    }
  });

  testWidgets('takes a style from the theme and one of its own', (
    tester,
  ) async {
    const red = Color(0xFFAA0000), blue = Color(0xFF0000AA);
    Color? around() => tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(Fluent2Styled),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .map(
          (d) => switch (d) {
            BoxDecoration(:final color) => color,
            ShapeDecoration(:final color) => color,
            _ => null,
          },
        )
        .where((color) => color == red || color == blue)
        .firstOrNull;
    await _pump(
      tester,
      components: const Fluent2ComponentThemes(
        menuBar: Fluent2Style(
          backgroundColor: WidgetStatePropertyAll<Color?>(red),
        ),
      ),
    );
    expect(around(), red);
    await _pump(
      tester,
      components: const Fluent2ComponentThemes(
        menuBar: Fluent2Style(
          backgroundColor: WidgetStatePropertyAll<Color?>(red),
        ),
      ),
      style: const Fluent2Style(
        backgroundColor: WidgetStatePropertyAll<Color?>(blue),
      ),
    );
    expect(around(), blue);
  });
}
