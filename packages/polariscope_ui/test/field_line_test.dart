// The words of a field and what stands beside them have one middle, and what stands at the end of a message field keeps to
// its last line.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    fields: {
      'text field': (words, mark) =>
          PolariscopeTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => PolariscopeTextField(
        controller: words,
        trailing: PolariscopeIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => PolariscopeSearchField(controller: words),
      'select': (words, _) => PolariscopeSelect<String>(
        items: [
          for (final o in [words.text])
            PolariscopeSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => PolariscopeCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
    },
    messageFields: {
      'message field': (words, mark) => PolariscopeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => PolariscopeTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: PolariscopeIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'polariscope_ui'),
    app: (child) => PolariscopeApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => PolariscopeTextField(controller: _words('')),
      'text field with a sign': () =>
          PolariscopeTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => PolariscopeTextField(
        controller: _words('Hall'),
        trailing: PolariscopeIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => PolariscopeTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => PolariscopeTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: PolariscopeIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => PolariscopeSearchField(controller: _words('')),
      'search field with words': () =>
          PolariscopeSearchField(controller: _words('Hall')),
      'password field': () =>
          PolariscopePasswordField(controller: _words('Hall')),
      'number field': () => PolariscopeNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          PolariscopeDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => PolariscopeDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => PolariscopeDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => PolariscopeDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => PolariscopeTimeField(value: null, onChanged: (_) {}),
      'tag input': () => PolariscopeTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () => PolariscopeTagInput<String>(
        values: const ['Hall'],
        onChanged: (_) {},
      ),
      'combobox': () => PolariscopeCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'combobox with a value': () => PolariscopeCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'select': () => PolariscopeSelect<String>(
        items: [
          for (final o in ['Hall']) PolariscopeSelectItem(value: o, label: o),
        ],
        value: 'Hall',
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => PolariscopeTextField(
        controller: _words('Hall'),
        trailing: PolariscopeFieldButton(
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
