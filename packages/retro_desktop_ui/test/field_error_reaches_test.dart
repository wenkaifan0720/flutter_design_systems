// A RetroDesktopFormField in error passes it to the control inside it (S2 of
// the round-2 state audit): the control's box takes the heavier edge and is
// heard as invalid.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';
import 'support/error_parts.dart';

void main() {
  setUpAll(loadRetroDesktopFonts);
  errorCases({
    'checkbox in a form field': (
      make: (wrong) => RetroDesktopFormField(
        labelText: 'Terms',
        errorText: wrong ? 'Accept the terms' : null,
        child: RetroDesktopCheckbox(
          value: false,
          semanticLabel: 'Accept',
          onChanged: (_) {},
        ),
      ),
      control: find.byType(RetroDesktopCheckbox),
      part: find.byType(RetroDesktopCheckbox),
    ),
    'text field in a form field': (
      make: (wrong) => RetroDesktopFormField(
        labelText: 'Name',
        errorText: wrong ? 'Enter a name' : null,
        child: const RetroDesktopTextField(),
      ),
      control: find.byType(RetroDesktopTextField),
      part: find.byType(RetroDesktopTextField),
    ),
    'select in a form field': (
      make: (wrong) => RetroDesktopFormField(
        labelText: 'Size',
        errorText: wrong ? 'Choose a size' : null,
        child: RetroDesktopSelect<int>(
          value: 1,
          onChanged: (_) {},
          options: const [
            RetroDesktopOption(1, 'Small'),
            RetroDesktopOption(2, 'Large'),
          ],
        ),
      ),
      control: find.byType(RetroDesktopSelect<int>),
      part: find.byType(RetroDesktopSelect<int>),
    ),
    'date field in a form field': (
      make: (wrong) => RetroDesktopFormField(
        labelText: 'Starts',
        errorText: wrong ? 'Too early' : null,
        child: RetroDesktopDateField(
          value: DateTime(2026, 6, 2),
          onChanged: (_) {},
        ),
      ),
      control: find.byType(RetroDesktopDateField),
      part: find.byType(RetroDesktopDateField),
    ),
    'number field in a form field': (
      make: (wrong) => RetroDesktopFormField(
        labelText: 'Guests',
        errorText: wrong ? 'Four at most' : null,
        mergeSemantics: false,
        child: RetroDesktopNumberField(value: 2, onChanged: (_) {}),
      ),
      control: find.byType(RetroDesktopNumberField),
      part: find.byType(RetroDesktopNumberField),
    ),
  });
}
