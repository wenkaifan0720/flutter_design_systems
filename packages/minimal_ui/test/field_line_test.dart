// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'minimal_ui'),
    app: (child) => MinimalApp(home: child),
    fields: {
      'text field': (words, mark) =>
          MinimalTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => MinimalTextField(
        controller: words,
        trailing: MinimalIconButton(
          mark,
          semanticLabel: 'Send',
          size: MinimalButtonSize.small,
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => MinimalSearchField(controller: words),
    },
    messageFields: {
      'message field': (words, mark) => MinimalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => MinimalTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: MinimalIconButton(
          mark,
          semanticLabel: 'Send',
          size: MinimalButtonSize.small,
          onPressed: () {},
        ),
      ),
    },
  );
  // A select and a time picker with a label are a line of settings, not a box.
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'minimal_ui'),
    app: (child) => MinimalApp(home: child),
    lists: const {'combobox', 'multi-select'},
    fields: {
      'text field': () => MinimalTextField(controller: _words('')),
      'text field with a sign': () =>
          MinimalTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => MinimalTextField(
        controller: _words('Hall'),
        trailing: MinimalIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => MinimalTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => MinimalTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: MinimalIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => MinimalSearchField(controller: _words('')),
      'search field with words': () =>
          MinimalSearchField(controller: _words('Hall')),
      'password field': () => MinimalPasswordField(controller: _words('Hall')),
      'input group': () => MinimalInputGroup(controller: _words('Hall')),
      'input group with a button': () => MinimalInputGroup(
        controller: _words('Hall'),
        trailing: MinimalIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () =>
          MinimalNumberField(value: 2, onChanged: (_) {}, min: 0, max: 9),
      'multi-select': () => MinimalMultiSelect<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'multi-select with a tag': () =>
          MinimalMultiSelect<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () =>
          MinimalCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => MinimalCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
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
