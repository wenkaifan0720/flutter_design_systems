// The text input types a CarbonTextField takes come with the main library,
// as Material's text field brings them: this file imports nothing else that
// could carry them.
import 'package:flutter_test/flutter_test.dart'
    show WidgetTester, expect, find, findsOneWidget, hasLength, testWidgets;
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets("a CarbonTextField's keyboard, action and capitals need only "
      'carbon_ui.dart', (WidgetTester tester) async {
    await pumpCarbon(
      tester,
      const CarbonTextField(
        labelText: 'Title',
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        // The rest of Material's set comes along too.
        semanticLabel: 'Title',
      ),
    );
    expect(find.byType(CarbonTextField), findsOneWidget);
    // SmartDashesType and SmartQuotesType are named, so the export holds.
    expect(SmartDashesType.values, hasLength(2));
    expect(SmartQuotesType.values, hasLength(2));
  });
}
