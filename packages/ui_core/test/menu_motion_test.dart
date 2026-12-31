// The menus of a split button and a menu bar, and the submenus of a context menu, move as they are told.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget part) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(fontSize: 14, color: Color(0xFF101010)),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Align(alignment: Alignment.topLeft, child: part),
);

const _entries = [
  RawMenuEntry(
    label: 'File',
    children: [
      RawMenuEntry(label: 'New', onPressed: _nothing),
      RawMenuEntry(
        label: 'Share',
        children: [RawMenuEntry(label: 'By mail', onPressed: _nothing)],
      ),
    ],
  ),
];

void _nothing() {}

Widget _surface(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => SizedBox(
  width: 160,
  child: Column(mainAxisSize: MainAxisSize.min, children: items),
);

Widget _split(RawMotion? motion, RawMotion? closeMotion) => RawSplitButton(
  motion: motion,
  closeMotion: closeMotion,
  label: 'Save',
  onPressed: () {},
  actions: [RawSplitAction(label: 'New', onPressed: () {})],
  buttonBuilder: (context, details) => Text(details.part.name),
  itemBuilder: (context, action, states) => Text(action.label),
  surfaceBuilder: _surface,
);

Widget _bar(RawMotion? motion, RawMotion? closeMotion) => RawMenuBar(
  motion: motion,
  closeMotion: closeMotion,
  menus: _entries,
  itemBuilder: (context, entry, level, states) =>
      SizedBox(height: 40, child: Text(entry.label)),
  surfaceBuilder: _surface,
);

Widget _context(RawMotion? motion, RawMotion? closeMotion) => RawContextMenu(
  motion: motion,
  closeMotion: closeMotion,
  menuChildren: _entries.single.children!,
  itemBuilder: (context, entry, level, states) =>
      SizedBox(height: 40, child: Text(entry.label)),
  surfaceBuilder: _surface,
  child: const SizedBox(width: 200, height: 100),
);

const RawMotion _slow = RawMotion.timed(
  duration: Duration(milliseconds: 400),
  curve: Curves.linear,
  exact: true,
);

void main() {
  // For how many frames of 16 ms [words] still shows.
  Future<int> stays(WidgetTester tester, String words) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.text(words).evaluate().isEmpty) return i;
    }
    return 100;
  }

  Future<void> open(WidgetTester tester, String name) async {
    switch (name) {
      case 'a split button':
        await tester.tap(find.text('toggle'));
      case 'a menu bar':
        await tester.tap(find.text('File'));
      default:
        await tester.tapAt(const Offset(50, 50), buttons: kSecondaryButton);
    }
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
  }

  const parts = {
    'a split button': _split,
    'a menu bar': _bar,
    'a context menu': _context,
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name closes in the time of its motion', (tester) async {
      await tester.pumpWidget(_app(part(_slow, null)));
      await open(tester, name);
      await tester.tapAt(const Offset(700, 500));
      expect(await stays(tester, 'New'), inInclusiveRange(20, 26));
    });

    testWidgets('$name closes with its closing motion', (tester) async {
      await tester.pumpWidget(_app(part(_slow, RawMotion.none)));
      await open(tester, name);
      await tester.tapAt(const Offset(700, 500));
      expect(await stays(tester, 'New'), lessThanOrEqualTo(1));
    });

    if (name == 'a split button') continue;
    testWidgets('a submenu of $name closes with it', (tester) async {
      await tester.pumpWidget(_app(part(RawMotion.none, null)));
      await open(tester, name);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.text('By mail'), findsOneWidget);
      await tester.tapAt(const Offset(700, 500));
      expect(await stays(tester, 'By mail'), lessThanOrEqualTo(1));
    });
  }
}
