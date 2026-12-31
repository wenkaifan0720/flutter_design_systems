import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Frosted's own on the pages: where things stand and how they look.
// What the pages do is walked with every edition's.
void main() {
  const w = StintWords(), ar = StintWords(StintLanguage.ar);
  final studio = StudioTester(
    (launch, repository) =>
        StintFrosted(launch: launch, repository: repository),
    loadFonts: frostedLoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  Rect key(WidgetTester tester, String label) => tester.getRect(
    find.byWidgetPredicate(
      (v) => v is FrostedIconButton && v.semanticLabel == label,
    ),
  );

  testWidgets('the keys beside the week stay whole at twice the text size', (
    tester,
  ) async {
    for (final words in [w, ar]) {
      await studio.open(
        tester,
        'page=time&scale=2&lang=${words.language.name}',
      );
      final before = key(tester, words.previousWeek);
      final after = key(tester, words.nextWeek);
      expect(before.width, greaterThanOrEqualTo(44));
      expect(after.size, before.size);
      // On one line, or the short form where that has no room.
      final week = mondayOf(studyToday);
      final range = tester.getRect(
        find.byWidgetPredicate(
          (v) =>
              v is Text &&
              {
                words.weekRange(week),
                words.weekRange(week, compact: true),
              }.contains(v.data?.replaceFirst('–\n', '– ')),
        ),
      );
      final rtl = words.language == StintLanguage.ar;
      expect((rtl ? after : before).right, lessThanOrEqualTo(range.left));
      expect((rtl ? before : after).left, greaterThanOrEqualTo(range.right));
      expect(before.center.dy, range.center.dy);
      expect(after.center.dy, range.center.dy);
    }
  });

  testWidgets('the tasks and the line over them share their edges', (
    tester,
  ) async {
    for (final words in [w, ar]) {
      await studio.open(
        tester,
        'page=tasks&layout=list&lang=${words.language.name}',
        width: 1440,
      );
      final rtl = words.language == StintLanguage.ar;
      final views = tester.getRect(
        find.byType(FrostedSegmentedButton<Arrangement>),
      );
      final filters = tester.getRect(
        find.widgetWithText(FrostedButton, words.filters),
      );
      final list = tester.getRect(find.byType(FrostedListSection).first);
      final line = views.expandToInclude(filters);
      expect(line.left, moreOrLessEquals(list.left, epsilon: .5));
      expect(line.right, moreOrLessEquals(list.right, epsilon: .5));
      expect(rtl ? views.right : views.left, rtl ? line.right : line.left);
    }
  });

  testWidgets('leaving a new task, Discard stands in the ink of a loss', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks');
    await press(tester, w.newTask);
    await write(tester, w.title, 'Walk the studio map');
    await tester.binding.handlePopRoute();
    await settle(tester);
    Color? ink(String words) => tester
        .renderObject<RenderParagraph>(drawn(words).last)
        .text
        .style
        ?.color;
    expect(ink(w.discard), isNot(ink(w.cancel)));
  });

  testWidgets('a date is picked in Arabic at twice the text size', (
    tester,
  ) async {
    final kept = await studio.open(tester, 'page=detail&scale=2&lang=ar');
    final due = find.byType(FrostedDateField);
    await Scrollable.ensureVisible(tester.element(due), alignment: .4);
    await settle(tester);
    await tester.tapAt(tester.getRect(due).bottomCenter - const Offset(0, 24));
    await settle(tester);
    await press(tester, RegExp(ar.number(24)));
    await press(
      tester,
      RawWidgetsLocalizations.of(tester.element(find.byType(FrostedDatePicker)))
          .okButtonLabel,
    );
    fits(tester, 'the calendar');
    expect(kept.snapshot.tasks.first.due, DateTime(2026, 11, 24));
  });

  testWidgets('a notice stands over a phone\'s bar', (tester) async {
    await studio.open(tester, 'page=today');
    await press(tester, w.keep);
    final notice = tester.getRect(find.byType(FrostedSnackBar));
    final bar = tester.getRect(find.byKey(const ValueKey(Place.today)));
    expect(notice.bottom, lessThanOrEqualTo(bar.top));
  });
}
