import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_core/stint_core.dart';
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Ledger's own on the pages: hours in columns that add up, an agent's
// words in its own ink until Maya has signed them, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintLedger(launch: launch, repository: repository),
    loadFonts: ledgerLoadFonts,
  );

  checkEnds(studio, design: 'ledger_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);

  testWidgets('the hours of a day stand in one column and add up', (
    tester,
  ) async {
    for (final width in [402.0, 1440.0]) {
      await studio.open(tester, 'page=today', width: width, height: 1200);
      // 1h 42m so far, on top of the 2h 45m that are entered.
      final running = find.text('42'), sum = find.text('27');
      expect(running, findsOne, reason: 'at $width');
      expect(sum, findsOne, reason: 'at $width');
      expect(tester.getRect(sum).right, tester.getRect(running).right);
      expect(words(tester), contains(w.duration(4 * 60 + 27)));
    }
  });

  testWidgets('every sum is the sum of what stands over it', (tester) async {
    int hours(String text) => int.parse(text.replaceAll(RegExp('[^0-9-]'), ''));
    // The projects, then the delivered ones: hours, budget and what is left.
    await studio.open(tester, 'page=projects', width: 1440, height: 1200);
    final figures = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (RegExp(r'^-?[\d,]+h$').hasMatch(text.data ?? '')) hours(text.data!),
    ];
    expect(figures, hasLength(3 * (3 + 1) + 3 * (2 + 1)));
    for (final table in [figures.sublist(0, 12), figures.sublist(12)]) {
      final lines = table.length ~/ 3 - 1;
      for (var column = 0; column < 3; column++) {
        final over = [
          for (var line = 0; line < lines; line++) table[3 * line + column],
        ];
        expect(over.reduce((a, b) => a + b), table[3 * lines + column]);
      }
    }
    // The phone's day: the entry that runs, the earlier ones, and the day.
    await studio.open(tester, 'page=today', width: 402, height: 1200);
    expect(words(tester), contains(w.earlierToday));
    for (final minutes in ['42', '45', '27']) {
      expect(find.text(minutes), findsWidgets);
    }
  });

  testWidgets('what an agent wrote is in its ink until Maya has signed it', (
    tester,
  ) async {
    Color? inkOf(String said) {
      final found = tester.widget<RichText>(
        find
            .byWidgetPredicate(
              (v) => v is RichText && v.text.toPlainText().contains(said),
            )
            .first,
      );
      var ink = found.text.style?.color;
      found.text.visitChildren((span) {
        ink = span.style?.color ?? ink;
        return false;
      });
      return ink;
    }

    await studio.open(tester, 'page=chat&id=tally', width: 1440, height: 1200);
    const said = 'Two entries from Tuesday';
    final book = inkOf('Stint');
    expect(inkOf(said), isNot(book));
    await press(tester, w.saveBoth);
    expect(words(tester), contains(w.bothSaved));
    expect(inkOf(said), book);
    // Taken back, it is the agent's again.
    await press(tester, w.undo);
    expect(inkOf(said), isNot(book));
  });
}
