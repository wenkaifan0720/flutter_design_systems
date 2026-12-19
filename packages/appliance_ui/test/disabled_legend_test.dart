// A disabled key stands level and matte, and its legend takes the disabled
// print: it reads unavailable beside a live one, in either mode.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Color _ink(WidgetTester tester, String words) => tester
    .widget<RichText>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a disabled key prints its legend in the disabled print, '
        '${brightness.name}', (tester) async {
      await tester.pumpWidget(
        ApplianceApp(
          brightness: brightness,
          home: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ApplianceButton(onPressed: null, child: Text('Save off')),
                ApplianceButton.filled(
                  onPressed: null,
                  child: Text('Send off'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final c = ApplianceTheme.of(tester.element(find.text('Save off'))).colors;
      expect(_ink(tester, 'Save off'), c.textDisabled);
      expect(_ink(tester, 'Send off'), c.textDisabled);
    });
  }
}
