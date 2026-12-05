// Running a check on the tester, matching its report, and a failed check
// reported as a test failure; the names 2.2.0 renamed still work.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

// A box 200 wide holding a row 300 wide: it overflows.
Widget _overflowing() => const Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 200,
      child: Row(children: [SizedBox(width: 300, height: 20)]),
    ),
  ),
);

void main() {
  testWidgets('runDesignCheck runs a check on the whole app or under a '
      'finder; hasNoDesignProblems matches a clean report', (tester) async {
    await tester.pumpWidget(_overflowing());
    tester.takeException();
    final report = await tester.runDesignCheck(
      const DesignOverflowCheck(label: 'Settings'),
    );
    expect(report.label, 'Settings');
    expect(report.problems, hasLength(1));
    expect(report, isNot(hasNoDesignProblems));
    final under = await tester.runDesignCheck(
      const DesignOverflowCheck(),
      at: find.byType(Row),
    );
    expect(under.problems, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    expect(
      await tester.runDesignCheck(const DesignOverflowCheck()),
      hasNoDesignProblems,
    );
  });

  testWidgets('runDesignCheck with no finder starts below the view, where '
      'a check reads its media query', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SwitchListTile(
            title: const Text('Notifications'),
            value: true,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    for (final check in const <DesignCheck>[
      DesignCheckableCheck(),
      DesignTapTargetCheck(),
      DesignCursorCheck(),
      DesignControlNodesCheck(),
      DesignOverflowCheck(),
      DesignClipCheck(),
    ]) {
      expect(await tester.runDesignCheck(check), hasNoDesignProblems);
    }
  });

  test('a report with no label heads its problems with their count', () {
    const report = DesignReport('', ['a row overflows by 100 px']);
    expect(
      () => report.verify(),
      throwsA(
        isA<DesignCheckError>().having(
          (error) => error.message,
          'message',
          '1 problem(s)\na row overflows by 100 px',
        ),
      ),
    );
  });

  test("hasNoDesignProblems' mismatch lists the problems", () {
    const report = DesignReport('Settings', ['a row overflows by 100 px']);
    final description = StringDescription();
    hasNoDesignProblems.describeMismatch(report, description, {}, false);
    expect(
      description.toString(),
      'Settings: 1 problem(s)\na row overflows by 100 px',
    );
  });

  test('a failed check is a test failure', () {
    const report = DesignReport('Settings', ['a row overflows by 100 px']);
    expect(report.verify, throwsA(isA<TestFailure>()));
    expect(report.verify, throwsA(isA<DesignCheckError>()));
    expect(report.isClean, isFalse);
    expect(const DesignReport('Settings', []).isClean, isTrue);
  });

  test('the former names still work', () {
    // ignore: deprecated_member_use_from_same_package, the former names are what this tests
    const check = DesignOverflowCheck(look: 'Settings');
    expect(check.label, 'Settings');
    // ignore: deprecated_member_use_from_same_package, as above
    expect(check.look, 'Settings');
    const report = DesignReport('Settings', []);
    // ignore: deprecated_member_use_from_same_package, as above
    expect(report.isAligned, isTrue);
    // ignore: deprecated_member_use_from_same_package, as above
    expect(DesignPalette.briefs, DesignPalette.common);
    expect(const DesignOverflowCheck().label, '');
  });
}
