// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _send(Widget mark) =>
    HologramIconButton(icon: mark, semanticLabel: 'Send', onPressed: () {});

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    fields: {
      'text field': (words, mark) =>
          HologramTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) =>
          HologramTextField(controller: words, trailing: _send(mark)),
      'search field': (words, _) => HologramSearchField(controller: words),
      'select': (words, _) => HologramSelect<int>(
        items: [HologramSelectItem(value: 0, label: words.text)],
        value: 0,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => HologramCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => HologramTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => HologramTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: _send(mark),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'hologram_ui'),
    app: (child) => HologramApp(home: child),
    lists: const {'select', 'combobox', 'tag input', 'multi-select'},
    fields: {
      'text field': () => HologramTextField(controller: _words('')),
      'text field with a sign': () =>
          HologramTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button': () => HologramTextField(
        controller: _words('Hall'),
        trailing: HologramIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => HologramTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => HologramTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: HologramIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => HologramSearchField(controller: _words('')),
      'search field with words': () =>
          HologramSearchField(controller: _words('Hall')),
      'password field': () => HologramPasswordField(controller: _words('Hall')),
      'input group': () => HologramInputGroup(controller: _words('Hall')),
      'input group with a button': () => HologramInputGroup(
        controller: _words('Hall'),
        trailing: HologramIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => HologramNumberField(value: 2, onChanged: (_) {}),
      'date picker': () => HologramDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => HologramDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => HologramDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'time field': () => HologramTimeField(value: null, onChanged: (_) {}),
      'tag input': () => HologramTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          HologramTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'multi-select': () => HologramMultiSelect<String>(
        hintText: 'Rooms',
        options: const ['Hall'],
        values: const {},
        labelOf: (o) => o,
        onChanged: (_) {},
      ),
      'multi-select with a tag': () => HologramMultiSelect<String>(
        options: const ['Hall'],
        values: const {'Hall'},
        labelOf: (o) => o,
        onChanged: (_) {},
      ),
      'combobox': () =>
          HologramCombobox<String>(options: const ['Hall'], onSelected: (_) {}),
      'combobox with a value': () => HologramCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => HologramSelect<int>(
        items: [const HologramSelectItem(value: 0, label: 'Hall')],
        value: 0,
        onChanged: (_) {},
      ),
      'text field with a field\'s button': () => HologramTextField(
        controller: _words('Hall'),
        trailing: HologramFieldButton(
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
