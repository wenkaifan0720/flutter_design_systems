// A page's footer keeps the page's sides: a form that sets its own
// padding (20 at the sides) had its Save at the kit's 24, out of line with
// its fields.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the footer keeps the page\'s sides (${direction.name})', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: ledgerPages,
          debugShowCheckedModeBanner: false,
          builder: (context, page) => LedgerHost(
            currency: 'USD',
            brightness: Brightness.light,
            child: Directionality(textDirection: direction, child: page!),
          ),
          home: LedgerScreen.form(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
            footer: LedgerButton.filled(
              const Text('Save'),
              expand: true,
              onPressed: () {},
            ),
            body: const LedgerTextField(labelText: 'Title'),
          ),
        ),
      );
      await tester.pump();
      final field = tester.getRect(find.byType(LedgerTextField));
      final save = tester.getRect(find.byType(LedgerButton));
      expect(save.left, field.left);
      expect(save.right, field.right);
    });
  }
}
