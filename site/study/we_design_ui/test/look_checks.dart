import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_we_design/design/theme.dart';
import 'package:stint_we_design/stint_we_design.dart';
import 'package:we_design_ui/we_design_ui.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'fonts.dart';

// What is WeUI's own on the pages: white cells from edge to edge, the green
// button at the foot under the thumb, a list beside what is open on a wider
// window, and care mode.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintWeDesign(launch: launch, repository: repository),
    loadFonts: loadTestFonts,
  );
  checkEnds(studio, design: 'we_design_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkHoursTable(studio);

  testWidgets('a phone has the places at its foot, until a page is opened', (
    tester,
  ) async {
    bool foot() =>
        control(starting(w.nameOf(Place.time)))
            .evaluate()
            .any((node) => placeOf(node).top > 800);
    await studio.open(tester, 'page=today');
    expect(foot(), isTrue);
    for (final page in [
      'settings',
      'detail',
      'project&id=guide',
      'chat&id=pin',
    ]) {
      await studio.open(tester, 'page=$page');
      expect(foot(), isFalse, reason: page);
    }
  });

  // The words stood beside the clock with only a gap between them, and in
  // Spanish and in large type on two and three lines.
  testWidgets("the timer's words follow the clock, or are one line under it", (
    tester,
  ) async {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      for (final scale in ['1', '1.5', '2']) {
        for (final width in [360.0, 402.0, 440.0]) {
          await studio.open(
            tester,
            'page=today&lang=${language.name}&scale=$scale',
            width: width,
          );
          final where = '${language.name}, $scale, $width';
          fits(tester, where);
          final clock = tester.getRect(
            find.descendant(
              of: find.byWidgetPredicate(
                (it) =>
                    it is Semantics &&
                    it.properties.identifier == 'stint-elapsed',
              ),
              matching: find.byType(RichText),
            ),
          );
          final said = tester.getRect(find.text(w.spentOfEstimate(102, 45)));
          expect(said.height, lessThan(clock.height * 1.5), reason: where);
          final beside = (said.center.dy - clock.center.dy).abs() < 2;
          expect(find.text(w.dot), beside ? findsOneWidget : findsNothing);
          if (!beside) {
            final rtl = language == StintLanguage.ar;
            expect(said.top, greaterThan(clock.bottom - 4), reason: where);
            expect(
              rtl ? said.right : said.left,
              moreOrLessEquals(rtl ? clock.right : clock.left, epsilon: 1),
              reason: where,
            );
          }
          if (scale == '1' && width == 402 && language == StintLanguage.en) {
            expect(beside, isTrue, reason: where);
          }
        }
      }
    }
  });

  testWidgets('cells reach from one edge of a phone to the other', (
    tester,
  ) async {
    for (final page in ['today', 'tasks', 'projects', 'time', 'settings']) {
      await studio.open(tester, 'page=$page');
      final cells = find.byType(WeListTile).evaluate();
      for (final cell in cells) {
        final at = tester.getRect(find.byWidget(cell.widget).first);
        expect((at.left, at.right), (0, 402), reason: page);
      }
    }
  });

  testWidgets('what a page is for stands green at its foot', (tester) async {
    await studio.open(tester, 'page=time');
    final add = tester.getRect(find.widgetWithText(WeButton, w.addEntry));
    expect(add.center.dx, 201);
    expect(add.bottom, greaterThan(700));
  });

  testWidgets("a phone's views are one switch across the page", (tester) async {
    for (final (page, view) in [
      ('tasks', w.taskStage(Stage.values.first)),
      ('time', w.timeView(TimeView.timesheet)),
      ('chat&id=noor', w.chat),
      ('project&id=guide', w.talk),
    ]) {
      await studio.open(tester, 'page=$page');
      final views = find.ancestor(
        of: find.text(view),
        matching: find.byWidgetPredicate((w) => w is WeSegmentedButton),
      );
      final at = tester.getRect(views.first);
      expect((at.left.round(), at.right.round()), (16, 386), reason: page);
    }
  });

  testWidgets('who is at work and what is asked begin on one line', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 2400);
    double left(String words) => tester.getRect(find.text(words).first).left;
    expect(
      left('Frame the entryway prints'),
      closeTo(left('Two entries without a project'), .5),
    );
    // One line in each column: the timer over the plan, those at work.
    final names = find.text('Proof the studio map');
    expect({
      for (final name in names.evaluate())
        tester.getRect(find.byWidget(name.widget)).left.round(),
    }, hasLength(2));
    expect(names, findsNWidgets(3));
  });

  testWidgets("time over the estimate is red, and a plan's tick and grip stand "
      'on one line', (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    final bar = tester.widget<WeProgressBar>(find.byType(WeProgressBar).first);
    expect(
      bar.style?.backgroundColor?.resolve({}),
      WeThemeData.light().colors.danger,
    );
    final ticks = find.byType(WeCheckbox).evaluate();
    expect(ticks, isNotEmpty);
    final start = tester.getRect(find.byType(WeProgressBar).first).left;
    for (final tick in ticks) {
      final at = tester.getRect(find.byWidget(tick.widget));
      // The checkbox is drawn 24 wide in its middle.
      expect(at.center.dx - 12, closeTo(start, .5));
      final grips = [
        for (final icon in tester.widgetList<WeIcon>(find.byType(WeIcon)))
          if (icon.icon == WeIcons.dragHandle)
            tester.getRect(find.byWidget(icon)).center.dy,
      ];
      expect(grips.any((y) => (y - at.center.dy).abs() < 1), isTrue);
    }
  });

  testWidgets('the list stays beside what was opened from it', (tester) async {
    for (final width in [834.0, 1440.0]) {
      for (final (page, other) in [
        ('project&id=guide', 'Workshop series'),
        ('chat&id=pin', 'Tally'),
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        final row = control(starting(other)).evaluate().map(placeOf);
        expect(
          row.any((at) => at.right <= 341),
          isTrue,
          reason: '$page $width',
        );
      }
    }
  });

  testWidgets('a page is no wider than 1200, in the middle', (tester) async {
    for (final page in ['today', 'tasks', 'time', 'projects', 'settings']) {
      await studio.open(tester, 'page=$page', width: 2560);
      for (final card in find.byType(WeCard).evaluate()) {
        final at = tester.getRect(find.byWidget(card.widget).first);
        expect(at.left, greaterThan(709.9), reason: page);
        expect(at.right, lessThan(1910.1), reason: page);
      }
    }
  });

  testWidgets('care mode is larger, and every page fits in it', (tester) async {
    double high() => tester.getSize(find.text(w.needsYou)).height;
    await studio.open(tester, 'page=today');
    final standard = high();
    await studio.open(tester, 'page=settings');
    await press(tester, starting(w.careMode));
    final care = siteTheme('care', null, Brightness.light).colors.accent;
    expect(care, isNot(siteTheme(null, null, Brightness.light).colors.accent));
    expect(
      WeTheme.of(tester.element(find.byType(WeListTile).first)).colors.accent,
      care,
    );
    await studio.open(tester, 'page=today&preset=care');
    expect(high(), greaterThan(standard));
    for (final width in [360.0, 402.0, 834.0, 1440.0]) {
      for (final page in [
        'today',
        'tasks',
        'detail',
        'project&id=guide',
        'chat&id=quill',
        'time',
        'settings',
      ]) {
        await studio.open(tester, 'page=$page&preset=care', width: width);
        fits(tester, '$page at $width');
      }
    }
  });

  testWidgets('every colour is on the pages, light and dark', (tester) async {
    for (final palette in sitePalettes) {
      for (final brightness in Brightness.values) {
        await studio.open(
          tester,
          'page=today&palette=${palette.id}&theme=${brightness.name}',
        );
        fits(tester, '${palette.label}, ${brightness.name}');
        final theme = WeTheme.of(tester.element(find.byType(WeButton).first));
        expect(
          theme.colors.accent,
          siteTheme(null, palette.id, brightness).colors.accent,
        );
      }
    }
  });

  testWidgets('a bubble is as wide as what it holds', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    double wide() => tester
        .getSize(
          find
              .ancestor(
                of: find.textContaining('Pasarela', findRichText: true),
                matching: find.byType(WeSurface),
              )
              .first,
        )
        .width;
    final shut = wide();
    expect(shut, lessThan(400));
    // With its steps open too.
    await press(tester, starting('Worked'));
    expect(wide(), inInclusiveRange(shut, 500));
  });

  testWidgets('the arrow keys go from view to view', (tester) async {
    await studio.open(tester, 'page=time', width: 1440, height: 1400);
    bool inViews() {
      var inside = false;
      FocusManager.instance.primaryFocus!.context!.visitAncestorElements((
        above,
      ) {
        inside = above.widget is WeSegmentedButton;
        return !inside;
      });
      return inside;
    }

    for (var i = 0; i < 20 && !inViews(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(inViews(), isTrue);
    for (final (key, seen) in [
      (LogicalKeyboardKey.arrowRight, w.people),
      (LogicalKeyboardKey.arrowLeft, w.weekTotal),
    ]) {
      await tester.sendKeyEvent(key);
      await settle(tester);
      expect(words(tester), contains(seen));
      expect(inViews(), isTrue);
    }
  });
}
