import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A table on a page that scrolls: rows that fit leave a swipe that starts on them to the page; rows that don't fit scroll first.
void main() {
  Future<ScrollController> pump(WidgetTester t, int rows) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(402, 874)),
          child: ScrollConfiguration(
            behavior: const GlassScrollBehavior(),
            child: ListView(
              controller: page,
              children: [
                const SizedBox(height: 300),
                SizedBox(
                  height: 320,
                  child: GlassTable(
                    columns: const [
                      GlassTableColumn(label: Text('Place')),
                      GlassTableColumn(label: Text('Country')),
                    ],
                    rows: [
                      for (var i = 0; i < rows; i++)
                        GlassTableRow(
                          cells: [Text('Place $i'), const Text('Norway')],
                          onSelectChanged: (_) {},
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    );
    return page;
  }

  for (final platform in [
    TargetPlatform.iOS,
    TargetPlatform.android,
    TargetPlatform.macOS,
  ]) {
    testWidgets(
      'on ${platform.name}, a swipe on rows that fit scrolls the page',
      (t) async {
        final page = await pump(t, 3);
        await t.drag(find.text('Place 1'), const Offset(0, -200));
        await t.pumpAndSettle();
        expect(page.offset, greaterThan(150));
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  testWidgets('given no height, it is as tall as its rows', (t) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final width in [390.0, 820.0]) {
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: Size(width, 874)),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    GlassTable(
                      columns: const [
                        GlassTableColumn(label: Text('Place')),
                        GlassTableColumn(label: Text('Country')),
                      ],
                      rows: [
                        for (var i = 0; i < 4; i++)
                          GlassTableRow(
                            cells: [Text('Place $i'), const Text('Norway')],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final table = t.getRect(find.byType(GlassTable));
      final last = t.getRect(find.text('Place 3'));
      expect(t.takeException(), isNull);
      expect(table.bottom, lessThan(last.bottom + 30), reason: '$width');
      expect(table.bottom, greaterThan(last.bottom), reason: '$width');
    }
  });

  testWidgets('rows that overflow scroll before the page does', (t) async {
    final page = await pump(t, 20);
    final rows = t.state<ScrollableState>(
      find.descendant(
        of: find.byType(GlassTable),
        matching: find.byType(Scrollable),
      ),
    );
    await t.drag(find.text('Place 2'), const Offset(0, -200));
    await t.pumpAndSettle();
    expect(rows.position.pixels, greaterThan(150));
    expect(page.offset, 0);
  });
}
