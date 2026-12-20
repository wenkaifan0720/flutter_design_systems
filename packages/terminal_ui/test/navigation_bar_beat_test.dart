// A phone's window list too narrow for equal cells keeps one beat between its
// names: the cells it can spare stand the same between each two, the ends
// taking what is left. An odd cell between two names read as a gap of its
// own: Stint's four places at 390 stood two cells apart, then one, then two.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

String _plain(RenderParagraph p) =>
    p.text.toPlainText(includeSemanticsLabels: false);

void main() {
  setUpAll(loadFaces);

  for (final width in const [360.0, 375.0, 390.0]) {
    for (final selected in const [0, 1, 3]) {
      testWidgets('names at ${width.toInt()}, ${selected + 1} current, '
          'stand evenly apart', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const names = ['Today', 'Tasks', 'Time', 'Settings'];
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: termPages,
            home: TermTheme(
              data: TermThemeData.light(),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TermNavigationBar(
                  destinations: [
                    for (final n in names)
                      TermNavigationDestination(label: Text(n)),
                  ],
                  selectedIndex: selected,
                  onDestinationSelected: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boxes = [
          for (final name in names)
            () {
              final p = tester
                  .renderObjectList<RenderParagraph>(find.byType(RichText))
                  .firstWhere((p) => _plain(p).startsWith(name));
              // The name's own letters, without its mark cell.
              final w = p
                  .getOffsetForCaret(
                    TextPosition(offset: name.length),
                    Rect.zero,
                  )
                  .dx;
              final at = p.localToGlobal(Offset.zero);
              return Rect.fromLTWH(at.dx, at.dy, w, p.size.height);
            }(),
        ];
        final gaps = [
          for (var i = 1; i < boxes.length; i++)
            boxes[i].left - boxes[i - 1].right,
        ];
        // Each name's letters: the gap after a name holds its mark's cell,
        // the same for every name.
        final cw = tester
            .element(find.byType(TermNavigationBar))
            .termGrid
            .cellWidth;
        expect(gaps.first, greaterThan(cw), reason: '$gaps');
        for (final g in gaps) {
          expect(
            g,
            moreOrLessEquals(gaps.first, epsilon: 0.01),
            reason: '$gaps',
          );
        }
        expect(
          boxes.first.left,
          greaterThanOrEqualTo(cw),
          reason: 'the first name off the edge',
        );
      });
    }
  }
}
