// The words of every field stand in its middle, and what stands beside them on the same line does too. One line of words
// is one height, whatever stands in the field.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  // Not its text area: Compose sets the first line 16 under its edge, and what stands at its end in its middle.
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'material_expressive_ui'),
    app: (child) => ExpressiveApp(home: child),
    fields: {
      'text field': (words, mark) =>
          ExpressiveTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => ExpressiveTextField(
        controller: words,
        trailing: ExpressiveIconButton(mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => ExpressiveSearchField(controller: words),
      'input group': (words, mark) =>
          ExpressiveInputGroup(controller: words, trailing: [mark]),
      'select': (words, _) => ExpressiveSelect<int>(
        options: [ExpressiveSelectOption(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'multi-select': (words, _) => ExpressiveMultiSelect<int>(
        options: [ExpressiveSelectOption(0, words.text)],
        values: const [0],
        onChanged: (_) {},
      ),
    },
  );
  // A number stands between Material's two buttons, which are 48.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'material_expressive_ui'),
    app: (child) => ExpressiveApp(home: child),
    lists: const {'select', 'combobox', 'multi-select'},
    fields: {
      'text field': () => ExpressiveTextField(controller: _words('')),
      'text field with a sign': () =>
          ExpressiveTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => ExpressiveTextField(
        controller: _words('Hall'),
        trailing: ExpressiveIconButton(
          _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => ExpressiveSearchField(controller: _words('')),
      'search field with words': () =>
          ExpressiveSearchField(controller: _words('Hall')),
      'password field': () =>
          ExpressivePasswordField(controller: _words('Hall')),
      'phone field': () => ExpressivePhoneField(
        value: const RawPhoneNumber('+442079460018'),
        onChanged: (_) {},
      ),
      'money field': () => ExpressiveMoneyField(
        value: const RawMoney(8500, 'EUR'),
        onChanged: (_) {},
      ),
      'money field for two currencies': () => ExpressiveMoneyField(
        value: const RawMoney(8500, 'EUR'),
        currencies: const ['EUR', 'USD'],
        onChanged: (_) {},
      ),
      'input group': () => ExpressiveInputGroup(controller: _words('Hall')),
      'input group with a button': () => ExpressiveInputGroup(
        controller: _words('Hall'),
        trailing: [
          ExpressiveIconButton(_sign, tooltip: 'Send', onPressed: () {}),
        ],
      ),
      'multi-select': () => ExpressiveMultiSelect<int>(
        options: const [ExpressiveSelectOption(0, 'Hall')],
        values: const [],
        onChanged: (_) {},
      ),
      'multi-select with a tag': () => ExpressiveMultiSelect<int>(
        options: const [ExpressiveSelectOption(0, 'Hall')],
        values: const [0],
        onChanged: (_) {},
      ),
      'message field': () => ExpressiveTextArea(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => ExpressiveTextArea(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: ExpressiveIconButton(
          _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'combobox': () => const ExpressiveCombobox<int>(
        options: [ExpressiveSelectOption(0, 'Hall')],
      ),
      'select': () => ExpressiveSelect<int>(
        options: const [ExpressiveSelectOption(0, 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
  // A date field has its name in its edge, and grows as a text field with one does.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'material_expressive_ui'),
    app: (child) => ExpressiveApp(home: child),
    fields: {
      'text field in its name': () => ExpressiveTextField(
        labelText: 'Date',
        controller: _words('6/18/2026'),
      ),
      'date field': () => const ExpressiveDockedDatePicker(),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
