/// Focus shows for the keyboard alone: a part a pointer used, or one a
/// surface the pointer opened and closed gives the focus back to, shows no
/// ring until a key is pressed.
library;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget _app(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, route) => Fluent2Host(child: route!),
  home: Builder(
    builder: (context) => ColoredBox(
      color: context.fluent2Theme.background,
      child: Align(alignment: Alignment.topCenter, child: child),
    ),
  ),
);

int _rings(WidgetTester tester) =>
    find.byType(Fluent2FocusRing).evaluate().length;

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

void main() {
  testWidgets('a dialog a mouse opened and cancelled gives the focus back '
      'with no ring, until a key', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Fluent2Button(
            onPressed: () => showFluent2Dialog<void>(
              context,
              builder: (dialogContext) => Fluent2Dialog(
                title: const Text('Delete the book?'),
                actions: [
                  Fluent2Button(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
            child: const Text('Delete'),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _click(tester, mouse, find.text('Delete'));
    expect(find.byType(Fluent2Dialog), findsOneWidget);
    expect(_rings(tester), 0, reason: 'a ring in the dialog a click opened');
    await _click(tester, mouse, find.text('Cancel'));
    expect(find.byType(Fluent2Dialog), findsNothing);
    expect(_rings(tester), 0, reason: 'a ring after the cancel click');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_rings(tester), 1, reason: 'a Tab shows the focus');
  });

  testWidgets('a row a mouse drags open, whose pane raises a dialog the mouse '
      'cancels, shows no ring', (tester) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 390,
          child: Builder(
            builder: (context) => Fluent2ListGroup(
              children: [
                for (final title in ['Middlemarch', 'Persuasion'])
                  Fluent2SwipeActions(
                    key: ValueKey(title),
                    trailing: [
                      Fluent2SwipeAction(
                        label: 'Remove',
                        icon: const Fluent2Icon(Fluent2Icons.delete),
                        tone: Fluent2Tone.danger,
                        onPressed: () => showFluent2Dialog<void>(
                          context,
                          builder: (dialogContext) => Fluent2Dialog(
                            title: const Text('Delete the book?'),
                            actions: [
                              Fluent2Button(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                child: const Text('Cancel'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    child: Fluent2ListItem(
                      title: Text(title),
                      subtitle: const Text('George Eliot'),
                      icon: const Fluent2Icon(Fluent2Icons.book),
                      trailing: const Fluent2LabelBadge(
                        label: Text('Reading'),
                        appearance: Fluent2BadgeAppearance.tint,
                      ),
                      chevron: true,
                      onTap: () {},
                      action: Fluent2IconButton(
                        const Fluent2Icon(Fluent2Icons.delete),
                        semanticLabel: 'Delete $title',
                        onPressed: () {},
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    final row = tester.getCenter(find.text('Middlemarch'));
    await mouse.moveTo(row);
    await mouse.down(row);
    for (var i = 0; i < 12; i++) {
      await mouse.moveBy(const Offset(-12, 0));
      await tester.pump(const Duration(milliseconds: 16));
      expect(_rings(tester), 0, reason: 'a ring while the row is dragged');
    }
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_rings(tester), 0, reason: 'a ring on the row the drag opened');
    await _click(tester, mouse, find.text('Remove'));
    expect(find.byType(Fluent2Dialog), findsOneWidget);
    await _click(tester, mouse, find.text('Cancel'));
    expect(find.byType(Fluent2Dialog), findsNothing);
    expect(_rings(tester), 0, reason: 'a ring after the cancel click');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_rings(tester), 1, reason: 'a Tab shows the focus');
  });

  testWidgets('a menu a mouse opened gives the focus back with no ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => Fluent2Button(
            onPressed: () => showFluent2Menu<String>(
              context,
              anchor: context,
              items: const [
                Fluent2MenuItem('title', 'Title'),
                Fluent2MenuItem('author', 'Author'),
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
    expect(_rings(tester), 0, reason: 'a ring in the menu a click opened');
    await _click(tester, mouse, find.text('Author'));
    expect(find.text('Author'), findsNothing);
    expect(_rings(tester), 0, reason: 'a ring after the menu closed');
  });
}
