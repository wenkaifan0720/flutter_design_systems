// The round-2 state audit (A4) found Minimal's select, checkbox, radio
// group and date-range picker drew nothing when the MinimalFormField round
// them showed an error (F15, S2), the date pills lost the error colour to the
// focus ring, and the code box a figure goes in turned to the ring's colour
// while the code was wrong (F16). shadcn/ui keeps `border-destructive` and a
// destructive ring on every aria-invalid control, focused or not.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/error_ink.dart';

typedef _Part = Widget Function({required bool wrong});

Widget _field(
  String label, {
  required bool wrong,
  bool group = false,
  required Widget child,
}) => MinimalFormField(
  labelText: label,
  errorText: wrong ? 'Not this one' : null,
  group: group,
  child: child,
);

final Map<String, (Type, _Part)> _parts = {
  'checkbox': (
    MinimalCheckbox,
    ({required wrong}) => _field(
      'Terms',
      wrong: wrong,
      child: MinimalCheckbox(value: false, onChanged: (_) {}),
    ),
  ),
  'radio group': (
    MinimalRadioGroup<String>,
    ({required wrong}) => _field(
      'Plan',
      wrong: wrong,
      group: true,
      child: MinimalRadioGroup<String>(
        value: null,
        onChanged: (_) {},
        options: const [
          MinimalRadioOption(value: 'a', label: Text('Monthly')),
          MinimalRadioOption(value: 'b', label: Text('Yearly')),
        ],
      ),
    ),
  ),
  'select': (
    MinimalSelect<String>,
    ({required wrong}) => _field(
      'Size',
      wrong: wrong,
      child: MinimalSelect<String>(
        labelText: 'Size',
        value: null,
        onChanged: (_) {},
        options: const [
          MinimalSelectOption('s', 'Small'),
          MinimalSelectOption('l', 'Large'),
        ],
      ),
    ),
  ),
  'date-range picker': (
    MinimalDateRangePicker,
    ({required wrong}) => _field(
      'Stay',
      wrong: wrong,
      child: MinimalDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
    ),
  ),
  'time range picker': (
    MinimalTimeRangePicker,
    ({required wrong}) => _field(
      'Working hours',
      wrong: wrong,
      child: MinimalTimeRangePicker(value: null, onChanged: (_) {}),
    ),
  ),
  'time picker': (
    MinimalTimePicker,
    ({required wrong}) => _field(
      'Remind me',
      wrong: wrong,
      child: MinimalTimePicker(
        labelText: 'Remind me',
        value: DateTime(2026, 6, 2, 9, 30),
        onChanged: (_) {},
      ),
    ),
  ),
  'date pill': (
    MinimalDatePicker,
    ({required wrong}) => _field(
      'Starts',
      wrong: wrong,
      child: MinimalDatePicker(
        labelText: 'Starts',
        value: DateTime(2026, 6, 2),
        mode: MinimalDatePickerMode.date,
        onChanged: (_) {},
      ),
    ),
  ),
  'date field': (
    MinimalDatePicker,
    ({required wrong}) => _field(
      'Starts',
      wrong: wrong,
      child: MinimalDatePicker(
        labelText: 'Starts',
        value: DateTime(2026, 6, 2),
        mode: MinimalDatePickerMode.date,
        presentation: MinimalDatePickerPresentation.field,
        onChanged: (_) {},
      ),
    ),
  ),
  'number field': (
    MinimalNumberField,
    ({required wrong}) => _field(
      'Guests',
      wrong: wrong,
      group: true,
      child: MinimalNumberField(
        labelText: 'Guests',
        value: 5,
        min: 0,
        max: 10,
        onChanged: (_) {},
      ),
    ),
  ),
  'file upload': (
    MinimalFileUpload,
    ({required wrong}) => _field(
      'Receipt',
      wrong: wrong,
      child: MinimalFileUpload(title: 'Drop a file', onBrowse: () {}),
    ),
  ),
  'one-time code': (
    MinimalInputOtp,
    ({required wrong}) =>
        MinimalInputOtp(length: 4, errorText: wrong ? 'Wrong code' : null),
  ),
};

void main() {
  for (final MapEntry(key: name, value: (type, make)) in _parts.entries) {
    for (final night in [false, true]) {
      for (final rtl in [false, true]) {
        final where = '${night ? 'night' : 'day'}, ${rtl ? 'rtl' : 'ltr'}';
        final part = find.byType(type).first;
        testWidgets('$name: draws the error of the field round it ($where)', (
          tester,
        ) async {
          final red = errorTheme(night: night).destructive;
          await tester.pumpWidget(
            errorHost(make(wrong: false), night: night, rtl: rtl),
          );
          await tester.pumpAndSettle();
          expect(await inkPixels(tester, part, red), 0);
          await tester.pumpWidget(
            errorHost(make(wrong: true), night: night, rtl: rtl),
          );
          await tester.pumpAndSettle();
          expect(
            await inkPixels(tester, part, red),
            greaterThanOrEqualTo(8),
            reason: 'its border, rule or circles in the destructive colour',
          );
        });

        testWidgets('$name: Tab focus keeps the error colour ($where)', (
          tester,
        ) async {
          final red = errorTheme(night: night).destructive;
          await tester.pumpWidget(
            errorHost(make(wrong: true), night: night, rtl: rtl),
          );
          await tester.pumpAndSettle();
          final resting = await inkPixels(tester, part, red, grow: 6);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(
            FocusManager.instance.primaryFocus?.context,
            isNotNull,
            reason: 'Tab reached the part',
          );
          expect(
            await inkPixels(tester, part, red, grow: 6),
            greaterThan(resting),
            reason: 'the focus ring or edge in the destructive colour',
          );
        });
      }
    }

    testWidgets('$name: heard as invalid in a field showing an error', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        errorHost(make(wrong: false), night: false, rtl: false),
      );
      await tester.pumpAndSettle();
      expect(invalidNodes(tester), 0);
      await tester.pumpWidget(
        errorHost(make(wrong: true), night: false, rtl: false),
      );
      await tester.pumpAndSettle();
      expect(invalidNodes(tester), greaterThanOrEqualTo(1));
      semantics.dispose();
    });
  }

  testWidgets('radio group: every option is heard as invalid', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      errorHost(
        _parts['radio group']!.$2(wrong: true),
        night: false,
        rtl: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(invalidLabels(tester), hasLength(2));
    semantics.dispose();
  });
}
