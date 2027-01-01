import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart' show LedgerFieldFrame;
import 'package:ledger_ui/ledger_ui.dart';

// A field that a press opens, such as a select, doubles its rule while it is open. Once it has closed again the rule is
// doubled only while the keys are used: a tap and a click leave nothing behind.
void main() {
  final fields = <String, Widget Function(FocusNode node)>{
    'a select': (node) => LedgerSelect<String>(
      items: const [
        LedgerSelectItem(value: 'Ink', label: 'Ink'),
        LedgerSelectItem(value: 'Paper', label: 'Paper'),
      ],
      value: 'Ink',
      focusNode: node,
      onChanged: (_) {},
    ),
    'a date field': (node) => LedgerDateField(
      value: DateTime(2026, 11, 12),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      focusNode: node,
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('a press leaves no second line under $name', (tester) async {
      tester.view
        ..physicalSize = const Size(1024, 768)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          home: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: SizedBox(width: 300, child: field(node)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final frame = find.byType(LedgerFieldFrame);
      // How much of the second line is drawn.
      double? second() => tester
          .widget<FractionallySizedBox>(
            find
                .descendant(
                  of: frame,
                  matching: find.byType(FractionallySizedBox),
                )
                .first,
          )
          .widthFactor;
      expect(second(), 0);
      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        await tester.tap(frame, kind: kind);
        await tester.pumpAndSettle();
        expect(second(), 1, reason: 'Open, by ${kind.name}.');
        await tester.tapAt(const Offset(1000, 750), kind: kind);
        await tester.pumpAndSettle();
        expect(second(), 0, reason: 'Closed, by ${kind.name}.');
      }
      node.requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(second(), 1, reason: 'The focus, after a key.');
      // Taken away while it is open.
      await tester.tap(frame);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.expand());
      await tester.pumpAndSettle();
    });
  }
}
