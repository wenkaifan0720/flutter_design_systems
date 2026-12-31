// One line of words stands in the middle of its field, what stands beside it too,
// and a message field's button keeps to the last line.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void _nothing() {}

Widget _button(Widget mark) =>
    HyperFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: _nothing);

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
    app: (child) => HyperApp(home: child),
    fields: {
      'text field': (words, mark) =>
          HyperTextField(controller: words, trailing: _button(mark)),
      'search field': (words, mark) => HyperSearchField(controller: words),
      'select': (words, mark) => HyperSelect<String>(
        items: [HyperSelectItem(value: words.text, label: words.text)],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, mark) => HyperCombobox<String>(
        options: [words.text],
        displayStringForOption: (option) => option,
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, mark) => HyperTagInput<String>(
        values: const [],
        hintText: words.text,
        onChanged: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => HyperTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _button(mark),
      ),
      'message field with a mark': (words, mark) => HyperTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a round button': (words, mark) => HyperTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: HyperIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: _nothing,
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
    app: (child) => HyperApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => HyperTextField(controller: _words('')),
      'text field with a sign': () =>
          HyperTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => HyperTextField(
        controller: _words('Hall'),
        trailing: HyperIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          HyperTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => HyperTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: HyperIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'password field': () => HyperPasswordField(controller: _words('Hall')),
      'number field': () => HyperNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          HyperDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => HyperDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => HyperDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => HyperDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => HyperTimeField(value: null, onChanged: (_) {}),
      'tag input': () => HyperTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          HyperTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () => HyperCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'combobox with a value': () => HyperCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'select': () => HyperSelect<String>(
        items: [const HyperSelectItem(value: 'Hall', label: 'Hall')],
        value: 'Hall',
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => HyperTextField(
        controller: _words('Hall'),
        trailing: HyperFieldButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  // HyperOS draws its search bar in a height of its own.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'hyper_design_ui'),
    app: (child) => HyperApp(home: child),
    fields: {
      'search field': () => HyperSearchField(controller: _words('')),
      'search field with words': () =>
          HyperSearchField(controller: _words('Hall')),
    },
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
