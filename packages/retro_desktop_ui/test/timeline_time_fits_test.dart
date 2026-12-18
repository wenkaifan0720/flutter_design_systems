// Retro Desktop's timeline at a phone's 390 in Arabic at twice the text: an entry's time
// stands at the end of its title's line while the title keeps room for its
// longest word, and drops under the title when it doesn't, so nothing
// overflows. In English at the usual size it still stands beside the title.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// Shows [part] on a page [width] wide, in [locale], its words at [text] times their size.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  double width = 390,
  double text = 2,
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    RetroDesktopApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('de')],
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: part,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

RetroDesktopTimeline _timeline(String title, String time) =>
    RetroDesktopTimeline(
      entries: [
        RetroDesktopTimelineEntry(title, time: time, done: true),
        const RetroDesktopTimelineEntry('Packed', current: true),
      ],
    );

void main() {
  testWidgets('a long time drops under its title at 390, Arabic, 200%', (
    tester,
  ) async {
    await _show(tester, _timeline('أُنشئ', 'الاثنين ٠٩:٤٠ صباحًا'));
    expect(tester.takeException(), isNull);
    const DesignOverflowCheck(label: 'Retro Desktop')
        .check(tester.element(find.byType(RetroDesktopTimeline)))
        .verify();
    final title = tester.getRect(find.text('أُنشئ'));
    final time = tester.getRect(find.text('الاثنين ٠٩:٤٠ صباحًا'));
    expect(time.top, greaterThanOrEqualTo(title.bottom));
    // Under the title, at its start: the right, right to left.
    expect(time.right, moreOrLessEquals(title.right, epsilon: 1));
  });

  testWidgets('a short time stays beside its title in English', (tester) async {
    await _show(
      tester,
      _timeline('Created', '9:40'),
      text: 1,
      locale: const Locale('en'),
    );
    expect(tester.takeException(), isNull);
    final title = tester.getRect(find.text('Created'));
    final time = tester.getRect(find.text('9:40'));
    expect(time.left, greaterThanOrEqualTo(title.right));
    expect(time.top, lessThan(title.bottom));
  });
}
