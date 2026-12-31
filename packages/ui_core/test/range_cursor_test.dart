// On the web with semantics on, the engine lays an input of the browser's
// over each part that says increase and decrease, and a browser draws its own
// arrow over an input. The first such part to mount asks for the page's rule
// that lets the part's cursor through (internal/web_semantics.dart), and so
// does the first part that shows a focus, for a design system's own slider
// beside it; off the web nothing is asked. range_cursor_page_test.dart and
// range_cursor_own_part_page_test.dart read the cursor in a browser.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/web_semantics.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _rating() => RawRating(
  value: 2,
  onChanged: (_) {},
  itemBuilder: (context, item) => const SizedBox(width: 24, height: 24),
);

void main() {
  var added = 0;
  final add = RawWebSemantics.add;
  final onWeb = RawWebSemantics.onWeb;
  setUp(() {
    added = 0;
    RawWebSemantics.reset();
    RawWebSemantics.add = () => added++;
  });
  tearDown(() {
    RawWebSemantics.add = add;
    RawWebSemantics.onWeb = onWeb;
    RawWebSemantics.reset();
  });

  testWidgets('on the web the first part adds the rule, and only the first', (
    tester,
  ) async {
    RawWebSemantics.onWeb = true;
    await tester.pumpWidget(harness(const SizedBox()));
    expect(added, 0);
    await tester.pumpWidget(harness(Center(child: _rating())));
    expect(added, 1);
    await tester.pumpWidget(harness(Column(children: [_rating(), _rating()])));
    await tester.pumpWidget(harness(const SizedBox()));
    await tester.pumpWidget(harness(Center(child: _rating())));
    expect(added, 1);
  });

  testWidgets('a part that shows a focus adds it too, for a design system\'s '
      'own slider on the page', (tester) async {
    RawWebSemantics.onWeb = true;
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            // A design system's own slider: its semantics, no ui_core part.
            Semantics(
              slider: true,
              value: '40%',
              increasedValue: '50%',
              decreasedValue: '30%',
              onIncrease: () {},
              onDecrease: () {},
              child: const SizedBox(width: 200, height: 40),
            ),
          ],
        ),
      ),
    );
    expect(added, 0);
    await tester.pumpWidget(
      harness(
        Center(
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Save'),
          ),
        ),
      ),
    );
    expect(added, 1);
  });

  testWidgets('off the web nothing is added', (tester) async {
    RawWebSemantics.onWeb = false;
    await tester.pumpWidget(harness(Center(child: _rating())));
    expect(added, 0);
  });
}
