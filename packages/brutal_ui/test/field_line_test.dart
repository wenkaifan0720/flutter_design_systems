// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/brutal_presets.dart';

void main() {
  for (final preset in brutalPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(BrutalThemeData Function() theme) {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'brutal_ui'),
    app: (child) => BrutalApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          BrutalTextField(controller: words, suffix: mark),
      'search field': (words, _) => BrutalSearchField(controller: words),
      'input group': (words, _) => BrutalInputGroup(controller: words),
      'select': (words, _) => BrutalSelect<int>(
        items: [BrutalSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => BrutalCombobox<String>(
        options: [words.text],
        displayStringForOption: (o) => o,
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => BrutalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => BrutalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: BrutalIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'brutal_ui'),
    app: (child) => BrutalApp(theme: theme(), home: child),
    border: theme().borderWidth,
    // A button is the field's end piece, as high as the field inside its edge.
    onEdge: const {
      'text field with a button',
      'text field with a button of words',
      'message field with a button',
    },
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => BrutalTextField(controller: _words('')),
      'text field with a sign': () =>
          BrutalTextField(controller: _words('Hall'), suffix: _sign),
      'text field with a button of words': () => BrutalTextField(
        controller: _words('Hall'),
        suffix: BrutalButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => BrutalTextField(
        controller: _words('Hall'),
        suffix: BrutalIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          BrutalTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => BrutalTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: BrutalIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => BrutalSearchField(controller: _words('')),
      'search field with words': () =>
          BrutalSearchField(controller: _words('Hall')),
      'password field': () => BrutalPasswordField(controller: _words('Hall')),
      'input group': () => BrutalInputGroup(controller: _words('Hall')),
      'date picker': () => BrutalDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => BrutalDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => BrutalDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'tag input': () => BrutalTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
        displayStringForOption: (o) => o,
      ),
      'tag input with a tag': () => BrutalTagInput<String>(
        values: const ['Hall'],
        onChanged: (_) {},
        displayStringForOption: (o) => o,
      ),
      'combobox': () => BrutalCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'combobox with a value': () => BrutalCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
        displayStringForOption: (o) => o,
      ),
      'select': () => BrutalSelect<int>(
        items: [const BrutalSelectItem(value: 0, label: Text('Hall'))],
        value: 0,
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => BrutalTextField(
        controller: _words('Hall'),
        suffix: BrutalFieldButton(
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
