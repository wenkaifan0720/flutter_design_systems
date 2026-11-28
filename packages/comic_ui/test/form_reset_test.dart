// What a form's reset() does to a ComicTextField with a validator and a controller, as its doc says: Material's
// TextFormField stands under it, so the field's initial value is the controller's text when the field was first
// built, and reset() writes it back and takes the error away; Material's own TextFormField does the same. Words typed
// since go, even across a rebuild. reset() and then clearing the controller empties the field, as the README's
// "clear the form after a save" snippet does.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart'
    show Material, MaterialApp, TextFormField;

void main() {
  late StateSetter rebuild;

  Future<(GlobalKey<RawFormState>, TextEditingController)> pump(
    WidgetTester tester, {
    String text = '',
    bool material = false,
  }) async {
    final key = GlobalKey<RawFormState>();
    final title = TextEditingController(text: text);
    addTearDown(title.dispose);
    String? check(String? value) =>
        (value ?? '').trim().isEmpty ? 'Enter the title' : null;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => ComicHost(child: child!),
        home: ComicScaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return RawForm(
                key: key,
                child: material
                    ? Material(
                        child: TextFormField(
                          controller: title,
                          validator: check,
                        ),
                      )
                    : ComicTextField(
                        labelText: 'Title',
                        controller: title,
                        validator: check,
                      ),
              );
            },
          ),
        ),
      ),
    );
    return (key, title);
  }

  for (final material in [false, true]) {
    final who = material ? "Material's TextFormField" : 'ComicTextField';
    testWidgets('$who: reset() writes back the text it was first built with', (
      tester,
    ) async {
      final (key, title) = await pump(
        tester,
        text: 'Draft',
        material: material,
      );
      await tester.enterText(find.byType(EditableText), 'Middlemarch');
      rebuild(() {});
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'Middlemarch, a study');
      key.currentState!.reset();
      await tester.pump();
      expect(title.text, 'Draft', reason: 'the text when it was first built');
    });
  }

  testWidgets('reset() and then clearing the controller empties the form', (
    tester,
  ) async {
    final (key, title) = await pump(tester);
    expect(key.currentState!.submit(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Enter the title'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Middlemarch');
    rebuild(() {});
    await tester.pump();
    expect(key.currentState!.submit(), isTrue);
    key.currentState!.reset();
    title.clear();
    await tester.pumpAndSettle();
    expect(title.text, isEmpty);
    expect(find.text('Enter the title'), findsNothing);
    expect(
      key.currentState!.submit(),
      isFalse,
      reason: 'the empty field checks again',
    );
  });
}
