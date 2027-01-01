// submenuDelay: how long the pointer rests before a submenu opens and closes.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _delay = Duration(milliseconds: 400);

final List<RawMenuEntry> _entries = [
  RawMenuEntry(label: 'New', onPressed: () {}),
  RawMenuEntry(
    label: 'Recent',
    children: [RawMenuEntry(label: 'Letter', onPressed: () {})],
  ),
  RawMenuEntry(
    label: 'Share',
    children: [RawMenuEntry(label: 'Mail', onPressed: () {})],
  ),
];

Widget _item(
  BuildContext context,
  RawMenuEntry entry,
  RawMenuLevel level,
  Set<WidgetState> states,
) => SizedBox(width: 160, height: 40, child: Text(entry.label));

Widget _surface(
  BuildContext context,
  RawPopoverInfo info,
  List<Widget> items,
) => Column(mainAxisSize: MainAxisSize.min, children: items);

// The same menu in each widget that has one, and what opens it.
final Map<String, (Widget Function(), Future<void> Function(WidgetTester))>
_menus = {
  'a menu bar': (
    () => RawMenuBar(
      menus: [RawMenuEntry(label: 'File', children: _entries)],
      itemBuilder: _item,
      surfaceBuilder: _surface,
      submenuDelay: _delay,
    ),
    (tester) => tester.tap(find.text('File')),
  ),
  'a context menu': (
    () => RawContextMenu(
      menuChildren: _entries,
      itemBuilder: _item,
      surfaceBuilder: _surface,
      submenuDelay: _delay,
      child: const SizedBox(width: 160, height: 40, child: Text('File')),
    ),
    (tester) => tester.tap(find.text('File'), buttons: kSecondaryButton),
  ),
  'a menu of its own': (
    () => RawPopover(
      arrowKeyNavigation: true,
      placement: const RawPopoverPlacement(matchAnchorWidth: false),
      anchorBuilder: (context, anchor) => RawButton(
        onPressed: anchor.toggle,
        builder: (context, states, _) =>
            const SizedBox(width: 160, height: 40, child: Text('File')),
      ),
      overlayBuilder: (context, info) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RawMenuRow(
            semanticLabel: 'New',
            onPressed: () {},
            builder: (context, states) =>
                const SizedBox(width: 160, height: 40, child: Text('New')),
          ),
          for (final entry in _entries.skip(1))
            RawSubmenuRow(
              entry: entry,
              itemBuilder: _item,
              surfaceBuilder: _surface,
              submenuDelay: _delay,
            ),
        ],
      ),
    ),
    (tester) => tester.tap(find.text('File')),
  ),
};

void main() {
  for (final MapEntry(key: name, value: (build, open)) in _menus.entries) {
    group(name, () {
      late TestGesture mouse;
      Future<void> start(WidgetTester tester) async {
        await tester.pumpWidget(
          harness(Align(alignment: Alignment.topLeft, child: build())),
        );
        await open(tester);
        await tester.pumpAndSettle();
        mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: const Offset(700, 500));
        addTearDown(mouse.removePointer);
      }

      Future<void> over(WidgetTester tester, String label) async {
        await mouse.moveTo(tester.getCenter(find.text(label)));
        await tester.pump();
      }

      testWidgets('opens a submenu once the pointer has rested', (
        tester,
      ) async {
        await start(tester);
        await over(tester, 'Recent');
        await tester.pump(const Duration(milliseconds: 390));
        expect(find.text('Letter'), findsNothing);
        // Moving on the same item doesn't begin again.
        await mouse.moveBy(const Offset(5, 0));
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(find.text('Letter'), findsOneWidget);
      });

      testWidgets('opens none that the pointer only crosses', (tester) async {
        await start(tester);
        await over(tester, 'Recent');
        await tester.pump(const Duration(milliseconds: 200));
        await over(tester, 'New');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Letter'), findsNothing);
        await over(tester, 'Recent');
        await tester.pump(const Duration(milliseconds: 200));
        await mouse.moveTo(const Offset(700, 500));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Letter'), findsNothing);
      });

      testWidgets('goes from one submenu to the next after the same time', (
        tester,
      ) async {
        await start(tester);
        await over(tester, 'Recent');
        await tester.pump(_delay);
        await tester.pumpAndSettle();
        await over(tester, 'Share');
        await tester.pump(const Duration(milliseconds: 390));
        expect(find.text('Letter'), findsOneWidget);
        expect(find.text('Mail'), findsNothing);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pumpAndSettle();
        expect(find.text('Letter'), findsNothing);
        expect(find.text('Mail'), findsOneWidget);
      });

      testWidgets('opens at once with a press or a key', (tester) async {
        await start(tester);
        await over(tester, 'Recent');
        await mouse.down(tester.getCenter(find.text('Recent')));
        await mouse.up();
        await tester.pumpAndSettle(const Duration(milliseconds: 10));
        expect(find.text('Letter'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle(const Duration(milliseconds: 10));
        expect(find.text('Letter'), findsNothing);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle(const Duration(milliseconds: 10));
        expect(find.text('Letter'), findsOneWidget);
      });
    });
  }
}
