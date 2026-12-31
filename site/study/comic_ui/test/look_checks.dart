import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_comic/design/theme.dart' show siteStyles;
import 'package:stint_comic/stint_comic.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Comic's own on the pages: who speaks has a balloon, an agent at work a
// cloud, and the styles the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintComic(launch: launch, repository: repository),
    loadFonts: comicLoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  /// The words in [part] that go on in the next line.
  List<String> brokenIn(WidgetTester tester, Finder part) => [
    for (final words in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: part, matching: find.byType(RichText)),
    ))
      if (words.text.toPlainText() case final text)
        for (final word in RegExp(r'\S+').allMatches(text))
          if (words
                  .getBoxesForSelection(
                    TextSelection(
                      baseOffset: word.start,
                      extentOffset: word.end,
                    ),
                  )
                  .map((box) => box.top)
                  .toSet()
                  .length >
              1)
            '${word[0]} in $text',
  ];

  testWidgets('on the narrowest phone the keys under a file keep their words', (
    tester,
  ) async {
    for (final style in siteStyles.keys) {
      for (final look in [
        'lang=en&density=compact',
        'lang=es',
        'lang=en&scale=2.0',
        'lang=es&scale=2.0&density=compact',
      ]) {
        await studio.open(
          tester,
          'page=detail&preset=$style&$look',
          width: 360,
          height: 740,
        );
        final host = tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!;
        final files = host.c.data.tasks
            .map((task) => host.c.attachments(task.id))
            .firstWhere((files) => files.length > 1);
        host.kit.showFiles(host.context, files, 0, onRemove: (_) {});
        await settle(tester);
        final keys = find.descendant(
          of: find.byType(ComicDialog),
          matching: find.byType(ComicButton),
        );
        expect(keys, findsExactly(2));
        expect(brokenIn(tester, keys), isEmpty, reason: '$style, $look');
      }
    }
  });

  testWidgets('titles and days keep their words in letters twice as large', (
    tester,
  ) async {
    for (final (page, part) in [
      (
        'today',
        find.byWidgetPredicate(
          (it) => it is Semantics && (it.properties.header ?? false),
        ),
      ),
      ('time', find.byType(ComicDisclosure)),
    ]) {
      await studio.open(
        tester,
        'page=$page&lang=es&scale=2.0',
        width: 360,
        height: 6400,
      );
      expect(part, findsWidgets);
      expect(brokenIn(tester, part), isEmpty, reason: page);
    }
  });

  ComicBalloon balloonOf(WidgetTester tester, String words) => tester.widget(
    find.ancestor(of: find.text(words), matching: find.byType(ComicBalloon)),
  );

  testWidgets('the words in a cloud have the ink of its paper', (tester) async {
    for (final theme in ['light', 'dark']) {
      await studio.open(tester, 'page=chat&theme=$theme');
      await tester.enterText(find.byType(EditableText).last, 'One line?');
      await settle(tester);
      tester.semantics.tap(control(starting(w.send)).last);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      final cloud = find.byWidgetPredicate(
        (it) => it is ComicBalloon && it.form == ComicBalloonForm.cloud,
      );
      final colors = ComicTheme.of(tester.element(cloud)).colors;
      final words = tester.widgetList<RichText>(
        find.descendant(of: cloud, matching: find.byType(RichText)),
      );
      final quiet = {
        for (final it in words)
          if (it.text.toPlainText() == w.atWork) it.text.style!.color,
      };
      expect(quiet, {colors.onPaperSecondary}, reason: theme);
      await letWork(tester);
    }
  });

  testWidgets('a person says what they are at, an agent thinks of it', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1600);
    expect(
      balloonOf(tester, 'Describe the pictures').form,
      ComicBalloonForm.cloud,
    );
    expect(balloonOf(tester, 'Check the specimen captions').form, isNull);
    // A question is said to Maya, by whoever asks it.
    expect(
      balloonOf(tester, w.questionOn(CardKind.names)).tail,
      ComicTail.side,
    );
  });
}
