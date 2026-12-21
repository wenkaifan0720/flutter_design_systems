import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  // A narrow row keeps its words' line breaks, as Material's ListTile does:
  // each line wraps on its own.
  testWidgets("a narrow row keeps its subtitle's line breaks", (tester) async {
    await tester.runAsync(termLoadFonts);
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: TermListTile(
              title: Text('Maya Reed'),
              subtitle: Text('Studio lead\nNow: Proof the studio map'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final shown = [
      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(TermListTile),
          matching: find.byType(Text),
        ),
      ))
        if (text.data != 'Maya Reed') text.data,
    ];
    expect(shown, ['Studio lead', 'Now: Proof the studio map']);
  });
}
