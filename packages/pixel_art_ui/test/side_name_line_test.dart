// A side column's name stands in a band as tall as an app bar, so it reads on
// one line with the title of the page beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  testWidgets("a side column's name reads on one line with the page's title", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(
        PixelScaffold(
          header: const Text('Stint'),
          destinations: const [
            PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Today'),
            PixelDestination(icon: PixelIcon(PixelIcons.tasks), label: 'Notes'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [PixelAppBar(title: Text('Inbox'))],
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
