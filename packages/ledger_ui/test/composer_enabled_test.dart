// The composer's text says it takes typing, as a text field's node does. On
// the web a text node that says nothing of it is a disabled input: with a
// screen reader on, a click left the browser's focus on the page and typing
// went nowhere.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets('the composer says it is enabled', (tester) async {
    final semantics = tester.ensureSemantics();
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
        home: Padding(
          padding: const EdgeInsets.all(24),
          child: LedgerComposer(
            hintText: 'Write a comment',
            onSubmitted: () {},
          ),
        ),
      ),
    );
    final entry = tester.getSemantics(find.byType(EditableText));
    final data = entry.getSemanticsData();
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    expect(data.label, 'Write a comment');
    semantics.dispose();
  });
}
