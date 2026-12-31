// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:comic_ui/comic_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';

// The example's styles are under test too: other heights and type.
// ignore: avoid_relative_lib_imports
import '../example/lib/presets/presets.dart';

void main() {
  for (final preset in comicStylePresets) {
    group(preset.name, () => _test(() => preset.theme(Brightness.light)));
  }
}

void _test(ComicThemeData Function() theme) {
  testFieldLine(
    loadFonts: comicLoadFonts,
    app: (child) => ComicApp(theme: theme(), home: child),
    fields: {
      'text field': (words, mark) =>
          ComicTextField(controller: words, trailing: mark),
      'select': (words, _) => ComicSelect<int>(
        options: [ComicSelectOption(0, words.text)],
        value: 0,
        onChanged: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ComicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => ComicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: ComicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  // The chosen values of a multi-select stand under the field.
  testFieldHeight(
    faces: const {ComicStateDecoration},
    loadFonts: comicLoadFonts,
    app: (child) => ComicApp(theme: theme(), home: child),
    lists: const {'select', 'combobox', 'multi-select'},
    fields: {
      'text field': () => ComicTextField(controller: _words('')),
      'text field with a sign': () =>
          ComicTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => ComicTextField(
        controller: _words('Hall'),
        trailing: ComicButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => ComicTextField(
        controller: _words('Hall'),
        trailing: ComicIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          ComicTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => ComicTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: ComicIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () =>
          ComicSearchField(hintText: '', controller: _words('')),
      'search field with words': () =>
          ComicSearchField(hintText: '', controller: _words('Hall')),
      'password field': () => ComicPasswordField(controller: _words('Hall')),
      'input group': () => ComicInputGroup(controller: _words('Hall')),
      'input group with a button': () => ComicInputGroup(
        controller: _words('Hall'),
        trailing: [
          ComicIconButton(_sign, semanticLabel: 'Send', onPressed: () {}),
        ],
      ),
      'number field': () => ComicNumberField(value: 2, onChanged: (_) {}),
      'date field': () =>
          ComicDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
      'multi-select': () => ComicMultiSelect<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'combobox': () =>
          ComicCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'select': () => ComicSelect<int>(
        options: [const ComicSelectOption(0, 'Hall')],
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
