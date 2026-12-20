// A side column's name stands in a band as tall as an app bar, so it reads on
// one line with the title of the page beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets("a side column's name reads on one line with the page's title", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: keycapPages,
        builder: (context, app) =>
            KeycapHost(brightness: Brightness.light, child: app!),
        home: KeycapScaffold(
          header: const Text('Stint'),
          destinations: const [
            KeycapDestination(
              icon: Icon(IconData(0xe000)),
              label: Text('Notes'),
            ),
            KeycapDestination(
              icon: Icon(IconData(0xe001)),
              label: Text('Folders'),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [KeycapAppBar(title: Text('Inbox'))],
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
