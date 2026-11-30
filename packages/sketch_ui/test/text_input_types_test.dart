// The text input types a SketchTextField takes come with the main library,
// as Material's text field brings them: this file imports nothing else that
// could carry them.
import 'package:flutter_test/flutter_test.dart'
    show WidgetTester, expect, find, findsOneWidget, hasLength, testWidgets;
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets("a SketchTextField's keyboard, action and capitals need only "
      'sketch_ui.dart', (WidgetTester tester) async {
    await pumpSketch(
      tester,
      const SketchTextField(
        labelText: 'Title',
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        // The rest of Material's set comes along too.
        semanticLabel: 'Title',
      ),
    );
    expect(find.byType(SketchTextField), findsOneWidget);
    // SmartDashesType and SmartQuotesType are named, so the export holds.
    expect(SmartDashesType.values, hasLength(2));
    expect(SmartQuotesType.values, hasLength(2));
  });
}
