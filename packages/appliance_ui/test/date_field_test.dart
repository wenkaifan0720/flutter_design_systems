// A date field stands among text fields as one of them: the same height
// and words' start, the day as the medium date; a press opens the month,
// and a day chosen comes back once.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('stands as a text field does and picks a day', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 800);
    addTearDown(tester.view.reset);
    final chosen = <DateTime>[];
    final title = TextEditingController(text: 'Proof');
    addTearDown(title.dispose);
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ApplianceTextField(labelText: 'Title', controller: title),
                ApplianceDateField(
                  labelText: 'Due date',
                  value: DateTime(2026, 11, 20),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                  onChanged: chosen.add,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();
    expect(chosen, [DateTime(2026, 11, 24)]);
  });

  testWidgets('a null onChanged leaves it inert', (tester) async {
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: ApplianceDateField(
            labelText: 'Due date',
            value: null,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Select date'), findsOneWidget);
    await tester.tap(find.text('Select date'));
    await tester.pumpAndSettle();
    expect(find.text('24'), findsNothing);
  });
}
