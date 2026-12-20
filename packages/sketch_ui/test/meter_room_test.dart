import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

void main() {
  testWidgets('a meter whose figure has no room beside its label puts it '
      'under the label', (tester) async {
    await tester.pumpWidget(
      const SketchApp(
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: SizedBox(
              width: 240,
              child: SketchMeter(
                value: 118,
                max: 160,
                high: 160,
                label: Text('Verbrauchte Stunden'),
                valueText: Text('118 Std. von 160 Std.'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('118 Std. von 160 Std.')).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('Verbrauchte Stunden')).dy,
      ),
    );
  });
}
