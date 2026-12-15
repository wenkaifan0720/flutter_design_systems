// Words and initials in capitals follow the app's language (a Turkish i keeps
// its dot, Greek capitals drop their accents), and a screen reader hears the
// words as written.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _cases = [
  (Locale('tr'), 'Bilgi', 'BİLGİ', 'işık ılgaz', 'İI'),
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
      home: LacquerTheme(
        data: LacquerThemeData.light(),
        child: SingleChildScrollView(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (locale, words, capitals, name, initials) in _cases) {
    testWidgets('words and initials in ${locale.languageCode} capitals', (
      tester,
    ) async {
      await _show(
        tester,
        locale,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LacquerButton(onPressed: () {}, child: Text(words)),
            LacquerSectionHeader(Text(words)),
            LacquerTable(
              columns: [LacquerTableColumn(Text(words))],
              rows: const [
                [Text('12')],
              ],
            ),
            LacquerDescriptionList(
              entries: [LacquerDescription(Text(words), const Text('12'))],
            ),
            LacquerAvatar(name: name),
          ],
        ),
      );
      expect(find.text(capitals), findsNWidgets(4));
      expect(find.text(initials), findsNWidgets(1));
      expect(find.bySemanticsLabel(RegExp(capitals)), findsNothing);
      expect(find.bySemanticsLabel(RegExp(words)), findsWidgets);
    });
  }
}
