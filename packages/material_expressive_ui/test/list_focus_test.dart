// The focus between a field and its list. A list opened by a key shows it, also when the last input was a press. Out of a
// combobox's list it goes back to the field at once, with the caret where it was.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

const _towns = [
  ExpressiveSelectOption('lima', 'Lima'),
  ExpressiveSelectOption('lisbon', 'Lisbon'),
  ExpressiveSelectOption('oslo', 'Oslo'),
];

Future<void> _page(WidgetTester tester, Widget field) => tester.pumpWidget(
  ExpressiveApp(
    home: Center(child: SizedBox(width: 280, child: field)),
  ),
);

/// The rows with a focus ring.
List<String?> _ringed() => [
  for (final paint in find.byType(CustomPaint).evaluate())
    if ('${(paint.widget as CustomPaint).foregroundPainter}'.contains(
      'FocusRing',
    ))
      (find
                  .descendant(
                    of: find.byWidget(paint.widget),
                    matching: find.byType(Text),
                  )
                  .evaluate()
                  .first
                  .widget
              as Text)
          .data,
];

void main() {
  for (final (key, row) in [
    (LogicalKeyboardKey.arrowDown, 'Lima'),
    (LogicalKeyboardKey.keyO, 'Oslo'),
  ]) {
    testWidgets(
      'after a press ${key.keyLabel} opens a select at $row, with its '
      'ring',
      (tester) async {
        final node = FocusNode();
        addTearDown(node.dispose);
        await _page(
          tester,
          ExpressiveSelect<String>(
            focusNode: node,
            labelText: 'Town',
            value: 'lima',
            options: _towns,
            onChanged: (_) {},
          ),
        );
        final field = find.byType(ExpressiveSelect<String>);
        await tester.tap(field, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(_ringed(), isEmpty, reason: 'a press opened it');
        await tester.tapAt(const Offset(8, 8), kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(find.text('Oslo'), findsNothing);
        node.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_ringed(), [row]);
      },
    );
  }

  for (final (key, text, caret) in [
    (LogicalKeyboardKey.enter, 'Lima', 4),
    (LogicalKeyboardKey.escape, 'Li', 2),
  ]) {
    testWidgets("${key.keyLabel} in a combobox's list goes back to the field "
        'at once', (tester) async {
      await _page(tester, const ExpressiveCombobox<String>(options: _towns));
      EditableText field() => tester.widget(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'Li');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(field().focusNode.hasFocus, isFalse, reason: 'in the list');
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(field().focusNode.hasFocus, isTrue);
      await tester.pumpAndSettle();
      expect(field().focusNode.hasFocus, isTrue);
      expect(
        field().controller.value,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: caret),
        ),
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
