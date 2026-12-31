// Escape closes the calendar of a date and time picker and the text of an info label, whether a finger, a mouse or a key
// opened them, and the button that opened them has the focus then.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final Map<String, (Widget Function(), String, String)> _parts = {
  'a date and time picker': (
    () => Fluent2DateTimePicker(
      value: DateTime(2026, 11, 12, 9),
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (_) {},
    ),
    'Select date',
    'OK',
  ),
  'an info label': (
    () => const Fluent2InfoLabel(
      Text('Budget'),
      info: Text('For the whole year.'),
    ),
    'Information about Budget',
    'For the whole year.',
  ),
};

void main() {
  for (final MapEntry(key: name, value: (part, button, open))
      in _parts.entries) {
    for (final way in ['a finger', 'a mouse', 'a key']) {
      testWidgets('Escape closes $name that $way opened', (tester) async {
        tester.view
          ..physicalSize = const Size(1200, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final field = FocusNode();
        addTearDown(field.dispose);
        await tester.pumpWidget(
          Fluent2App(
            home: Column(
              children: [
                SizedBox(width: 200, child: Fluent2TextField(focusNode: field)),
                part(),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        final at = tester.getCenter(find.bySemanticsLabel(button));
        bool hasFocus() {
          final node = FocusManager.instance.primaryFocus;
          return node is! FocusScopeNode && node!.rect.contains(at);
        }

        for (final typing in [false, true]) {
          if (way == 'a key') {
            for (var i = 0; i < 20 && !hasFocus(); i++) {
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              await tester.pump();
            }
            await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          } else {
            typing
                ? field.requestFocus()
                : FocusScope.of(tester.element(find.bySemanticsLabel(button)))
                      .requestScopeFocus();
            await tester.pumpAndSettle();
            await tester.tapAt(
              at,
              kind: way == 'a mouse'
                  ? PointerDeviceKind.mouse
                  : PointerDeviceKind.touch,
            );
          }
          await tester.pumpAndSettle();
          expect(find.text(open), findsOne);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text(open), findsNothing);
          expect(hasFocus(), isTrue, reason: 'the button that opened it');
        }
      });
    }
  }
}
