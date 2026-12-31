// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in civicStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CivicThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    app: (child) => CivicApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CivicTextField(controller: words, suffix: mark),
      'text field with an icon': (words, mark) =>
          CivicTextField(controller: words, suffixIcon: mark),
      'select': (words, _) => CivicSelect<int>(
        items: [CivicSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CivicCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'text area': (words, _) =>
          CivicTextArea(controller: words, minLines: 1, maxLines: 6),
    },
  );
  // Its search field is a row with a button, its password and dates have labels of their own, and its chosen values stand in a list under it.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'civic_ui'),
    app: (child) => CivicApp(theme: theme(), home: child),
    // A unit is the field's end piece, as high as the field, as on GOV.UK.
    onEdge: const {'text field with a sign'},
    lists: const {'select', 'combobox', 'multi-select'},
    fields: {
      'text field': () => CivicTextField(controller: _words('')),
      'text field with a sign': () =>
          CivicTextField(controller: _words('Hall'), suffix: _sign),
      'message field': () =>
          CivicTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'number field': () => CivicNumberField(value: 2, onChanged: (_) {}),
      'multi-select': () => CivicMultiSelect<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'combobox': () =>
          CivicCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => CivicCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => CivicSelect<int>(
        items: [const CivicSelectItem(value: 0, label: 'Hall')],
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
