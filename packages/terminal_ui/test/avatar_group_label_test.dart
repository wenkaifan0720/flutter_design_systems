import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // An app names the people in its own words: a screen reader hears its
  // label, not the names one by one.
  testWidgets('an avatar group says its semantic label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const TermApp(
        home: Center(
          child: TermAvatarGroup(
            names: ['Noor Haddad', 'Inez Park'],
            semanticLabel: 'People on it: Noor Haddad, Inez Park',
          ),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel('People on it: Noor Haddad, Inez Park'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
