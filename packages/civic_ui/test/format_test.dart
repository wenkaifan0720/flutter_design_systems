// Civic's words for dates, times, sums and counts: the plain shapes a
// public service prints, in the app's language. In English, Civic's house
// style ("9am to 5pm", "midday"); in another language, its digits and its
// time.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A context under [locale]'s words, on the device's 12-hour clock unless
// [twentyFour].
Future<BuildContext> _under(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool twentyFour = false,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(alwaysUse24HourFormat: twentyFour),
      child: Localizations(
        locale: locale,
        delegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return context;
}

void main() {
  testWidgets('a time drops its zero minutes and names midday and midnight', (
    tester,
  ) async {
    final context = await _under(tester);
    String twelve(int h, [int m = 0]) => CivicFormat.clock(
      context,
      DateTime(2026, 1, 1, h, m),
      twentyFourHour: false,
    );
    expect(twelve(9), '9am');
    expect(twelve(17, 30), '5:30pm');
    expect(twelve(12), 'midday');
    expect(twelve(0), 'midnight');
    expect(twelve(12, 15), '12:15pm');
    expect(twelve(0, 5), '12:05am');
    expect(
      CivicFormat.clock(
        context,
        DateTime(2026, 1, 1, 9, 5),
        twentyFourHour: true,
      ),
      '09:05',
    );
    expect(
      CivicFormat.clockRange(
        context,
        DateTime(2026, 1, 1, 9),
        DateTime(2026, 1, 1, 17),
        twentyFourHour: false,
      ),
      '9am to 5pm',
    );
  });

  testWidgets("a time follows the device's 24-hour setting", (tester) async {
    final at = DateTime(2026, 1, 1, 17, 30);
    expect(CivicFormat.time(await _under(tester), at), '5:30pm');
    expect(
      CivicFormat.time(await _under(tester, twentyFour: true), at),
      '17:30',
    );
  });

  testWidgets('in another language a time is that language\'s', (tester) async {
    final context = await _under(tester, locale: const Locale('fr'));
    final at = DateTime(2026, 1, 1, 17, 30);
    expect(CivicFormat.clock(context, at, twentyFourHour: true), '17:30');
    expect(
      CivicFormat.clockRange(
        context,
        DateTime(2026, 1, 1, 9),
        at,
        twentyFourHour: true,
      ),
      '09:00 – 17:30',
    );
  });

  testWidgets('a sum drops zero cents unless asked to keep them', (
    tester,
  ) async {
    final context = await _under(tester);
    expect(CivicFormat.money(context, 6000, symbol: '€'), '€60');
    expect(CivicFormat.money(context, 6250, symbol: '€'), '€62.50');
    expect(
      CivicFormat.money(context, 6000, symbol: '€', cents: true),
      '€60.00',
    );
    expect(CivicFormat.money(context, -1200, symbol: '€'), '-€12');
    expect(CivicFormat.money(context, 123456700, symbol: '€'), '€1,234,567');
  });

  testWidgets('counts and plurals', (tester) async {
    final context = await _under(tester);
    expect(CivicFormat.count(context, 1240), '1,240');
    expect(CivicFormat.plural(context, 1, 'permit', 'permits'), '1 permit');
    expect(CivicFormat.plural(context, 3, 'permit', 'permits'), '3 permits');
    expect(CivicFormat.plural(context, 2, 'person', 'people'), '2 people');
    expect(CivicFormat.month(context, DateTime(2026, 11, 3)), 'November');
  });

  testWidgets("sums and counts are in the reader's digits", (tester) async {
    final ar = await _under(tester, locale: const Locale('ar'));
    expect(CivicFormat.count(ar, 1240), isNot(contains('1')));
    expect(CivicFormat.money(ar, 6250, symbol: '€'), '€٦٢٫٥٠');
    final fr = await _under(tester, locale: const Locale('fr'));
    expect(CivicFormat.money(fr, 6250, symbol: '€'), '€62,50');
  });

  test('the chrome reads its sizes from the measures', () {
    expect(CivicTopBar.height, CivicChromeMetrics.topBar);
    expect(CivicTopBar.ruleHeight, CivicChromeMetrics.topBarRule);
    expect(CivicNavigationBar.height, CivicChromeMetrics.navigationBar);
    expect(CivicChromeMetrics.sideNavigation, CivicLayout.sideNavigationWidth);
  });
}
