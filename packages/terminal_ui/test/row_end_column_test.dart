// In a narrow list every row's words at the end stand beside the subtitle,
// short title or long (a long one wraps), so the ends keep one column. On a
// line they share they take at most half the row; on a line of their own
// they may take all of it, and where they are longer they go on under it.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

void main() {
  setUpAll(loadFaces);

  testWidgets('the status stands beside the author, short title or long', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        home: TermTheme(
          data: TermThemeData.dark(),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 390,
              child: Column(
                children: [
                  for (final (title, status) in const [
                    ('Beloved', 'to read'),
                    ('A Psalm for the Wild-Built and the Long Way', 'reading'),
                  ])
                    TermListTile(
                      title: Text(title),
                      subtitle: const Text('an author'),
                      trailing: Text(status),
                      onTap: () {},
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // The long title wraps; the status stands beside its author, at the end,
    // as the short title's does.
    final short = tester.getRect(find.text('to read'));
    final long = tester.getRect(find.text('reading'));
    expect(
      short.top,
      greaterThanOrEqualTo(tester.getRect(find.text('Beloved')).bottom - 0.5),
    );
    expect(short.right, closeTo(long.right, 0.5));
    final authors = find.text('an author');
    expect(
      short.center.dy,
      closeTo(tester.getRect(authors.first).center.dy, 0.5),
    );
    expect(
      long.center.dy,
      closeTo(tester.getRect(authors.last).center.dy, 0.5),
    );
  });

  const long = 'waiting at the library since the spring, then lent twice';
  Future<void> row(WidgetTester tester, double width) => tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      home: TermTheme(
        data: TermThemeData.dark(),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: TermListTile(
              title: const Text('Beloved'),
              subtitle: const Text('Toni Morrison'),
              trailing: const Text(long),
              onTap: () {},
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('on lines of their own (390) the words at the end are whole, '
      'within the row', (tester) async {
    await row(tester, 390);
    expect(tester.takeException(), isNull);
    // The row lays them out line by line.
    final ends = find.byWidgetPredicate(
      (w) =>
          w is Text && (w.data?.isNotEmpty ?? false) && long.contains(w.data!),
    );
    expect(
      tester.widgetList<Text>(ends).map((line) => line.data).join(' '),
      long,
    );
    final author = tester.getRect(find.text('Toni Morrison'));
    final tile = tester.getRect(find.byType(TermListTile));
    for (var i = 0; i < ends.evaluate().length; i++) {
      final end = tester.getRect(ends.at(i));
      expect(end.top, greaterThanOrEqualTo(author.bottom - 0.5));
      expect(end.right, lessThanOrEqualTo(tile.right + 0.5));
      expect(end.height, closeTo(TermThemeData.dark().grid.lineHeight, 0.5));
    }
    expect(tester.getSize(ends.first).width, greaterThan(390 / 2));
  });

  testWidgets('on a line they share (800) the words at the end take at most '
      'half the row', (tester) async {
    await row(tester, 800);
    expect(tester.takeException(), isNull);
    final end = tester.getRect(find.text(long));
    expect(end.width, lessThanOrEqualTo(800 / 2 + 0.5));
    expect(
      end.center.dy,
      closeTo(tester.getRect(find.text('Toni Morrison')).center.dy, 0.5),
    );
  });
}
