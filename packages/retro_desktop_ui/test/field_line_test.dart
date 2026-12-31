// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'retro_desktop_ui'),
    app: (child) => RetroDesktopApp(home: child),
    fields: {
      'text field': (words, mark) =>
          RetroDesktopTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => RetroDesktopTextField(
        controller: words,
        trailing: RetroDesktopIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'select': (words, _) => RetroDesktopSelect<int>(
        options: [RetroDesktopOption(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => RetroDesktopCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
  );
  // A number stands between two buttons, as high as a button.
  testFieldHeight(
    faces: const {RetroDesktopHighlight},
    loadFonts: () => loadFontManifest(package: 'retro_desktop_ui'),
    app: (child) => RetroDesktopApp(home: child),
    // A button fills the sunken edge, as in Windows 95.
    onEdge: const {
      'text field with a button',
      'text field with a button of words',
      'input group with a button',
    },
    lists: const {'select', 'combobox'},
    fields: {
      'text field': () => RetroDesktopTextField(controller: _words('')),
      'text field with a sign': () =>
          RetroDesktopTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => RetroDesktopTextField(
        controller: _words('Hall'),
        trailing: RetroDesktopButton(const Text('Go'), onPressed: () {}),
      ),
      'text field with a button': () => RetroDesktopTextField(
        controller: _words('Hall'),
        trailing: RetroDesktopIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () =>
          RetroDesktopSearchField(hintText: '', controller: _words('')),
      'search field with words': () =>
          RetroDesktopSearchField(hintText: '', controller: _words('Hall')),
      'password field': () =>
          RetroDesktopPasswordField(controller: _words('Hall')),
      'input group': () => RetroDesktopInputGroup(controller: _words('Hall')),
      'input group with a button': () => RetroDesktopInputGroup(
        controller: _words('Hall'),
        trailing: RetroDesktopIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'date field': () => RetroDesktopDateField(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
      ),
      'date range field': () => RetroDesktopDateRangeField(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => RetroDesktopDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => RetroDesktopTimeField(value: null, onChanged: (_) {}),
      'combobox': () => RetroDesktopCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
      ),
      'combobox with a value': () => RetroDesktopCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => RetroDesktopSelect<int>(
        options: [const RetroDesktopOption(0, 'Hall')],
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
