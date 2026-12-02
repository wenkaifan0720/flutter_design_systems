// The other way in, documented under "Good to know": an app that keeps
// Flutter's MaterialApp hosts Ledger in its builder, and every page, dialog
// and toast is Ledger's as under LedgerApp.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('MaterialApp with LedgerHost in its builder hosts Ledger', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => LedgerHost(
          currency: 'USD',
          brightness: Brightness.dark,
          child: child!,
        ),
        home: Builder(
          builder: (context) => LedgerScreen(
            topBar: const LedgerTopBar(title: Text('Accounts')),
            body: LedgerButton.filled(
              const Text('Save'),
              onPressed: () => LedgerToast.show(context, 'Saved'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Accounts'));
    expect(LedgerTheme.of(context).isDark, isTrue);
    expect(
      LedgerTheme.of(context).background,
      LedgerThemeData.dark().background,
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Saved'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
