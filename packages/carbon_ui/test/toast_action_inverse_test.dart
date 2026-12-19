// A high-contrast toast's action takes the toast's inverse ink, by day and
// by night: its words are the toast's words (`text-inverse`), never the
// page's tertiary ink, which on the inverse plane all but vanished. A
// low-contrast toast's action keeps the page's tertiary ink.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

Color _wordsOf(WidgetTester tester, String words) => tester
    .widget<RichText>(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == words,
      ),
    )
    .text
    .style!
    .color!;

void main() {
  for (final brightness in Brightness.values) {
    for (final low in [false, true]) {
      testWidgets(
        '${low ? 'low' : 'high'} contrast, ${brightness.name}: the action\'s ink',
        (tester) async {
          await pumpCarbon(
            tester,
            Builder(
              builder: (context) => CarbonButton(
                onPressed: () => showCarbonToast(
                  context,
                  'Task deleted',
                  lowContrast: low,
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
                child: const Text('Delete'),
              ),
            ),
            brightness: brightness,
          );
          await tester.tap(find.text('Delete'));
          await tester.pumpAndSettle();
          final c = CarbonTheme.of(tester.element(find.text('Delete'))).colors;
          final undo = _wordsOf(tester, 'Undo');
          final message = _wordsOf(tester, 'Task deleted');
          if (low) {
            expect(undo, c.buttonTertiary);
          } else {
            expect(undo, message);
            expect(undo, c.textInverse);
          }
        },
      );
    }
  }
}
