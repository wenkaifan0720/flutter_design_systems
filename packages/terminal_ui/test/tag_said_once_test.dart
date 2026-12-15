// A screen reader hears a tag's words once.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  testWidgets('a tag says its words once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const TermApp(
        home: Center(child: TermTag(label: Text('Draft'))),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(TermTag)),
      isSemantics(label: 'Draft'),
    );
    handle.dispose();
  });
}
