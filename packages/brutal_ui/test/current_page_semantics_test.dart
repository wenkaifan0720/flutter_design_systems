import 'dart:ui' show Tristate;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final dots in [false, true]) {
      final name = dots ? 'PageDots' : 'Pagination';
      testWidgets(
        '$name identifies the current page after moving forward and back in ${direction.name}',
        (tester) async {
          var current = 1;
          await tester.pumpWidget(
            MaterialApp(
              home: BrutalTheme(
                data: BrutalThemeData.light(),
                child: Directionality(
                  textDirection: direction,
                  child: Center(
                    child: StatefulBuilder(
                      builder: (context, update) {
                        void change(int page) => update(() => current = page);
                        return dots
                            ? BrutalPageDots(
                                page: current - 1,
                                pageCount: 3,
                                onPageChanged: (i) => change(i + 1),
                              )
                            : BrutalPagination(
                                page: current,
                                pageCount: 3,
                                onPageChanged: change,
                              );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
          final words = RawWidgetsLocalizations.of(
            tester.element(
              find.byType(dots ? BrutalPageDots : BrutalPagination),
            ),
          );
          Finder button(String label) => find.byWidgetPredicate(
            (w) => w is RawButton && w.semanticLabel == label,
          );
          Tristate selection(String label) => tester
              .getSemantics(button(label))
              .getSemanticsData()
              .flagsCollection
              .isSelected;
          for (final target in [1, 3, 2, 1]) {
            if (target != current) {
              await tester.tap(button(words.positionLabel(target, 3)));
              await tester.pumpAndSettle();
            }
            expect(current, target);
            for (var p = 1; p <= 3; p++) {
              expect(
                selection(words.positionLabel(p, 3)),
                p == current ? Tristate.isTrue : Tristate.isFalse,
                reason: 'page $p, current $current',
              );
            }
            if (!dots) {
              for (final label in [
                words.previousPageTooltip,
                words.nextPageTooltip,
              ]) {
                expect(selection(label), Tristate.none);
              }
            }
          }
        },
        semanticsEnabled: true,
      );
    }
  }
}
