// A message composer's send ring stands on its one line's middle: bottom
// aligned, it sat 11 under the pill's top and 5 over its foot. As the words
// grow it keeps to the last line, as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets(
    'send stands on one line\'s middle',
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final text = TextEditingController(text: 'Looks good');
      addTearDown(text.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: ledgerPages,
          debugShowCheckedModeBanner: false,
          builder: (context, page) => LedgerHost(
            currency: 'USD',
            brightness: Brightness.light,
            child: page!,
          ),
          home: plainPage(
            Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: Alignment.topCenter,
                child: LedgerComposer(
                  controller: text,
                  sendLabel: 'Send',
                  onSubmitted: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final pill = tester.getRect(find.byType(LedgerComposer));
      final send = tester.getRect(
        find.descendant(
          of: find.byType(LedgerComposer),
          matching: find.bySemanticsLabel('Send'),
        ),
      );
      expect(send.center.dy, closeTo(pill.center.dy, 0.5));
    },
  );
}
