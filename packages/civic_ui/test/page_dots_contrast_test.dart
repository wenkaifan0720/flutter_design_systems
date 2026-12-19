// Each page mark reads 3:1 against the page it is drawn on, by day and by
// night: a mark that isn't the page shown says only by its drawing that a
// page is there.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final live in [false, true]) {
      testWidgets(
        'page marks read 3:1, ${brightness.name}${live ? ', as buttons' : ''}',
        (tester) async {
          await tester.pumpWidget(
            CivicApp(
              brightness: brightness,
              home: Center(
                child: CivicPageDots(
                  pageCount: 5,
                  selectedIndex: 1,
                  onPageChanged: live ? (_) {} : null,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final report = await tester.runDesignCheck(
            const DesignPageDotsCheck(label: 'Civic', dots: CivicPageDots),
          );
          expect(report.advisories, hasLength(5));
          expect(
            report.problems,
            isEmpty,
            reason: report.advisories.join('\n'),
          );
        },
      );
    }
  }
}
