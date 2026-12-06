// A month's chart labels its ruler's first day from the month it is given, in
// the reader's language (ui_core's RawWidgetsLocalizations): March reads
// "Mar 1", a German October "1. Okt.", an Arabic one "١ أكتوبر"; the last
// day in the reader's digits. And an action bar needs its act's words or a composed act.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

Future<void> _pump(WidgetTester t, Locale locale, Widget part) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      builder: (context, _) => LedgerHost(
        currency: 'USD',
        brightness: Brightness.light,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(width: 350, child: part),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

const _grid = [LedgerGridLine(100, '100')];

/// Each month's chart, showing [month].
Map<String, Widget> _charts(DateTime month) => {
  'LedgerCumulativeChart': LedgerCumulativeChart(
    cumulative: const [10, 40, 90],
    budget: 200,
    days: 31,
    high: 250,
    grid: _grid,
    budgetLabel: const Text('Budget'),
    month: month,
  ),
  'LedgerDayBars': LedgerDayBars(
    values: const [10, 30, 20],
    days: 31,
    grid: _grid,
    month: month,
  ),
  'LedgerMonthLine': LedgerMonthLine(
    values: const [100, 90, 120],
    start: 100,
    days: 31,
    low: 0,
    high: 200,
    grid: _grid,
    month: month,
  ),
  'LedgerStepTotal': LedgerStepTotal(
    steps: const [(1, 50), (9, 30)],
    days: 31,
    high: 100,
    grid: _grid,
    month: month,
  ),
};

void main() {
  for (final (locale, month, first, last) in [
    (const Locale('en'), DateTime(2026, 3, 17), 'Mar 1', '31'),
    (const Locale('de'), DateTime(2026, 10, 28), '1. Okt.', '31'),
    (const Locale('ar'), DateTime(2026, 10, 28), '١ أكتوبر', '٣١'),
  ]) {
    for (final MapEntry(key: name, value: chart) in _charts(month).entries) {
      testWidgets('$name labels ${locale.languageCode} ${month.month}/1 '
          '"$first"', (t) async {
        await _pump(t, locale, chart);
        expect(find.text(first), findsOneWidget);
        expect(find.text(last), findsOneWidget);
      });
    }
  }

  testWidgets('an action bar with a composed act needs no words', (t) async {
    await _pump(
      t,
      const Locale('en'),
      LedgerActionBar(
        summary: const Text('\$12.00'),
        action: LedgerButton(const Text('Pay'), onPressed: () {}),
      ),
    );
    expect(find.text('Pay'), findsOneWidget);
  });

  test('an action bar with neither words nor a composed act fails', () {
    expect(() => LedgerActionBar(onTap: () {}), throwsAssertionError);
  });
}
