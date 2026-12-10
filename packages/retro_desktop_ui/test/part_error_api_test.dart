// Retro Desktop 5.1.0: every part that takes a value can show an error of
// its own (decision 2 of the round-2 state audit).
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';
import 'support/error_parts.dart';

void main() {
  setUpAll(loadRetroDesktopFonts);
  errorCases({
    'number field, errorText': (
      make: (wrong) => RetroDesktopNumberField(
        value: 2,
        onChanged: (_) {},
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
      ),
      control: find.byType(RetroDesktopNumberField),
      part: find.byType(RetroDesktopNumberField),
    ),
    // The box itself takes the heavier edge; before, only the note under it showed the error.
    'select, errorText': (
      make: (wrong) => RetroDesktopSelect<int>(
        value: 1,
        onChanged: (_) {},
        errorText: wrong ? 'Choose a size' : null,
        options: const [
          RetroDesktopOption(1, 'Small'),
          RetroDesktopOption(2, 'Large'),
        ],
      ),
      // The popup's box: the edge round it, drawn on top of it.
      control: find
          .descendant(
            of: find.byType(RetroDesktopSelect<int>),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.position == DecorationPosition.foreground,
            ),
          )
          .first,
      part: find.byType(RetroDesktopSelect<int>),
    ),
    'date picker, errorText': (
      make: (wrong) => RetroDesktopDatePicker(
        value: DateTime(2026, 6, 2),
        onChanged: (_) {},
        errorText: wrong ? 'Too early' : null,
      ),
      control: find.byType(RetroDesktopDatePicker),
      part: find.byType(RetroDesktopDatePicker),
    ),
    'date range picker, errorText': (
      make: (wrong) => RetroDesktopDateRangePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        initialMonth: DateTime(2026, 6),
        onChanged: (_) {},
        errorText: wrong ? 'Pick at least two nights' : null,
      ),
      control: find.byType(RetroDesktopDateRangePicker),
      part: find.byType(RetroDesktopDateRangePicker),
    ),
    'time picker, errorText': (
      make: (wrong) => RetroDesktopTimePicker(
        value: const RetroDesktopTime(9, 30),
        onChanged: (_) {},
        errorText: wrong ? 'Pick a time between 9:00 and 17:00' : null,
      ),
      control: find.byType(RetroDesktopTimePicker),
      part: find.byType(RetroDesktopTimePicker),
    ),
    'file upload, errorText': (
      // A drop area fills the box it is given: one an app would give it.
      make: (wrong) => SizedBox(
        height: 240,
        child: RetroDesktopFileUpload(
          semanticLabel: 'Receipt',
          onChoose: () {},
          errorText: wrong ? 'Attach a receipt' : null,
        ),
      ),
      control: find.byType(RetroDesktopFileUpload),
      part: find.byType(RetroDesktopFileUpload),
    ),
  });
}
