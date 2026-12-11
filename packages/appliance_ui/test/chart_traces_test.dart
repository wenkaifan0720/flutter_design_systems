// The display's first trace is its own ink (ApplianceColors.onDisplay), in
// every finish by day and by night: the charts draw their readings in the
// glass's ink, as a monitor does, and keep the signal
// (ApplianceColors.displaySignal) for the one reading picked and an app's
// today. (Until 5.2 every chart's first trace was the signal, so a whole
// chart lit up in the colour that should single one figure out.)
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
        final lamps = [
          for (final lamp in tester.widgetList<ApplianceLamp>(
            find.byType(ApplianceLamp),
          ))
            lamp.color!,
        ];
        expect(lamps.first, c.onDisplay);
        expect(lamps[1], c.ready);
        expect(lamps, isNot(contains(c.displaySignal)));
      });
    }
  }

  test("warm's picked reading is today's", () {
    expect(ApplianceColors.light.displaySignal, const Color(0xFFD0550E));
    expect(ApplianceColors.dark.displaySignal, ApplianceColors.dark.signal);
  });
}
