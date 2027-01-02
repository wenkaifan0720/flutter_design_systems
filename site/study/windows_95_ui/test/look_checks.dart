import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_windows_95/stint_windows_95.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Windows 95's own: a page and a talk stand on the desk at once, each in a
// window that is pulled by its title.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintWindows95(launch: launch, repository: repository),
    loadFonts: win95LoadFonts,
  );

  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  Finder window(String title) => find.byWidgetPredicate(
    (widget) =>
        widget is Win95Window &&
        widget.title is Text &&
        (widget.title as Text).data == title,
  );
  bool front(WidgetTester tester, String title) =>
      tester.widget<Win95Window>(window(title).first).isActive ?? true;

  testWidgets('a talk opens over the page, which stays on the desk', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    await press(tester, 'Noor Haddad');
    expect(front(tester, 'Noor Haddad'), isTrue);
    final page = 'Stint - ${w.tasks}';
    expect(front(tester, page), isFalse);

    // A press on the page brings it to the front, and the talk stays open.
    await tester.tapAt(
      tester.getTopLeft(window(page).first) + const Offset(400, 12),
    );
    await settle(tester);
    expect(front(tester, page), isTrue);
    expect(front(tester, 'Noor Haddad'), isFalse);

    // Closed, it is gone, and the page is in front.
    await press(tester, 'Noor Haddad');
    await press(tester, 'Close');
    expect(window('Noor Haddad'), findsNothing);
    expect(front(tester, page), isTrue);
  }, variant: deviceAt(1440));

  for (final language in ['en', 'ar']) {
    testWidgets('a window goes where its title is pulled, $language', (
      tester,
    ) async {
      await studio.open(
        tester,
        'page=chat&id=quill&lang=$language',
        width: 1440,
      );
      Rect at() => tester.getRect(window('Quill').first);
      final was = at();
      final mouse = await tester.startGesture(
        Offset(was.center.dx + 60, was.top + 10),
        kind: PointerDeviceKind.mouse,
      );
      for (var step = 0; step < 10; step++) {
        await mouse.moveBy(const Offset(-20, -6));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await settle(tester);
      expect(at().size, was.size);
      expect(at().topLeft, was.topLeft + const Offset(-200, -60));
      expect(tester.takeException(), isNull);
    }, variant: deviceAt(1440));
  }
}
