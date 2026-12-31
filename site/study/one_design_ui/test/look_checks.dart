import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is One UI's own on the pages: one looks at the upper half and touches the
// lower, and in a wide window the two lie beside each other.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintOneDesign(launch: launch, repository: repository),
    loadFonts: oneLoadFonts,
  );

  checkEnds(studio, design: 'one_design_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  testWidgets("on a phone all that Today has to press starts under the page's "
      'upper third', (tester) async {
    await studio.open(tester, 'page=today', width: 402);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final figures = tester.getRect(find.text('01:42:00'));
    expect(figures.center.dx, moreOrLessEquals(screen.width / 2, epsilon: 1));
    expect(figures.bottom, lessThan(screen.height / 3));
    final stop = tester.getRect(find.widgetWithText(OneButton, w.stopTimer));
    final other = tester.getRect(find.widgetWithText(OneButton, w.switchTask));
    expect(stop.top, greaterThan(screen.height * .3));
    expect(stop.size, other.size);
    for (final button in tester.widgetList(find.byType(OneButton))) {
      expect(
        tester.getRect(find.byWidget(button)).top,
        greaterThanOrEqualTo(stop.top),
      );
    }
  });

  testWidgets('a place begins something beside the bar, and nowhere else', (
    tester,
  ) async {
    for (final (page, label) in [
      ('today', w.startNew),
      ('tasks', w.newTask),
      ('projects', w.newProject),
      ('time', w.addEntry),
      ('chats', w.newChat),
    ]) {
      await studio.open(tester, 'page=$page', width: 402);
      expect(
        find.descendant(
          of: find.byType(OneFloatingActionButton),
          matching: find.bySemanticsLabel(label),
        ),
        findsOneWidget,
        reason: page,
      );
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: page);
    }
  });

  testWidgets('a scrolled page has its small name, and all of the window', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 402);
    final before = tester.getRect(find.byType(OneSearchField)).top;
    await tester.drag(
      find.text('Send the materials list'),
      const Offset(0, -420),
    );
    await tester.pumpAndSettle();
    expect(before, greaterThan(250));
    // Under the line of the buttons, which stays.
    expect(
      tester.getRect(find.byType(OneSearchField)).top,
      inInclusiveRange(60, 80),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('in a wide window what one looks at stays while the rest '
      'scrolls', (tester) async {
    await studio.open(tester, 'page=today', width: 1440, height: 900);
    final figures = tester.getRect(find.text('01:42:00'));
    final first = find.text(w.needsYou);
    expect(tester.getRect(first).left, greaterThan(figures.right));
    await tester.drag(first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('01:42:00')), figures);
  });

  testWidgets('a tablet has the open chat and room beside their lists', (
    tester,
  ) async {
    await studio.open(tester, 'page=chats', width: 834, height: 1112);
    expect(find.text(w.messageTo('Tally')), findsOneWidget);
    await tester.tap(find.text('Noor Haddad').first);
    await tester.pumpAndSettle();
    expect(find.text(w.messageTo('Noor Haddad')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await studio.open(tester, 'page=projects', width: 834, height: 1112);
    await tester.tap(find.text('Workshop series').first);
    await tester.pumpAndSettle();
    expect(find.text('Workshop series'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
