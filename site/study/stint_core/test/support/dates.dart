import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

/// Checks that every date a task's page shows or says follows the
/// language's order: in English the month comes before the day, in the
/// facts ("Nov 17, 09:00"), the due date, a date field's boxes and the
/// comments alike.
void checkDateOrder({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
}) {
  const w = StintWords();
  const months = 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';
  // A day before a month's name: 20 Nov, 20. November.
  final dayFirst = RegExp('\\b\\d{1,2}(st|nd|rd|th|\\.)?\\s+($months)');
  // A date in figures whose first part can only be a day: 20/11/2026.
  final figures = RegExp(r'\b(\d{1,2})[/.-](\d{1,2})[/.-]\d{2,4}\b');

  // What a screen reader is told and what the page prints, in reading order.
  List<String> said(WidgetTester tester) {
    final all = <String>[];
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      all.addAll([data.label, data.value].where((s) => s.isNotEmpty));
      for (final child in node.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      )) {
        visit(child);
      }
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    for (final element in find.byType(RichText).evaluate()) {
      all.add((element.renderObject! as RenderParagraph).text.toPlainText());
    }
    return all;
  }

  for (final page in ['detail', 'comments']) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('every date on a task\'s $page at $width puts the month '
          'first in English', (tester) async {
        final semantics = tester.ensureSemantics();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 4000);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          app(
            StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page')),
            StintRepository(clock: () => studyMorning),
          ),
        );
        await tester.pumpAndSettle();
        final texts = said(tester);
        for (final text in texts) {
          expect(dayFirst.hasMatch(text), isFalse, reason: text);
          for (final date in figures.allMatches(text)) {
            expect(int.parse(date[1]!), lessThanOrEqualTo(12), reason: text);
          }
        }
        // A date field in boxes: the month's box before the day's.
        final month = texts.indexWhere((s) => s.startsWith(w.monthPart));
        final day = texts.indexWhere((s) => s.startsWith(w.dayPart));
        if (month >= 0 && day >= 0) {
          expect(month, lessThan(day), reason: 'the boxes are in that order');
        }
        // The order the page's date fields are told to keep.
        final pattern = RawWidgetsLocalizations.of(
          tester.element(find.byType(EditableText).first),
        ).dateFieldPattern;
        expect(
          pattern.indexOf(RegExp('[ML]')),
          lessThan(pattern.indexOf('d')),
          reason: pattern,
        );
        semantics.dispose();
      });
    }
  }
}
