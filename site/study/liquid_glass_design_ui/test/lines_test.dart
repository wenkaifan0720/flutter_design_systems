// What stands on one line on a page: the ends of a list's rows, and the headings of two columns.
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

void main() {
  final studio = StudioTester(stintPlain, loadFonts: loadFaces);

  for (final width in [402.0, 834.0, 1440.0]) {
    for (final language in [StintLanguage.en, StintLanguage.ar]) {
      testWidgets('what stands at a row\'s end ends where the lines between the rows do, at ${width.round()} in ${language.name}', (tester) async {
        final w = StintWords(language), rtl = language == StintLanguage.ar;
        // How far from the end of its row each of [parts] ends, against how far from the start the section's [heading] begins: the lines keep
        // that room at both ends.
        void check(String heading, Finder parts, {required double within}) {
          final rows = find.byType(StintRow), first = tester.getRect(rows.first), name = tester.getRect(find.text(heading).first);
          final inset = rtl ? first.right - name.right : name.left - first.left;
          expect(inset, inInclusiveRange(8, 24));
          expect(parts, findsWidgets);
          for (final part in parts.evaluate()) {
            final one = find.byElementPredicate((e) => e == part);
            final row = tester.getRect(find.ancestor(of: one, matching: rows)), at = tester.getRect(one);
            expect(rtl ? at.left - row.left : row.right - at.right, closeTo(inset, within), reason: '$heading: $at in $row');
          }
        }

        await studio.open(tester, 'page=tasks&layout=list&lang=${language.name}', width: width);
        // Beside a face there are the dots of its row where there is room; their sign has a little air of its own.
        if (width < 600) {
          check(w.thisWeek, find.byType(GiveTo), within: .1);
        } else {
          check(w.thisWeek, find.descendant(of: find.byType(StintRow), matching: find.byIcon(CupertinoIcons.ellipsis)), within: 2.5);
        }
        tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!
          ..roomViews['guide'] = RoomView.tasks
          ..openRoom('guide');
        await settle(tester);
        check(w.taskStage(Stage.todo), find.byType(GiveTo), within: .1);
      });
    }
  }

  testWidgets('the headings of Today\'s two columns stand on one line', (tester) async {
    const w = StintWords();
    for (final width in [1200.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      double foot(String heading) {
        final line = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(heading), matching: find.byType(RichText)));
        return line.localToGlobal(Offset.zero).dy + line.getDryBaseline(line.constraints, TextBaseline.alphabetic)!;
      }

      expect(foot(w.needsYou), closeTo(foot(w.todaysPlan), .01), reason: 'at ${width.round()}');
    }
  });

  testWidgets('in Arabic the arrows beside the week point away from it', (tester) async {
    await studio.open(tester, 'page=time&lang=ar', width: 1280);
    for (final icon in [CupertinoIcons.back, CupertinoIcons.forward]) {
      expect(icon.matchTextDirection, isTrue);
      expect(find.byIcon(icon), findsWidgets);
    }
    expect(
      tester.getCenter(find.byIcon(CupertinoIcons.back).first).dx,
      greaterThan(tester.getCenter(find.byIcon(CupertinoIcons.forward).first).dx),
    );
  });

  testWidgets('in Arabic every chat says when it was on the line of its name', (tester) async {
    await studio.open(tester, 'page=chats&lang=ar', width: 402);
    final heights = [for (final row in find.byType(GlassListRow).evaluate()) row.size!.height]..sort();
    expect(heights.length, greaterThan(4));
    // A line more would make it some 20 higher.
    expect(heights.last - heights.first, lessThan(4));
  });

  testWidgets('in Arabic the projects have their whole names in a narrow window', (tester) async {
    await studio.open(tester, 'page=projects&lang=ar', width: 1024);
    for (final name in tester.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(GlassTable), matching: find.byType(RichText)))) {
      expect(name.didExceedMaxLines, isFalse, reason: name.text.toPlainText());
    }
  });

  for (final (height, safe) in [(900.0, 0.0), (900.0, 32.0), (420.0, 0.0)]) {
    testWidgets('the places along the top stand in one line with the buttons beside them, ${height.round()} high, ${safe.round()} taken', (tester) async {
      tester.view.padding = FakeViewPadding(top: safe);
      addTearDown(tester.view.resetPadding);
      await studio.open(tester, 'page=tasks', width: 834, height: height);
      final places = tester.getRect(find.byType(GlassTabBar)), plus = tester.getRect(find.byIcon(CupertinoIcons.add).first);
      expect(places.center.dy, closeTo(plus.center.dy, .5));
    });
  }
}
