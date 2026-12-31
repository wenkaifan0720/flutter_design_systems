// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in termStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(TermThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    app: (child) => TermApp(theme: theme(), home: child),
    // The grid's: every sign on a line is on its cells.
    within: 1,
    fields: {
      'text field': (words, mark) =>
          TermTextField(controller: words, suffix: mark),
      'select': (words, _) => TermSelect<int>(
        items: [TermSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => TermCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
  );
  // A tag input has its tags on a line over the words, and a number is one line without a frame.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'terminal_ui'),
    app: (child) => TermApp(theme: theme(), home: child),
    // The times it takes stand in its edge.
    onEdge: const {'time field'},
    // A frame of letters is drawn on both sides of the line where the input ends.
    border: 5,
    lists: const {'select', 'combobox'},
    fields: {
      'text field': () => TermTextField(controller: _words('')),
      'text field with a sign': () =>
          TermTextField(controller: _words('Hall'), suffix: _sign),
      'password field': () => TermPasswordField(controller: _words('Hall')),
      'date picker': () => TermDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => TermDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => TermTimeField(value: null, onChanged: (_) {}),
      'combobox': () =>
          TermCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => TermCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => TermSelect<int>(
        items: [const TermSelectItem(value: 0, label: 'Hall')],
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
