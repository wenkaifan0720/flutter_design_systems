// A badge's figure reads 4.5:1 on its square in every theme: Red 60, where
// Carbon's badge indicator takes support-error (Red 50 in the dark themes,
// 3.4:1 under white).
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a badge figure reads 4.5:1, ${brightness.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        CarbonApp(
          brightness: brightness,
          home: const Center(child: CarbonBadge(count: 2)),
        ),
      );
      await tester.pumpAndSettle();
      final figure = tester.widget<Text>(find.text('2'));
      final frame = tester.widget<CarbonFrame>(
        find.descendant(
          of: find.byType(CarbonBadge),
          matching: find.byType(CarbonFrame),
        ),
      );
      final ratio = _contrast(figure.style!.color!, frame.decoration.fill!);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });
  }
}
