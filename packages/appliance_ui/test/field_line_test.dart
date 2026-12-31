// The words of every field stand in its middle, and what stands beside them on the same line does too.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'appliance_ui'),
    app: (child) => ApplianceApp(home: child),
    fields: {
      'text field': (words, mark) =>
          ApplianceTextField(controller: words, trailing: mark),
      'text field with a button': (words, mark) => ApplianceTextField(
        controller: words,
        trailing: ApplianceIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': (words, _) => ApplianceSearchField(controller: words),
      'select': (words, _) => ApplianceSelect<String>(
        items: [
          for (final o in [words.text])
            ApplianceSelectItem(value: o, label: Text(o)),
        ],
        value: words.text,
        onChanged: (_) {},
      ),
      'combobox': (words, _) => ApplianceCombobox<String>(
        options: [words.text],
        value: words.text,
        onSelected: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => ApplianceTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
      'message field with a button': (words, mark) => ApplianceTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: ApplianceIconButton(
          icon: mark,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
    },
  );
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'appliance_ui'),
    app: (child) => ApplianceApp(home: child),
    lists: const {'select', 'combobox', 'tag input'},
    fields: {
      'text field': () => ApplianceTextField(controller: _words('')),
      'text field with a sign': () =>
          ApplianceTextField(controller: _words('Hall'), trailing: _sign),
      'text field with a button of words': () => ApplianceTextField(
        controller: _words('Hall'),
        trailing: ApplianceButton(onPressed: () {}, child: const Text('Go')),
      ),
      'text field with a button': () => ApplianceTextField(
        controller: _words('Hall'),
        trailing: ApplianceIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'message field': () => ApplianceTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
      ),
      'message field with a button': () => ApplianceTextField(
        controller: _words('Hall'),
        minLines: 1,
        maxLines: 6,
        trailing: ApplianceIconButton(
          icon: _sign,
          semanticLabel: 'Send',
          onPressed: () {},
        ),
      ),
      'search field': () => ApplianceSearchField(controller: _words('')),
      'search field with words': () =>
          ApplianceSearchField(controller: _words('Hall')),
      'search field with a button': () =>
          ApplianceSearchField(controller: _words('Hall')),
      'input group': () => ApplianceInputGroup(controller: _words('Hall')),
      'date field': () => ApplianceDateField(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date picker': () => ApplianceDatePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date range picker': () => ApplianceDateRangePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'date and time field': () => ApplianceDateTimePicker(
        value: DateTime(2026, 6, 18),
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      'tag input': () => ApplianceTagInput<String>(
        options: const ['Kitchen'],
        values: const [],
        onChanged: (_) {},
      ),
      'tag input with a tag': () =>
          ApplianceTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
      'combobox': () => ApplianceCombobox<String>(
        options: const ['Hall'],
        onSelected: (_) {},
      ),
      'combobox with a value': () => ApplianceCombobox<String>(
        options: const ['Hall'],
        value: 'Hall',
        onSelected: (_) {},
      ),
      'select': () => ApplianceSelect<String>(
        items: [
          for (final o in ['Hall'])
            ApplianceSelectItem(value: o, label: Text(o)),
        ],
        value: 'Hall',
        onChanged: (_) {},
      ),
    },
  );

  // It has a label above it, so it can't be compared with a text field.
  for (final direction in TextDirection.values) {
    testWidgets(
      "the button of a password field has the same space on three sides, ${direction.name}",
      (tester) async {
        await tester.pumpWidget(
          ApplianceApp(
            home: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.topLeft,
                child: AppliancePasswordField(controller: _words('Hall')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final surfaces = find.descendant(
          of: find.byType(AppliancePasswordField),
          matching: find.byType(AnimatedApplianceSurface),
        );
        final field = tester.getRect(surfaces.first);
        final button = tester.getRect(surfaces.last);
        final after = direction == TextDirection.rtl
            ? button.left - field.left
            : field.right - button.right;
        expect(button.top - field.top, closeTo(after, .5));
        expect(field.bottom - button.bottom, closeTo(after, .5));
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
