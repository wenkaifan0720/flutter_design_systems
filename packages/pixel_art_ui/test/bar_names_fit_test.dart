// A phone's bar of five places, two with long names: each name keeps to one
// line, the bar sharing its width by the names where even shares can't hold
// the longest at the smallest pixel size.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a bar keeps each place name on a line when the bar has room', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.reset);
    const names = ['Today', 'Tasks', 'Projects', 'Time', 'Settings'];
    await tester.pumpWidget(
      PixelApp(
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.bottomCenter,
          child: PixelNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: [
              for (final name in names)
                PixelDestination(
                  icon: const PixelIcon(PixelIcons.home),
                  label: name,
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final line = tester.getSize(find.text('Today')).height;
    for (final name in names) {
      expect(
        tester.getSize(find.text(name)).height,
        line,
        reason: '$name keeps to one line',
      );
    }
  });
}
