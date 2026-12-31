// Comic in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:comic_ui/comic_ui.dart';
import 'package:comic_ui/src/comic/internal/texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<ComicLocalizations> _in(WidgetTester tester, Locale locale) async {
  late ComicLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = ComicLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/comic/localizations.dart',
    english: {'ComicLocalizations', 'ComicLocalizationsEn'},
    translated: {'_ComicLocalizationsShared'},
    texts: comicTexts,
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.average, 'Durchschnitt');
    expect(words.removeFile('Plan.pdf'), 'Plan.pdf entfernen');
    expect(words.rangeFrom('Preis'), 'Preis, Minimum');
    words = await _in(tester, const Locale('en'));
    expect(words.average, 'Average');
    expect(words.rangeFrom('Price'), 'Price, from');
  });
}
