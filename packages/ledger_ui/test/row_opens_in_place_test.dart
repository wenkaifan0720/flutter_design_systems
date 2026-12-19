// A row whose press opens something on the page (a dialog, a viewer) is heard
// as a button; one that goes somewhere stays a link.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

Future<SemanticsData> _row(WidgetTester tester, {required bool inPlace}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, page) => LedgerHost(currency: 'USD', child: page!),
      home: plainPage(
        LedgerRow(
          title: const Text('site-plan.png'),
          subtitle: const Text('1.2 MB'),
          opensInPlace: inPlace,
          onTap: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getSemantics(find.text('site-plan.png')).getSemanticsData();
}

void main() {
  testWidgets('a row that opens something in place is a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final row = await _row(tester, inPlace: true);
    expect(row.flagsCollection.isButton, isTrue);
    expect(row.flagsCollection.isLink, isFalse);
    expect(row.hasAction(SemanticsAction.tap), isTrue);
    expect(row.label, contains('1.2 MB'));
    handle.dispose();
  });

  testWidgets('a row that goes somewhere stays a link', (tester) async {
    final handle = tester.ensureSemantics();
    final row = await _row(tester, inPlace: false);
    expect(row.flagsCollection.isLink, isTrue);
    expect(row.flagsCollection.isButton, isFalse);
    handle.dispose();
  });
}
