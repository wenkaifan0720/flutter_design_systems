/// At large text a month too long for its line takes a second one, and the
/// header grows with it: the weekdays stand under the year, not over it.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets('a long month at 200% text stands whole over the weekdays', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xff000000),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: ExpressiveHost(
            theme: ExpressiveThemeData.baseline(Brightness.light),
            brightness: Brightness.light,
            child: child!,
          ),
        ),
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            // The test's letters are as wide as they are high, and no word is
            // cut: the longest one fits here.
            width: 480,
            child: ExpressiveCalendar(
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              value: DateTime(2026, 9, 12),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final month = find.text('septiembre de 2026');
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(of: month, matching: find.byType(RichText)),
    );
    final needed = words.getMaxIntrinsicHeight(words.size.width);
    expect(needed, greaterThan(56), reason: 'the month needs a second line');
    expect(words.size.height, moreOrLessEquals(needed));
    expect(
      tester.getRect(month).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('L').first).top),
      reason: 'the weekdays stand under the whole month',
    );
  });
}
