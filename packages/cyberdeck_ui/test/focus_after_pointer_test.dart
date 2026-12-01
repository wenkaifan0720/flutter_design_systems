// Focus shows after a key only. A dialog answered with the mouse or a touch
// leaves no pips on the button that opened it, and a swiped row's action
// pressed by touch leaves none on the row; Tab then shows them.
import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CyberdeckHost(
    child: Center(child: SizedBox(width: 390, child: child)),
  ),
);

bool _shown(WidgetTester t, Finder of) => t
    .widgetList<CyberdeckPips>(
      find.descendant(of: of, matching: find.byType(CyberdeckPips)),
    )
    .any((p) => p.shown);

bool _anyShown(WidgetTester t) =>
    t.widgetList<CyberdeckPips>(find.byType(CyberdeckPips)).any((p) => p.shown);

Widget _opener() => Builder(
  builder: (context) => CyberdeckButton(
    key: const ValueKey('open'),
    onPressed: () => showCyberdeckDialog<void>(
      context: context,
      builder: (dialog) => CyberdeckDialog(
        title: const Text('Delete book?'),
        actions: [
          CyberdeckButton(
            key: const ValueKey('keep'),
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Keep'),
          ),
        ],
      ),
    ),
    child: const Text('Open'),
  ),
);

Future<void> _mouseTap(WidgetTester t, Finder f) async {
  final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: t.getCenter(f));
  await mouse.down(t.getCenter(f));
  await mouse.up();
  await mouse.removePointer();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a dialog answered with the mouse leaves no pips on its opener', (
    t,
  ) async {
    await t.pumpWidget(_host(_opener()));
    final open = find.byKey(const ValueKey('open'));
    await _mouseTap(t, open);
    expect(
      find.textContaining(RegExp('delete book', caseSensitive: false)),
      findsOneWidget,
    );
    expect(_anyShown(t), isFalse, reason: 'no pips in the dialog');
    await _mouseTap(t, find.byKey(const ValueKey('keep')));
    expect(
      find.textContaining(RegExp('delete book', caseSensitive: false)),
      findsNothing,
    );
    expect(_shown(t, open), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_anyShown(t), isTrue, reason: 'Tab shows focus');
  });

  testWidgets('a dialog answered by touch leaves no pips on its opener', (
    t,
  ) async {
    await t.pumpWidget(_host(_opener()));
    final open = find.byKey(const ValueKey('open'));
    await t.tap(open);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('keep')));
    await t.pumpAndSettle();
    expect(_shown(t, open), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("a swiped row's action pressed by touch leaves no pips", (
    t,
  ) async {
    var archived = 0;
    await t.pumpWidget(
      _host(
        CyberdeckSwipeActions(
          endActions: [
            RawSwipeAction(label: 'Archive', onPressed: () => archived++),
          ],
          child: CyberdeckListTile(title: const Text('Piranesi'), onTap: () {}),
        ),
      ),
    );
    final row = find.byType(CyberdeckListTile);
    await t.drag(row, const Offset(-200, 0));
    await t.pumpAndSettle();
    await t.tap(find.textContaining(RegExp('archive', caseSensitive: false)));
    await t.pumpAndSettle();
    expect(archived, 1);
    expect(_anyShown(t), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_anyShown(t), isTrue, reason: 'Tab shows focus');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
