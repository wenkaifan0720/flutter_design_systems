// Words and initials in capitals follow the app's language (a Turkish i keeps
// its dot, Greek capitals drop their accents), and a screen reader hears the
// words as written.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

const _cases = [
  (Locale('tr'), 'Bilgi', 'BİLGİ', 'işık ılgaz', 'İI'),
  (Locale('el'), 'Κράτηση', 'ΚΡΑΤΗΣΗ', 'Άννα Ίριδα', 'ΑΙ'),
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
      home: FrostedTheme(
        data: FrostedThemeData.opal(),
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
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        locale,
        Column(
          children: [
            FrostedAvatarGroup([name]),
            FrostedMonogram(name),
            SizedBox(
              width: 360,
              child: FrostedSwipeActions(
                initiallyOpen: true,
                trailing: [
                  FrostedSwipeAction(
                    label: Text(words),
                    icon: const SizedBox.square(dimension: 20),
                    onPressed: () {},
                  ),
                ],
                child: const SizedBox(height: 64),
              ),
            ),
          ],
        ),
      );
      expect(find.text(initials), findsNWidgets(2));
      expect(find.text(capitals), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(capitals)), findsNothing);
      semantics.dispose();
    });
  }
}
