/// Keycap's figures in the reader's digits and its chrome words in the
/// reader's language: a badge's count, a progress bar's share, a skeleton's
/// and a one-time code field's names, a date picker's hint, a carousel's
/// keys.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:keycap_ui/keycap_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('de'),
  bool settle = true,
}) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, page) =>
          KeycapTheme(data: KeycapThemeData.of(Brightness.light), child: page!),
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 358, child: child),
      ),
    ),
  );
  // A skeleton shimmers as long as it shows: pump a frame, not a settle.
  settle
      ? await tester.pumpAndSettle()
      : await tester.pump(const Duration(milliseconds: 100));
}

RawWidgetsLocalizations _words(WidgetTester tester, Type of) =>
    RawWidgetsLocalizations.of(tester.element(find.byType(of)));

void main() {
  testWidgets("a badge counts in the reader's digits", (tester) async {
    await _pump(
      tester,
      const KeycapBadge(count: 5),
      locale: const Locale('ar'),
    );
    final five = _words(tester, KeycapBadge).formatDecimal(5);
    expect(five, isNot('5'));
    expect(find.text(five), findsOneWidget);
  });

  testWidgets("a progress bar's share is said as the reader says one", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const KeycapProgressBar(value: 0.6, semanticLabel: 'Hochladen'),
    );
    final share = _words(tester, KeycapProgressBar).formatPercent(0.6);
    expect(share, isNot('60%'));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Hochladen')).value,
      share,
    );
    semantics.dispose();
  });

  testWidgets("a skeleton and a one-time code field take ui_core's words", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [KeycapSkeleton(width: 120), KeycapOtpField()],
      ),
      settle: false,
    );
    final words = _words(tester, KeycapOtpField);
    expect(words.oneTimeCodeLabel, isNot('One-time code'));
    expect(find.bySemanticsLabel(words.oneTimeCodeLabel), findsWidgets);
    semantics.dispose();
  });

  testWidgets("an empty date picker says ui_core's word, Keycap's in "
      'English', (tester) async {
    Widget picker() => KeycapDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    );
    await _pump(tester, picker());
    expect(
      find.text(_words(tester, KeycapDatePicker).datePickerHelpText),
      findsOneWidget,
    );
    await _pump(tester, picker(), locale: const Locale('en'));
    expect(find.text('Choose a day'), findsOneWidget);
  });
}
