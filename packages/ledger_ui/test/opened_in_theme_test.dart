// The command palette opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

void main() {
  testWidgets('the palette takes the theme round its button', (tester) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: Builder(
          builder: (context) => LedgerTheme(
            data: LedgerTheme.of(context)
                .copyWith(density: LedgerDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: LedgerButton(
                  const Text('Open'),
                  onPressed: () => LedgerCommandPalette.show(
                    context,
                    commands: [
                      LedgerCommand(label: 'New entry', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final inside = tester.element(find.byType(EditableText));
    expect(LedgerTheme.of(inside).density, LedgerDensity.compact);
  });
}
