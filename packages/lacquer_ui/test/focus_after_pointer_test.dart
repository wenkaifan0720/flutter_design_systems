// Focus shows after a key only. A dialog answered with the mouse or a touch
// leaves no focus on the button that opened it, and a swiped row's action
// pressed by touch leaves none; Tab then shows it.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/host.dart';

bool _focusShown(WidgetTester t, [Finder? of]) => t
    .stateList<RawButtonState>(
      of == null
          ? find.byType(RawButton)
          : find.descendant(of: of, matching: find.byType(RawButton)),
    )
    .any((s) => s.states.contains(WidgetState.focused));

Widget _opener() => Builder(
  builder: (context) => LacquerButton(
    key: const ValueKey('open'),
    onPressed: () => showLacquerDialog<void>(
      context: context,
      builder: (dialog) => LacquerDialog(
        title: const Text('Remove this book?'),
        actions: [
          LacquerButton(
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
  final open = find.byKey(const ValueKey('open'));
  final keep = find.byKey(const ValueKey('keep'));

  testWidgets('a dialog answered with the mouse leaves no focus on its '
      'opener', (t) async {
    await pumpLacquer(t, _opener());
    await _mouseTap(t, open);
    expect(keep, findsOneWidget);
    expect(_focusShown(t), isFalse, reason: 'none in the dialog');
    await _mouseTap(t, keep);
    expect(keep, findsNothing);
    expect(_focusShown(t, open), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_focusShown(t), isTrue, reason: 'Tab shows focus');
  });

  testWidgets('a dialog answered by touch leaves no focus on its opener', (
    t,
  ) async {
    await pumpLacquer(t, _opener());
    await t.tap(open);
    await t.pumpAndSettle();
    await t.tap(keep);
    await t.pumpAndSettle();
    expect(_focusShown(t, open), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("a swiped row's action pressed by touch leaves no focus", (
    t,
  ) async {
    var archived = 0;
    await pumpLacquer(
      t,
      LacquerSwipeRow(
        endActions: [
          LacquerSwipeAction(
            label: const Text('Archive'),
            onPressed: () => archived++,
          ),
        ],
        child: LacquerListTile(title: const Text('Orlando'), onTap: () {}),
      ),
    );
    await t.drag(find.byType(LacquerListTile), const Offset(-200, 0));
    await t.pumpAndSettle();
    await t.tap(find.textContaining(RegExp('archive', caseSensitive: false)));
    await t.pumpAndSettle();
    expect(archived, 1);
    expect(_focusShown(t), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(_focusShown(t), isTrue, reason: 'Tab shows focus');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
