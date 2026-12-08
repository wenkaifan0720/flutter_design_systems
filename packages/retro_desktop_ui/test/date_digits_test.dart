// The days of a date picker and of a calendar are in the app's digits: in an Arabic app, Arabic-Indic, as ui_core's
// calendar writes them (RawCalendarDayDetails.label).
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets(
    'in Arabic a date picker\'s month, weekdays and days are in ui_core\'s words and digits',
    (tester) async {
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: retroDesktopPages,
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            RetroDesktopLocalizations.delegate,
            RawWidgetsLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          builder: (context, app) =>
              RetroDesktopHost(brightness: Brightness.light, child: app!),
          home: Center(
            child: RetroDesktopDatePicker(
              value: DateTime(2026, 11, 20),
              today: DateTime(2026, 11, 20),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('١٢'), findsOneWidget);
      expect(find.text('12'), findsNothing);
      // The month's head and the weekdays in the same words as the days.
      final names = RawWidgetsLocalizations.forLocale(const Locale('ar'));
      expect(
        find.text(names.formatMonthYear(DateTime(2026, 11))),
        findsOneWidget,
      );
      expect(
        find.text(names.formatShortWeekday(DateTime.monday)),
        findsOneWidget,
      );
    },
  );

  testWidgets('in Arabic a calendar\'s days read in Arabic-Indic digits', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          RetroDesktopLocalizations.delegate,
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: (context, app) =>
            RetroDesktopHost(brightness: Brightness.light, child: app!),
        home: Center(
          child: RetroDesktopCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            value: DateTime(2026, 11, 20),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('١٢'), findsOneWidget);
    expect(find.text('12'), findsNothing);
  });
}
