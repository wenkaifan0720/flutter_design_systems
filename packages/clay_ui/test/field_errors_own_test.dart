// Decision 2 of the round-2 audit: the parts that had no error of their own
// take one, drawn as the look's text field draws its error, the message under
// them, and say they are invalid.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_parts.dart';

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ClayApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: SizedBox(width: 360, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _anyInvalid(WidgetTester tester) {
  var invalid = false;
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    var field = false;
    n.visitChildren((c) {
      field =
          field ||
          c.getSemanticsData().flagsCollection.isFocused != Tristate.none;
      return true;
    });
    if ((d.flagsCollection.isFocused != Tristate.none ||
            d.value.isNotEmpty ||
            (d.label.isNotEmpty && field)) &&
        d.validationResult == SemanticsValidationResult.invalid) {
      invalid = true;
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(ClayApp)));
  return invalid;
}

void main() {
  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'number field',
      (e) => ClayNumberField(
        semanticLabel: 'Copies',
        value: 2,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => ClayTimePicker(
        semanticLabel: 'Reminder',
        value: const ClayTime(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'file upload',
      (e) =>
          ClayFileDrop(labelText: 'Attachment', onChoose: () {}, errorText: e),
    ),
    (
      'checkbox in a field',
      (e) => ClayFormField(
        errorText: e,
        child: ClayCheckbox(
          semanticLabel: 'Receipt',
          value: false,
          onChanged: (_) {},
          isError: e != null,
        ),
      ),
    ),
  ]) {
    testWidgets('a $name given an error shows it and says it is invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, build(null));
      expect(_anyInvalid(tester), isFalse);
      await _show(tester, build('Required'));
      expect(find.text('Required'), findsOneWidget);
      expect(_anyInvalid(tester), isTrue);
      semantics.dispose();
    });
  }

  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'number field',
      (e) => ClayNumberField(
        semanticLabel: 'Copies',
        value: 2,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => ClayTimePicker(
        semanticLabel: 'Reminder',
        value: const ClayTime(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'file upload',
      (e) =>
          ClayFileDrop(labelText: 'Attachment', onChoose: () {}, errorText: e),
    ),
  ]) {
    testWidgets("a $name keeps the keyboard's focus as its error comes", (
      tester,
    ) async {
      await _show(tester, build(null));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(tester, build('Required'));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  }
}
