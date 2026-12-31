// The action of a toast ends as far from its edge as the toast begins.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('as much room after the action as before its mark', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page');
    await tester.pumpWidget(
      const LedgerApp(
        currency: 'USD',
        home: SizedBox.expand(key: page),
      ),
    );
    await tester.pump();
    LedgerToast.show(
      tester.element(find.byKey(page)),
      'Kept',
      actionLabel: 'Undo',
      onActionPressed: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    // The toast stands in the middle of the window.
    final start = tester.getRect(find.byType(LedgerToastCard)).left + 14;
    final end = tester.getRect(find.text('Undo')).right;
    expect(start, closeTo(1200 - end, .5));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('what it returns closes the toast', (tester) async {
    const page = ValueKey('page');
    await tester.pumpWidget(
      const LedgerApp(
        currency: 'USD',
        home: SizedBox.expand(key: page),
      ),
    );
    final toast = LedgerToast.show(tester.element(find.byKey(page)), 'Saved')!;
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    toast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
