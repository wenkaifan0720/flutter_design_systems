// A badge's count stands in the reader's own digits: in Arabic, 12 is written
// ١٢.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'badge': (
      ComicIconButton(
        const Text('a'),
        semanticLabel: 'a',
        onPressed: () {},
        badge: 12,
      ),
      '١٢',
    ),
    'badge past its most': (
      ComicIconButton(
        const Text('a'),
        semanticLabel: 'a',
        onPressed: () {},
        badge: 120,
      ),
      '٩٩+',
    ),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        ComicApp(
          locale: const Locale('ar'),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: Center(child: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(digits), findsOne);
      expect(find.textContaining(RegExp('[0-9]')), findsNothing);
    });
  }
}
