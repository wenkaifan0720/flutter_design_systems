// A BrutalTextField with a controller in a RawForm: the form's reset() hides
// the field's error and leaves its text, as the field's doc says (the form
// never writes to the controller); the README's clear-after-save (reset(),
// then clear the controllers) empties the form with no error showing, and
// the next edit checks nothing until the next submit.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _error = 'Enter the title';

Widget _app(
  GlobalKey<RawFormState> form,
  TextEditingController title, {
  VoidCallback? onSubmit,
  ValueChanged<String>? onSaved,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, child) => BrutalHost(child: child!),
  home: BrutalScreen(
    body: RawForm(
      key: form,
      onSubmitted: onSubmit,
      child: BrutalTextField(
        controller: title,
        labelText: 'Title',
        validator: (value) => (value ?? '').trim().isEmpty ? _error : null,
        onSaved: (value) => onSaved?.call(value ?? ''),
      ),
    ),
  ),
);

void main() {
  testWidgets("a form's reset() hides a field's error and leaves its text", (
    tester,
  ) async {
    final form = GlobalKey<RawFormState>();
    final title = TextEditingController();
    addTearDown(title.dispose);
    await tester.pumpWidget(_app(form, title));

    expect(form.currentState!.submit(), isFalse);
    await tester.pump();
    expect(find.text(_error), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Piranesi');
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(find.text(_error), findsOneWidget);

    form.currentState!.reset();
    await tester.pump();
    expect(find.text(_error), findsNothing);

    await tester.enterText(find.byType(EditableText), 'Piranesi');
    await tester.pump();
    form.currentState!.reset();
    await tester.pump();
    expect(title.text, 'Piranesi');
    expect(find.text('Piranesi'), findsOneWidget);
    expect(find.text(_error), findsNothing);
  });

  testWidgets('reset() and then clearing the controller empties the form '
      'after a save, with no error showing', (tester) async {
    final form = GlobalKey<RawFormState>();
    final title = TextEditingController();
    addTearDown(title.dispose);
    final saved = <String>[];
    await tester.pumpWidget(
      _app(
        form,
        title,
        onSaved: saved.add,
        onSubmit: () {
          form.currentState!.reset();
          title.clear();
        },
      ),
    );

    await tester.enterText(find.byType(EditableText), 'Piranesi');
    expect(form.currentState!.submit(), isTrue);
    await tester.pump();
    expect(saved, ['Piranesi']);
    expect(title.text, isEmpty);
    expect(find.text('Piranesi'), findsNothing);
    expect(find.text(_error), findsNothing);

    // The form checks again only on the next submit.
    await tester.enterText(find.byType(EditableText), 'S');
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(find.text(_error), findsNothing);
    expect(form.currentState!.submit(), isFalse);
    await tester.pump();
    expect(find.text(_error), findsOneWidget);
  });
}
