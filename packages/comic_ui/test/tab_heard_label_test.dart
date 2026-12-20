// A tab can be heard saying more than it shows, a count its widget draws as a
// badge, while its words alone size it: a name heard longer than it is drawn
// made a phone's tabs scroll, the bar hugging its tabs only while a count
// showed.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The names the tabs are heard by.
List<String> _heard(WidgetTester tester) => [
  for (final e in find.bySemanticsLabel(RegExp('Comments')).evaluate())
    tester
        .getSemantics(find.byElementPredicate((x) => identical(x, e)))
        .label
        .split('\n')
        .first,
];

void main() {
  setUpAll(comicLoadFonts);

  Future<RawTabBar> pump(WidgetTester tester, {List<String>? heard}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ComicApp(
        home: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ComicTabBar(
              tabs: const ['Details', 'Comments'],
              semanticLabels: heard,
              tabWidgets: const [
                Text('Details'),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [Text('Comments'), ComicBadge(2)],
                ),
              ],
              onTap: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.widget<RawTabBar>(find.byType(RawTabBar));
  }

  testWidgets('a tab is heard by its semantic label, sized by its words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final bar = await pump(
      tester,
      heard: const ['Details', 'Comments, 2 unread'],
    );
    expect(bar.isScrollable, isFalse, reason: 'the tabs share the row');
    expect(_heard(tester), contains('Comments, 2 unread'));
    // The badge's row fits its tab's share, uncut.
    final row = tester.getRect(find.byType(Row).last);
    final cell = tester.getRect(find.byType(RawTabBar));
    expect(row.right, lessThanOrEqualTo(cell.right));
    handle.dispose();
  });

  testWidgets('with no semantic labels a tab is heard by its words', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    expect(_heard(tester), contains('Comments'));
    handle.dispose();
  });
}
