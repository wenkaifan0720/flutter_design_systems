// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'neumorphism_ui'),
    app: (child) => NeumorphicApp(home: child),
    fields: {
      'text field': (words, mark) =>
          NeumorphicTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => NeumorphicTextField(
        controller: words,
        trailing: NeumorphicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) =>
          NeumorphicSearchField(hintText: '', controller: words),
      'select': (words, _) => NeumorphicSelect<String>(
        options: [
          for (final o in [words.text]) NeumorphicMenuItem(o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => NeumorphicCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => NeumorphicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => NeumorphicTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: NeumorphicIconButton(
          mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    faces: const {NeumorphicSurface},
    loadFonts: () => loadFontManifest(package: 'neumorphism_ui'),
    app: (child) => NeumorphicApp(home: child),
    // A part is light and shade alone, and these fall on the edge. The test under this
    // one measures the faces.
    onEdge: const {
      'text field with a button',
      'text field with a button of words',
      'message field with a button',
      'search field with words',
      'input group with a button',
      'multi-select with a tag',
    },
    lists: const {'select', 'combobox', 'multi-select'},
    fields: {
      'text field': () => NeumorphicTextField(controller: _words('')),
      'text field with a sign': () =>
          NeumorphicTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => NeumorphicTextField(
        controller: _words('Hall'),
        trailing: NeumorphicButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => NeumorphicTextField(
        controller: _words('Hall'),
        trailing: NeumorphicIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => NeumorphicTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => NeumorphicTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: NeumorphicIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () =>
          NeumorphicSearchField(hintText: '', controller: _words('')),
      'search field with words': () =>
          NeumorphicSearchField(hintText: '', controller: _words('Hall')),
      'password field': () =>
          NeumorphicPasswordField(controller: _words('Hall')),
      'input group': () => NeumorphicInputGroup(controller: _words('Hall')),
      'input group with a button': () => NeumorphicInputGroup(
        controller: _words('Hall'),
        trailing: NeumorphicIconButton(
          _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'number field': () => NeumorphicNumberField(value: 2, onChanged: (_) {}),
      'multi-select': () => NeumorphicMultiSelect<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'multi-select with a tag': () => NeumorphicMultiSelect<String>(
        values: const ['Hall'],
        onChanged: (_) {},
      ),
      'combobox': () => NeumorphicCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
      ),
      'combobox with a value': () => NeumorphicCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => NeumorphicSelect<String>(
        options: [
          for (final o in ['Hall']) NeumorphicMenuItem(o, label: Text(o)),
        ],
        value: 'Hall',
        onChanged: (_) {},
      ),
    },
  );
  for (final letters in const [1.0, 2.0]) {
    testWidgets(
      'a button and a chip in a field leave its edge free, letters ${letters}x',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = letters;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          NeumorphicApp(
            home: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeumorphicTextField(
                  controller: _words('Hall'),
                  trailing: NeumorphicIconButton(
                    _sign,
                    semanticLabel: 'Send',
                    onPressed: () {},
                  ),
                ),
                NeumorphicInputGroup(
                  controller: _words('Hall'),
                  trailing: NeumorphicIconButton(
                    _sign,
                    semanticLabel: 'Send',
                    onPressed: () {},
                  ),
                ),
                NeumorphicMultiSelect<String>(
                  values: const ['Hall'],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final (field, part) in [
          (NeumorphicTextField, NeumorphicIconButton),
          (NeumorphicInputGroup, NeumorphicIconButton),
          (NeumorphicMultiSelect<String>, NeumorphicChip),
        ]) {
          final well = tester.getRect(find.byType(field));
          final face = tester.getRect(
            find
                .descendant(
                  of: find.descendant(
                    of: find.byType(field),
                    matching: find.byType(part),
                  ),
                  matching: find.byType(NeumorphicSurface),
                )
                .first,
          );
          final room = [
            face.top - well.top,
            well.bottom - face.bottom,
            face.left - well.left,
            well.right - face.right,
          ].reduce(math.min);
          expect(room, greaterThan(3.99), reason: '$field');
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
