// The typed date takes the reader's own digits, in the order of the language:
// the day comes first in Arabic.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets('a date typed in Arabic digits', (tester) async {
    final heard = <DateTime>[];
    await tester.pumpWidget(
      ExpressiveApp(
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Center(
          child: SizedBox(
            width: 360,
            child: ExpressiveDatePicker(
              selected: null,
              currentDate: DateTime(2026, 9, 26),
              initialMode: ExpressiveDatePickerMode.input,
              onChanged: heard.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '١٢٠٣٢٠٢٦');
    await tester.pump();
    // With the marks that let it run from right to left.
    expect(find.text('12\u{200F}/03\u{200F}/2026'), findsOneWidget);
    expect(heard, [DateTime(2026, 3, 12)]);
  });
}
