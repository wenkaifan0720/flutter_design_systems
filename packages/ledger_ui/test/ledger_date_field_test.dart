// LedgerDateField stands in a form as a text field does: its label above,
// the day on the line where a field's words start, as tall as a field's
// line; a press raises the month in a sheet, and Done sets the day struck.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('stands as a text field does and sets a day', (tester) async {
    final chosen = <DateTime>[];
    final title = TextEditingController(text: 'Proof');
    addTearDown(title.dispose);
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          LedgerTextField(labelText: 'Title', controller: title),
          LedgerDateField(
            labelText: 'Due date',
            value: DateTime(2026, 11, 20),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: chosen.add,
          ),
        ],
      ),
    );
    expect(find.text('Nov 20, 2026'), findsOneWidget);
    final typed = tester.getRect(find.text('Proof'));
    final day = tester.getRect(find.text('Nov 20, 2026'));
    expect(day.left, moreOrLessEquals(typed.left, epsilon: 1));
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Nov 20, 2026')),
      matchesSemantics(
        label: 'Due date',
        value: 'Friday, November 20, 2026',
        isButton: true,
        hasExpandedState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    semantics.dispose();
    await tester.tap(find.text('Nov 20, 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24').last);
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(chosen, [DateTime(2026, 11, 24)]);
  });

  testWidgets('a null onChanged holds it', (tester) async {
    await _pump(
      tester,
      LedgerDateField(
        labelText: 'Due date',
        value: null,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: null,
      ),
    );
    expect(find.text('Select date'), findsOneWidget);
    await tester.tap(find.text('Select date'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
  });
}
