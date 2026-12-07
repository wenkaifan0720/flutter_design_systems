// Focus shows for the keyboard only (family item 2d): a key a mouse opened a
// dialog from stays as it was at rest once the dialog is cancelled, as does a
// row a mouse dragged open; a Tab after either lights the focus (on a key
// its legend brightens, on a row its rim). Faces are read with the mouse
// resting off every part, so no hover light is mistaken for focus.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

// The faces under [part], the whole app when null.
List<StudioDecoration> _faces(WidgetTester tester, [Finder? part]) {
  Finder all(Type type) => part == null
      ? find.byType(type)
      : find.descendant(of: part, matching: find.byType(type));
  return [
    for (final s in tester.widgetList<StudioSurface>(all(StudioSurface)))
      s.decoration,
    for (final s in tester.widgetList<AnimatedStudioSurface>(
      all(AnimatedStudioSurface),
    ))
      s.decoration,
  ];
}

// A mouse that rests in the window's corner, off every part.
Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<void> _rest(WidgetTester tester, TestGesture mouse) async {
  await mouse.moveTo(Offset.zero);
  await tester.pumpAndSettle();
}

Future<void> _click(WidgetTester tester, TestGesture mouse, Finder f) async {
  final at = tester.getCenter(f);
  await mouse.moveTo(at);
  await mouse.down(at);
  await mouse.up();
  await tester.pumpAndSettle();
  await _rest(tester, mouse);
}

void main() {
  setUpAll(studioLoadFonts);

  testWidgets('a key stays at rest after a mouse-cancelled dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      StudioApp(
        home: Builder(
          builder: (context) => StudioScreen(
            body: Center(
              child: StudioButton(
                const Text('Discard'),
                onPressed: () => showStudioDialog<void>(
                  context: context,
                  builder: (context) => StudioDialog(
                    title: const Text('Discard this take?'),
                    actions: [
                      StudioButton(
                        const Text('Keep'),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _rest(tester, mouse);
    final key = find.widgetWithText(StudioButton, 'Discard');
    final rest = _faces(tester, key);
    expect(rest, isNotEmpty);
    await _click(tester, mouse, key);
    expect(find.text('Discard this take?'), findsOneWidget);
    await _click(tester, mouse, find.text('Keep'));
    expect(find.text('Discard this take?'), findsNothing);
    expect(_faces(tester, key), rest, reason: 'no key pressed, no light');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_faces(tester, key), isNot(rest), reason: 'a Tab lights it');
  });

  testWidgets('a row a mouse dragged open stays at rest', (tester) async {
    await tester.pumpWidget(
      StudioApp(
        home: StudioScreen(
          body: StudioListGroup(
            children: [
              StudioSwipeRow(
                endActions: [
                  StudioSwipeAction(
                    label: const Text('Delete'),
                    isDestructiveAction: true,
                    onPressed: () {},
                  ),
                ],
                child: StudioListTile(
                  title: const Text('Room tone'),
                  onTap: () {},
                ),
              ),
              StudioListTile(title: const Text('Tape, again'), onTap: () {}),
            ],
          ),
        ),
      ),
    );
    final mouse = await _mouse(tester);
    await _rest(tester, mouse);
    final row = find.widgetWithText(StudioListTile, 'Room tone');
    final other = find.widgetWithText(StudioListTile, 'Tape, again');
    final rowRest = _faces(tester, row);
    final otherRest = _faces(tester, other);
    expect(rowRest, isNotEmpty);
    final from = tester.getCenter(row);
    await mouse.moveTo(from);
    await mouse.down(from);
    for (var i = 0; i < 8; i++) {
      await mouse.moveBy(const Offset(-20, 0));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();
    await _rest(tester, mouse);
    expect(find.text('Delete'), findsOneWidget);
    expect(_faces(tester, row), rowRest, reason: 'dragged open: no light');
    await _click(tester, mouse, other);
    expect(_faces(tester, other), otherRest, reason: 'clicked: no light');
    final before = _faces(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(_faces(tester), isNot(before), reason: 'a Tab lights the focus');
  });
}
