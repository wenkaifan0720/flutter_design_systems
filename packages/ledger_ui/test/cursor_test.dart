// The pointer's cursor over what takes a tap or a drag: a live slider takes a
// click over its track and grabs over its knob (the family's drag-cursor rule,
// as ui_core's RawRangeSlider) and an off one shows the arrow; the click cursor
// over a select's label and a tab of the phone's tab bar, the caret cursor over
// a text field's label; an off field defers to what it stands on.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: ledgerPages,
  debugShowCheckedModeBanner: false,
  builder: (context, page) =>
      LedgerHost(currency: 'USD', brightness: Brightness.light, child: page!),
  home: plainPage(
    Padding(
      padding: const EdgeInsets.all(24),
      child: Align(alignment: Alignment.topCenter, child: child),
    ),
  ),
);

Future<TestGesture> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(1440, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_host(child));
  await t.pump();
  final mouse = await t.createGesture(
    kind: PointerDeviceKind.mouse,
    pointer: 1,
  );
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await t.pump();
  return mouse;
}

/// The cursor the mouse shows resting at [at].
Future<MouseCursor?> _over(WidgetTester t, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await t.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

/// The slider's track: the strip under its label line.
Finder get _track => find
    .descendant(
      of: find.byType(LedgerSlider),
      matching: find.byType(CustomPaint),
    )
    .last;

Rect _strip(WidgetTester t) => t.getRect(_track);

void main() {
  group('slider', () {
    Widget slider(ValueChanged<double>? set) => LedgerSlider(
      label: const Text('Paper weight'),
      value: 120,
      min: 80,
      max: 200,
      onChanged: set,
    );

    testWidgets('a live one takes a click over its track and grabs over its '
        'knob', (t) async {
      final mouse = await _pump(t, SizedBox(width: 400, child: slider((_) {})));
      final strip = _strip(t);
      // The knob stands at a third of the way (120 of 80 to 200), the track
      // runs on to its ends.
      for (final (at, want) in [
        (strip.centerLeft + const Offset(4, 0), SystemMouseCursors.click),
        (
          Offset(strip.left + 11 + (strip.width - 22) / 3, strip.center.dy),
          SystemMouseCursors.grab,
        ),
        (strip.centerRight - const Offset(4, 0), SystemMouseCursors.click),
      ]) {
        expect(await _over(t, mouse, at), want, reason: '$at');
      }
    });

    testWidgets('an off one shows the arrow', (t) async {
      final mouse = await _pump(t, SizedBox(width: 400, child: slider(null)));
      final strip = _strip(t);
      for (final at in [
        strip.centerLeft + const Offset(4, 0),
        Offset(strip.left + 11 + (strip.width - 22) / 3, strip.center.dy),
        strip.center,
      ]) {
        expect(
          await _over(t, mouse, at),
          SystemMouseCursors.basic,
          reason: '$at',
        );
      }
    });
  });

  testWidgets('a field\'s label shows the cursor of what a tap on it focuses', (
    t,
  ) async {
    final mouse = await _pump(
      t,
      SizedBox(
        width: 400,
        child: Column(
          children: [
            const LedgerTextField(labelText: 'Payee'),
            LedgerSelect<String>(
              labelText: 'Account',
              value: 'everyday',
              items: const [
                LedgerSelectItem(value: 'everyday', label: 'Everyday'),
                LedgerSelectItem(value: 'savings', label: 'Savings'),
              ],
              onChanged: (_) {},
            ),
            const LedgerTextField(labelText: 'Memo', enabled: false),
          ],
        ),
      ),
    );
    expect(
      await _over(t, mouse, t.getCenter(find.text('PAYEE'))),
      SystemMouseCursors.text,
    );
    expect(
      await _over(t, mouse, t.getCenter(find.text('ACCOUNT'))),
      SystemMouseCursors.click,
    );
    expect(
      await _over(t, mouse, t.getCenter(find.text('MEMO'))),
      SystemMouseCursors.basic,
    );
  });

  testWidgets('a tab of the phone tab bar shows the click cursor', (t) async {
    final mouse = await _pump(
      t,
      SizedBox(
        width: 390,
        child: LedgerNavBar(
          items: const [
            LedgerNavItem(Icon(LucideIcons.house), 'Home'),
            LedgerNavItem(Icon(LucideIcons.receipt), 'Register'),
            LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    );
    for (final name in ['Home', 'Register', 'Settings']) {
      expect(
        await _over(t, mouse, t.getCenter(find.text(name))),
        SystemMouseCursors.click,
        reason: name,
      );
    }
  });
}
