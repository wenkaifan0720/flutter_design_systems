import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_neumorphism/stint_neumorphism.dart';
import 'package:ui_core/ui_core.dart' show RawTabBar;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Neumorphism's own on the pages: the relief says how the work stands,
// in every style the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
    loadFonts: neumorphicLoadFonts,
  );

  /// The surface under [words] that is as wide as a card, if there is one.
  NeumorphicSurfaceLevel? under(WidgetTester tester, String words) => find
      .ancestor(
        of: drawn(words).first,
        matching: find.byWidgetPredicate(
          (widget) => widget is NeumorphicSurface && !widget.round,
        ),
      )
      .evaluate()
      .map((element) => (element.widget as NeumorphicSurface).cast)
      .firstOrNull;

  checkEnds(studio, design: 'neumorphism_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

  testWidgets('on the board work stands out and a question is a hollow', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(under(tester, 'Send the materials list'), isNull);
    expect(
      under(tester, 'Edit the walking route'),
      NeumorphicSurfaceLevel.slab,
    );
    expect(under(tester, 'Check the plant names'), NeumorphicSurfaceLevel.well);
    expect(under(tester, 'Print attendance sheets'), isNull);
  });

  testWidgets('a view with a count keeps clear of its ends in large text', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail&scale=2', width: 402);
    final bar = tester.getRect(find.byType(RawTabBar));
    final name = tester.getRect(
      find.descendant(
        of: find.byType(RawTabBar),
        matching: find.text(w.comments),
      ),
    );
    final count = tester.getRect(
      find.descendant(
        of: find.byType(RawTabBar),
        matching: find.byType(NeumorphicBadge),
      ),
    );
    expect(name.left - bar.center.dx, greaterThan(4));
    expect(bar.right - count.right, greaterThan(4));
  });

  testWidgets('a row has the focus again once its task is closed', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    final row = drawn('Proof the studio map');
    FocusNode focusOf(Element words) =>
        Focus.of(words, createDependency: false);
    focusOf(row.evaluate().first).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(words(tester), contains(w.taskDetail));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(words(tester), isNot(contains(w.taskDetail)));
    expect(focusOf(row.evaluate().single).hasPrimaryFocus, isTrue);
  });

  testWidgets('a card is a hollow until its question is answered', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=tally', width: 1440);
    const line = 'Call with the Trust';
    expect(under(tester, line), NeumorphicSurfaceLevel.well);
    await press(tester, w.saveBoth);
    expect(under(tester, line), NeumorphicSurfaceLevel.slab);
  });

  testWidgets('the timer sinks back when it is stopped', (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    double relief() {
      final style = tester
          .widget<NeumorphicMiniDial>(find.byType(NeumorphicMiniDial))
          .style!;
      return (style.slots[NeumorphicReliefStyle.slot]?.resolve(
            {},
          ) as NeumorphicReliefStyle?)?.intensity ??
          1;
    }

    expect(relief(), 1);
    await press(tester, w.stopTimer);
    expect(relief(), lessThan(.5));
    await press(tester, w.startTimer);
    expect(relief(), 1);
  });
}
