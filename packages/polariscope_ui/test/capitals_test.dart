// Words and initials in capitals follow the app's language (a Turkish i keeps
// its dot, Greek capitals drop their accents), and a screen reader hears the
// words as written.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

const _cases = [
  (Locale('tr'), 'Bilgi', 'BİLGİ', 'iı', 'İI'),
  (Locale('el'), 'Κράτηση', 'ΚΡΑΤΗΣΗ', 'άί', 'ΑΙ'),
];

void main() {
  for (final (locale, words, capitals, letters, initials) in _cases) {
    testWidgets('words and initials in ${locale.languageCode} capitals', (
      tester,
    ) async {
      await tester.pumpWidget(
        PolariscopeApp(
          locale: locale,
          supportedLocales: [locale],
          home: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeSectionHeader(words),
              PolariscopeAvatar(initials: letters, semanticLabel: 'Ada'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(capitals), findsOneWidget);
      expect(find.text(initials), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(capitals)), findsNothing);
      expect(find.bySemanticsLabel(words), findsOneWidget);
    });
  }
}
