import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The head of an open task. On a wide window it is the bar alone: Back, the task's two views in the middle in the title's place, the check. On a
// phone the title is in the bar and the views under it.
void main() {
  final bar = find.byType(GlassNavigationBar);
  final views = find.byType(GlassSegmentedControl<TaskView>);

  Future<StintWords> open(WidgetTester tester, String query, double width, {StintLanguage language = StintLanguage.en}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 1000);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=${language.name}&$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    return StintWords(language);
  }

  Rect key(WidgetTester tester, String label) => tester.getRect(find.descendant(of: bar, matching: find.bySemanticsLabel(label)).first);

  // The views in the bar, in the middle between the bar's two ends, 48 high round the line of its keys of 44, as on an iPad.
  void inTheMiddle(WidgetTester tester, StintWords w, String where) {
    expect(
      find.descendant(of: bar, matching: views),
      findsOneWidget,
      reason: where,
    );
    final it = tester.getRect(views), back = key(tester, w.back), sidebar = find.byType(GlassSidebar<Place>);
    // The page's own middle: the window's less the sidebar.
    var page = Offset.zero & tester.view.physicalSize;
    if (sidebar.evaluate().isNotEmpty) {
      final side = tester.getRect(sidebar);
      page = side.left == 0 ? Rect.fromLTRB(side.right, 0, page.right, page.bottom) : Rect.fromLTRB(0, 0, side.left, page.bottom);
    }
    expect(it.center.dx, closeTo(page.center.dx, .6), reason: where);
    expect(it.center.dy, closeTo(back.center.dy, .6), reason: where);
    expect(tester.getSize(find.descendant(of: bar, matching: find.byType(GlassButtonGroup)).first).height, 44, reason: where);
    expect(it.height, 48, reason: where);
    expect(it.width, lessThanOrEqualTo(tester.renderObject<RenderBox>(views).getMaxIntrinsicWidth(double.infinity) + .1), reason: where);
    expect(it.overlaps(back), isFalse, reason: where);
  }

  bool heading(WidgetTester tester, String label) {
    var found = false;
    bool look(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.flagsCollection.isHeader && data.label == label) found = true;
      node.visitChildren(look);
      return true;
    }

    look(tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ?? tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return found;
  }

  for (final width in const [640.0, 780.0, 1100.0, 1440.0]) {
    testWidgets("a task's views stand in the middle of the bar, ${width.round()} wide", (tester) async {
      for (final language in const [StintLanguage.en, StintLanguage.es, StintLanguage.ar]) {
        for (final page in const ['detail', 'comments']) {
          final where = '$page in ${language.name} at $width';
          final w = await open(tester, 'page=$page', width, language: language);
          inTheMiddle(tester, w, where);
          expect(find.byType(GlassBreadcrumb), findsNothing, reason: where);
          expect(find.text(w.taskDetail), findsNothing, reason: where);
          expect(heading(tester, w.taskDetail), isTrue, reason: where);
        }
      }
    });
  }

  testWidgets('the form starts where a new task\'s does, which keeps its title in the bar', (tester) async {
    final card = find.byType(GlassListSection);
    final w = await open(tester, 'page=detail', 1440);
    final top = tester.getRect(card.first).top;
    await tester.tap(find.bySemanticsLabel(w.back));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(w.newTask).first);
    await tester.pumpAndSettle();
    expect(views, findsNothing);
    expect(find.descendant(of: bar, matching: find.text(w.newTask)), findsOneWidget);
    expect(tester.getRect(card.first).top, top);
  });

  testWidgets('a task opened from its project has the same head', (tester) async {
    final w = await open(tester, 'page=project', 1440);
    await tester.ensureVisible(find.text(w.showTasks));
    await tester.pumpAndSettle();
    await tester.tap(find.text(w.showTasks));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit the walking route').first);
    await tester.pumpAndSettle();
    inTheMiddle(tester, w, 'from the project');
  });

  testWidgets('after a save the bar says so before the check, and the views stay in the middle', (tester) async {
    for (final width in const [640.0, 780.0, 1440.0]) {
      for (final language in const [StintLanguage.en, StintLanguage.es, StintLanguage.ar]) {
        // The test's font is wider than Roboto: at 640 it leaves no room for the Spanish words before the check.
        if (width == 640 && language == StintLanguage.es) continue;
        final where = '${language.name} at $width';
        final w = await open(tester, 'page=detail', width, language: language);
        await tester.enterText(find.byType(EditableText).first, 'Proof the studio map again');
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel(w.save));
        await tester.pumpAndSettle();
        inTheMiddle(tester, w, where);
        final said = tester.getRect(find.descendant(of: bar, matching: find.text(w.saved))), check = key(tester, w.save), it = tester.getRect(views);
        if (language == StintLanguage.ar) {
          expect(said.left, greaterThanOrEqualTo(check.right), reason: where);
          expect(said.right, lessThan(it.left), reason: where);
        } else {
          expect(said.right, lessThanOrEqualTo(check.left), reason: where);
          expect(said.left, greaterThan(it.right), reason: where);
        }
        expect(said.height, lessThanOrEqualTo(44), reason: where);
      }
    }
  });

  testWidgets('at twice the size of text the views stay in the bar, their words as large as before', (tester) async {
    double? high;
    for (final query in const ['page=comments', 'page=comments&scale=2']) {
      final w = await open(tester, query, 640, language: StintLanguage.es);
      inTheMiddle(tester, w, query);
      final word = tester.getSize(find.descendant(of: views, matching: find.text(w.details)).last).height;
      expect(word, high ??= word, reason: query);
    }
  });

  testWidgets('on a phone the views stand under the title', (tester) async {
    for (final (query, width, language) in const [
      ('page=detail', 402.0, StintLanguage.en),
      ('page=comments', 440.0, StintLanguage.en),
      ('page=comments&scale=2', 402.0, StintLanguage.es),
    ]) {
      final where = '$query at $width';
      final w = await open(tester, query, width, language: language);
      expect(views, findsOneWidget, reason: where);
      expect(
        find.descendant(of: bar, matching: views),
        findsNothing,
        reason: where,
      );
      expect(
        find.descendant(of: bar, matching: find.text(w.taskDetail)),
        findsOneWidget,
        reason: where,
      );
      expect(tester.getRect(views).top, greaterThan(key(tester, w.back).bottom), reason: where);
      expect(tester.getCenter(views).dx, closeTo(width / 2, .6), reason: where);
    }
  });
}
