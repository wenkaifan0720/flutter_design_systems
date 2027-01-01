import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_polariscope/stint_polariscope.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Polariscope's own on the pages: the more a thing bears, the more bands
// run through its piece, and what bears nothing is clear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
    loadFonts: polariscopeLoadFonts,
  );

  /// How strong the bands are in the piece [words] stand on.
  double bands(WidgetTester tester, Finder words) {
    final piece = find.ancestor(
      of: words,
      matching: find.byWidgetPredicate(
        (widget) => '${widget.runtimeType}' == '_Piece',
      ),
    );
    final card = find.descendant(
      of: piece.first,
      matching: find.byType(PolariscopeCard),
    );
    return tester.widget<PolariscopeCard>(card.first).bands!.strength;
  }

  checkEnds(studio, design: 'polariscope_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);
  checkPanels(studio);

  testWidgets("a row's words stand on the page's edges in every density", (
    tester,
  ) async {
    final ends = <(double, double)>{};
    for (final density in ['comfortable', 'compact']) {
      await studio.open(tester, 'page=chats&density=$density', width: 1024);
      ends.add((
        tester.getRect(drawn('Noor Haddad').last).left,
        tester.getRect(drawn('Thu 17:45').last).right,
      ));
    }
    expect(ends, hasLength(1));
  });

  testWidgets('a sign at the side stays beside its words in large text', (
    tester,
  ) async {
    await studio.open(tester, 'page=today&scale=2', width: 1440);
    final signs = find.descendant(
      of: find.byType(StintOpenRow),
      matching: find.byType(PolariscopeIcon),
    );
    expect(signs, findsAtLeast(6));
    for (final sign in signs.evaluate()) {
      // It is drawn from the top of its box, as wide as the box.
      final box = sign.size!;
      expect(box.width, box.height, reason: '${sign.widget}');
    }
  });

  testWidgets('the nearer a task is due the more bands run through it', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    final today = bands(tester, drawn('Edit the walking route').first);
    final tomorrow = bands(tester, drawn('Send the materials list').first);
    final later = bands(tester, drawn('Pack the welcome table').first);
    expect(today, greaterThan(tomorrow));
    expect(tomorrow, greaterThan(later));
    expect(later, greaterThan(0));
    expect(bands(tester, drawn('Print attendance sheets').first), 0);
  });

  testWidgets("Maya's timer is clear when it is stopped", (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    final running = bands(tester, drawn(w.switchTask).first);
    expect(running, greaterThan(0));
    await press(tester, w.stopTimer);
    await tester.pump(const Duration(seconds: 1));
    expect(bands(tester, drawn(w.switchTask).first), 0);
    await press(tester, w.startTimer);
    await tester.pump(const Duration(seconds: 1));
    expect(bands(tester, drawn(w.switchTask).first), greaterThan(0));
  });

  testWidgets('a budget that won’t last bears more than one that will', (
    tester,
  ) async {
    await studio.open(tester, 'page=projects', width: 1440);
    double of(String project) => bands(tester, drawn(project).last);
    expect(of('Open studio'), of('Field guide'));
    expect(of('Field guide'), greaterThan(of('Workshop series')));
  });
}
