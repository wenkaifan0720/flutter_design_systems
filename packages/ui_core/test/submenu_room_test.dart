// A submenu with too little room on both sides of its menu, as on a phone: it
// keeps its own width and lies over the menu, whose rows stay in view beside it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _button = ValueKey('button');
const _menuKey = ValueKey('menu');
const _submenu = ValueKey('submenu');

late RawPopoverInfo _info;

// A window [width] wide with a menu 200 wide at [at], whose second item opens
// a submenu of a row [wide] wide.
Future<void> _open(
  WidgetTester tester, {
  double width = 390,
  double wide = 240,
  double keyboard = 0,
  AlignmentGeometry at = AlignmentDirectional.topStart,
  TextDirection textDirection = TextDirection.ltr,
  bool capped = true,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
  Widget face(String label, double width) =>
      SizedBox(width: width, height: 40, child: Text(label));
  await tester.pumpWidget(
    harness(
      textDirection: textDirection,
      Align(
        alignment: at,
        child: RawPopover(
          arrowKeyNavigation: true,
          semanticLabel: 'More',
          placement: const RawPopoverPlacement(matchAnchorWidth: false),
          anchorBuilder: (context, anchor) => RawButton(
            key: _button,
            onPressed: anchor.toggle,
            builder: (context, states, _) =>
                const SizedBox(width: 80, height: 40),
          ),
          overlayBuilder: (context, info) => Column(
            key: _menuKey,
            mainAxisSize: MainAxisSize.min,
            children: [
              RawMenuRow(
                semanticLabel: 'Rename',
                onPressed: () {},
                builder: (context, states) => face('Rename', 200),
              ),
              RawSubmenuRow(
                entry: RawMenuEntry(
                  label: 'Move to',
                  children: [RawMenuEntry(label: 'Archive', onPressed: () {})],
                ),
                itemBuilder: (context, entry, level, states) =>
                    face(entry.label, entry.children == null ? wide : 200),
                surfaceBuilder: (context, info, items) {
                  _info = info;
                  return ConstrainedBox(
                    key: _submenu,
                    constraints: capped
                        ? BoxConstraints.loose(info.maxSize)
                        : const BoxConstraints(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: items,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(_button));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Move to'));
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in TextDirection.values) {
    for (final capped in [true, false]) {
      testWidgets('has its own width over its menu, ${direction.name}, '
          '${capped ? 'in' : 'without'} the room it is told', (tester) async {
        await _open(tester, textDirection: direction, capped: capped);
        final menu = tester.getRect(find.byKey(_menuKey));
        final submenu = tester.getRect(find.byKey(_submenu));
        final ltr = direction == TextDirection.ltr;
        expect(submenu.width, 240);
        // At the edge of the screen, the start of the menu's rows beside it.
        expect(ltr ? submenu.right : 390 - submenu.left, 390 - 8);
        expect(
          ltr ? submenu.left - menu.left : menu.right - submenu.right,
          390 - 8 - 240 - 8,
        );
        expect(submenu.top, tester.getRect(find.text('Move to')).top);
      });
    }
  }

  testWidgets('from a menu at the other edge it leaves most of it in view', (
    tester,
  ) async {
    await _open(tester, at: AlignmentDirectional.topEnd);
    expect(_info.side, RawPopoverSide.start);
    final submenu = tester.getRect(find.byKey(_submenu));
    expect((submenu.left, submenu.width), (8, 240));
  });

  testWidgets('over an on-screen keyboard too', (tester) async {
    await _open(tester, keyboard: 300);
    expect(tester.getSize(find.byKey(_submenu)).width, 240);
  });

  testWidgets('it opens beside its menu on the side that holds it', (
    tester,
  ) async {
    await _open(tester, width: 500);
    expect(
      tester.getRect(find.byKey(_submenu)).left,
      tester.getRect(find.byKey(_menuKey)).right,
    );
    await tester.pumpWidget(const SizedBox());
    // The room at the end would do for a list that gets smaller.
    await _open(tester, width: 700, at: const Alignment(-0.1, -1));
    final menu = tester.getRect(find.byKey(_menuKey));
    expect(700 - 8 - menu.right, inInclusiveRange(200, 239));
    expect(_info.side, RawPopoverSide.start);
    expect(tester.getRect(find.byKey(_submenu)).right, menu.left);
  });

  testWidgets('one wider than the screen has all of its width', (tester) async {
    await _open(tester, wide: 600);
    final submenu = tester.getRect(find.byKey(_submenu));
    expect((submenu.left, submenu.right), (8, 390 - 8));
    tester.takeException();
  });
}
