// In error, a part still shows where the keyboard is (state audit round 2,
// F12): its edge is the danger light and the keyboard's focus light lies
// just inside it, as a select's does. A field round a part in error puts the
// part in error (S2): it draws its danger edge. A combobox in error lights
// one lamp, on its message's line (F13).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_parts.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];

Finder _surfaceOf(Type part) => find
    .descendant(
      of: find.byType(part),
      matching: find.byType(AnimatedStudioSurface),
    )
    .first;

void main() {
  final inError = <String, (Widget, Type)>{
    'text field': (const StudioTextField(errorText: 'Wrong'), StudioTextField),
    'text area': (
      const StudioTextField(maxLines: 3, errorText: 'Wrong'),
      StudioTextField,
    ),
    'password field': (
      const StudioPasswordField(errorText: 'Wrong'),
      StudioPasswordField,
    ),
    'code field': (
      const StudioCodeField(length: 4, errorText: 'Wrong'),
      StudioCodeField,
    ),
    'checkbox': (
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: StudioCheckbox(value: false, isError: true, onChanged: (_) {}),
      ),
      StudioCheckbox,
    ),
    'checked checkbox': (
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: StudioCheckbox(value: true, isError: true, onChanged: (_) {}),
      ),
      StudioCheckbox,
    ),
  };
  for (final MapEntry(key: name, value: (part, type)) in inError.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        testWidgets('a $name in error shows the focus Tab gives it '
            '(${brightness.name}, ${direction.name})', (tester) async {
          await showPart(
            tester,
            part,
            brightness: brightness,
            direction: direction,
          );
          final rest = await partPixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await settleParts(tester);
          expect(
            edgeChange(
              tester,
              rest,
              await partPixels(tester),
              _surfaceOf(type),
            ),
            readsAtAGlance,
          );
        });
      }
    }
  }

  testWidgets('a checked checkbox in error keeps its danger edge by day', (
    tester,
  ) async {
    Widget box(bool error) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: StudioCheckbox(value: true, isError: error, onChanged: (_) {}),
    );
    await showPart(tester, box(false));
    final ok = await partPixels(tester);
    await showPart(tester, box(true));
    expect(
      edgeChange(
        tester,
        ok,
        await partPixels(tester),
        _surfaceOf(StudioCheckbox),
      ),
      readsAtAGlance,
    );
  });

  final inField = <String, (Widget, Type)>{
    'checkbox': (
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: StudioCheckbox(value: false, onChanged: (_) {}),
      ),
      StudioCheckbox,
    ),
    'select': (
      StudioSelect<int>(
        items: const [
          StudioSelectItem(value: 1, label: 'A4'),
          StudioSelectItem(value: 2, label: 'Letter'),
        ],
        value: 1,
        onChanged: (_) {},
      ),
      StudioSelect<int>,
    ),
    'date picker': (
      StudioDatePicker(
        value: null,
        onChanged: (_) {},
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ),
      StudioDatePicker,
    ),
  };
  for (final MapEntry(key: name, value: (part, type)) in inField.entries) {
    for (final brightness in _themes) {
      for (final direction in TextDirection.values) {
        testWidgets('a $name in a field in error draws its danger edge '
            '(${brightness.name}, ${direction.name})', (tester) async {
          Widget field(String? error) => StudioFormField(
            labelText: 'Paper',
            errorText: error,
            child: part,
          );
          await showPart(
            tester,
            field(null),
            brightness: brightness,
            direction: direction,
          );
          final ok = await partPixels(tester);
          final okBox = tester.getRect(_surfaceOf(type));
          await showPart(
            tester,
            field('Choose one'),
            brightness: brightness,
            direction: direction,
          );
          expect(tester.getRect(_surfaceOf(type)), okBox);
          expect(
            edgeChange(tester, ok, await partPixels(tester), _surfaceOf(type)),
            readsAtAGlance,
          );
        });
      }
    }
  }

  testWidgets('a combobox in error lights one lamp, on its message', (
    tester,
  ) async {
    await showPart(
      tester,
      StudioCombobox<String>(
        labelText: 'Destination',
        options: const ['Lima', 'Lisbon'],
        labelOf: (s) => s,
        errorText: 'Enter a valid value.',
      ),
    );
    final messages = tester
        .widgetList<StudioFieldMessage>(find.byType(StudioFieldMessage))
        .where((m) => m.error != null);
    expect(messages, hasLength(1));
    expect(find.text('Enter a valid value.'), findsOneWidget);
  });
}
