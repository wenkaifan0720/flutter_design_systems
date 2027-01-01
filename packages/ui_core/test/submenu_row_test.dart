// RawSubmenuRow: an item that opens a menu beside it, in a menu of a design
// system's own, with the keys, the pointer and the press of RawMenuBar's.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _button = ValueKey('button');

// Each item's states, as last painted, and the commands that ran.
final Map<String, Set<WidgetState>> _seen = {};
final List<String> _ran = [];

Widget _face(String label, Set<WidgetState> states) {
  _seen[label] = states;
  return SizedBox(width: 160, height: 40, child: Text(label));
}

Widget _menu({
  TextDirection textDirection = TextDirection.ltr,
  bool closes = true,
  FocusNode? focusNode,
  List<RawMenuEntry>? children,
}) => harness(
  textDirection: textDirection,
  Align(
    alignment: Alignment.topCenter,
    child: RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: 'More',
      placement: const RawPopoverPlacement(matchAnchorWidth: false),
      anchorBuilder: (context, anchor) => RawButton(
        key: _button,
        onPressed: anchor.toggle,
        builder: (context, states, _) => const SizedBox(width: 80, height: 40),
      ),
      overlayBuilder: (context, info) {
        RawMenuEntry to(String label) => RawMenuEntry(
          label: label,
          onPressed: () {
            if (closes) info.closeFor(RawOpenChangeReason.itemPress);
            _ran.add(label);
          },
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RawMenuRow(
              semanticLabel: 'Rename',
              onPressed: () {},
              builder: (context, states) => _face('Rename', states),
            ),
            RawSubmenuRow(
              focusNode: focusNode,
              entry: RawMenuEntry(
                label: 'Move to',
                children:
                    children ??
                    [
                      to('Archive'),
                      RawMenuEntry(label: 'Folder', children: [to('Travel')]),
                    ],
              ),
              itemBuilder: (context, entry, level, states) =>
                  _face(entry.label, states),
              surfaceBuilder: (context, info, items) =>
                  Column(mainAxisSize: MainAxisSize.min, children: items),
            ),
          ],
        );
      },
    ),
  ),
);

void main() {
  setUp(() {
    _seen.clear();
    _ran.clear();
  });

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, [Widget? menu]) async {
    await tester.pumpWidget(menu ?? _menu());
    await tester.tap(find.byKey(_button));
    await tester.pumpAndSettle();
  }

  bool focused(String label) => _seen[label]!.contains(WidgetState.focused);

  for (final direction in TextDirection.values) {
    testWidgets('the arrow keys, ${direction.name}', (tester) async {
      final ltr = direction == TextDirection.ltr;
      final towards = ltr
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      final back = ltr
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      await open(tester, _menu(textDirection: direction));
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(focused('Move to'), isTrue);
      await press(tester, back);
      expect(find.text('Archive'), findsNothing);
      await press(tester, towards);
      expect(focused('Archive'), isTrue);
      expect(_seen['Move to'], contains(WidgetState.selected));
      final row = tester.getRect(find.text('Move to'));
      final beside = tester.getRect(find.text('Archive'));
      expect(ltr ? beside.left : row.left, ltr ? row.right : beside.right);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, towards);
      expect(focused('Travel'), isTrue);
      await press(tester, back);
      expect(find.text('Travel'), findsNothing);
      expect(focused('Folder'), isTrue);
      await press(tester, back);
      expect(find.text('Archive'), findsNothing);
      expect(focused('Move to'), isTrue);
    });
  }

  testWidgets('Escape closes the menu beside it, then the menu', (
    tester,
  ) async {
    await open(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.text('Archive'), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Archive'), findsNothing);
    expect(focused('Move to'), isTrue);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Move to'), findsNothing);
  });

  testWidgets('the pointer over it opens it, a press leaves it open, and '
      'another item closes it', (tester) async {
    await open(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Move to')));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    await mouse.down(tester.getCenter(find.text('Move to')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    // Across another item it has a moment to come to the menu beside it.
    await mouse.moveTo(tester.getCenter(find.text('Rename')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_seen['Rename'], contains(WidgetState.hovered));
    await mouse.moveTo(tester.getCenter(find.text('Archive')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsOneWidget);
    await mouse.moveTo(tester.getCenter(find.text('Rename')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Archive'), findsNothing);
    expect(_seen['Rename'], contains(WidgetState.hovered));
    expect(_seen['Move to'], isNot(contains(WidgetState.selected)));
  });

  testWidgets('a command closes its menu and runs', (tester) async {
    await open(tester, _menu(closes: false));
    await tester.tap(find.text('Move to'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(_ran, ['Archive']);
    expect(find.text('Archive'), findsNothing);
    expect(find.text('Move to'), findsOneWidget, reason: 'the app closes it');

    await tester.tap(find.text('Move to'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Folder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Travel'));
    await tester.pumpAndSettle();
    expect(_ran, ['Archive', 'Travel']);
    expect(find.text('Folder'), findsNothing);
  });

  testWidgets('a command can close the whole menu', (tester) async {
    await open(tester);
    await tester.tap(find.text('Move to'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(_ran, ['Archive']);
    expect(find.text('Move to'), findsNothing);
  });

  testWidgets('without items it opens nothing', (tester) async {
    await open(tester, _menu(children: const []));
    await tester.tap(find.text('Move to'));
    await tester.pumpAndSettle();
    expect(_seen['Move to'], contains(WidgetState.disabled));
    expect(_seen['Move to'], isNot(contains(WidgetState.selected)));
  });

  testWidgets('its focus node is the one that was given', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await open(tester, _menu(focusNode: node));
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(focused('Archive'), isTrue);
  });
}
