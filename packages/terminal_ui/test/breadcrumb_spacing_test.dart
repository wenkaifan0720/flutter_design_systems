// A breadcrumb prints its path evenly: a cell either side of each '/',
// however long each crumb is, where a short crumb's tap target is wider
// than its words.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

void main() {
  setUpAll(loadFaces);

  testWidgets('a cell either side of each slash', (tester) async {
    late double cell;
    await tester.pumpWidget(
      TermApp(
        home: Builder(
          builder: (context) {
            cell = context.termGrid.cellWidth;
            return Center(
              child: TermBreadcrumb(
                crumbs: [
                  (label: 'Tasks', onPressed: () {}),
                  (label: 'Open studio', onPressed: () {}),
                  (label: 'Proof the studio map', onPressed: null),
                ],
              ),
            );
          },
        ),
      ),
    );
    final slashes = find.text('/');
    expect(slashes, findsNWidgets(2));
    final words = [
      tester.getRect(find.text('Tasks')),
      tester.getRect(find.text('Open studio')),
      tester.getRect(find.text('Proof the studio map')),
    ];
    for (var i = 0; i < 2; i++) {
      final slash = tester.getRect(slashes.at(i));
      expect(slash.left - words[i].right, moreOrLessEquals(cell, epsilon: 0.5));
      expect(
        words[i + 1].left - slash.right,
        moreOrLessEquals(cell, epsilon: 0.5),
      );
    }
  });
}
