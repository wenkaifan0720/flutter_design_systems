// One line of words stands in the middle of its field, what stands beside it too,
// and a message field's button keeps to the last line.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void _nothing() {}

Widget _button(Widget mark) =>
    WeFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: _nothing);

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    fields: {
      'text field': (words, mark) =>
          WeTextField(controller: words, trailing: _button(mark)),
      'search field': (words, mark) => WeSearchField(controller: words),
      'select': (words, mark) => WeSelect<String>(
        items: [WeSelectItem(value: words.text, label: words.text)],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, mark) => WeCombobox<String>(
        options: [words.text],
        displayStringForOption: (option) => option,
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, mark) => WeTagInput<String>(
        values: const [],
        hintText: words.text,
        onChanged: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => WeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _button(mark),
      ),
      'message field with an icon at its end': (words, mark) => WeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with any button at its end': (words, mark) => WeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: WeIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: _nothing,
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    lists: const {'combobox', 'tag input'},
    fields: {
      'text field': () => WeTextField(controller: _words('')),
      'text field with a sign': () =>
          WeTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => WeTextField(
        controller: _words('Hall'),
        trailing: WeIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          WeTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => WeTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: WeIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'password field': () => WePasswordField(controller: _words('Hall')),
      'number field': () => WeNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          WeDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => WeDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => WeDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => WeDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => WeTimeField(value: null, onChanged: (_) {}),
      'tag input': () => WeTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          WeTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          WeCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => WeCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => WeSelect<String>(
        items: [const WeSelectItem(value: 'Hall', label: 'Hall')],
        value: 'Hall',
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => WeTextField(
        controller: _words('Hall'),
        trailing: WeFieldButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  // WeUI draws its search bar in a height of its own.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'we_design_ui'),
    app: (child) => WeApp(home: child),
    fields: {
      'search field': () => WeSearchField(controller: _words('')),
      'search field with words': () =>
          WeSearchField(controller: _words('Hall')),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
