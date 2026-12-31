// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    fields: {
      'text field': (words, mark) =>
          ClayTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => ClayTextField(
        controller: words,
        suffix: ClayIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => ClaySearchField(controller: words),
      'select': (words, _) => ClaySelect<String>(
        items: [
          for (final o in [words.text])
            ClaySelectItem(value: o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => ClayCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ClayTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => ClayTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: ClayIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'clay_ui'),
    app: (child) => ClayApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => ClayTextField(controller: _words('')),
      'text field with a sign': () =>
          ClayTextField(controller: _words('Hall'), suffix: _sign),
      'text field with a button of words': () => ClayTextField(
        controller: _words('Hall'),
        suffix: ClayButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => ClayTextField(
        controller: _words('Hall'),
        suffix: ClayIconButton(icon: _sign, tooltip: 'Send', onPressed: () {}),
      ),
      'message field': () =>
          ClayTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => ClayTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: ClayIconButton(icon: _sign, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': () => ClaySearchField(controller: _words('')),
      'search field with words': () =>
          ClaySearchField(controller: _words('Hall')),
      'password field': () => ClayPasswordField(controller: _words('Hall')),
      'input group': () => ClayInputGroup(controller: _words('Hall')),
      'input group with a button': () => ClayInputGroup(
        controller: _words('Hall'),
        trailing: ClayIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => ClayNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => ClayDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => ClayDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => ClayDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => ClayTimeField(value: null, onChanged: (_) {}),
      'tag input': () => ClayTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          ClayTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          ClayCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => ClayCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => ClaySelect<String>(
        items: [
          for (final o in ['Hall']) ClaySelectItem(value: o, label: Text(o)),
        ],
        value: 'Hall',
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
