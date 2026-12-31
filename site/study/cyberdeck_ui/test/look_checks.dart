import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Cyberpunk's own on the pages: Today is the net with who is wired to
// which project, what needs Maya breaks in as an alert, and on every other place
// what runs stands in the bar.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintCyberdeck(launch: launch, repository: repository),
    loadFonts: cyberdeckLoadFonts,
  );

  checkEnds(studio, design: 'cyberdeck_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  // In a low window the projects and the chats have no room at the side.
  testWidgets('a chat has its mark at the side in the lowest window', (
    tester,
  ) async {
    for (final height in [520.0, 650.0]) {
      await studio.open(
        tester,
        'page=chat&id=pin',
        width: 1280,
        height: height,
      );
      final row = find.byWidgetPredicate(
        (widget) => widget is StintOpenRow && widget.open,
      );
      final places = tester.widget<CyberdeckScaffold>(
        find.byType(CyberdeckScaffold).first,
      );
      expect(
        places.selectedIndex >= 0,
        row.evaluate().isEmpty,
        reason: 'at $height',
      );
    }
  });

  // Until all is still an agent would be through with its work.
  Future<void> moment(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
  }

  Finder onNet(String who, [String what = '']) => find.bySemanticsLabel(
    RegExp('^${RegExp.escape([who, what].join(w.listSeparator))}'),
  );

  testWidgets('everybody at work is on the net with what they are at', (
    tester,
  ) async {
    for (final width in [402.0, 834.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 1400);
      for (final (who, what) in [
        ('Maya', 'Proof the studio map, Open studio'),
        ('Sam', 'Edit the walking route, Field guide'),
        ('Noor', 'Confirm the print workshop, Workshop series'),
        ('Quill', 'Describe the pictures, Field guide'),
        ('Tally', 'Add up November, Field guide'),
      ]) {
        expect(onNet(who, what), findsOneWidget, reason: '$who at $width');
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets("the timer is Maya's own wire: she stays as it is unplugged", (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      final row = tester.getRect(onNet('Maya', 'Proof'));
      await tester.tap(find.bySemanticsLabel(w.stopTimer));
      await moment(tester);
      expect(tester.getRect(onNet('Maya', w.stoppedTimer)), row);
      await tester.tap(find.bySemanticsLabel(w.startTimer));
      await moment(tester);
      expect(tester.getRect(onNet('Maya', 'Proof')), row);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a project of the net opens its room', (tester) async {
    await studio.open(tester, 'page=today', width: 402);
    await tester.tap(
      find.bySemanticsLabel(
        ['Field guide', w.waitingForYou(2)].join(w.listSeparator),
      ),
    );
    await moment(tester);
    expect(find.bySemanticsLabel('Field guide'), findsWidgets);
    expect(onNet('Maya'), findsNothing);
  });

  testWidgets('what needs Maya is one striped alert, until nothing does', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 402, height: 2400);
    expect(find.byType(CyberdeckHazard), findsOneWidget);
    for (final answer in [w.putBack, w.saveBoth, 'Ask the Trust first']) {
      await tester.tap(find.bySemanticsLabel(answer).first);
      await moment(tester);
    }
    expect(find.byType(CyberdeckHazard), findsNothing);
    expect(find.text(w.nothingNeedsYou), findsOneWidget);
    // The notices go by themselves.
    await tester.pump(const Duration(seconds: 10));
    await moment(tester);
  });

  testWidgets('what runs stands in the bar of a place, once', (tester) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width);
      expect(find.byType(CyberdeckStatusStrip), findsNothing);
      for (final page in ['tasks', 'projects', 'chats', 'time']) {
        await studio.open(tester, 'page=$page', width: width);
        expect(
          find.byType(CyberdeckStatusStrip),
          findsOneWidget,
          reason: '$page at $width',
        );
      }
      await studio.open(tester, 'page=project&id=guide', width: width);
      expect(find.byType(CyberdeckStatusStrip), findsNothing);
    }
    await studio.open(tester, 'page=tasks&layout=list', width: 1440);
    await tester.tap(find.text('Edit the walking route'));
    await moment(tester);
    expect(find.byType(CyberdeckStatusStrip), findsOneWidget);
  });
}
