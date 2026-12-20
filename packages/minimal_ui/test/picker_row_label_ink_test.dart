// A date or time picker's row names itself in the row's own ink, as a
// switch row does. In the muted ink, a live time read as one turned off.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final mode in MinimalDatePickerMode.values) {
      testWidgets('a ${mode.name} row\'s label in the row\'s ink '
          '(${brightness.name})', (tester) async {
        await tester.pumpWidget(
          MinimalApp(
            light: MinimalThemeData.standard(Brightness.light),
            dark: MinimalThemeData.standard(Brightness.dark),
            brightness: brightness,
            home: Builder(
              builder: (context) => ColoredBox(
                color: context.minimalTheme.background,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      MinimalDatePicker(
                        labelText: 'Reminder time',
                        value: DateTime(2026, 11, 20, 9, 30),
                        mode: mode,
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        final ink = tester
            .element(find.byType(MinimalDatePicker))
            .minimalTheme
            .foreground;
        final label = tester.widget<RichText>(
          find.descendant(
            of: find.byType(MinimalDatePicker),
            matching: find.byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText() == 'Reminder time',
            ),
          ),
        );
        expect(label.text.style?.color, ink);
      });
    }
  }
}
