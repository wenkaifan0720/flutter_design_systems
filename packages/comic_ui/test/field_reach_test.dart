// A text field takes a tap wherever a screen reader outlines it: bare, with a validator in a form, or inside an
// app's own FormField (which outlines the label with the frame). A field's label that focuses its control shows the
// click cursor over it.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';

class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) => ComicScaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(ComicSpace.wide),
      child: Form(
        child: ComicColumn(
          gap: ComicSpace.wide,
          children: [
            const ComicTextField(labelText: 'Town', initialValue: 'Brighton'),
            ComicTextField(
              labelText: 'Email address',
              initialValue: 'alex@example.com',
              helperText: 'We send the receipt here.',
              validator: (value) => (value ?? '').contains('@')
                  ? null
                  : 'Enter an email address.',
            ),
            FormField<String>(
              initialValue: 'Alex Morgan',
              builder: (field) => ComicTextField(
                labelText: 'Full name',
                initialValue: 'Alex Morgan',
                onChanged: field.didChange,
                errorText: field.errorText,
              ),
            ),
            ComicDateField(
              labelText: 'Started',
              value: DateTime(2026, 11, 2),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  double width, {
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ComicApp(
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: const _Form(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, direction) in [
    (390.0, TextDirection.ltr),
    (390.0, TextDirection.rtl),
    (1440.0, TextDirection.ltr),
  ]) {
    testWidgets('at $width, ${direction.name}, a tap reaches what a screen '
        'reader outlines, under the right cursor', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, width, direction: direction);
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(cursorGuideline));
      semantics.dispose();
    });
  }

  testWidgets("a press on a field's label focuses the field", (tester) async {
    await _pump(tester, 390);
    for (final label in ['Town', 'Full name']) {
      await tester.tap(find.text(label));
      await tester.pump();
      final field = find.ancestor(
        of: find.text(label),
        matching: find.byType(ComicTextField),
      );
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue, reason: label);
    }
  });
}
