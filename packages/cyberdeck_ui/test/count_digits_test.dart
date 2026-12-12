// A count stands in the reader's own digits: in Arabic, 12 is written ١٢.
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final counts = <String, (Widget, String)>{
    'badge': (const CyberdeckBadge(count: 12), '١٢'),
    'avatar group': (
      const CyberdeckAvatarGroup(
        avatars: [CyberdeckAvatar(initials: 'ع')],
        overflowCount: 12,
      ),
      '+١٢',
    ),
    'pie chart': (
      const CyberdeckDonutChart(
        semanticLabel: 'أجزاء',
        slices: [
          RawPieSlice(label: 'أ', value: 7),
          RawPieSlice(label: 'ب', value: 5),
        ],
      ),
      '١٢',
    ),
  };
  for (final MapEntry(key: name, value: (widget, digits)) in counts.entries) {
    testWidgets('$name: the count in Arabic digits', (tester) async {
      await tester.pumpWidget(
        CyberdeckApp(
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
