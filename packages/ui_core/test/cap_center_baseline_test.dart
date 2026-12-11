// A cap-centred label's baseline is where it is drawn: a row aligned by
// baseline lines the drawn words up with their neighbours', in a stat's
// shrunk figure too.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A single line of the test font at [fontSize] (scaled): its baseline
// three quarters of a line below the line's top, the paragraph's top as drawn.
double _drawnBaseline(WidgetTester tester, String text, double line) =>
    tester.getRect(find.text(text)).top + line * 0.75;

void main() {
  for (final scale in const [1.0, 2.0]) {
    testWidgets('in a row aligned by baseline, a label centred in a taller '
        "box sits on its neighbour's baseline (text at ${scale * 100}%)", (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          const Align(
            alignment: Alignment.topLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total', style: TextStyle(fontSize: 14)),
                SizedBox(
                  height: 48,
                  child: RawCapCenter(
                    child: Text('Save', style: TextStyle(fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
          textScale: scale,
        ),
      );
      final line = 14 * scale;
      final cap = tester.renderObject<RenderBox>(find.byType(RawCapCenter));
      final paragraph = tester.renderObject<RenderBox>(find.text('Save'));
      // It is drawn moved down inside its box.
      expect(
        paragraph.localToGlobal(Offset.zero).dy,
        greaterThan(cap.localToGlobal(Offset.zero).dy),
      );
      expect(
        _drawnBaseline(tester, 'Save', line),
        closeTo(_drawnBaseline(tester, 'Total', line), 0.01),
      );
      // Its dry baseline is the same line.
      final dry = cap.getDryBaseline(cap.constraints, TextBaseline.alphabetic)!;
      expect(
        cap.localToGlobal(Offset(0, dry)).dy,
        closeTo(_drawnBaseline(tester, 'Save', line), 0.01),
      );
    });
  }

  testWidgets("a stat's cap-centred figure, shrunk to fit, keeps the row on "
      "the figures' baseline", (tester) async {
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                for (final (label, value) in const [
                  ('Users', '1,204'),
                  ('Revenue', r'$12,400,000'),
                ])
                  Expanded(
                    child: RawStat(
                      label: label,
                      value: value,
                      builder: (context, d) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(d.label, style: const TextStyle(fontSize: 12)),
                          RawStatValue(
                            fit: true,
                            child: RawCapCenter(
                              child: Text(
                                d.value,
                                style: const TextStyle(fontSize: 40),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    double drawn(String text) {
      final r = tester.getRect(find.text(text));
      return r.top + r.height * 0.75;
    }

    expect(tester.getRect(find.text(r'$12,400,000')).height, lessThan(40));
    expect(drawn(r'$12,400,000'), closeTo(drawn('1,204'), 0.01));
  });

  testWidgets('a label with no room to move reports its own baseline', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const Align(
          alignment: Alignment.topLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total', style: TextStyle(fontSize: 14)),
              RawCapCenter(
                child: Text(
                  'A long label\nover two lines',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // Two lines are not centred by their capitals: drawn where laid out.
    expect(
      tester.getRect(find.textContaining('A long label')).top,
      tester.getRect(find.text('Total')).top,
    );
  });
}
