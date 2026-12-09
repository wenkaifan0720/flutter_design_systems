// A number field's node says increase and decrease, so on the web it is an
// input of the browser's and a Tab stop there, apart from the entry's own.
// Focused (a browser's Tab, a screen reader), it passes the focus to the
// entry: before, it took none, and the page's focus sat on a part that showed
// nothing.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_contract.dart';
import 'behaviour_harness.dart';

RawNumberFieldDetails? _details;

Widget _field({required bool enabled}) => harness(
  Align(
    alignment: Alignment.topLeft,
    child: RawNumberField(
      value: 2,
      semanticLabel: 'Copies',
      onChanged: enabled ? (_) {} : null,
      fieldBuilder: (context, d) {
        _details = d;
        return SizedBox(
          width: 120,
          height: 44,
          child: EditableText(
            controller: d.controller,
            focusNode: d.focusNode,
            keyboardType: d.keyboardType,
            inputFormatters: d.inputFormatters,
            readOnly: d.states.contains(WidgetState.disabled),
            onEditingComplete: d.onEditingComplete,
            style: const TextStyle(fontSize: 16),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF808080),
          ),
        );
      },
      buttonBuilder: (context, d) => SizedBox(
        width: 44,
        height: 44,
        child: Center(child: Text(d.isIncrement ? '+' : '-')),
      ),
    ),
  ),
);

void main() {
  testWidgets('the field\'s node, focused, passes the focus to the entry, '
      'which shows it', (tester) async {
    await tester.pumpWidget(_field(enabled: true));
    final node = semanticsOf(tester, find.byType(RawNumberField));
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.focus), isTrue);
    expect(_details!.focusNode.hasFocus, isFalse);

    semanticsOwner().performAction(node.id, SemanticsAction.focus);
    await tester.pump();
    expect(_details!.focusNode.hasFocus, isTrue);
    expect(_details!.states, contains(WidgetState.focused));
  });

  testWidgets('a disabled field offers no focus', (tester) async {
    await tester.pumpWidget(_field(enabled: false));
    final data = semanticsOf(
      tester,
      find.byType(RawNumberField),
    ).getSemanticsData();
    expect(data.hasAction(SemanticsAction.focus), isFalse);
  });
}
