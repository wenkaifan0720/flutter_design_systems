// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/carbon_presets.dart';

void main() {
  for (final preset in carbonPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CarbonThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CarbonTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => CarbonTextField(
        controller: words,
        trailing: CarbonIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => CarbonSearchField(controller: words),
      'input group': (words, _) => CarbonInputGroup(controller: words),
      'select': (words, _) => CarbonSelect<int>(
        items: [CarbonSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CarbonCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          CarbonTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
    // As the send button of IBM's own chat field (carbon-ai-chat).
    endOnFirstLine: true,
    messageFields: {
      'message field': (words, mark) => CarbonTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => CarbonTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: CarbonIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child) => CarbonApp(theme: theme(), home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => CarbonTextField(controller: _words('')),
      'text field with a sign': () =>
          CarbonTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => CarbonTextField(
        controller: _words('Hall'),
        trailing: CarbonIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          CarbonTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => CarbonTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: CarbonIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => CarbonSearchField(controller: _words('')),
      'search field with words': () =>
          CarbonSearchField(controller: _words('Hall')),
      'password field': () => CarbonPasswordField(controller: _words('Hall')),
      'input group': () => CarbonInputGroup(controller: _words('Hall')),
      'number field': () => CarbonNumberField(value: 2, onChanged: (_) {}),
      'phone field': () => CarbonPhoneField(
        value: const RawPhoneNumber('+442079460018'),
        onChanged: (_) {},
      ),
      'money field': () => CarbonMoneyField(
        value: const RawMoney(8500, 'EUR'),
        onChanged: (_) {},
      ),
      'money field for two currencies': () => CarbonMoneyField(
        value: const RawMoney(8500, 'EUR'),
        currencies: const ['EUR', 'USD'],
        onChanged: (_) {},
      ),
      'date picker': () => CarbonDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => CarbonDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => CarbonDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => CarbonTimeField(value: null, onChanged: (_) {}),
      'tag input': () => CarbonTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          CarbonTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          CarbonCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => CarbonCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => CarbonSelect<int>(
        items: [const CarbonSelectItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
