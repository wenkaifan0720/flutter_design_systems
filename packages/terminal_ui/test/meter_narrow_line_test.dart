// A meter in a line too narrow for its label beside the bar (larger text
// on a phone) gives the label a line of its own, and a long reading wraps.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

void main() {
  setUpAll(loadFaces);

  for (final (name, label, reading) in [
    ('a long label', 'Verbrauchte Stunden', '118 von 160'),
    ('a long reading', 'Stunden', '118 Std. von 160 Std., 42 Std. frei'),
  ]) {
    testWidgets('$name fits a narrow line at large text', (tester) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TermApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 300,
                  child: TermMeter(
                    label: Text(label),
                    value: 0.74,
                    reading: Text(reading),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(label), findsOneWidget);
      expect(find.text(reading), findsOneWidget);
      expect(
        tester.getSize(find.byType(TermMeter)).width,
        lessThanOrEqualTo(300),
      );
    });
  }
}
