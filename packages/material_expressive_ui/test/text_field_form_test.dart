// What a form does with ExpressiveTextField, as its doc and the README say:
// without a validator, onSaved or autovalidateMode a Form's reset() and
// validate() pass it by and its text stays, and clearing its controller
// empties it; with a validator it is one of the Form's fields. The README's
// Forms advice empties the form after a save by clearing the controller.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/plain_page.dart';

// The README's Forms advice: check on save, the problem in errorText, the
// controller cleared after a save.
class _AddBook extends StatefulWidget {
  const _AddBook({required this.saved});

  final List<String> saved;

  @override
  State<_AddBook> createState() => _AddBookState();
}

class _AddBookState extends State<_AddBook> {
  final _title = TextEditingController();
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    setState(
      () => _titleError = _title.text.trim().isEmpty
          ? 'Enter the book’s title'
          : null,
    );
    if (_titleError != null) return;
    widget.saved.add(_title.text.trim());
    _title.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: ExpressiveSpacing.s24,
    children: [
      ExpressiveTextField(
        labelText: 'Title',
        controller: _title,
        errorText: _titleError,
      ),
      ExpressiveFilledButton(
        expand: true,
        onPressed: _save,
        child: const Text('Save book'),
      ),
    ],
  );
}

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, child) => ExpressiveHost(child: child!),
  home: home,
);

String _shown(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

void main() {
  testWidgets("a Form's reset() and validate() pass the field by", (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final title = TextEditingController(text: 'Middlemarch');
    addTearDown(title.dispose);
    await tester.pumpWidget(
      _app(
        Form(
          key: form,
          child: ExpressiveTextField(labelText: 'Title', controller: title),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Emma');
    await tester.pump();
    form.currentState!.reset();
    await tester.pump();
    expect(title.text, 'Emma');
    expect(_shown(tester), 'Emma');
    expect(form.currentState!.validate(), isTrue);
    title.clear();
    await tester.pump();
    expect(_shown(tester), isEmpty);
  });

  testWidgets("with a validator the field is one of the Form's fields", (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final title = TextEditingController(text: 'Middlemarch');
    final saved = <String>[];
    addTearDown(title.dispose);
    await tester.pumpWidget(
      _app(
        Form(
          key: form,
          child: ExpressiveTextField(
            labelText: 'Title',
            controller: title,
            validator: (text) =>
                text == null || text.trim().isEmpty ? 'Enter a title' : null,
            onSaved: (text) => saved.add(text!),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a title'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Emma');
    await tester.pump();
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect(saved, ['Emma']);
    form.currentState!.reset();
    await tester.pump();
    expect(title.text, 'Middlemarch');
  });

  testWidgets("the README's form is empty again after a save", (tester) async {
    final saved = <String>[];
    await tester.pumpWidget(_app(_AddBook(saved: saved)));
    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the book’s title'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Persuasion');
    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(saved, ['Persuasion']);
    expect(_shown(tester), isEmpty);
    expect(find.text('Enter the book’s title'), findsNothing);
  });
}
