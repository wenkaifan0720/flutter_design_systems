// A badge's count stands in the reader's own digits: in Arabic, 12 is written
// ١٢.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'badge': (const ExpressiveBadge.count(12), '١٢'),
    'badge past its most': (const ExpressiveBadge.count(1200), '٩٩٩+'),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        ExpressiveApp(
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
