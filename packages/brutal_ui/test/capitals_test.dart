// Legends in capitals follow the app's language (a Turkish i keeps its dot,
// Greek capitals drop their accents), and a screen reader hears the words as
// written.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _cases = [
  (Locale('tr'), 'Bilgi', 'BİLGİ', 'ılgaz işık', 'Iİ'),
  (Locale('el'), 'Κράτηση', 'ΚΡΑΤΗΣΗ', 'Άννα Ίριδα', 'ΑΙ'),
];

Future<void> _show(WidgetTester tester, Locale locale, Widget child) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(1200, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: BrutalTheme(
        data: BrutalThemeData.light(),
        child: SingleChildScrollView(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (locale, words, capitals, name, initials) in _cases) {
    testWidgets('legends and initials in ${locale.languageCode} capitals', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        locale,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BrutalTag(Text(words)),
            BrutalStat(label: words, value: '12'),
            BrutalSectionHeader(Text(words)),
            BrutalTable(
              columns: [BrutalTableColumn(words)],
              rows: const [
                ['12'],
              ],
            ),
            BrutalDescriptionList(
              entries: [BrutalDescription(Text(words), const Text('12'))],
            ),
            BrutalTimeline(
              entries: [
                BrutalTimelineEntry(title: const Text('12'), time: Text(words)),
              ],
            ),
            BrutalAvatar(name: name),
          ],
        ),
      );
      expect(find.text(capitals), findsNWidgets(6));
      expect(find.text(initials), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(capitals)), findsNothing);
      expect(find.bySemanticsLabel(RegExp(words)), findsWidgets);
      semantics.dispose();
    });
  }
}
