import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart' show LacquerListArrow;
import 'package:lacquer_ui/lacquer_ui.dart';

// Under each other in a form, a select's arrow and a combobox's stand in one line.
void main() {
  for (final (name, density) in [
    ('standard', RawDensity.standard),
    ('compact', RawDensity.compact),
  ]) {
    testWidgets("a combobox's arrow stands under a select's, $name", (
      tester,
    ) async {
      await tester.pumpWidget(
        LacquerApp(
          theme: LacquerThemeData.light().copyWith(density: density),
          home: Center(
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LacquerSelect<String>(
                    items: const [
                      LacquerSelectItem(value: 'Ink', label: Text('Ink')),
                    ],
                    value: 'Ink',
                    onChanged: (_) {},
                  ),
                  LacquerCombobox<String>(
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
              matching: find.byType(LacquerListArrow),
            ),
          )
          .dx;
      expect(
        arrowIn(LacquerCombobox<String>),
        moreOrLessEquals(arrowIn(LacquerSelect<String>), epsilon: 0.5),
      );
    });
  }
}
