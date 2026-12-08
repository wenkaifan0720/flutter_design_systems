// Ledger's double rule shows under what holds the focus only while the keys
// hold it. A row dragged open and shut with the pointer, an act pressed in
// it, and a dialog raised and answered (or dismissed on its scrim) with the
// pointer leave no rule anywhere, the focus back on the opener; a key then
// brings the rule.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/plain_page.dart';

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

void _size(WidgetTester t) {
  t.view.physicalSize = const Size(1024, 768);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// The focus rules drawn now, anywhere.
int _rules(WidgetTester t) => t
    .widgetList<LedgerFocusRing>(find.byType(LedgerFocusRing))
    .where((r) => r.shown)
    .length;

Widget _row({VoidCallback? onDelete}) => LedgerSwipeActions(
  trailing: [
    LedgerSwipeAction(
      'Delete',
      icon: const Icon(LucideIcons.trash2),
      tone: LedgerSwipeTone.destructive,
      onPressed: onDelete ?? () {},
    ),
  ],
  child: LedgerRow(
    title: const Text('Studio rent'),
    value: const LedgerAmount(1240),
    subtitle: const Text('Due Nov 1'),
    onTap: () {},
  ),
);

Widget _opener() => Builder(
  builder: (context) => LedgerButton(
    const Text('Delete'),
    onPressed: () => LedgerDialog.show(
      context,
      title: 'Delete this entry?',
      type: LedgerDialogType.destructive,
      confirmLabel: 'Delete entry',
    ),
  ),
);

Future<void> _dragOpenAndShut(WidgetTester t, PointerDeviceKind kind) async {
  final g = await t.startGesture(
    t.getCenter(find.text('Studio rent')),
    kind: kind,
  );
  for (var i = 0; i < 10; i++) {
    await g.moveBy(const Offset(-20, 0));
    await t.pump();
    expect(_rules(t), 0, reason: 'mid-drag');
  }
  await g.up();
  await t.pumpAndSettle();
  expect(find.text('DELETE'), findsOneWidget);
  expect(_rules(t), 0, reason: 'open');
  await t.drag(find.byType(LedgerRow), const Offset(200, 0), kind: kind);
  await t.pumpAndSettle();
  expect(find.text('DELETE'), findsNothing);
  expect(_rules(t), 0, reason: 'shut');
}

void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    group(kind.name, () {
      testWidgets('a row dragged open and shut draws no rule', (t) async {
        _size(t);
        await t.pumpWidget(_host(_row()));
        await _dragOpenAndShut(t, kind);
      });

      testWidgets('an act pressed in an open row leaves no rule on the row', (
        t,
      ) async {
        _size(t);
        var deleted = 0;
        await t.pumpWidget(_host(_row(onDelete: () => deleted++)));
        await t.drag(
          find.text('Studio rent'),
          const Offset(-200, 0),
          kind: kind,
        );
        await t.pumpAndSettle();
        await t.tap(find.text('DELETE'), kind: kind);
        await t.pumpAndSettle();
        expect(deleted, 1);
        expect(_rules(t), 0);
      });

      testWidgets('a dialog answered with the pointer leaves no rule on its '
          'opener', (t) async {
        _size(t);
        await t.pumpWidget(_host(_opener()));
        await t.tap(find.text('Delete'), kind: kind);
        await t.pumpAndSettle();
        // Open on its safe act, which holds the focus without a rule.
        expect(find.text('Cancel'), findsOneWidget);
        expect(_rules(t), 0, reason: 'open');
        await t.tap(find.text('Cancel'), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Cancel'), findsNothing);
        expect(_rules(t), 0, reason: 'answered');
        // A key brings the rule, on the opener.
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        expect(_rules(t), 1);
      });

      testWidgets('a dialog dismissed on its scrim leaves no rule', (t) async {
        _size(t);
        await t.pumpWidget(_host(_opener()));
        await t.tap(find.text('Delete'), kind: kind);
        await t.pumpAndSettle();
        await t.tapAt(const Offset(8, 760), kind: kind);
        await t.pumpAndSettle();
        expect(find.text('Cancel'), findsNothing);
        expect(_rules(t), 0);
      });
    });
  }

  testWidgets('on a phone a touch leaves no rule either', (t) async {
    _size(t);
    await t.pumpWidget(_host(_opener()));
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(_rules(t), 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
