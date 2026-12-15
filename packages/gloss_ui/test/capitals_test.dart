// Initials in capitals follow the app's language: a Turkish i keeps its dot,
// Greek capitals drop their accents, each initial on its own.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _cases = [
  (Locale('tr'), 'işık ılgaz', 'İI'),
  (Locale('el'), 'Άννα Ίριδα', 'ΑΙ'),
];

Future<void> _show(WidgetTester tester, Locale locale, Widget child) async {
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
      home: GlossTheme(
        data: GlossThemeData.light(),
        child: Center(child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (locale, name, initials) in _cases) {
    testWidgets('initials in ${locale.languageCode} capitals', (tester) async {
      await _show(
        tester,
        locale,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossAvatar(name: name),
            SizedBox(width: 80, child: GlossBrand(name.split(' ').first)),
          ],
        ),
      );
      expect(find.text(initials), findsOneWidget);
      expect(find.text(initials.characters.first), findsOneWidget);
    });
  }
}
