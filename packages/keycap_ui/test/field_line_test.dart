// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The mark over the middle of the whole key: a key's own sign stands on its face,
// over the key's foot.
Widget _send(Widget mark) => Stack(
  alignment: Alignment.center,
  children: [
    KeycapIconButton(
      icon: const SizedBox.square(dimension: 16),
      semanticLabel: 'Send',
      onPressed: () {},
    ),
    mark,
  ],
);

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'keycap_ui'),
    app: (child) => KeycapApp(home: child),
    fields: {
      'text field': (words, mark) =>
          KeycapTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          KeycapTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => KeycapSearchField(controller: words),
      // On a key its words stand on the key's face.
      'select in a well': (words, _) => KeycapSelect<int>(
        items: [KeycapSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
        well: true,
      ),
      'combobox': (words, _) => KeycapCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => KeycapTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => KeycapTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
  testFieldHeight(
    faces: const {KeycapCap},
    loadFonts: () => loadFontManifest(package: 'keycap_ui'),
    app: (child) => KeycapApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => KeycapTextField(controller: _words('')),
      'text field with a sign': () =>
          KeycapTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => KeycapTextField(
        controller: _words('Hall'),
        trailing: KeycapButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => KeycapTextField(
        controller: _words('Hall'),
        trailing: KeycapIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          KeycapTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => KeycapTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: KeycapIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => KeycapSearchField(controller: _words('')),
      'search field with words': () =>
          KeycapSearchField(controller: _words('Hall')),
      'password field': () => KeycapPasswordField(controller: _words('Hall')),
      'input group': () => KeycapInputGroup(controller: _words('Hall')),
      'date field': () => KeycapDateField(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date picker': () => KeycapDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => KeycapDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => KeycapDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time picker': () => KeycapTimePicker(value: null, onChanged: (_) {}),
      'tag input': () => KeycapTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          KeycapTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          KeycapCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => KeycapCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => KeycapSelect<int>(
        items: [const KeycapSelectItem(value: 0, label: Text('Hall'))],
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
