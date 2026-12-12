// Counts stand in the reader's own digits on tabs, filters, chips and badges:
// in Arabic, 12 is written ١٢.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'tab bar': (
      MinimalTabBar(
        tabs: const [Text('a'), Text('b')],
        counts: const [12, null],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
      '١٢',
    ),
    'filter': (
      MinimalFilter(const Text('a'), count: 12, onPressed: () {}),
      '١٢',
    ),
    'chip': (MinimalChip(const Text('a'), count: 12, onPressed: () {}), '١٢'),
    'badge': (const MinimalBadge(count: 12), '١٢'),
    'badge past its most': (const MinimalBadge(count: 120), '٩٩+'),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        MinimalApp(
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
