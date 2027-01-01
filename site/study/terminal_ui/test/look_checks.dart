import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Terminal's own on the pages: panes on one grid, a talk that is a log,
// a line at the foot that says what goes on, and keys that work everywhere.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintTerminal(launch: launch, repository: repository),
    loadFonts: termLoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);

  // Between a phone and a computer the sums stood ten cells before the end.
  testWidgets('the sums of the report stand at the end of their frame', (
    tester,
  ) async {
    for (final width in [402.0, 600.0, 660.0]) {
      await studio.open(tester, 'page=report', width: width);
      final pane = find
          .ancestor(
            of: drawn('Maya Reed').last,
            matching: find.byType(TermPane),
          )
          .first;
      // Maya's own row opens nothing; the others open a chat.
      for (final sum in ['15h 45m', '31h 45m', '1h 34m']) {
        final words = find.descendant(
          of: pane,
          matching: find.text(sum, findRichText: true),
        );
        expect(
          tester.getRect(pane).right - tester.getRect(words.last).right,
          inInclusiveRange(9, 2.5 * 9),
          reason: '$sum at ${width.round()}',
        );
      }
    }
  });

  testWidgets('the panes of a page begin and end on one edge', (tester) async {
    for (final width in [402.0, 1440.0]) {
      for (final page in ['today', 'time', 'report', 'detail', 'settings']) {
        await studio.open(tester, 'page=$page', width: width);
        // Not those of the list beside the page.
        final start = width == 402 ? 0.0 : 28 * 9.0;
        final panes = [
          for (final pane in find.byType(TermPane).evaluate())
            tester.getRect(find.byWidget(pane.widget)),
        ].where((pane) => pane.left > start);
        final left = panes.map((p) => p.left).reduce((a, b) => a < b ? a : b);
        final right = panes.map((p) => p.right).reduce((a, b) => a > b ? a : b);
        for (final pane in panes) {
          expect((pane.left - left) % 9, 0, reason: '$page: $pane');
          expect((right - pane.right) % 9, 0, reason: '$page: $pane');
        }
      }
    }
  });

  // The names took 56 cells, so the ends of the facts were cut on every width.
  testWidgets('what everybody does now is read whole on the team page', (
    tester,
  ) async {
    for (final width in [1024.0, 1366.0, 2560.0]) {
      await studio.open(tester, 'page=team', width: width);
      final now = find.textContaining('Now: ');
      expect(now, findsWidgets);
      for (final facts in now.evaluate()) {
        final lines = find.descendant(
          of: find.byWidget(facts.widget),
          matching: find.byType(RichText),
        );
        final paragraph = tester.renderObject<RenderParagraph>(lines.first);
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: '${paragraph.text.toPlainText()} at $width',
        );
      }
    }
  });

  // In this style a button is a block: those of the settings grew into one.
  testWidgets('in Modern TUI the blocks keep apart and in line', (
    tester,
  ) async {
    Rect faceOf(Finder button) => tester.getRect(
      find.descendant(of: button, matching: find.byType(CustomPaint)).first,
    );
    for (final width in [402.0, 1440.0]) {
      await studio.open(
        tester,
        'page=settings&preset=modern_tui',
        width: width,
      );
      final picks = [
        for (final pick
            in find
                .ancestor(
                  of: find.byWidgetPredicate(
                    (widget) =>
                        widget is RichText &&
                        widget.text
                            .toPlainText(includeSemanticsLabels: false)
                            .endsWith(' ▾'),
                  ),
                  matching: find.byType(TermButton),
                )
                .evaluate())
          faceOf(find.byWidget(pick.widget)),
      ]..sort((a, b) => a.top.compareTo(b.top));
      expect(picks.length, greaterThan(2));
      for (var i = 1; i < picks.length; i++) {
        expect(picks[i].top - picks[i - 1].bottom, greaterThan(8));
        expect(picks[i].right, picks[i - 1].right);
      }

      await studio.open(tester, 'page=today&preset=modern_tui', width: width);
      // On a wide page they stand at its end.
      if (width > 1000) continue;
      final stop = faceOf(find.widgetWithText(TermButton, w.stopTimer).first);
      final over = tester.getRect(find.textContaining('57m over the').first);
      // The painter leaves its own first cell empty.
      final cell = tester
          .element(find.byType(TermPane).first)
          .termGrid
          .cellWidth;
      expect(stop.left + cell, moreOrLessEquals(over.left, epsilon: .5));
    }
  });

  // "Fieldwork · 478h…", where the row has a count at its end.
  testWidgets('beside a short name the facts of a row are read whole', (
    tester,
  ) async {
    final all = <String>[];
    for (final page in ['projects', 'report', 'time']) {
      for (final width in [
        360.0,
        402.0,
        540.0,
        600.0,
        640.0,
        700.0,
        760.0,
        834.0,
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        all.addAll([
          for (final line in tester.renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(TermListTile),
              matching: find.byType(RichText),
            ),
          ))
            if (line.didExceedMaxLines)
              '$page at $width: ${line.text.toPlainText()}',
        ]);
      }
    }
    expect(all, isEmpty);
  });

  // Quill's stood beside its name, those of the others under theirs.
  testWidgets("the agents' rows in Settings are alike", (tester) async {
    for (final width in [402.0, 834.0, 1024.0, 1280.0, 1440.0, 1920.0]) {
      await studio.open(tester, 'page=settings', width: width);
      final facts = find.descendant(
        of: find.byType(TermListTile),
        matching: find.textContaining('Asks first to', findRichText: true),
      );
      final tops = {
        for (final fact in facts.evaluate())
          (tester.getTopLeft(find.byWidget(fact.widget)).dy -
                  tester
                      .getTopLeft(
                        find.ancestor(
                          of: find.byWidget(fact.widget),
                          matching: find.byType(TermListTile),
                        ),
                      )
                      .dy)
              .round(),
      };
      expect(tops, hasLength(1), reason: '${width.round()}');
    }
  });

  testWidgets('a room is a log: when, who and what in three columns', (
    tester,
  ) async {
    await studio.open(
      tester,
      'page=project&id=guide',
      width: 1440,
      height: 2400,
    );
    double end(String name) => tester.getRect(drawn(name).first).right;
    double start(String words) => tester
        .getRect(find.textContaining(words, findRichText: true).first)
        .left;
    // The names end on one line, the words begin on another.
    expect(end('Noor'), end('Sam'));
    expect(end('Inez'), end('Sam'));
    expect(start('The footbridge.'), start('The printer needs'));
    expect(start('9:40'), start('9:52'));
    expect(start('The footbridge.'), greaterThan(end('Sam')));
  });

  testWidgets('what Maya writes in a chat stands after the prompt', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=chat&id=quill', width: width);
      final asked = tester.getRect(find.textContaining('What is').first);
      final prompt = tester.getRect(drawn('>').first);
      expect(prompt.right, asked.left);
      expect(prompt.top, asked.top);
    }
  });

  testWidgets("the line at the foot has the timer's key where the timer is", (
    tester,
  ) async {
    Finder foot(String words) => find.descendant(
      of: find.byType(TermStatusLine),
      matching: find.textContaining(words),
    );
    for (final (page, has) in [
      ('today', true),
      ('time', true),
      ('tasks', false),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440);
      expect(foot(w.stopTimer), has ? findsOne : findsNothing, reason: page);
      expect(foot('01:42:00'), findsNothing, reason: page);
      expect(foot(w.questionCount(3)), findsOne, reason: page);
    }
    await studio.open(tester, 'page=time');
    expect(find.byType(TermStatusLine), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the keys work from any page', (tester) async {
    final kept = await studio.open(tester, 'page=settings', width: 1440);
    Future<void> alt(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await settle(tester);
    }

    await alt(LogicalKeyboardKey.digit3);
    expect(words(tester), contains(w.weekTotal));
    await alt(LogicalKeyboardKey.digit1);
    expect(words(tester), contains(w.greeting));
    await alt(LogicalKeyboardKey.keyT);
    expect(kept.snapshot.timer, isNull);
    await alt(LogicalKeyboardKey.keyT);
    expect(kept.snapshot.timer, isNotNull);
    await alt(LogicalKeyboardKey.keyW);
    expect(words(tester), contains(w.switchTask));
    expect(find.byType(EditableText), findsWidgets);
  });
}
