// A screen reader hears the name of a field for a day with its time once.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('a field for a day with its time is named once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: SizedBox(
            width: 400,
            child: ApplianceDateTimePicker(
              labelText: 'Starts',
              value: DateTime(2026, 11, 12, 9),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(
        const DesignFieldSemanticsCheck(label: 'Appliance'),
      ),
      hasNoDesignProblems,
    );
    semantics.dispose();
  });
}
