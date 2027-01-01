// Minimal 5.1.0: every part that takes a value takes an error of its own
// (F15, decision 2 of the round-2 state audit): `invalid` marks it as
// shadcn/ui's aria-invalid does (a destructive border and ring, heard as
// invalid), and `errorText` adds the message under it, as a
// MinimalFormField prints it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_parts.dart';

import 'support/error_ink.dart';

// [control] is where the error colour is drawn at rest; [ring] (the
// control, unless given) is where Tab draws the focus ring.
typedef _Case = ({Widget part, Finder control, String? message, Finder? ring});

final Map<String, _Case Function()> _cases = {
  'checkbox, invalid': () => (
    part: MinimalCheckbox(value: true, onChanged: (_) {}, invalid: true),
    control: find.byType(MinimalCheckbox),
    message: null,
    ring: null,
  ),
  'radio, invalid': () => (
    part: MinimalRadio(selected: false, onPressed: () {}, invalid: true),
    control: find.byType(MinimalRadio),
    message: null,
    ring: null,
  ),
  'radio group, errorText': () => (
    part: MinimalRadioGroup<String>(
      value: 'a',
      onChanged: (_) {},
      errorText: 'Choose a plan',
      options: const [
        MinimalRadioOption(value: 'a', label: Text('Monthly')),
        MinimalRadioOption(value: 'b', label: Text('Yearly')),
      ],
    ),
    control: find.byType(MinimalRadio).last,
    message: 'Choose a plan',
    // The ring stands round the whole option, clear of its mark and words.
    ring: find.byType(MinimalPressFeedback),
  ),
  'radio group, invalid': () => (
    part: MinimalRadioGroup<String>(
      value: null,
      onChanged: (_) {},
      invalid: true,
      options: const [MinimalRadioOption(value: 'a', label: Text('Monthly'))],
    ),
    control: find.byType(MinimalRadio),
    message: null,
    ring: null,
  ),
  'select, errorText': () => (
    part: MinimalSelect<String>(
      labelText: 'Size',
      value: null,
      onChanged: (_) {},
      errorText: 'Choose a size',
      options: const [MinimalSelectOption('s', 'Small')],
    ),
    control: find.byType(MinimalPressable),
    message: 'Choose a size',
    ring: null,
  ),
  'select, invalid': () => (
    part: MinimalSelect<String>(
      labelText: 'Size',
      value: null,
      onChanged: (_) {},
      invalid: true,
      options: const [MinimalSelectOption('s', 'Small')],
    ),
    control: find.byType(MinimalPressable),
    message: null,
    ring: null,
  ),
  'date pill, errorText': () => (
    part: MinimalDatePicker(
      labelText: 'Starts',
      value: DateTime(2026, 6, 2),
      mode: MinimalDatePickerMode.date,
      onChanged: (_) {},
      errorText: 'Too early',
    ),
    control: find.byType(MinimalPressable),
    message: 'Too early',
    ring: null,
  ),
  'date field, invalid': () => (
    part: MinimalDatePicker(
      labelText: 'Starts',
      value: DateTime(2026, 6, 2),
      mode: MinimalDatePickerMode.date,
      presentation: MinimalDatePickerPresentation.field,
      onChanged: (_) {},
      invalid: true,
    ),
    control: find.byType(MinimalPressable),
    message: null,
    ring: null,
  ),
  'time picker, errorText': () => (
    part: MinimalTimePicker(
      labelText: 'Remind me',
      value: DateTime(2026, 6, 2, 9, 30),
      onChanged: (_) {},
      errorText: 'Past the closing hour',
    ),
    control: find.byType(MinimalPressable),
    message: 'Past the closing hour',
    ring: null,
  ),
  'date-range picker, errorText': () => (
    part: MinimalDateRangePicker(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
      errorText: 'Choose your nights',
    ),
    control: find.byType(MinimalPressable),
    message: 'Choose your nights',
    ring: null,
  ),
  'time range picker, errorText': () => (
    part: MinimalTimeRangePicker(
      value: null,
      onChanged: (_) {},
      errorText: 'Outside our opening hours',
    ),
    control: find.byType(MinimalPressable),
    message: 'Outside our opening hours',
    ring: null,
  ),
  'number field, errorText': () => (
    part: MinimalNumberField(
      labelText: 'Guests',
      value: 5,
      min: 0,
      max: 10,
      onChanged: (_) {},
      errorText: 'Four at most',
    ),
    control: find.byType(MinimalNumberField),
    message: 'Four at most',
    ring: null,
  ),
  'file upload, errorText': () => (
    part: MinimalFileUpload(
      title: 'Drop a file',
      onBrowse: () {},
      errorText: 'PDF only',
    ),
    control: find.byType(MinimalPressable),
    message: 'PDF only',
    ring: null,
  ),
};

void main() {
  for (final MapEntry(key: name, value: make) in _cases.entries) {
    for (final night in [false, true]) {
      for (final rtl in [false, true]) {
        final where = '${night ? 'night' : 'day'}, ${rtl ? 'rtl' : 'ltr'}';
        testWidgets('$name: drawn and heard in error ($where)', (tester) async {
          final semantics = tester.ensureSemantics();
          final red = errorTheme(night: night).destructive;
          final c = make();
          await tester.pumpWidget(errorHost(c.part, night: night, rtl: rtl));
          await tester.pumpAndSettle();
          if (c.message case final message?) {
            expect(find.text(message), findsOneWidget);
          }
          expect(
            await inkPixels(tester, c.control.first, red, grow: 1),
            greaterThanOrEqualTo(8),
            reason: 'its border, rule or circle in the destructive colour',
          );
          expect(invalidNodes(tester), greaterThanOrEqualTo(1));
          // Tab: the ring in the destructive colour too.
          final ring = (c.ring ?? c.control).first;
          final resting = await inkPixels(tester, ring, red, grow: 10);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(
            await inkPixels(tester, ring, red, grow: 10),
            greaterThan(resting),
          );
          semantics.dispose();
        });
      }
    }
  }

  testWidgets('no error, nothing drawn or heard as invalid', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      errorHost(
        Column(
          children: [
            MinimalCheckbox(value: true, onChanged: (_) {}),
            MinimalSelect<String>(
              labelText: 'Size',
              value: null,
              onChanged: (_) {},
              options: const [MinimalSelectOption('s', 'Small')],
            ),
            MinimalNumberField(value: 5, min: 0, max: 10, onChanged: (_) {}),
          ],
        ),
        night: false,
        rtl: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      await inkPixels(
        tester,
        find.byType(Column).first,
        errorTheme(night: false).destructive,
      ),
      0,
    );
    expect(invalidNodes(tester), 0);
    semantics.dispose();
  });
}
