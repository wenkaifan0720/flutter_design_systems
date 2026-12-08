// Page dots that are targets tell a screen reader which page is shown: that
// dot reads selected and the others not, as the pagination's pages and the
// rail's destinations do. Both directions.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _host(TextDirection direction, Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Directionality(
      textDirection: direction,
      child: Center(child: child),
    ),
  ),
);

// Whether a dot says it is shown (isTrue), says it is not (isFalse) or says
// nothing of it (none).
Tristate _selected(WidgetTester t, String label) => t
    .getSemantics(find.bySemanticsLabel(label))
    .getSemanticsData()
    .flagsCollection
    .isSelected;

void main() {
  setUpAll(loadFaces);

  for (final direction in TextDirection.values) {
    for (final index in const [0, 2]) {
      testWidgets('TermPageDots (${direction.name}): page ${index + 1} of 4 '
          'reads selected, the other pages not', (t) async {
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          _host(
            direction,
            TermPageDots(count: 4, index: index, onChanged: (_) {}),
          ),
        );
        for (var i = 0; i < 4; i++) {
          expect(
            _selected(t, 'page ${i + 1}'),
            i == index ? Tristate.isTrue : Tristate.isFalse,
            reason: 'page ${i + 1}',
          );
        }
        semantics.dispose();
      });
    }
  }
}
