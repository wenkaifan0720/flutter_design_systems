import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'screen.dart';

/// The dates the page now shows or says with the day before the month, which only
/// English is asked for: in its words, in figures and in a date field's boxes.
Iterable<String> dayFirstDates(WidgetTester tester) sync* {
  const months = 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';
  final dayFirst = RegExp(
    '\\b\\d{1,2}(st|nd|rd|th|\\.)?[ \u{a0}]+($months)\\b',
  );
  final figures = RegExp(r'\b(\d{1,2})[/.-](\d{1,2})[/.-]\d{2,4}\b');
  final texts = [
    for (final node in heard(tester))
      if (node.getSemanticsData() case final data) ...[data.label, data.value],
    for (final words in tester.allRenderObjects.whereType<RenderParagraph>())
      words.text.toPlainText(),
  ];
  for (final text in texts) {
    if (dayFirst.hasMatch(text) ||
        figures.allMatches(text).any((date) => int.parse(date[1]!) > 12)) {
      yield 'the day before the month: "$text"';
    }
  }
  const w = StintWords();
  final month = texts.indexWhere((said) => said.startsWith(w.monthPart));
  final day = texts.indexWhere((said) => said.startsWith(w.dayPart));
  if (month >= 0 && day >= 0 && day < month) yield 'the day\'s box is first';
}
