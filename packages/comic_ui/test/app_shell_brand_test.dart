// ComicAppShell.brand shows where its doc says: at the masthead's start from 1024 wide, and on a phone or a tablet on
// the bar of a page whose ComicAppBar has no title; a titled page letters its own title there, as Material's AppBar.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

Future<void> _shell(WidgetTester tester, double width, {String? title}) async {
  await tester.runAsync(comicLoadFonts);
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        ComicLocalizations.delegate,
      ],
      home: ComicHost(
        child: ComicAppShell(
          brand: 'Shelf',
          destinations: const [
            ComicNavItem(
              label: 'Books',
              short: 'Books',
              icon: Icon(ComicGlyphs.book),
            ),
            ComicNavItem(
              label: 'Settings',
              short: 'Settings',
              icon: Icon(ComicGlyphs.settings),
            ),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: ComicScaffold(
            topBar: ComicAppBar(title: title == null ? null : Text(title)),
            body: const Text('A page'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _lettered(String words) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == words.toLowerCase(),
);

void main() {
  for (final width in const [390.0, 800.0]) {
    testWidgets('at $width an untitled page\'s bar letters the brand', (
      tester,
    ) async {
      await _shell(tester, width);
      expect(find.byType(ComicLogo), findsOneWidget);
    });

    testWidgets('at $width a titled page letters its title, not the brand', (
      tester,
    ) async {
      await _shell(tester, width, title: 'Books on the shelf');
      expect(find.byType(ComicLogo), findsNothing);
      expect(_lettered('Books on the shelf'), findsOneWidget);
    });
  }

  testWidgets('at 1440 the masthead letters the brand over a titled page', (
    tester,
  ) async {
    await _shell(tester, 1440, title: 'Books on the shelf');
    expect(find.byType(ComicLogo), findsOneWidget);
    final logo = tester.getRect(find.byType(ComicLogo));
    expect(logo.top, lessThan(90), reason: 'In the masthead');
    expect(logo.left, lessThan(120), reason: 'At its start');
  });
}
