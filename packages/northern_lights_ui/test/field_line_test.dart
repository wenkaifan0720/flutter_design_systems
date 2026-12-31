// The words of every field stand in its middle, and what stands beside them on
// the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    fields: {
      'text field': (words, mark) =>
          AuroraTextField(controller: words, trailing: mark),
      'search field': (words, _) => AuroraSearchField(controller: words),
      'select': (words, _) => AuroraSelect<int>(
        items: [AuroraSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => AuroraCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
      'tag input': (words, _) =>
          AuroraTagInput<String>(values: [words.text], onChanged: (_) {}),
    },
    messageFields: {
      'message field': (words, mark) => AuroraTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: AuroraFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'northern_lights_ui'),
    app: (child) => AuroraApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => AuroraTextField(controller: _words('')),
      'text field with a sign': () =>
          AuroraTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => AuroraTextField(
        controller: _words('Hall'),
        trailing: AuroraButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => AuroraTextField(
        controller: _words('Hall'),
        trailing: AuroraIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          AuroraTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => AuroraTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: AuroraIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => AuroraSearchField(controller: _words('')),
      'search field with words': () =>
          AuroraSearchField(controller: _words('Hall')),
      'password field': () => AuroraPasswordField(controller: _words('Hall')),
      'number field': () => AuroraNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          AuroraDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => AuroraDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => AuroraDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => AuroraDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => AuroraTimeField(value: null, onChanged: (_) {}),
      'tag input': () => AuroraTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          AuroraTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          AuroraCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => AuroraCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => AuroraSelect<int>(
        items: [const AuroraSelectItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => AuroraTextField(
        controller: _words('Hall'),
        trailing: AuroraFieldButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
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
