// A disclosure's small line is heard after its name, as it reads on screen:
// a folded "Dates" line with the range beside it says the range too.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  testWidgets('a disclosure is heard with its small line', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const RetroDesktopApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: RetroDesktopDisclosure(
            title: Text('Dates'),
            subtitle: Text('Sep 7 – Dec 18, 2026'),
            child: Text('The calendar'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final heard = <String>[];
    void walk(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.flagsCollection.isButton) {
        heard.add('${data.label}|${data.value}');
      }
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(heard.toSet(), {'Dates|Sep 7 – Dec 18, 2026'});
    semantics.dispose();
  });
}
