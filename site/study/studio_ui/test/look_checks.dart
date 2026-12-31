import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:stint_studio/stint_studio.dart';
import 'package:studio_ui/studio_ui.dart'
    show
        DefaultStudioLocalizations,
        StudioButton,
        StudioLocalizations,
        StudioMeter,
        studioLoadFonts;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/entries.dart';
import '../../stint_core/test/support/screen.dart';

// What is Studio's own on the pages: the running task on the transport, the
// day's tasks as tracks on one scale, bars that move for everybody at work, and
// the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintStudio(launch: launch, repository: repository),
    loadFonts: studioLoadFonts,
  );

  checkEnds(studio, design: 'studio_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkTimeKeys(studio, StudioButton, bezel: 2);

  testWidgets('the transport stands over every page of a desktop', (
    tester,
  ) async {
    for (final page in ['today', 'tasks', 'time', 'projects', 'settings']) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(find.text('01:42:00'), findsOne, reason: page);
    }
    // A phone has it on Today alone.
    await studio.open(tester, 'page=today', width: 402);
    expect(find.text('01:42:00'), findsOne);
    await studio.open(tester, 'page=tasks', width: 402);
    expect(find.text('01:42:00'), findsNothing);
  });

  testWidgets('stopped, the transport says so and offers a task to start', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    await press(tester, w.stopTimer);
    expect(find.text('01:42:00'), findsNothing);
    await press(tester, w.startTimer);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('everybody at work has bars that move; a long bar is a share', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1600);
    final crew = tester.element(find.text(w.atWorkNow.toUpperCase())).crew;
    final head = tester.getRect(find.text(w.atWorkNow.toUpperCase()));
    Iterable<Element> below(bool Function(Widget widget) test) =>
        find.byWidgetPredicate(test).evaluate().where((e) {
          final at = tester.getRect(find.byWidget(e.widget));
          return at.top > head.bottom && at.left > head.left;
        });
    final bars = below(
      (v) => v is CustomPaint && '${v.painter.runtimeType}' == '_BarsPainter',
    );
    expect(bars, hasLength(crew.atWork.length));
    // Only what is counted has a long bar: an agent's items, Maya's timer.
    expect(
      below((v) => v is StudioMeter)
          .map((e) => (e.widget as StudioMeter).level),
      [
        1,
        for (final now in crew.atWork)
          if (now.of case final of?) now.done! / of,
      ],
    );
  });

  // Their bezels touched, and 10:00 was narrower than 09:00.
  testWidgets('the times of an entry are two keys of one width, apart', (
    tester,
  ) async {
    await studio.open(tester, 'page=time', height: 1200);
    await press(tester, w.addEntry);
    Rect key(String time) => tester.getRect(
      find.ancestor(of: find.text(time), matching: find.byType(StudioButton)),
    );
    final starts = key('09:00');
    final ends = key('10:00');
    expect(ends.top - starts.bottom, greaterThanOrEqualTo(6));
    expect(ends.left, moreOrLessEquals(starts.left, epsilon: .5));
    expect(ends.width, moreOrLessEquals(starts.width, epsilon: .5));
  });

  // "Open studio · 57m over the 4…"
  testWidgets('the transport says whole how the time stands', (tester) async {
    for (final width in [600.0, 640.0, 719.0, 720.0, 834.0, 1280.0]) {
      await studio.open(tester, 'page=tasks', width: width);
      final over = find.textContaining('57m over the 45m estimate');
      expect(over, findsWidgets, reason: 'at $width');
      final line = tester.renderObject<RenderParagraph>(
        find.descendant(of: over.first, matching: find.byType(RichText)),
      );
      expect(
        line.didExceedMaxLines,
        isFalse,
        reason: '${line.text.toPlainText()} at $width, ${line.size}',
      );
    }
  });

  // In Arabic they stood on two lines.
  testWidgets('how long somebody is at work stands on one line', (
    tester,
  ) async {
    for (final language in StintLanguage.values) {
      for (final width in [402.0, 1440.0]) {
        await studio.open(
          tester,
          'page=today&lang=${language.name}',
          width: width,
        );
        final w = StintWords(language);
        final crew = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
            .crew;
        for (final now in crew.atWork) {
          final said = find.text(
            w.duration(math.max(1, crew.now.difference(now.since).inMinutes)),
          );
          expect(said, findsWidgets);
          for (final text in said.evaluate()) {
            final line = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.byWidget(text.widget),
                matching: find.byType(RichText),
              ),
            );
            expect(
              line.size.width,
              greaterThanOrEqualTo(line.getMaxIntrinsicWidth(double.infinity)),
              reason: '${now.who} in ${language.name} at $width',
            );
          }
        }
      }
    }
  });

  // "Nothing matches" stood in the Arabic list of projects.
  testWidgets('what a component says by itself is in the language of the app', (
    tester,
  ) async {
    List<String> texts(StudioLocalizations l) => [
      l.comboboxEmptyLabel,
      l.commandPaletteEmptyLabel,
      l.datePickerHintText,
      l.dateRangePickerHintText,
      l.dataTableSelectPageLabel,
      l.splitViewGripLabel,
      l.cancelLabel,
      l.stepOf(2, 4),
    ];
    final english = texts(const DefaultStudioLocalizations());
    for (final language in StintLanguage.values) {
      if (language == StintLanguage.en) continue;
      await studio.open(tester, 'page=today&lang=${language.name}');
      final said = texts(
        StudioLocalizations.of(tester.element(find.byType(StudioButton).first)),
      );
      expect(said.where(english.contains), isEmpty, reason: language.name);
    }
  });

  // "2h 30m3h" on a phone 360 wide.
  testWidgets('the hours over the days keep apart', (tester) async {
    for (final language in StintLanguage.values) {
      for (final width in [360.0, 402.0, 834.0]) {
        await studio.open(
          tester,
          'page=time&lang=${language.name}',
          width: width,
        );
        final w = StintWords(language);
        final c = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!
            .crew
            .c;
        // Those of one line under each other's names.
        final lines = <List<Rect>>[];
        for (final minutes in {...c.dailyMinutes(c.week)}) {
          if (minutes == 0) continue;
          for (final text in [w.duration(minutes), w.hours(minutes)]) {
            for (final at in find.text(text).evaluate()) {
              final place = tester.getRect(find.byWidget(at.widget));
              final line = lines.where(
                (line) => (line.first.center.dy - place.center.dy).abs() < 4,
              );
              line.isEmpty ? lines.add([place]) : line.first.add(place);
            }
          }
        }
        final days = lines.reduce((a, b) => b.length > a.length ? b : a)
          ..sort((a, b) => a.left.compareTo(b.left));
        expect(days.length, greaterThan(2));
        for (var i = 1; i < days.length; i++) {
          expect(
            days[i].left - days[i - 1].right,
            greaterThanOrEqualTo(4),
            reason: '${language.name} at $width',
          );
        }
      }
    }
  });

  testWidgets('Enter sends what is written to an agent', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    final field = find.byType(EditableText).last;
    await tester.enterText(field, 'Is the brief ready?');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    expect(words(tester), contains('Is the brief ready?'));
    await letWork(tester);
  });
}
