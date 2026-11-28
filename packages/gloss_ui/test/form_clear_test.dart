// A Gloss form field resets as Material's TextFormField does: with a
// controller, its initial value is the controller's text when it was last
// built, so reset() alone brings the typed words back. reset() and then
// clearing the controllers empties the form, with no error showing.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void main() {
  testWidgets('reset() and then clear() empties a form after a save', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController();
    addTearDown(name.dispose);
    late StateSetter rebuild;
    var check = AutovalidateMode.disabled;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => GlossHost(child: child!),
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return GlossScreen(
              body: Form(
                key: form,
                autovalidateMode: check,
                child: GlossTextFormField(
                  controller: name,
                  labelText: 'Name',
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Name the recipe' : null,
                ),
              ),
            );
          },
        ),
      ),
    );

    // A save that fails shows the error; from then on it clears as the
    // field is put right.
    expect(form.currentState!.validate(), isFalse);
    rebuild(() => check = AutovalidateMode.onUserInteraction);
    await tester.pump();
    expect(find.text('Name the recipe'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Dune');
    await tester.pump();
    expect(find.text('Name the recipe'), findsNothing);

    // Saved. The page rebuilt with the words typed, so reset() alone brings
    // them back: Material's behaviour, kept.
    expect(form.currentState!.validate(), isTrue);
    rebuild(() => check = AutovalidateMode.disabled);
    await tester.pump();
    form.currentState!.reset();
    await tester.pump();
    expect(name.text, 'Dune');

    // reset() and then clear(): the form is empty and quiet.
    form.currentState!.reset();
    name.clear();
    await tester.pump();
    expect(name.text, isEmpty);
    expect(find.text('Dune'), findsNothing);
    expect(find.text('Name the recipe'), findsNothing);
    expect(
      form.currentState!.validate(),
      isFalse,
      reason: 'its value is empty',
    );
  });

  testWidgets("reset() writes the controller back to its text at the page's "
      'last build', (tester) async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: 'Soup');
    addTearDown(name.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => GlossHost(child: child!),
        home: GlossScreen(
          body: Form(
            key: form,
            child: GlossTextFormField(controller: name, labelText: 'Name'),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Dune');
    await tester.pump();
    expect(name.text, 'Dune');
    // Nothing rebuilt the page since 'Soup': reset() puts it back in the
    // controller, as Material's TextFormField does.
    form.currentState!.reset();
    await tester.pump();
    expect(name.text, 'Soup');
    expect(find.text('Soup'), findsOneWidget);
  });
}
