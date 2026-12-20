// A text area's first line stands as far under its label as a text
// field's line does: its paper began 8 higher, the label tight on the words.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets('a text area\'s first line stands as a field\'s', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final notes = TextEditingController(text: 'Use the courtyard entrance.');
    addTearDown(notes.dispose);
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LedgerTextField(labelText: 'Title'),
                const SizedBox(height: 24),
                LedgerTextArea(labelText: 'Notes', controller: notes),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    double firstLineUnderLabel(String label, Type field) {
      final top = tester.getRect(find.text(label)).bottom;
      final editable = find.descendant(
        of: find.byType(field),
        matching: find.byType(EditableText),
      );
      // The first line's caret: where its words stand.
      final render = tester.state<EditableTextState>(editable).renderEditable;
      final caret = render.getLocalRectForCaret(const TextPosition(offset: 0));
      return render.localToGlobal(caret.center).dy - top;
    }

    expect(
      firstLineUnderLabel('NOTES', LedgerTextArea),
      // A field nudges its one line to stand its capitals on the box's
      // middle (2 at this size); the paper's lines keep to their rules.
      closeTo(firstLineUnderLabel('TITLE', LedgerTextField), 2.5),
    );
  });
}
