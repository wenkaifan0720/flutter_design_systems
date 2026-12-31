// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/streamline_presets.dart';

void main() {
  for (final preset in streamlinePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(StreamlineThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          StreamlineTextField(controller: words, trailing: mark),
      'search field': (words, _) => StreamlineSearchField(controller: words),
      'input group': (words, mark) =>
          StreamlineInputGroup(controller: words, trailing: mark),
      'select': (words, _) => StreamlineSelect<int>(
        items: [StreamlineSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => StreamlineCombobox<String>(
        options: [words.text],
        displayStringForOption: (o) => o,
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => StreamlineTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => StreamlineTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: StreamlineIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'streamline_ui'),
    app: (child) => StreamlineApp(theme: theme(), home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => StreamlineTextField(controller: _words('')),
      'text field with a sign': () =>
          StreamlineTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => StreamlineTextField(
        controller: _words('Hall'),
        trailing: StreamlineButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => StreamlineTextField(
        controller: _words('Hall'),
        trailing: StreamlineIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => StreamlineTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => StreamlineTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: StreamlineIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => StreamlineSearchField(controller: _words('')),
      'search field with words': () =>
          StreamlineSearchField(controller: _words('Hall')),
      'password field': () =>
          StreamlinePasswordField(controller: _words('Hall')),
      'input group': () => StreamlineInputGroup(controller: _words('Hall')),
      'input group with a button': () => StreamlineInputGroup(
        controller: _words('Hall'),
        trailing: StreamlineIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => StreamlineNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          StreamlineDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'date picker': () => StreamlineDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => StreamlineDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => StreamlineDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => StreamlineTimeField(value: null, onChanged: (_) {}),
      'time picker': () => StreamlineTimePicker(value: null, onChanged: (_) {}),
      'tag input': () => StreamlineTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          StreamlineTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'multi-select': () => StreamlineMultiSelect<int>(
        items: [const StreamlineSelectItem(value: 0, label: 'Hall')],
        values: const {},
        onChanged: (_) {},
      ),
      'multi-select with a tag': () => StreamlineMultiSelect<int>(
        items: [const StreamlineSelectItem(value: 0, label: 'Hall')],
        values: const {0},
        onChanged: (_) {},
      ),
      'combobox': () => StreamlineCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'combobox with a value': () => StreamlineCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'select': () => StreamlineSelect<int>(
        items: [const StreamlineSelectItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => StreamlineTextField(
        controller: _words('Hall'),
        trailing: StreamlineFieldButton(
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
