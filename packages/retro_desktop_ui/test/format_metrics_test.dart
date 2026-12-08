import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

void main() {
  for (final (locale, number, integer, month, date, percent) in [
    (
      const Locale('en'),
      '1,234.5',
      '07',
      'November 2026',
      'Saturday, November 7, 2026',
      '42%',
    ),
    (
      const Locale('de'),
      '1.234,5',
      '07',
      'November 2026',
      'Samstag, 7. November 2026',
      matches(RegExp(r'^42\s%$')),
    ),
    (const Locale('ar'), '١٬٢٣٤٫٥', '٠٧', 'نوفمبر ٢٠٢٦', null, null),
  ]) {
    testWidgets("formats in the reader's language: ${locale.languageCode}", (
      tester,
    ) async {
      late BuildContext at;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          locale: locale,
          supportedLocales: RawWidgetsLocalizations.supportedLocales,
          localizationsDelegates: const [RawWidgetsLocalizations.delegate],
          builder: (context, _) => Builder(
            builder: (context) {
              at = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final day = DateTime(2026, 11, 7);
      expect(RetroDesktopFormat.number(at, 1234.5), number);
      expect(RetroDesktopFormat.integer(at, 7, digits: 2), integer);
      expect(RetroDesktopFormat.monthYear(at, day), month);
      if (date != null) expect(RetroDesktopFormat.date(at, day), date);
      if (percent != null) expect(RetroDesktopFormat.percent(at, .42), percent);
      expect(
        RetroDesktopFormat.mediumDate(at, day),
        RawWidgetsLocalizations.forLocale(locale).formatMediumDate(day),
      );
    });
  }
  testWidgets('chrome minimum follows the host platform', (tester) async {
    late double minimum;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        builder: (context, child) => RetroDesktopTheme(
          data: RetroDesktopThemeData.classic(Brightness.light),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            minimum = RetroDesktopChromeMetrics.targetOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final touch = [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.fuchsia,
    ].contains(defaultTargetPlatform);
    // ui_core's touch floor under a finger; the desk's reach, as tall, under a pointer.
    expect(minimum, touch ? RawTapTargets.fallback.touch.height : 40);
  }, variant: TargetPlatformVariant.all());
}
