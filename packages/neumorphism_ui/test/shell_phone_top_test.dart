// An app on the shell gets the documented phone top: each place's root page stands under the shell's header, with the
// page's actions at its end and its lead in the header's place; a pushed page shows its own bar; at a desktop's width
// the header heads the pilaster alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show loadNeumorphicFonts;
import 'support/plain_page.dart';

const _places = [
  NeumorphicDestination(
    label: Text('Books'),
    icon: Icon(NeumorphicGlyphs.bookOpen),
  ),
  NeumorphicDestination(
    label: Text('Settings'),
    icon: Icon(NeumorphicGlyphs.settings),
  ),
];

Future<GlobalKey<NavigatorState>> _pump(
  WidgetTester t, {
  double width = 390,
  double maxWidth = 1200,
  Widget? lead,
  Widget? header = const NeumorphicBrandRow(name: Text('Shelf')),
}) async {
  t.view.physicalSize = Size(width, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final books = GlobalKey<NavigatorState>();
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      debugShowCheckedModeBanner: false,
      builder: (context, page) => NeumorphicHost(child: page!),
      home: NeumorphicAppShell(
        header: header,
        navigatorKeys: [books, GlobalKey<NavigatorState>()],
        destinations: _places,
        branches: [
          (context) => NeumorphicScaffold(
            maxWidth: maxWidth,
            lead: lead,
            actions: [
              NeumorphicIconButton(
                const Icon(NeumorphicGlyphs.plus),
                semanticLabel: 'Add a book',
                onPressed: () {},
              ),
            ],
            topBar: const NeumorphicAppBar(title: Text('Books')),
            body: const Text('Every book'),
          ),
          (context) => const NeumorphicScaffold(body: Text('Settings page')),
        ],
      ),
    ),
  );
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
  return books;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final width in [390.0, 800.0]) {
    testWidgets(
      'a root page stands under the header, its actions at the end (${width.toInt()})',
      (t) async {
        await _pump(t, width: width);
        expect(find.text('Shelf'), findsOneWidget);
        final brand = t.getRect(find.text('Shelf'));
        final add = t.getRect(find.byType(NeumorphicIconButton));
        final title = t.getRect(find.text('Books').first);
        // The top of the page, above the page's own title.
        expect(brand.top, lessThan(60));
        expect(brand.bottom, lessThanOrEqualTo(title.top));
        // The key at the end of the same line, on the page's margin.
        expect(add.right, closeTo(width - 20, 4));
        expect(
          (add.center.dy - brand.center.dy).abs(),
          lessThan(add.height / 2),
        );
      },
    );
  }

  testWidgets("on a tablet the top keeps to the page's measure", (t) async {
    await _pump(t, width: 800, maxWidth: 600);
    final page = t.getRect(find.text('Books').first);
    final brand = t.getRect(find.byType(NeumorphicBrandRow));
    final add = t.getRect(find.byType(NeumorphicIconButton));
    // The page stands centred at 600, its words 20 in from its edges.
    expect(page.left, closeTo(120, 1));
    expect(brand.left, closeTo(page.left, 1));
    expect(add.right, closeTo(680, 1));
  });

  testWidgets("a root's lead stands in the header's place", (t) async {
    await _pump(t, lead: const Text('All shelves'));
    expect(find.text('All shelves'), findsOneWidget);
    expect(find.text('Shelf'), findsNothing);
    expect(find.byType(NeumorphicIconButton), findsOneWidget);
  });

  testWidgets('a pushed page shows its own bar, not the header', (t) async {
    final books = await _pump(t);
    books.currentState!.push(
      NeumorphicPageRoute<void>(
        builder: (context) => NeumorphicScaffold(
          actions: [
            NeumorphicIconButton(
              const Icon(NeumorphicGlyphs.trash2),
              semanticLabel: 'Delete',
              onPressed: () {},
            ),
          ],
          topBar: const NeumorphicAppBar(title: Text('Stoner')),
          body: const Text('A book'),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Stoner'), findsOneWidget);
    expect(find.text('Shelf'), findsNothing);
    expect(find.bySemanticsLabel('Delete'), findsNothing);
  });

  testWidgets('at a desktop the header heads the pilaster once', (t) async {
    await _pump(t, width: 1440);
    expect(find.text('Shelf'), findsOneWidget);
    expect(t.getRect(find.text('Shelf')).left, lessThan(272));
    expect(find.bySemanticsLabel('Add a book'), findsNothing);
  });

  testWidgets('with no header and nothing of its own a root has no top', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: neumorphicPages,
        debugShowCheckedModeBanner: false,
        builder: (context, page) => NeumorphicHost(child: page!),
        home: NeumorphicAppShell(
          destinations: _places,
          branches: [
            (context) => const NeumorphicScaffold(body: Text('Every book')),
            (context) => const NeumorphicScaffold(body: Text('Settings page')),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Every book')).top, lessThan(40));
  });
}
