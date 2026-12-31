// Every field with words in it: one line of them stands in the field's middle, what
// stands beside it too, and a button beside several lines keeps to the last.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';

// [mark] in the button that a field has at its end.
Widget _button(Widget mark) =>
    NothingFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: () {});

final Map<String, FieldOfWords> _fields = {
  'text field': (words, mark) =>
      NothingTextField(controller: words, trailing: _button(mark)),
  'text field without a button': (words, _) =>
      NothingTextField(controller: words),
  'search field': (words, _) => NothingSearchField(controller: words),
  'combobox': (words, _) => NothingCombobox<String>(
    controller: words,
    options: [words.text],
    displayStringForOption: (words) => words,
    onSelected: (_) {},
  ),
  'tag input': (words, _) => NothingTagInput<String>(
    controller: words,
    values: const [],
    onChanged: (_) {},
  ),
  'select': (words, _) => NothingSelect<String>(
    items: [NothingSelectItem(value: words.text, label: words.text)],
    value: words.text,
    onChanged: (_) {},
  ),
};

final Map<String, FieldOfWords> _messageFields = {
  'message field': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: _button(mark),
  ),
  'message field with a mark': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: mark,
  ),
  'message field with a round button': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 6,
    trailing: NothingIconButton(
      icon: mark,
      semanticLabel: 'Send',
      onPressed: () {},
    ),
  ),
  'field of several lines': (words, mark) => NothingTextField(
    controller: words,
    minLines: 1,
    maxLines: 4,
    trailing: _button(mark),
  ),
};

void main() {
  group('with a finger,', () {
    testFieldLine(
      loadFonts: nothingLoadFonts,
      app: (child) => NothingApp(home: child),
      fields: _fields,
      messageFields: _messageFields,
      // A field of these sizes on a computer begins between two of the screen's
      // pixels, and Linux draws letters on whole ones: a third of a pixel more.
      within: .7,
    );
    testFieldHeight(
      loadFonts: nothingLoadFonts,
      app: (child) => NothingApp(home: child),
      // A select has the check mark before its options.
      lists: const {'combobox', 'tag input with options'},
      fields: {
        'text field': () => NothingTextField(controller: _words('')),
        'text field with a sign': () =>
            NothingTextField(controller: _words('Hall'), trailing: _sign),
        'text field with a button': () => NothingTextField(
          controller: _words('Hall'),
          trailing: NothingIconButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
        'message field': () => NothingTextField(
          controller: _words('Hall'),
          minLines: 1,
          maxLines: 6,
        ),
        'message field with a button': () => NothingTextField(
          controller: _words('Hall'),
          minLines: 1,
          maxLines: 6,
          trailing: NothingIconButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
        'search field': () => NothingSearchField(controller: _words('')),
        'search field with words': () =>
            NothingSearchField(controller: _words('Hall')),
        'password field': () =>
            NothingPasswordField(controller: _words('Hall')),
        'number field': () => NothingNumberField(value: 2, onChanged: (_) {}),
        'date field': () =>
            NothingDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
        'date picker': () => NothingDatePicker(
          value: DateTime(2026, 6, 18),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'date range picker': () => NothingDateRangePicker(
          value: null,
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'date and time field': () => NothingDateTimePicker(
          value: DateTime(2026, 6, 18),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'time field': () => NothingTimeField(value: null, onChanged: (_) {}),
        'tag input': () =>
            NothingTagInput<String>(values: const [], onChanged: (_) {}),
        'tag input with options': () => NothingTagInput<String>(
          options: const ['Hall'],
          values: const [],
          onChanged: (_) {},
        ),
        'tag input with a tag': () =>
            NothingTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
        'combobox': () => NothingCombobox<String>(
          options: const ['Hall'],
          onSelected: (_) {},
        ),
        'combobox with a value': () => NothingCombobox<String>(
          options: const ['Hall'],
          value: 'Hall',
          onSelected: (_) {},
        ),
        'select': () => NothingSelect<String>(
          items: [const NothingSelectItem(value: 'Hall', label: 'Hall')],
          value: 'Hall',
          onChanged: (_) {},
        ),
        'text field with a field\'s button': () => NothingTextField(
          controller: _words('Hall'),
          trailing: NothingFieldButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
      },
    );
  });

  group('with a mouse,', () {
    testFieldLine(
      loadFonts: nothingLoadFonts,
      app: (child) => RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: NothingApp(
          theme: NothingThemeData.light(density: NothingDensity.compact),
          home: child,
        ),
      ),
      fields: _fields,
      messageFields: _messageFields,
    );
  });
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
