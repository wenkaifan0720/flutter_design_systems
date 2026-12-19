// A tab's name with a badge after it (a Text.rich) reads in the same
// capitals as a plain one, its badge as given; a screen reader hears it as
// written.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a rich tab name is set in capitals as a plain one', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      CyberdeckApp(
        home: Center(
          child: CyberdeckTabBar(
            selectedIndex: 0,
            onChanged: (_) {},
            tabs: const [
              Text('Details'),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'Comments'),
                    WidgetSpan(child: CyberdeckBadge(count: 2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('DETAILS'), findsOneWidget);
    // Drawn in capitals (a span's plain text with its label is as written).
    final drawn = [
      for (final r in tester.widgetList<RichText>(find.byType(RichText)))
        r.text.toPlainText(includeSemanticsLabels: false),
    ];
    expect(drawn, contains(startsWith('COMMENTS')));
    expect(find.bySemanticsLabel(RegExp('Comments')), findsOneWidget);
    semantics.dispose();
  });
}
