import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('an input group asks for the keyboard its figure wants', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CyberdeckApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 240,
            child: CyberdeckInputGroup(
              labelText: 'Budget',
              suffix: Text('h'),
              keyboardType: TextInputType.number,
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).keyboardType,
      TextInputType.number,
    );
  });
}
