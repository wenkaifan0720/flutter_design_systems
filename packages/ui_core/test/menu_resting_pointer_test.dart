// A mouse that rests where a menu opens or scrolls by a key: the highlight stays with the keys until the mouse moves.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

final Map<String, Set<WidgetState>> _states = {};

List<String> get _lit => [
  for (final MapEntry(:key, :value) in _states.entries)
    if (value.contains(WidgetState.hovered) ||
        value.contains(WidgetState.focused))
      key,
];

// A menu of rows 44 high under a title 44 high, at the top left.
Widget _menu(List<RawMenuEntry> entries, {bool follow = true}) => Align(
  alignment: Alignment.topLeft,
  child: RawMenuBar(
    menus: [RawMenuEntry(label: 'File', children: entries)],
    highlightFollowsPointer: follow,
    itemBuilder: (context, entry, level, states) {
      if (level == RawMenuLevel.menu) _states[entry.label] = states;
      return SizedBox(width: 160, height: 44, child: Text(entry.label));
    },
    surfaceBuilder: (context, info, items) => SizedBox(
      width: 160,
      height: 132,
      child: SingleChildScrollView(child: Column(children: items)),
    ),
  ),
);

Future<TestGesture> _mouseAt(WidgetTester tester, Offset place) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: place);
  await tester.pump();
  return mouse;
}

Future<void> _keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
}

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: child,
);

void main() {
  setUp(_states.clear);

  List<RawMenuEntry> rows(int count) => [
    for (var i = 1; i <= count; i++)
      RawMenuEntry(label: 'Row $i', onPressed: () {}),
  ];

  for (final follow in [true, false]) {
    final how = follow ? '' : ', the hover by itself';
    testWidgets('opened by a key, the menu starts on its first row$how', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_menu(rows(3), follow: follow)));
      // Over the place of the second row.
      final mouse = await _mouseAt(tester, const Offset(80, 110));
      await _keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.enter]);
      final first = Focus.of(tester.element(find.text('Row 1')));
      expect(first.hasPrimaryFocus, isTrue);
      if (!follow) return;
      expect(_lit, ['Row 1']);

      await mouse.moveBy(const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(_lit, ['Row 2']);
    });

    testWidgets('a submenu waits for the mouse to move$how', (tester) async {
      await tester.pumpWidget(
        _app(
          _menu([
            ...rows(1),
            RawMenuEntry(
              label: 'More',
              children: [RawMenuEntry(label: 'Inner', onPressed: () {})],
            ),
          ], follow: follow),
        ),
      );
      final mouse = await _mouseAt(tester, const Offset(80, 110));
      await _keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.enter]);
      expect(find.text('Inner'), findsNothing);

      await mouse.moveBy(const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(find.text('Inner'), findsOneWidget);
    });
  }

  testWidgets('rows that a key scrolls under the mouse stay unlit', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_menu(rows(12))));
    await _mouseAt(tester, const Offset(80, 110));
    await _keys(tester, [LogicalKeyboardKey.tab, LogicalKeyboardKey.enter]);
    for (var i = 2; i <= 12; i++) {
      await _keys(tester, [LogicalKeyboardKey.arrowDown]);
      expect(_lit, ['Row $i']);
    }
  });
}
