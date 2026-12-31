// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'studio_ui'),
    app: (child) => StudioApp(home: child),
    fields: {
      'text field': (words, mark) =>
          StudioTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => StudioTextField(
        controller: words,
        suffix: StudioIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => StudioSearchField(controller: words),
      'select': (words, _) => StudioSelect<String>(
        items: [
          for (final o in [words.text]) StudioSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => StudioCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
        labelOf: (o) => o,
      ),
    },
    messageFields: {
      'message field': (words, mark) => StudioTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => StudioTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: StudioIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
    },
  );
  testFieldHeight(
    faces: const {StudioSurface},
    loadFonts: () => loadFontManifest(package: 'studio_ui'),
    app: (child) => StudioApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => StudioTextField(controller: _words('')),
      'text field with a sign': () =>
          StudioTextField(controller: _words('Hall'), suffix: _sign),
      'text field with a button of words': () => StudioTextField(
        controller: _words('Hall'),
        suffix: StudioButton(const Text('Go'), onPressed: () {}),
      ),
      'text field with a button': () => StudioTextField(
        controller: _words('Hall'),
        suffix: StudioIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          StudioTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => StudioTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: StudioIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => StudioSearchField(controller: _words('')),
      'search field with words': () =>
          StudioSearchField(controller: _words('Hall')),
      'password field': () => StudioPasswordField(controller: _words('Hall')),
      'input group': () => StudioInputGroup(controller: _words('Hall')),
      'input group with a button': () => StudioInputGroup(
        controller: _words('Hall'),
        trailing: StudioIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'date picker': () => StudioDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => StudioDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => StudioDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'tag input': () => StudioTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
        labelOf: (o) => o,
      ),
      'tag input with a tag': () => StudioTagInput<String>(
        values: const ['Hall'],
        onChanged: (_) {},
        labelOf: (o) => o,
      ),
      'combobox': () => StudioCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
        labelOf: (o) => o,
      ),
      'combobox with a value': () => StudioCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
        labelOf: (o) => o,
      ),
      'select': () => StudioSelect<String>(
        items: [
          for (final o in ['Hall']) StudioSelectItem(value: o, label: o),
        ],
        value: 'Hall',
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
