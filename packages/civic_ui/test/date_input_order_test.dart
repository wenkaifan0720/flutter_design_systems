// A date input's boxes stand in the order the reader writes a date:
// month, day, year in American English (USWDS's memorable date); day,
// month, year in British (GOV.UK's).
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

Future<List<String>> _order(WidgetTester tester, Locale locale) async {
  final controllers = [for (var i = 0; i < 3; i++) TextEditingController()];
  addTearDown(() {
    for (final c in controllers) {
      c.dispose();
    }
  });
  await tester.pumpWidget(
    CivicApp(
      locale: locale,
      // An English region's dates are its own when the app lists it.
      supportedLocales: const [
        ...RawWidgetsLocalizations.supportedLocales,
        Locale('en', 'GB'),
      ],
      home: Center(
        child: CivicDateInput(
          labelText: 'When is it due?',
          dayLabel: 'Day',
          monthLabel: 'Month',
          yearLabel: 'Year',
          dayController: controllers[0],
          monthController: controllers[1],
          yearController: controllers[2],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final labels = ['Day', 'Month', 'Year'];
  return labels..sort(
    (a, b) => tester
        .getTopLeft(find.text(a))
        .dx
        .compareTo(tester.getTopLeft(find.text(b)).dx),
  );
}

void main() {
  testWidgets('month first in American English', (tester) async {
    expect(await _order(tester, const Locale('en', 'US')), [
      'Month',
      'Day',
      'Year',
    ]);
  });

  testWidgets('day first in British English', (tester) async {
    expect(await _order(tester, const Locale('en', 'GB')), [
      'Day',
      'Month',
      'Year',
    ]);
  });
}
