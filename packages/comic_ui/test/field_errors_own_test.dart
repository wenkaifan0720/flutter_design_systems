// Decision 2 of the round-2 audit: the parts that had no error of their own
// take one, drawn as the look's text field draws its error, the message under
// them, and say they are invalid.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ComicApp(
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
            ((d.label.isNotEmpty || d.hint.isNotEmpty) && field)) &&
        d.validationResult == SemanticsValidationResult.invalid) {
      invalid = true;
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(ComicApp)));
  return invalid;
}

// An inline month is a grid of days, none marked invalid (ui_core's rule),
// and ARIA has no invalid on a group: these say their error in the group's
// hint, read as the group is entered (Material's calendar has no error at all).
const _hintOnly = {'date picker', 'date range picker'};

void main() {
  for (final (name, build) in <(String, Widget Function(String?))>[
    ('text field', (e) => ComicTextField(labelText: 'Title', errorText: e)),
    (
      'password field',
      (e) => ComicPasswordField(
        labelText: 'Password',
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'text area',
      (e) => ComicTextArea(labelText: 'Note', onChanged: (_) {}, errorText: e),
    ),
    (
      'input group',
      (e) => ComicInputGroup(
        labelText: 'Weight',
        trailing: const [Text('kg')],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'select',
      (e) => ComicSelect<String>(
        labelText: 'Paper',
        value: 'A4',
        options: const [
          ComicSelectOption('A4', 'A4'),
          ComicSelectOption('A5', 'A5'),
        ],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'multi-select',
      (e) => ComicMultiSelect<String>(
        labelText: 'Labels',
        options: const ['Work', 'Home'],
        values: const [],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'one-time code',
      (e) => ComicInputOtp(
        labelText: 'Code',
        length: 4,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'file upload',
      (e) => ComicFileUpload(
        labelText: 'Attachment',
        onChoose: () {},
        files: const [],
        onRemove: (_) {},
        errorText: e,
      ),
    ),
    (
      'combobox',
      (e) => ComicCombobox<String>(
        labelText: 'City',
        options: const ['Lima', 'Oslo'],
        onSelected: (_) {},
        errorText: e,
      ),
    ),
    (
      'number field',
      (e) => ComicNumberField(
        unit: 'Copies',
        min: 1,
        max: 9,
        value: 2,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'radio group',
      (e) => ComicRadioGroup<String>(
        labelText: 'Delivery',
        groupValue: 'Pickup',
        options: const [
          ComicRadio('Pickup', 'Pickup'),
          ComicRadio('Courier', 'Courier'),
        ],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'date picker',
      (e) => ComicDatePicker(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'date range picker',
      (e) => ComicDateRangePicker(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => ComicTimePicker(
        value: const ComicTime(9, 30),
        onChanged: (_) {},
        errorText: e,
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
      expect(_anyInvalid(tester), !_hintOnly.contains(name));
      semantics.dispose();
    });
  }

  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'select',
      (e) => ComicSelect<String>(
        labelText: 'Paper',
        value: 'A4',
        options: const [
          ComicSelectOption('A4', 'A4'),
          ComicSelectOption('A5', 'A5'),
        ],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'multi-select',
      (e) => ComicMultiSelect<String>(
        labelText: 'Labels',
        options: const ['Work', 'Home'],
        values: const [],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'combobox',
      (e) => ComicCombobox<String>(
        labelText: 'City',
        options: const ['Lima', 'Oslo'],
        onSelected: (_) {},
        errorText: e,
      ),
    ),
    (
      'number field',
      (e) => ComicNumberField(
        unit: 'Copies',
        min: 1,
        max: 9,
        value: 2,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'radio group',
      (e) => ComicRadioGroup<String>(
        labelText: 'Delivery',
        groupValue: 'Pickup',
        options: const [
          ComicRadio('Pickup', 'Pickup'),
          ComicRadio('Courier', 'Courier'),
        ],
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'date picker',
      (e) => ComicDatePicker(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'date range picker',
      (e) => ComicDateRangePicker(
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 11, 12),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'time picker',
      (e) => ComicTimePicker(
        value: const ComicTime(9, 30),
        onChanged: (_) {},
        errorText: e,
      ),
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
