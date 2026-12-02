/// Focus shows for the keyboard alone: a part a pointer used, or one a
/// surface the pointer opened and closed gives the focus back to, shows no
/// frost cleared until a key is pressed.
library;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

final _desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

Widget _app(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) => FrostedHost(child: route!),
  home: FrostedScaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: 390, child: child),
    ),
  ),
);

int _shown(WidgetTester tester) => tester
    .widgetList<FrostedFocusRing>(find.byType(FrostedFocusRing))
    .where((r) => r.shown)
    .length;

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(1, 1));
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder f) async {
  await mouse.moveTo(tester.getCenter(f));
  await mouse.down(tester.getCenter(f));
  await mouse.up();
  await tester.pumpAndSettle();
}

Widget _dialog(BuildContext dialogContext) => FrostedDialog(
  title: const Text('Delete the book?'),
  cancelLabel: const Text('Cancel'),
  onCancel: () => Navigator.of(dialogContext).pop(),
);

void main() {
  testWidgets('a dialog a mouse opened and cancelled gives the focus back '
      'with nothing shown, until a key', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FrostedButton(
            onPressed: () => showFrostedDialog<void>(context, builder: _dialog),
            child: const Text('Delete'),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _click(tester, mouse, find.text('Delete'));
    expect(find.byType(FrostedDialog), findsOneWidget);
    expect(
      _shown(tester),
      0,
      reason: 'focus shown in the dialog a click opened',
    );
    await _click(tester, mouse, find.text('Cancel'));
    expect(find.byType(FrostedDialog), findsNothing);
    expect(_shown(tester), 0, reason: 'focus shown after the cancel click');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_shown(tester), 1, reason: 'a Tab shows the focus');
  }, variant: _desktop);

  testWidgets('a row a mouse drags open, whose tile raises a dialog the mouse '
      'cancels, shows nothing', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FrostedListSection(
            title: const Text('Books'),
            rows: [
              for (final title in ['Middlemarch', 'Persuasion'])
                FrostedSwipeActions(
                  key: ValueKey(title),
                  trailing: [
                    FrostedSwipeAction(
                      label: const Text('Remove'),
                      icon: const Icon(FrostedGlyphs.delete),
                      tone: FrostedSwipeTone.destructive,
                      onPressed: () =>
                          showFrostedDialog<void>(context, builder: _dialog),
                    ),
                  ],
                  child: FrostedListTile(
                    title: Text(title),
                    meta: const Text('George Eliot'),
                    onPressed: () {},
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    final row = tester.getCenter(find.text('Middlemarch'));
    await mouse.moveTo(row);
    await mouse.down(row);
    for (var i = 0; i < 14; i++) {
      await mouse.moveBy(const Offset(-12, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_shown(tester), 0, reason: 'focus shown while the row is dragged');
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_shown(tester), 0, reason: 'focus shown on the row the drag opened');
    await _click(tester, mouse, find.text('REMOVE'));
    expect(find.byType(FrostedDialog), findsOneWidget);
    await _click(tester, mouse, find.text('Cancel'));
    expect(find.byType(FrostedDialog), findsNothing);
    expect(_shown(tester), 0, reason: 'focus shown after the cancel click');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_shown(tester), 1, reason: 'a Tab shows the focus');
  }, variant: _desktop);

  testWidgets('a menu a mouse opened gives the focus back with nothing shown', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FrostedButton(
            onPressed: () => showFrostedMenu<String>(
              context,
              anchor: context,
              items: const [
                FrostedMenuItem('title', Text('Title')),
                FrostedMenuItem('author', Text('Author')),
              ],
            ),
            child: const Text('Sort'),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _click(tester, mouse, find.text('Sort'));
    expect(find.text('Author'), findsOneWidget);
    expect(_shown(tester), 0, reason: 'focus shown in the menu a click opened');
    await _click(tester, mouse, find.text('Author'));
    expect(find.text('Author'), findsNothing);
    expect(_shown(tester), 0, reason: 'focus shown after the menu closed');
  }, variant: _desktop);
}
