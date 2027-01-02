// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    fields: {
      'text field': (words, mark) =>
          SpectrumTextField(controller: words, suffix: mark),
      'text area': (words, _) =>
          SpectrumTextField(controller: words, minLines: 1, maxLines: 6),
      'search field': (words, _) => SpectrumSearchField(controller: words),
      'picker': (words, _) => SpectrumPicker<int>(
        items: [SpectrumPickerItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combo box': (words, _) => SpectrumComboBox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          SpectrumTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child) => SpectrumApp(home: child),
    fields: {
      'text field': () => SpectrumTextField(controller: _words('')),
      'text field with a sign': () =>
          SpectrumTextField(controller: _words('Hall'), suffix: _sign),
      'text field with a button of words': () => SpectrumTextField(
        controller: _words('Hall'),
        suffix: SpectrumActionButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => SpectrumTextField(
        controller: _words('Hall'),
        suffix: SpectrumActionButton(
          semanticLabel: 'Send',
          onPressed: () {},
          child: _sign,
        ),
      ),
      'message field': () => SpectrumTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => SpectrumTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: SpectrumActionButton(
          semanticLabel: 'Send',
          onPressed: () {},
          child: _sign,
        ),
      ),
      'search field': () => SpectrumSearchField(controller: _words('')),
      'search field with words': () =>
          SpectrumSearchField(controller: _words('Hall')),
      'password field': () => SpectrumPasswordField(controller: _words('Hall')),
      'number field': () => SpectrumNumberField(value: 2, onChanged: (_) {}),
      'phone field': () => SpectrumPhoneField(
        value: const RawPhoneNumber('+442079460018'),
        onChanged: (_) {},
      ),
      'money field': () => SpectrumMoneyField(
        value: const RawMoney(8500, 'EUR'),
        onChanged: (_) {},
      ),
      'money field for two currencies': () => SpectrumMoneyField(
        value: const RawMoney(8500, 'EUR'),
        currencies: const ['EUR', 'USD'],
        onChanged: (_) {},
      ),
      'date field': () =>
          SpectrumDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => SpectrumDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => SpectrumDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => SpectrumTimeField(value: null, onChanged: (_) {}),
      'tag input': () =>
          SpectrumTagInput<String>(values: const [], onChanged: (_) {}),
      'tag input with a tag': () =>
          SpectrumTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          SpectrumComboBox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => SpectrumComboBox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => SpectrumPicker<int>(
        items: [const SpectrumPickerItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => SpectrumTextField(
        controller: _words('Hall'),
        suffix: SpectrumFieldButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
    // In React Spectrum S2 a picker has no border and the same padding, so its
    // text starts 2 earlier (Picker.tsx), and a part of a date has a padding of
    // 2 of its own (DateField.tsx).
    ownStart: {
      'date field',
      'date picker',
      'date range picker',
      'time field',
      'select',
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
