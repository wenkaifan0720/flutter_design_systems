import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _page(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: ComicTheme(
    data: ComicThemeData.offset(),
    child: Align(alignment: Alignment.topCenter, child: child),
  ),
);

bool _ruled(WidgetTester tester, String key) => tester
    .widget<ComicRuled>(
      find
          .descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(ComicRuled),
          )
          .first,
    )
    .rule;

void main() {
  testWidgets(
    'a list tells its first row, through a wrapper, to draw no rule above',
    (tester) async {
      await tester.pumpWidget(
        _page(
          const ComicList(
            children: [
              KeyedSubtree(
                key: ValueKey('wrapper'),
                child: Padding(
                  padding: EdgeInsets.zero,
                  child: ComicKvRow(
                    Text('Fat'),
                    Text('12 g'),
                    key: ValueKey('a'),
                  ),
                ),
              ),
              ComicKvRow(Text('Salt'), Text('1 g'), key: ValueKey('b')),
            ],
          ),
        ),
      );
      expect(_ruled(tester, 'a'), isFalse);
      expect(_ruled(tester, 'b'), isTrue);
    },
  );

  testWidgets("a section's rows hear their place too", (tester) async {
    await tester.pumpWidget(
      _page(
        const ComicListSection(
          children: [
            ComicListTile(key: ValueKey('a'), title: Text('One')),
            ComicListTile(key: ValueKey('b'), title: Text('Two')),
          ],
        ),
      ),
    );
    expect(_ruled(tester, 'a'), isFalse);
    expect(_ruled(tester, 'b'), isTrue);
  });

  testWidgets(
    "a row's own isFirst overrides its list, and a row on its own keeps its rule",
    (tester) async {
      await tester.pumpWidget(
        _page(
          const Column(
            children: [
              ComicList(
                children: [
                  ComicKvRow(
                    Text('Fat'),
                    Text('12 g'),
                    key: ValueKey('a'),
                    isFirst: false,
                  ),
                  ComicKvRow(
                    Text('Salt'),
                    Text('1 g'),
                    key: ValueKey('b'),
                    isFirst: true,
                  ),
                ],
              ),
              ComicKvRow(Text('Sugar'), Text('3 g'), key: ValueKey('c')),
            ],
          ),
        ),
      );
      expect(_ruled(tester, 'a'), isTrue);
      expect(_ruled(tester, 'b'), isFalse);
      expect(_ruled(tester, 'c'), isTrue);
    },
  );
}
