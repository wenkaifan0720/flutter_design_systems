// Civic in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<CivicLocalizations> _in(WidgetTester tester, Locale locale) async {
  late CivicLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = CivicLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/civic/localizations.dart',
    english: {'CivicLocalizations'},
    translated: {'_CivicLocalizationsShared'},
    texts: civicTexts,
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.showAllSectionsLabel, 'Alle Abschnitte anzeigen');
    expect(words.characterCount(12, 200), startsWith('Noch 12'));
    expect(words.characterCount(-3, 200), 'Zeichen zu viel: 3');
    words = await _in(tester, const Locale('en'));
    expect(words.showAllSectionsLabel, 'Show all sections');
  });
}
