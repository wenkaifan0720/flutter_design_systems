// In a form, a combobox's value starts where a text field's does: 16 in,
// as Carbon's list box field and text input both stand.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("a combobox's value lines up with a text field's", (
    tester,
  ) async {
    final title = TextEditingController(text: 'Proof the map');
    addTearDown(title.dispose);
    await tester.pumpWidget(
      CarbonApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CarbonTextField(labelText: 'Title', controller: title),
                CarbonCombobox<String>(
                  labelText: 'Project',
                  value: 'Open studio',
                  options: const ['Open studio', 'Field guide'],
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final typed = tester.getRect(find.text('Proof the map'));
    final chosen = tester.getRect(find.text('Open studio'));
    expect(chosen.left, moreOrLessEquals(typed.left, epsilon: 0.5));
  });
}
