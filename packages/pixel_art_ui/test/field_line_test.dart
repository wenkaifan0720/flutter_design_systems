// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    // All of it stands on the grid of art pixels, one of which is two high.
    within: 2,
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    fields: {
      'text field': (words, mark) =>
          PixelTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => PixelTextField(
        controller: words,
        trailing: PixelFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => PixelSearchField(controller: words),
      'select': (words, _) => PixelSelect<String>(
        items: [
          for (final o in [words.text]) PixelSelectItem(value: o, label: o),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => PixelCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => PixelTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => PixelTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: PixelFieldButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  // A tag input has its tags on a line over the words.
  testFieldHeight(
    faces: const {PixelPaint},
    loadFonts: () => loadFontManifest(package: 'pixel_art_ui'),
    app: (child) => PixelApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => PixelTextField(controller: _words('')),
      'text field with a sign': () =>
          PixelTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => PixelTextField(
        controller: _words('Hall'),
        trailing: PixelButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => PixelTextField(
        controller: _words('Hall'),
        trailing: PixelIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () =>
          PixelTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
      'message field with a button': () => PixelTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: PixelIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => PixelSearchField(controller: _words('')),
      'search field with words': () =>
          PixelSearchField(controller: _words('Hall')),
      'password field': () => PixelPasswordField(controller: _words('Hall')),
      'number field': () => PixelNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => PixelDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => PixelDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => PixelDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => PixelTimeField(value: null, onChanged: (_) {}),
      'tag input': () => PixelTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'combobox': () =>
          PixelCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => PixelCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => PixelSelect<String>(
        items: [
          for (final o in ['Hall']) PixelSelectItem(value: o, label: o),
        ],
        value: 'Hall',
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => PixelTextField(
        controller: _words('Hall'),
        trailing: PixelFieldButton(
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
