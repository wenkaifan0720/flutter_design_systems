// A calendar caps its day numbers by the widest of them, measured once for the
// whole month and kept. On the web, the font for numbers the look doesn't bundle
// (Arabic's, Bengali's) arrives after the first frame: the month measures them
// again in it, rather than holding them to the first font's width.
@Tags(['alone'])
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

// The measure is kept by locale: the same numbers in another English are
// measured on their own.
Widget _page(String country) => WidgetsApp(
  key: UniqueKey(),
  color: const Color(0xFF000000),
  locale: Locale('en', country),
  supportedLocales: [Locale('en', country)],
  builder: (context, _) => MediaQuery.withClampedTextScaling(
    minScaleFactor: 2,
    maxScaleFactor: 2,
    child: RetroDesktopTheme(
      data: RetroDesktopThemeData.classic(),
      child: Center(
        child: SizedBox(
          width: 320,
          child: RetroDesktopCalendar(
            value: DateTime(2026, 12, 9),
            firstDate: DateTime(2026, 12),
            lastDate: DateTime(2026, 12, 31),
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  ),
);

// The numbers as they stand on the page, once their cells have shrunk them.
List<Size> _numbers(WidgetTester tester) => [
  for (var day = 10; day <= 28; day++)
    tester.getRect(find.text('$day').first).size,
];

void main() {
  testWidgets('the day numbers take their size in a font that arrives late', (
    tester,
  ) async {
    await tester.pumpWidget(_page('US'));
    await tester.pumpAndSettle();
    final early = _numbers(tester);

    await tester.runAsync(retroDesktopLoadFonts);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.system.name,
      SystemChannels.system.codec.encodeMessage(<String, Object?>{
        'type': 'fontsChange',
      }),
      (_) {},
    );
    await tester.pumpAndSettle();
    final late = _numbers(tester);
    expect(late, isNot(early), reason: 'the new font has other widths');

    await tester.pumpWidget(_page('GB'));
    await tester.pumpAndSettle();
    expect(late, _numbers(tester), reason: 'as a fresh measure');
  });
}
