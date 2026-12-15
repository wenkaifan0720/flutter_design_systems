// A section's head with a note longer than the room beside its rubric:
// the note turns onto more lines at the end, never runs past the page.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets('a long note wraps beside the rubric at a phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        builder: (context, _) => const LedgerHost(
          currency: 'USD',
          brightness: Brightness.light,
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Align(
              alignment: Alignment.topCenter,
              child: LedgerHead(
                Text('Colour'),
                note: Text('The seal and the paper of every page'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final note = tester.getRect(
      find.text('THE SEAL AND THE PAPER OF EVERY PAGE'),
    );
    expect(note.right, lessThanOrEqualTo(390 - 24 + .5));
    expect(
      // The rubric's span tells a screen reader its words as written, which the finder reads.
      tester.getRect(find.textContaining('Colour')).right,
      lessThan(note.left),
    );
  });

  testWidgets("a control at the head's end keeps its own width", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget head(Widget? before) => WidgetsApp(
      color: const Color(0xFF000000),
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      builder: (context, _) => LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Align(
            alignment: Alignment.topCenter,
            child:
                before ??
                LedgerHead(
                  const Text('Spending by category this year'),
                  trailing: LedgerSegmentedControl(
                    options: const ['1M', '3M', '1Y', 'All'],
                    value: '1Y',
                    onChanged: (_) {},
                  ),
                ),
          ),
        ),
      ),
    );
    // The control's own width, alone.
    await tester.pumpWidget(
      head(
        LedgerSegmentedControl(
          options: const ['1M', '3M', '1Y', 'All'],
          value: '1Y',
          onChanged: (_) {},
        ),
      ),
    );
    final own = tester
        .getSize(find.byType(LedgerSegmentedControl<String>))
        .width;
    await tester.pumpWidget(head(null));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(LedgerSegmentedControl<String>)).width,
      own,
    );
  });
}
