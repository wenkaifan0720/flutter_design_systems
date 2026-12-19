// A short way back keeps its slash beside it: the room its target needs
// past its words falls after the slash, so each step stands as far from
// its slash as every other.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('each step stands as far from its slash', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: LedgerBreadcrumb([
              LedgerCrumb('A', onTap: () {}),
              LedgerCrumb('Open studio', onTap: () {}),
              const LedgerCrumb('Proof'),
            ]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final slashes = [
      for (var i = 0; i < 2; i++) tester.getRect(find.text('/').at(i)),
    ];
    expect(slashes, hasLength(2));
    final first = tester.getRect(find.text('A'));
    final second = tester.getRect(find.text('OPEN STUDIO'));
    // The first step stands on the column, its words then its slash.
    expect(first.left, 40);
    expect(
      slashes[0].left - first.right,
      moreOrLessEquals(slashes[1].left - second.right),
    );
  });
}
