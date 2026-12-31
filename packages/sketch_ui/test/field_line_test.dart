// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';

// The example's styles are under test too: another hand, other heights.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/sketch_presets.dart';

void main() {
  for (final preset in sketchPresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(SketchThemeData Function() theme) {
  testFieldLine(
    loadFonts: sketchLoadFonts,
    app: (child) => SketchApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          SketchTextField(controller: words, trailing: mark),
      'select': (words, _) => SketchSelect<int>(
        items: [SketchSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => SketchCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => SketchTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => SketchTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: SketchIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: sketchLoadFonts,
    app: (child) => SketchApp(theme: theme(), home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => SketchTextField(controller: _words('')),
      'text field with a sign': () =>
          SketchTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => SketchTextField(
        controller: _words('Hall'),
        trailing: SketchIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          SketchTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => SketchTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: SketchIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => SketchSearchField(controller: _words('')),
      'search field with words': () =>
          SketchSearchField(controller: _words('Hall')),
      'password field': () => SketchPasswordField(controller: _words('Hall')),
      'input group': () => SketchInputGroup(controller: _words('Hall')),
      'number field': () => SketchNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => SketchDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => SketchDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => SketchDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => SketchTimeField(value: null, onChanged: (_) {}),
      'tag input': () => SketchTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          SketchTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          SketchCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => SketchCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => SketchSelect<int>(
        items: [const SketchSelectItem(value: 0, label: 'Hall')],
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
