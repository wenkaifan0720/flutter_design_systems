// At 200 % text the slider's range words and its input give way, as they do
// on a narrow screen, so Carbon's least track (200) stays between them and
// nothing overflows; at 100 % the widths are unchanged.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  Widget slider() => CarbonSlider(
    semanticLabel: 'Daily goal',
    value: 30,
    min: 5,
    max: 90,
    valueText: (v) => '${v.round()} minutes',
    onChanged: (_) {},
  );

  for (final width in const [326.0, 688.0]) {
    testWidgets('at 200 % text in $width: no overflow, the track keeps 200', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpCarbon(
        tester,
        Center(
          child: SizedBox(width: width, child: slider()),
        ),
        width: 1000,
      );
      expect(tester.takeException(), isNull);
      final words = find.text('5 minutes');
      if (words.evaluate().isNotEmpty) {
        final start = tester.getRect(words).right;
        final end = tester.getRect(find.text('90 minutes')).left;
        expect(end - start, greaterThanOrEqualTo(200));
      }
    });
  }

  testWidgets('at 100 % text in 326 the range words still show', (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      Center(child: SizedBox(width: 326, child: slider())),
      width: 1000,
    );
    expect(find.text('5 minutes'), findsOneWidget);
    expect(find.text('90 minutes'), findsOneWidget);
  });
}
