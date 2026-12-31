// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/cyberdeck_presets.dart';

// The tags stand over the field, which is a text field.
void main() {
  for (final preset in cyberdeckPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(CyberdeckThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    app: (child) => CyberdeckApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          CyberdeckTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => CyberdeckTextField(
        controller: words,
        trailing: CyberdeckIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => CyberdeckSearchField(controller: words),
      'input group': (words, mark) =>
          CyberdeckInputGroup(controller: words, suffix: mark),
      'select': (words, _) => CyberdeckSelect<int>(
        items: [CyberdeckSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => CyberdeckCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => CyberdeckTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => CyberdeckTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: CyberdeckIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  // A tag input has its tags on a line over the words.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'cyberdeck_ui'),
    app: (child) => CyberdeckApp(theme: theme(), home: child),
    // A button in an input group is its end piece.
    onEdge: const {'input group with a button'},
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => CyberdeckTextField(controller: _words('')),
      'text field with a sign': () =>
          CyberdeckTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => CyberdeckTextField(
        controller: _words('Hall'),
        trailing: CyberdeckIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => CyberdeckTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => CyberdeckTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: CyberdeckIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => CyberdeckSearchField(controller: _words('')),
      'search field with words': () =>
          CyberdeckSearchField(controller: _words('Hall')),
      'password field': () =>
          CyberdeckPasswordField(controller: _words('Hall')),
      'input group': () => CyberdeckInputGroup(controller: _words('Hall')),
      'input group with a button': () => CyberdeckInputGroup(
        controller: _words('Hall'),
        suffix: CyberdeckIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => CyberdeckNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => CyberdeckDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => CyberdeckDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => CyberdeckDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'tag input': () => CyberdeckTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'combobox': () => CyberdeckCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
      ),
      'combobox with a value': () => CyberdeckCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => CyberdeckSelect<int>(
        items: [const CyberdeckSelectItem(value: 0, label: Text('Hall'))],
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
