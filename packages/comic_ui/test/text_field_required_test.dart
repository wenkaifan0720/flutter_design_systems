// A required ComicTextField shows the mark beside its label and is said as required, as a required ComicDateField
// is: the required flag on its node and, where the platform says nothing of the flag (every platform but the web in
// Flutter 3.47), the words after its name.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Future<void> _pump(WidgetTester tester, Widget field) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        ComicLocalizations.delegate,
      ],
      builder: (context, child) => ComicHost(child: child!),
      home: ComicScaffold(body: ComicColumn(children: [field])),
    ),
  );
  await tester.pumpAndSettle();
}

SemanticsData _node(WidgetTester tester, String name) => tester
    .getSemantics(find.bySemanticsLabel(RegExp('^$name')))
    .getSemanticsData();

void main() {
  testWidgets('a required text field draws the mark beside its label', (
    tester,
  ) async {
    await _pump(
      tester,
      const ComicTextField(labelText: 'Title', required: true),
    );
    final label = tester.widget<RichText>(
      find.descendant(
        of: find.byType(ComicTextField),
        matching: find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().toUpperCase().startsWith('TITLE'),
        ),
      ),
    );
    expect(label.text.toPlainText().toUpperCase(), 'TITLE *');
  });

  testWidgets('it is said as a required date field is', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const ComicTextField(labelText: 'Title', required: true),
    );
    final text = _node(tester, 'Title');
    await _pump(
      tester,
      ComicDateField(
        labelText: 'Title',
        required: true,
        value: null,
        onChanged: (_) {},
      ),
    );
    final date = _node(tester, 'Title');
    // The date field's merged node goes on with its box's words ("Choose a date") on a line of their own.
    expect(text.label, date.label.split('\n').first);
    expect(text.label, isNot('Title'), reason: 'the words follow the name');
    expect(text.flagsCollection.isRequired, date.flagsCollection.isRequired);
    handle.dispose();
  });

  testWidgets('a field that is not required says only its name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const ComicTextField(labelText: 'Title'));
    expect(_node(tester, 'Title').label, 'Title');
    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('*'),
      ),
      findsNothing,
    );
    handle.dispose();
  });
}
