// Initials in capitals follow the app's language: a Turkish i keeps its dot,
// Greek capitals drop their accents, each initial on its own.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:flutter_test/flutter_test.dart';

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
      home: ExpressiveTheme(
        data: ExpressiveThemeData.baseline(),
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
          children: [ExpressiveAvatar(name: name)],
        ),
      );
      expect(find.text(initials), findsOneWidget);
    });
  }
}
