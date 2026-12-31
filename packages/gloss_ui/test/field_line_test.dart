// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'gloss_ui'),
    app: (child) => GlossApp(home: child),
    fields: {
      'text field': (words, mark) =>
          GlossTextField(controller: words, suffix: mark),
      'text field with a button': (words, mark) => GlossTextField(
        controller: words,
        suffix: GlossIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': (words, _) => GlossSearchField(controller: words),
      'input group': (words, mark) =>
          GlossInputGroup(controller: words, trailing: mark),
      'select': (words, _) => GlossSelect<int>(
        items: [GlossSelectItem(value: 0, label: Text(words.text))],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => GlossCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => GlossTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: mark,
      ),
      'message field with a button': (words, mark) => GlossTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        suffix: GlossIconButton(icon: mark, tooltip: 'Send', onPressed: () {}),
      ),
      'text area': (words, _) =>
          GlossTextArea(controller: words, minLines: 1, maxLines: 6),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'gloss_ui'),
    app: (child) => GlossApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => GlossTextField(controller: _words('')),
      'text field with a sign': () =>
          GlossTextField(controller: _words('Hall'), suffix: _sign),
      'text field with a button of words': () => GlossTextField(
        controller: _words('Hall'),
        suffix: GlossButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => GlossTextField(
        controller: _words('Hall'),
        suffix: GlossIconButton(icon: _sign, tooltip: 'Send', onPressed: () {}),
      ),
      'message field': () =>
          GlossTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => GlossTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        suffix: GlossIconButton(icon: _sign, tooltip: 'Send', onPressed: () {}),
      ),
      'search field': () => GlossSearchField(controller: _words('')),
      'search field with words': () =>
          GlossSearchField(controller: _words('Hall')),
      'password field': () => GlossPasswordField(controller: _words('Hall')),
      'input group': () => GlossInputGroup(controller: _words('Hall')),
      'input group with a button': () => GlossInputGroup(
        controller: _words('Hall'),
        trailing: GlossIconButton(
          icon: _sign,
          tooltip: 'Send',
          onPressed: () {},
        ),
      ),
      'date picker': () => GlossDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => GlossDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => GlossDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'tag input': () => GlossTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          GlossTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          GlossCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => GlossCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => GlossSelect<int>(
        items: [const GlossSelectItem(value: 0, label: Text('Hall'))],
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
