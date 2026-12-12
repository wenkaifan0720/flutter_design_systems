// A badge's count stands in the reader's own digits: in Arabic, 12 is read
// out ١٢ (the face painted it so already).
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'badge': (
      const StudioBadge(count: 12, child: SizedBox.square(dimension: 24)),
      '١٢',
    ),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        StudioApp(
          locale: const Locale('ar'),
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          home: Center(child: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.semantics.byPredicate((node) => node.value == digits),
        findsOne,
      );
    });
  }
}
