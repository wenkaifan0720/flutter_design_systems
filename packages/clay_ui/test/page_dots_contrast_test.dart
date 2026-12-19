// Each dot of another page reads 3:1 against the clay it is drawn on, by
// day and by night: it says only by its drawing that a page is there. (The
// shown page's is the look's coral, three dots wide.)
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final live in [false, true]) {
      testWidgets(
        'page dots read 3:1, ${brightness.name}${live ? ', as keys' : ''}',
        (tester) async {
          await tester.pumpWidget(
            ClayApp(
              brightness: brightness,
              home: Center(
                child: ClayPageDots(
                  pageCount: 5,
                  page: 1,
                  onPageChanged: live ? (_) {} : null,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final report = await tester.runDesignCheck(
            const DesignPageDotsCheck(label: 'Clay', dots: ClayPageDots),
          );
          expect(report.advisories, hasLength(5));
          expect(
            [
              for (final p in report.problems)
                if (!p.startsWith('page dot 2 of 5')) p,
            ],
            isEmpty,
            reason: report.advisories.join('\n'),
          );
        },
      );
    }
  }
}
