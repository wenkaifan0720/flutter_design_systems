// A text form field has no required mark of its own: stood in an
// ApplianceField(required: true) with no label of its own, it reads
// "Title *", a screen reader hears its name once, and the form still checks
// it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the field marks it and the form checks it', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      late BuildContext form;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ApplianceHost(child: child!),
          home: ApplianceScreen(
            body: ApplianceForm(
              child: Builder(
                builder: (context) {
                  form = context;
                  return ApplianceField(
                    labelText: 'Title',
                    required: true,
                    child: ApplianceTextFormField(
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Enter the title'
                          : null,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Title *'), findsOneWidget);
      final node = tester.getSemantics(find.byType(EditableText));
      expect(RegExp('Title').allMatches(node.label).length, 1);

      expect(ApplianceForm.submit(form), isFalse);
      await tester.pump();
      expect(find.text('Enter the title'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });
}
