// The words of every field stand in the middle of its well, and what stands beside
// them on the same line does too. In a message field what stands at the end keeps
// to the last line.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

const _label = SizedBox.shrink();

// [field], whose label is empty, with the same room under it as the label's place
// leaves over it: its middle is the well's.
Widget _well(Widget field) => Padding(
  padding: const EdgeInsets.only(bottom: FrostedChromeMetrics.fieldLabelGap),
  child: field,
);

Widget _button(Widget mark) =>
    FrostedIconButton(mark, semanticLabel: 'Send', onPressed: () {});

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'frosted_ui'),
    app: (child) => FrostedApp(home: child),
    fields: {
      'text field': (words, mark) => _well(
        FrostedTextField(label: _label, controller: words, trailing: mark),
      ),
      'text field with a button': (words, mark) => _well(
        FrostedTextField(
          label: _label,
          controller: words,
          trailing: _button(mark),
        ),
      ),
      'search field': (words, _) => FrostedSearchField(controller: words),
      'select': (words, _) => _well(
        FrostedSelect<String>(
          label: _label,
          options: [FrostedSelectOption(words.text, Text(words.text))],
          value: words.text,
          onChanged: (_) {},
        ),
      ),
      'combobox': (words, _) => _well(
        FrostedCombobox<String>(
          label: _label,
          options: [words.text],
          value: words.text,
          onSelected: (_) {},
        ),
      ),
    },
    messageFields: {
      'message field': (words, mark) => _well(
        FrostedTextField(
          label: _label,
          controller: words,
          minLines: 1,
          maxLines: 6,
          trailing: mark,
        ),
      ),
      'message field with a button': (words, mark) => _well(
        FrostedTextField(
          label: _label,
          controller: words,
          minLines: 1,
          maxLines: 6,
          trailing: _button(mark),
        ),
      ),
      'composer': (words, _) =>
          FrostedComposer(controller: words, onSend: (_) {}, onAttach: () {}),
    },
  );
  // A number stands between two round buttons, which are higher than a field.
  testFieldHeight(
    faces: const {FrostedFocusRing},
    loadFonts: () => loadFontManifest(package: 'frosted_ui'),
    app: (child) => FrostedApp(home: child),
    fields: {
      'text field': () =>
          FrostedTextField(labelText: 'L', controller: _words('')),
      'text field with a sign': () => FrostedTextField(
        labelText: 'L',
        controller: _words('Hall'),
        trailing: _sign,
      ),
      'text field with a button of words': () => FrostedTextField(
        labelText: 'L',
        controller: _words('Hall'),
        trailing: FrostedButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => FrostedTextField(
        labelText: 'L',
        controller: _words('Hall'),
        trailing: FrostedIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => FrostedTextField(
        labelText: 'L',
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => FrostedTextField(
        labelText: 'L',
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: FrostedIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'password field': () =>
          FrostedPasswordField(labelText: 'L', controller: _words('Hall')),
      'input group': () =>
          FrostedInputGroup(labelText: 'L', controller: _words('Hall')),
      'input group with a button': () => FrostedInputGroup(
        labelText: 'L',
        controller: _words('Hall'),
        suffix: FrostedIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'date field': () => FrostedDateField(
        labelText: 'L',
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
      ),
      'date range field': () => FrostedDateRangeField(
        labelText: 'L',
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => FrostedDateTimePicker(
        labelText: 'L',
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'multi-select': () => FrostedMultiSelect<String>(
        labelText: 'L',
        values: const [],
        onChanged: (_) {},
      ),
      'multi-select with a tag': () => FrostedMultiSelect<String>(
        labelText: 'L',
        values: const ['Hall'],
        onChanged: (_) {},
      ),
      'combobox': () => FrostedCombobox<String>(
        labelText: 'L',
        options: const ['Hall'],
        onSelected: (_) {},
      ),
      'combobox with a value': () => FrostedCombobox<String>(
        labelText: 'L',
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => FrostedSelect<String>(
        labelText: 'L',
        options: [const FrostedSelectOption('Hall', Text('Hall'))],
        value: 'Hall',
        onChanged: (_) {},
      ),
    },
    // A single figure stands in the middle of a part as wide as two figures, on
    // a phone as wide as a finger.
    ownStart: {'date and time field'},
  );
  // A search field is as high under a pointer as under a finger, 40.
  // Its fields have their names over them, so the button is measured against the well.
  for (final letters in const [1.0, 2.0]) {
    testWidgets(
      'a button in a field leaves its edge free, letters ${letters}x',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = letters;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          FrostedApp(
            home: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FrostedTextField(
                  labelText: 'L',
                  controller: _words('Hall'),
                  trailing: FrostedIconButton(
                    _sign,
                    semanticLabel: 'Send',
                    onPressed: () {},
                  ),
                ),
                FrostedInputGroup(
                  labelText: 'L',
                  controller: _words('Hall'),
                  suffix: FrostedIconButton(
                    _sign,
                    semanticLabel: 'Send',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final field in [FrostedTextField, FrostedInputGroup]) {
          final box = tester.getRect(find.byType(field));
          final disc = tester.getRect(
            find
                .descendant(
                  of: find.descendant(
                    of: find.byType(field),
                    matching: find.byType(FrostedIconButton),
                  ),
                  matching: find.byType(FrostedGlass),
                )
                .first,
          );
          expect(box.bottom - disc.bottom, greaterThan(3.99), reason: '$field');
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
    testFieldHeight(
      loadFonts: () => loadFontManifest(package: 'frosted_ui'),
      app: (child) => FrostedApp(home: child),
      fields: {
        'search field': () => FrostedSearchField(controller: _words('')),
        'search field with words': () =>
            FrostedSearchField(controller: _words('Hall')),
      },
    );
  }
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
