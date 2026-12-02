// A toast stands where Material's SnackBar stands under the same shell: on a desktop's masthead shell, whose page
// column keeps the masthead's start keyline, a page's Scaffold spans the window under the masthead and its SnackBar
// centres on the window, not on the column; so does the toast. Left to right and right to left.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

Widget _app(TextDirection direction, Widget Function(BuildContext) page) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        ComicLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: ComicHost(child: child!),
      ),
      home: ComicAppShell.branches(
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
        branches: [page, (context) => const SizedBox()],
      ),
    );

Widget _rows(void Function(BuildContext) seen) => Builder(
  builder: (context) {
    seen(context);
    return ComicListSection(
      children: [
        for (final (i, title) in ['Piranesi', 'Stoner'].indexed)
          ComicListTile(isFirst: i == 0, title: Text(title), onPressed: () {}),
      ],
    );
  },
);

void main() {
  setUpAll(loadComicFonts);

  for (final direction in TextDirection.values) {
    testWidgets(
      '${direction.name}: a desktop toast centres where a SnackBar does',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        // Material: a page's Scaffold under the shell, its column at the start, a floating SnackBar as wide as a toast.
        late BuildContext material;
        await tester.pumpWidget(
          _app(
            direction,
            (context) => Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ComicScaffold.readableWidth,
                  ),
                  child: _rows((c) => material = c),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        ScaffoldMessenger.of(material).showSnackBar(
          const SnackBar(
            content: Text('Saved Piranesi'),
            behavior: SnackBarBehavior.floating,
            width: 560,
          ),
        );
        await tester.pumpAndSettle();
        final bar = tester.getRect(
          find
              .descendant(
                of: find.byType(SnackBar),
                matching: find.byType(Material),
              )
              .first,
        );
        ScaffoldMessenger.of(material).removeCurrentSnackBar();
        await tester.pumpAndSettle();

        // Comic: the same shell, its own page, a toast.
        late BuildContext comic;
        await tester.pumpWidget(
          _app(
            direction,
            (context) => ComicScaffold(
              topBar: const ComicAppBar(title: Text('Books')),
              body: _rows((c) => comic = c),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final column = tester.getRect(find.byType(ComicListSection));
        showComicToast(comic, 'Saved Piranesi', tone: ComicTone.success);
        await tester.pumpAndSettle();
        final toast = tester.getRect(find.byType(ComicToast));

        expect(
          toast.center.dx,
          moreOrLessEquals(bar.center.dx, epsilon: 0.5),
          reason: "the toast centres where Material's SnackBar does",
        );
        expect(
          (column.center.dx - toast.center.dx).abs(),
          greaterThan(100),
          reason: 'the shell leaves the column at the start: the case measured',
        );
        expect(toast.bottom, lessThanOrEqualTo(900 - 16));
        await tester.pump(const Duration(seconds: 12));
        await tester.pumpAndSettle();
      },
    );
  }
}
