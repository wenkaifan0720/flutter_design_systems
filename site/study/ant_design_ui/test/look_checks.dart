import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_ant_design/design/theme.dart';
import 'package:stint_ant_design/stint_ant_design.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'fonts.dart';

// What is Ant Design's own on the pages: a dark list of places beside cards on
// grey, antd-mobile's parts on a phone, and the compact sizes.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
    loadFonts: loadTestFonts,
  );

  checkEnds(studio, design: 'ant_design_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkHoursTable(studio);

  testWidgets('the places stand beside the page, and are drawn in', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    double wide() => tester.getSize(find.byType(AntSider)).width;
    final open = wide();
    await press(tester, 'Hide the side list');
    expect(wide(), lessThan(open / 2));
    // A tablet has them drawn in, a phone at its foot.
    await studio.open(tester, 'page=today', width: 834);
    expect(wide(), lessThan(open / 2));
    await studio.open(tester, 'page=today');
    expect(find.byType(AntSider), findsNothing);
    expect(find.byType(AntTabBar), findsOne);
  });

  testWidgets('a page begins where its name does', (tester) async {
    for (final width in [1440.0, 1920.0]) {
      for (final (page, name, edge) in [
        ('today', w.greeting, find.text(w.needsYou)),
        ('tasks', w.tasks, find.byType(AntSegmented<Arrangement>)),
        ('time', w.time, find.text(w.timeView(TimeView.timesheet))),
        ('projects', w.projects, find.byType(AntTabs)),
        ('chat&id=new', w.newChat, find.byType(AntSender)),
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        final head = find.byWidgetPredicate(
          (text) => text is Text && text.data == name && text.style != null,
        );
        expect(
          tester.getRect(edge).left,
          tester.getRect(head.last).left,
          reason: '$page at $width',
        );
      }
    }
  });

  testWidgets('a page is no wider than 1200', (tester) async {
    for (final page in ['today', 'tasks', 'time', 'projects']) {
      await studio.open(tester, 'page=$page', width: 2560);
      for (final card in find.byType(AntCard).evaluate()) {
        expect(card.size!.width, lessThanOrEqualTo(1200), reason: page);
      }
    }
  });

  testWidgets('the compact sizes are smaller, and every page fits in them', (
    tester,
  ) async {
    double high() => tester
        .getSize(
          find
              .descendant(
                of: find.widgetWithText(AntButton, w.newTask),
                matching: find.byType(AntSurface),
              )
              .first,
        )
        .height;
    await studio.open(tester, 'page=tasks', width: 1440);
    final standard = high();
    await studio.open(tester, 'page=tasks&density=compact', width: 1440);
    expect(high(), lessThan(standard));
    for (final page in ['today', 'tasks', 'detail', 'time', 'settings']) {
      await studio.open(tester, 'page=$page&density=compact', width: 1440);
      fits(tester, page);
    }
  });

  testWidgets('every colour is on the pages, light and dark', (tester) async {
    for (final palette in sitePalettes) {
      for (final brightness in Brightness.values) {
        await studio.open(
          tester,
          'page=today&palette=${palette.id}&theme=${brightness.name}',
          width: 1440,
        );
        fits(tester, '${palette.label}, ${brightness.name}');
        final theme = AntTheme.of(tester.element(find.byType(AntSider)));
        expect(
          theme.colors.primary.base,
          siteTheme(null, palette.id, brightness).colors.primary.base,
        );
      }
    }
  });

  testWidgets('by night what Picture book fills is lighter than its page', (
    tester,
  ) async {
    for (final (width, place) in [(402.0, AntTabBar), (1440.0, AntSider)]) {
      await studio.open(
        tester,
        'page=today&preset=picture_book&theme=dark',
        width: width,
      );
      final colors = AntTheme.of(tester.element(find.byType(place))).colors;
      final page = colors.container;
      for (final fill in [
        colors.fill,
        colors.fillSecondary,
        colors.fillTertiary,
        colors.fillQuaternary,
      ]) {
        expect(
          Color.alphaBlend(fill, page).computeLuminance(),
          greaterThan(page.computeLuminance()),
          reason: '$fill at $width',
        );
      }
    }
  });

  testWidgets('the button in a phone’s notice can be read in Picture book', (
    tester,
  ) async {
    for (final theme in ['light', 'dark']) {
      await studio.open(
        tester,
        'page=chat&id=quill&preset=picture_book&theme=$theme',
      );
      await press(tester, w.more);
      await press(tester, w.deleteChat);
      final word = tester.widget<RichText>(
        find.descendant(of: find.text(w.undo), matching: find.byType(RichText)),
      );
      expect(word.text.style!.color!.computeLuminance(), greaterThan(.7));
    }
  });

  testWidgets('a bubble is as wide as what it holds', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440);
    double wide() => tester
        .getSize(
          find
              .ancestor(
                of: find.textContaining('Pasarela', findRichText: true),
                matching: find.byType(DecoratedBox),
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
    for (final (page, there, back) in [
      ('time', w.people, w.weekTotal),
      (
        'project&id=guide',
        'Sequence the photographs',
        w.moveTo(ProjectStage.review),
      ),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440, height: 1400);
      bool inTabs() {
        var inside = false;
        FocusManager.instance.primaryFocus!.context!.visitAncestorElements((
          above,
        ) {
          inside = above.widget is AntTabs;
          return !inside;
        });
        return inside;
      }

      for (var i = 0; i < 20 && !inTabs(); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      for (final (key, seen) in [
        (LogicalKeyboardKey.arrowRight, there),
        (LogicalKeyboardKey.arrowLeft, back),
      ]) {
        await tester.sendKeyEvent(key);
        await settle(tester);
        expect(words(tester), contains(seen), reason: page);
        expect(inTabs(), isTrue, reason: page);
      }
    }
  });
}
