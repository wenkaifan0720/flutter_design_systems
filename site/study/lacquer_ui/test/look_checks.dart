import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart'
    show LacquerButton, LacquerCard, LacquerDialog;
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart' show StudioScope;
import 'package:stint_lacquer/design/theme.dart' show siteStyles;
import 'package:stint_lacquer/fonts.dart';
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/entries.dart';
import '../../stint_core/test/support/screen.dart';

// What is Art Deco's own on the pages: the clock over the desk, programmes that
// add up, a hole in the rack for every project and chat, a door for each project,
// and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintLacquer(launch: launch, repository: repository),
    loadFonts: loadLacquerSiteFonts,
  );
  checkEnds(studio, design: 'lacquer_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkTimeKeys(studio, LacquerButton);

  // The dialog's own words stand in the middle, and the form's stood there too.
  testWidgets('the words of a form start at the start in a dialog', (
    tester,
  ) async {
    await studio.open(tester, 'page=time', width: 1280);
    // ignore: unawaited_futures
    tester
        .widget<StudioScope>(find.byType(StudioScope).first)
        .host
        .currentState!
        .addTime();
    await settle(tester);
    final dialog = find.byType(LacquerDialog);
    double startOf(String words) => tester
        .getRect(
          find
              .descendant(
                of: dialog,
                matching: find.text(words, findRichText: true),
              )
              .last,
        )
        .left;
    final labels = [w.starts, w.ends].map(startOf);
    expect(labels.toSet(), hasLength(1));
    final aligns = tester
        .widgetList<RichText>(
          find.descendant(of: dialog, matching: find.byType(RichText)),
        )
        .where((text) => text.text.toPlainText() == w.starts)
        .map((text) => text.textAlign);
    expect(aligns, everyElement(TextAlign.start));
  });

  // A key took so much room beside its word that a narrow phone's broke it.
  testWidgets("the words on the desk's two keys are whole on a narrow phone", (
    tester,
  ) async {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      for (final style in siteStyles.keys) {
        for (final density in ['compact', 'comfortable']) {
          final where =
              'page=today&lang=${language.name}&preset=$style&density=$density';
          await studio.open(tester, where, width: 360);
          for (final key in [w.stopTimer, w.switchTask]) {
            final words = tester.renderObject<RenderParagraph>(
              find.byWidgetPredicate(
                (part) =>
                    part is RichText &&
                    part.text.toPlainText().toLowerCase() == key.toLowerCase(),
              ),
            );
            expect(
              words.getMinIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(words.size.width + .5),
              reason: '"$key", $where',
            );
            expect(words.didExceedMaxLines, isFalse, reason: '"$key", $where');
          }
        }
      }
    }
  });

  testWidgets('one clock shows the running task, on every page of a desktop', (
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

  testWidgets('a programme adds up what stands on it', (tester) async {
    int minutes(String text) {
      final parts = RegExp(r'^(?:(\d+)h)?\s?(?:(\d+)m)?$').firstMatch(text)!;
      return int.parse(parts[1] ?? '0') * 60 + int.parse(parts[2] ?? '0');
    }

    final figure = RegExp(r'^(\d+h( \d+m)?|\d+m)$');
    List<int> under(WidgetTester tester, Finder head) {
      final card = tester.getRect(
        find.ancestor(of: head, matching: find.byType(LacquerCard)).first,
      );
      return [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final said?
              when figure.hasMatch(said) &&
                  card.contains(tester.getCenter(find.byWidget(e.widget))))
            minutes(said),
      ];
    }

    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 2400);
      final plan = under(tester, find.text(w.todaysPlan));
      expect(plan, hasLength(5), reason: 'at $width');
      expect(plan.take(4).reduce((a, b) => a + b), plan.last);
    }
    // Every day before its entries, and the week at the foot.
    await studio.open(tester, 'page=time', width: 1440, height: 2400);
    final week = under(tester, find.text('Maya Reed').last);
    final total = week.last, lines = week.sublist(0, week.length - 1);
    expect(lines.reduce((a, b) => a + b), 2 * total);
  });

  testWidgets('the rack has a hole for every project and chat, none cut', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    for (final name in [
      'Open studio',
      'Field guide',
      'Workshop series',
      w.allProjects,
      'Tally',
      'Noor Haddad',
      'Pin',
      'Sam, Inez',
      'Quill',
    ]) {
      final rects = [
        for (final e in find.text(name).evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ].where((r) => r.left < 272);
      expect(rects, isNotEmpty, reason: name);
      expect(rects.first.right, lessThan(272), reason: name);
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
