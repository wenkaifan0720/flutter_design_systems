// The current place in a phone's navigation bar carries Carbon's 2 px rule
// whole along its top, over the bar's 1 px hairline (Carbon's selected tab
// border stands in for the rule under it); the other places keep the
// hairline alone, also under a pointer's wash. Before, the hairline was laid
// over the places and ate the rule's first pixel.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';
import 'support/pixels.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the current place\'s rule shows 2 px (${brightness.name})', (
      tester,
    ) async {
      final key = GlobalKey();
      await pumpCarbon(
        tester,
        Builder(
          builder: (context) => RepaintBoundary(
            key: key,
            child: CarbonNavigationBar(
              destinations: const [
                CarbonDestination(
                  icon: CarbonIcon(CarbonIcons.home),
                  label: 'Overview',
                ),
                CarbonDestination(
                  icon: CarbonIcon(CarbonIcons.book),
                  label: 'Books',
                ),
                CarbonDestination(
                  icon: CarbonIcon(CarbonIcons.settings),
                  label: 'Settings',
                ),
              ],
              selectedIndex: 1,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
        brightness: brightness,
      );
      final c = CarbonTheme.of(tester.element(find.byType(CarbonNavigationBar)))
          .colors;
      final shot = await Shot.of(tester, key);
      final third = shot.width ~/ 3;
      final current = third + third ~/ 2;
      final other = third ~/ 2;
      for (final y in [0, 1]) {
        expect(
          apart(shot.at(current, y), c.interactive),
          lessThan(3),
          reason: 'current place, row $y',
        );
      }
      expect(apart(shot.at(current, 2), c.interactive), greaterThan(40));
      expect(apart(shot.at(other, 0), c.borderSubtle01), lessThan(3));
      expect(apart(shot.at(other, 1), c.interactive), greaterThan(40));
    });
  }
}
