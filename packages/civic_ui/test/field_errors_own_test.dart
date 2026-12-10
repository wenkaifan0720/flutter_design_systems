// X-E2 of the round-2 audit: a part given its own error says it is invalid,
// as a GOV.UK input in error does (`aria-invalid`).
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_parts.dart';

import 'state_paint.dart';

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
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

  visit(tester.getSemantics(find.byType(CivicApp)));
  return invalid;
}

void main() {
  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'number field',
      (e) => CivicNumberField(
        labelText: 'Copies',
        value: 2,
        min: 1,
        max: 10,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'radio group',
      (e) => CivicRadioGroup<String>(
        labelText: 'Delivery',
        groupValue: 'Pickup',
        onChanged: (_) {},
        errorText: e,
        children: const [
          CivicRadio(value: 'Pickup', labelText: 'Pickup'),
          CivicRadio(value: 'Courier', labelText: 'Courier'),
        ],
      ),
    ),
    (
      'date input',
      (e) => CivicDateInput(
        labelText: 'Due',
        dayLabel: 'Day',
        monthLabel: 'Month',
        yearLabel: 'Year',
        errorText: e,
      ),
    ),
    (
      'time input',
      (e) => CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: const RawTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'date range picker',
      (e) => CivicDateRangePicker(
        labelText: 'Stay',
        value: null,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'color picker',
      (e) => CivicColorPicker(
        labelText: 'Colour',
        value: const Color(0xFF1D70B8),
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
      expect(_anyInvalid(tester), isTrue);
      semantics.dispose();
    });
  }

  testWidgets('a text field in error draws the rule beside its prefix red, '
      'as the rest of its edge', (tester) async {
    const grey = Color(0xff808080);
    final base = CivicThemeData.light();
    final theme = base.copyWith(
      textFieldStyle: (base.textFieldStyle ?? const RawStyle()).merge(
        const RawStyle(
          side: WidgetStatePropertyAll(BorderSide(width: 2, color: grey)),
        ),
      ),
    );
    for (final error in [null, 'Required']) {
      await tester.pumpWidget(
        stage(
          CivicApp(
            theme: theme,
            home: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 300,
                child: CivicTextField(
                  labelText: 'Price',
                  prefix: const Text('£'),
                  errorText: error,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final well = find.byType(RawInputGroup).first;
      expect(
        (await paintOf(tester, well)).shows(grey, within: 2),
        error == null,
        reason: error == null ? 'at rest' : 'in error',
      );
    }
  });
  for (final (name, build) in <(String, Widget Function(String?))>[
    (
      'number field',
      (e) => CivicNumberField(
        labelText: 'Copies',
        value: 2,
        min: 1,
        max: 10,
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'radio group',
      (e) => CivicRadioGroup<String>(
        labelText: 'Delivery',
        groupValue: 'Pickup',
        onChanged: (_) {},
        errorText: e,
        children: const [
          CivicRadio(value: 'Pickup', labelText: 'Pickup'),
          CivicRadio(value: 'Courier', labelText: 'Courier'),
        ],
      ),
    ),
    (
      'time input',
      (e) => CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: const RawTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
        errorText: e,
      ),
    ),
    (
      'color picker',
      (e) => CivicColorPicker(
        labelText: 'Colour',
        value: const Color(0xFF1D70B8),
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
