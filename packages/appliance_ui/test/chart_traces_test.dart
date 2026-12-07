// The display's first trace is the colours' signal on the glass
// (ApplianceColors.displaySignal), in every finish by day and by night: by
// day a deeper tone of the signal than the key's, never the signal's words,
// which are deep enough for the housing and read muddy on the glass.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palettes.dart';

void main() {
  for (final name in [for (final p in appliancePalettes) p.id]) {
    for (final b in Brightness.values) {
      testWidgets('$name, ${b.name}: the first trace', (tester) async {
        final theme = paletteNamed(name).theme(b);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: ApplianceTheme(
              data: theme,
              child: const Center(
                child: ApplianceDonutChart(
                  semanticLabel: 'Hours',
                  slices: [('Design', 3), ('Build', 2)],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final c = theme.colors;
        final first = tester
            .widgetList<ApplianceLamp>(find.byType(ApplianceLamp))
            .first
            .color!;
        expect(first, c.displaySignal);
        expect(first, isNot(c.signalText));
      });
    }
  }

  test("warm's first trace is today's", () {
    expect(ApplianceColors.light.displaySignal, const Color(0xFFD0550E));
    expect(ApplianceColors.dark.displaySignal, ApplianceColors.dark.signal);
  });
}
