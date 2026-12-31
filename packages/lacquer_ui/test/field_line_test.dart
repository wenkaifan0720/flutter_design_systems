// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _send(Widget mark) =>
    LacquerIconButton(icon: mark, semanticLabel: 'Send', onPressed: () {});

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    fields: {
      'text field': (words, mark) =>
          LacquerTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          LacquerTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => LacquerSearchField(controller: words),
      'select': (words, _) => LacquerSelect<int>(
        items: [LacquerSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => LacquerCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => LacquerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => LacquerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'lacquer_ui'),
    app: (child) => LacquerApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => LacquerTextField(controller: _words('')),
      'text field with a sign': () =>
          LacquerTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => LacquerTextField(
        controller: _words('Hall'),
        trailing: LacquerIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => LacquerTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => LacquerTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: LacquerIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => LacquerSearchField(controller: _words('')),
      'search field with words': () =>
          LacquerSearchField(controller: _words('Hall')),
      'password field': () => LacquerPasswordField(controller: _words('Hall')),
      'input group': () => LacquerInputGroup(controller: _words('Hall')),
      'input group with a button': () => LacquerInputGroup(
        controller: _words('Hall'),
        trailing: LacquerIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => LacquerNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => LacquerDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => LacquerDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => LacquerDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => LacquerTimeField(value: null, onChanged: (_) {}),
      'tag input': () => LacquerTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          LacquerTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          LacquerCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => LacquerCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => LacquerSelect<int>(
        items: [const LacquerSelectItem(value: 0, label: Text('Hall'))],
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
