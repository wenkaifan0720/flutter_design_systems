// Counts stand in the reader's own digits on tabs, chips, badges and filters:
// in Arabic, 12 is written ١٢.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'tabs': (
      LedgerTabs(
        tabs: const [Text('a'), Text('b')],
        counts: const [12, null],
        selectedIndex: 0,
        onSelected: (_) {},
      ),
      '١٢',
    ),
    'chip': (LedgerChip(const Text('a'), count: 12, onTap: () {}), '١٢'),
    'badge': (
      const LedgerBadge(count: 12, child: SizedBox.square(dimension: 24)),
      '١٢',
    ),
    'badge past its most': (
      const LedgerBadge(count: 120, child: SizedBox.square(dimension: 24)),
      '٩٩+',
    ),
    'filters in force': (
      LedgerSearchEntry(
        hintText: 'a',
        onTap: () {},
        onFilterPressed: () {},
        filterCount: 12,
      ),
      '١٢',
    ),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'EUR',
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
