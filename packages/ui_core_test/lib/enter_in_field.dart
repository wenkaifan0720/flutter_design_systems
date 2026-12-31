/// A test for Enter in the fields of a design system that suggest options while the user types, such as a combobox and a
/// tag input: it chooses the highlighted option, and the user can type on.
///
/// ```dart
/// testEnterKeepsField(
///   app: (home) => PlannerApp(home: home),
///   fields: {
///     'a combobox': () => PlannerCombobox(
///       options: const ['Hall', 'Garden'],
///       onSelected: (_) {},
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a field keeps the focus and the keyboard after Enter, whether it chose an option or nothing matches.
///
/// A field with `onSubmitted` alone loses both. Give it `onEditingComplete: field.submit` instead.
///
/// [app] puts a home page in the design system's app. [fields] are those to type in, with their names, each with the
/// option "Garden".
void testEnterKeepsField({
  required Widget Function(Widget home) app,
  required Map<String, ValueGetter<Widget>> fields,
}) {
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final (what, text) in [
      ('chose an option', 'Gar'),
      ('matched nothing', 'Zzz'),
    ]) {
      testWidgets('$name keeps the focus after Enter $what', (tester) async {
        await tester.pumpWidget(
          app(Align(alignment: Alignment.topCenter, child: field())),
        );
        await restOf(tester);
        final entry = find.byType(EditableText).first;
        await tester.showKeyboard(entry);
        await tester.enterText(entry, text);
        await restOf(tester);
        tester.testTextInput.log.clear();
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await restOf(tester);
        expect(
          tester.widget<EditableText>(entry).focusNode.hasFocus,
          isTrue,
          reason: 'The field lost the focus.',
        );
        expect(
          [for (final call in tester.testTextInput.log) call.method],
          isNot(contains('TextInput.clearClient')),
          reason: 'The field lost the keyboard.',
        );
        await tester.pumpWidget(const SizedBox());
        await restOf(tester);
      });
    }
  }
}
