// The arrow at the end of a combobox and of a multi-select opens the list and
// closes it, and opens it again after Escape closed it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _options = [
  Fluent2Option('hall', 'Hall'),
  Fluent2Option('garden', 'Garden'),
];

final Map<String, Widget Function()> _fields = {
  'combobox': () => Fluent2Combobox<String>(
    options: _options,
    value: null,
    onChanged: (_) {},
  ),
  'multi-select': () => Fluent2MultiSelect<String>(
    options: _options,
    selected: const [],
    onChanged: (_) {},
  ),
};

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('$name: its arrow opens and closes the list, and opens it '
          'after Escape: ${kind.name}', (tester) async {
        await tester.pumpWidget(
          Fluent2App(
            home: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: 300, child: field()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Future<bool> press() async {
          await tester.tap(
            find.byIcon(Fluent2Icons.chevronDown).first,
            kind: kind,
          );
          await tester.pumpAndSettle();
          return find.text('Garden').evaluate().isNotEmpty;
        }

        expect(await press(), isTrue);
        expect(await press(), isFalse);
        expect(await press(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Garden'), findsNothing);
        expect(await press(), isTrue, reason: 'after Escape');
        expect(await press(), isFalse);
      });
    }
  }
}
