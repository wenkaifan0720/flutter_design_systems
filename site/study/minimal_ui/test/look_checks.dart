import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_minimal/design/theme.dart';
import 'package:stint_minimal/fonts.dart';
import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Minimal's own on the pages: one sheet whose lines begin on one edge,
// and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
    loadFonts: loadMinimalSiteFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // In Spanish Console broke "Planificación" before its last letter and cut the
  // name of the dates.
  testWidgets("the projects' table has its stages and dates whole", (
    tester,
  ) async {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      for (final style in siteStyles.keys) {
        for (final width in [1024.0, 1440.0]) {
          final where = 'page=projects&lang=${language.name}&preset=$style';
          await studio.open(tester, '$where&density=compact', width: width);
          final own = {
            w.due,
            for (final stage in ProjectStage.values) w.stageName(stage),
          };
          for (final part in find.byType(RichText).evaluate()) {
            final words = part.renderObject! as RenderParagraph;
            final said = words.text.toPlainText();
            if (!own.contains(said)) continue;
            expect(
              words.getMaxIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(words.size.width + .5),
              reason: '"$said", $where at ${width.round()}',
            );
          }
        }
      }
    }
  });

  // Swiss poster set "132h 54m" on two lines beside "6 of 10" on one.
  for (final style in siteStyles.keys) {
    testWidgets('the report has each figure on one line in $style', (
      tester,
    ) async {
      await studio.open(tester, 'page=report&preset=$style');
      for (final width in [402.0, 680.0, 834.0, 1024.0, 1440.0]) {
        studio.resize(tester, width);
        await settle(tester, 600, 300);
        for (final figure in ['132h 54m', '2h 49m']) {
          final words = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(figure).first,
              matching: find.byType(RichText),
            ),
          );
          final lines = {
            for (final box in words.getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: figure.length),
            ))
              box.top,
          };
          expect(lines, hasLength(1), reason: '$figure at ${width.round()}');
        }
      }
    });
  }

  // Between 780 and 880 the two keys of Metro map's timer stood apart, each as
  // wide as a key may be, and ended before the card did.
  testWidgets('the timer has its keys beside each other', (tester) async {
    for (final style in siteStyles.keys) {
      await studio.open(tester, 'page=today&preset=$style', width: 640);
      for (var width = 640.0; width <= 960; width += 40) {
        studio.resize(tester, width);
        await settle(tester, 600, 300);
        final keys = [
          for (final word in [w.stopTimer, w.switchTask])
            tester.getRect(
              find
                  .ancestor(
                    of: find.text(word).first,
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            ),
        ];
        final gap = keys.last.left - keys.first.right;
        expect(
          gap,
          inInclusiveRange(0, 17),
          reason: '$style at ${width.round()}',
        );
      }
    }
  });

  testWidgets("a phone's own signs stand out from the bar under them", (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 59);
    addTearDown(tester.view.reset);
    for (final style in siteStyles.keys) {
      for (final theme in ['light', 'dark']) {
        await studio.open(
          tester,
          'page=today&preset=$style&theme=$theme',
          width: 402,
        );
        final layer = tester.binding.renderViews.first.debugLayer!;
        final signs = layer.find<SystemUiOverlayStyle>(const Offset(60, 30));
        final page = tester.element(find.byType(MinimalAppBar)).minimalTheme;
        expect(
          signs?.statusBarIconBrightness,
          page.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          reason: '$style, $theme',
        );
      }
    }
  });

  testWidgets('a page begins where its title does', (tester) async {
    for (final width in [1440.0, 1920.0]) {
      for (final (page, title, edge) in [
        ('today', w.today, find.text(w.greeting)),
        ('time', w.time, find.text(w.timeView(TimeView.timesheet))),
        ('projects', w.projects, find.text(w.name)),
        ('team', w.projects, find.text(w.people.toUpperCase())),
        ('tasks', w.tasks, find.byType(MinimalSegmentedButton<Arrangement>)),
        (
          'tasks&layout=list',
          w.tasks,
          find.byType(MinimalSegmentedButton<Arrangement>),
        ),
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        final head = find.descendant(
          of: find.byType(MinimalAppBar),
          matching: find.byWidgetPredicate(
            (v) => v is RichText && v.text.toPlainText().startsWith(title),
          ),
        );
        expect(
          tester.getRect(edge).left,
          tester.getRect(head).left,
          reason: '$page at $width',
        );
      }
    }
  });

  testWidgets('a sheet is round at every corner', (tester) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=time', width: width);
      await press(tester, w.addEntry);
      final sheet = tester.widget<MinimalBottomSheet>(
        find.byType(MinimalBottomSheet),
      );
      expect(sheet.floating, isTrue, reason: 'at $width');
    }
  });

  testWidgets('only an answer that waits for Maya is in the accent', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 1600);
    final accent = [
      for (final button in tester.widgetList<MinimalButton>(
        find.byType(MinimalButton),
      ))
        if (button.variant == MinimalButtonVariant.primary)
          (button.child as Text).data,
    ];
    expect(accent, [w.sendNow, w.keep, w.saveBoth]);
  });
}
