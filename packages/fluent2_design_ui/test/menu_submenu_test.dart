// A menu in a menu and one choice of several in [Fluent2Menu], opened by a
// control and drawn in place.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/menu_rows.dart'
    show Fluent2MenuLine;
import 'package:fluent2_design_ui/src/fluent2_design/parts/menu_surface.dart';

const _items = [
  Fluent2MenuItem('open', 'Open'),
  Fluent2MenuItem(
    'move',
    'Move to',
    children: [
      Fluent2MenuItem('inbox', 'Inbox'),
      Fluent2MenuItem(
        'more',
        'More',
        divider: true,
        children: [
          Fluent2MenuItem('2026', 'Year 2026'),
          Fluent2MenuItem('2025', 'Year 2025', enabled: false),
        ],
      ),
    ],
  ),
  Fluent2MenuItem('print', 'Print'),
  Fluent2MenuItem(
    'share',
    'Share',
    enabled: false,
    children: [Fluent2MenuItem('mail', 'By mail')],
  ),
];

final List<String?> _chosen = [];

Future<void> _pump(
  WidgetTester tester, {
  bool inPlace = false,
  List<Fluent2MenuItem<String>> items = _items,
  Fluent2Device device = Fluent2Device.web,
  TextDirection direction = TextDirection.ltr,
}) async {
  _chosen.clear();
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(900, 600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      key: UniqueKey(),
      device: device,
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: Align(
        alignment: Alignment.topCenter,
        child: inPlace
            ? Fluent2Menu<String>(items: items, onSelected: _chosen.add)
            : Builder(
                builder: (context) => Fluent2Button(
                  onPressed: () async => _chosen.add(
                    await Fluent2Menu.show<String>(context, items: items),
                  ),
                  child: const Text('Actions'),
                ),
              ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  for (final device in Fluent2Device.values) {
    testWidgets('gives the value chosen in a submenu, ${device.name}', (
      tester,
    ) async {
      await _pump(tester, device: device);
      await _tap(tester, 'Actions');
      await _tap(tester, 'Move to');
      expect(_chosen, isEmpty);
      // More has a line over it there, too.
      final line = tester.getRect(find.byType(Fluent2MenuLine));
      expect(line.top, greaterThan(tester.getRect(find.text('Inbox')).bottom));
      expect(line.bottom, lessThan(tester.getRect(find.text('More')).top));
      await _tap(tester, 'More');
      await _tap(tester, 'Year 2026');
      expect(_chosen, ['2026']);
      for (final gone in ['Open', 'Inbox', 'Year 2026']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
    });
  }

  testWidgets('gives it in place too, and the menu stays', (tester) async {
    await _pump(tester, inPlace: true);
    await _tap(tester, 'Move to');
    await _tap(tester, 'Inbox');
    expect(_chosen, ['inbox']);
    expect(find.text('Inbox'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('what is off does not open or choose', (tester) async {
    await _pump(tester);
    await _tap(tester, 'Actions');
    await _tap(tester, 'Share');
    expect(find.text('By mail'), findsNothing);
    await _tap(tester, 'Move to');
    await _tap(tester, 'More');
    await _tap(tester, 'Year 2025');
    expect(_chosen, isEmpty);
    expect(find.text('Year 2025'), findsOneWidget);
  });

  testWidgets('a submenu opens under the mouse and closes at the next row', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 599));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Move to')));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Print')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Inbox'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    final (into, back) = direction == TextDirection.ltr
        ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
        : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
    testWidgets('works with the keys, ${direction.name}', (tester) async {
      await _pump(tester, direction: direction);
      await _press(tester, LogicalKeyboardKey.tab);
      await _press(tester, LogicalKeyboardKey.enter);
      await _press(tester, LogicalKeyboardKey.keyM);
      await _press(tester, into);
      expect(find.text('Inbox'), findsOneWidget);
      await _press(tester, back);
      expect(find.text('Inbox'), findsNothing);
      // The focus is back on its row, and the arrows go on from there.
      await _press(tester, LogicalKeyboardKey.arrowDown);
      await _press(tester, LogicalKeyboardKey.arrowUp);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Inbox'), findsOneWidget);
      await _press(tester, LogicalKeyboardKey.escape);
      expect(find.text('Inbox'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      await _press(tester, into);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(_chosen, ['inbox']);
    });
  }

  testWidgets('a submenu stands beside its row', (tester) async {
    await _pump(tester);
    await _tap(tester, 'Actions');
    await _tap(tester, 'Move to');
    final sub = tester.getRect(
      find.ancestor(
        of: find.text('Inbox'),
        matching: find.byType(Fluent2MenuSurface),
      ),
    );
    final row = tester.getRect(find.text('Move to'));
    expect(sub.left, greaterThan(row.right));
    expect(
      tester.getCenter(find.text('Inbox')).dy,
      moreOrLessEquals(row.center.dy, epsilon: 6),
    );
  });

  testWidgets('one of several is a radio button to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      inPlace: true,
      items: const [
        Fluent2MenuItem('s', 'Small', checked: false, isRadio: true),
        Fluent2MenuItem('l', 'Large', checked: true, isRadio: true),
        Fluent2MenuItem('b', 'Status bar', checked: true),
      ],
    );
    expect(
      tester.getSemantics(find.text('Large')),
      isSemantics(
        label: 'Large',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Small')),
      isSemantics(
        label: 'Small',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: false,
      ),
    );
    expect(
      tester.getSemantics(find.text('Status bar')),
      isSemantics(label: 'Status bar', isInMutuallyExclusiveGroup: false),
    );
    handle.dispose();
  });
}
