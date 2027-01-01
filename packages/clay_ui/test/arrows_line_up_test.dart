import 'package:clay_ui/clay_parts.dart' show ClayChevronPainter;
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// Under each other in a form, a select's arrow and a combobox's stand in one line.
void main() {
  for (final (name, density) in [
    ('standard', ClayDensity.standard),
    ('compact', ClayDensity.compact),
  ]) {
    testWidgets("a combobox's arrow stands under a select's, $name", (
      tester,
    ) async {
      await tester.pumpWidget(
        ClayApp(
          theme: ClayThemeData.light().copyWith(density: density),
          home: Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClaySelect<String>(
                    items: const [
                      ClaySelectItem(value: 'Ink', label: Text('Ink')),
                    ],
                    value: 'Ink',
                    onChanged: (_) {},
                  ),
                  ClayCombobox<String>(
                    options: const ['Ink'],
                    value: 'Ink',
                    onSelected: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      double arrowIn(Type field) => tester
          .getCenter(
            find.descendant(
              of: find.byType(field),
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.painter is ClayChevronPainter,
              ),
            ),
          )
          .dx;
      expect(
        arrowIn(ClayCombobox<String>),
        moreOrLessEquals(arrowIn(ClaySelect<String>), epsilon: 0.5),
      );
    });
  }
}
