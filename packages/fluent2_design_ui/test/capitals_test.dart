// Initials in capitals follow the app's language: a Turkish i keeps its dot,
// Greek capitals drop their accents, each initial on its own.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
      home: Fluent2Theme(
        data: Fluent2ThemeData.lapis(),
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
          children: [Fluent2Avatar(name: name)],
        ),
      );
      expect(find.text(initials), findsOneWidget);
    });
  }
}
