// A side column's name stands in a band as tall as an app bar, so it reads on
// one line with the title of the page beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  testWidgets("a side column's name reads on one line with the page's title", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Sora's own line, not the test font's, sets where a top-aligned name
    // would fall.
    await loadSora();
    await tester.pumpWidget(
      HologramApp(
        home: HologramScaffold(
          // A mark taller than the name's line, as an app's mark is.
          header: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(dimension: 32),
              SizedBox(width: 8),
              Text('Stint'),
            ],
          ),
          destinations: const [
            HologramDestination(icon: Text('◇'), label: 'Today'),
            HologramDestination(icon: Text('▢'), label: 'Notes'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [HologramAppBar(title: Text('Inbox'))],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.getCenter(find.text('Stint'));
    final title = tester.getCenter(find.text('Inbox'));
    expect(name.dx, lessThan(title.dx));
    expect(name.dy, moreOrLessEquals(title.dy, epsilon: 0.5));
  });
}
