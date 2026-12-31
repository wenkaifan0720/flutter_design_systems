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

  testOneTextChanged<ComicLocalizations>(
    source: 'lib/src/comic/localizations.dart',
    english: {'ComicLocalizations', 'ComicLocalizationsEn'},
    translated: {'_ComicLocalizationsShared'},
    app: _AppTexts.new,
    of: ComicLocalizations.of,
    texts: {
      'tryAgain': (t) => t.tryAgain,
      'average': (t) => t.average,
      'removeFile': (t) => t.removeFile('Plan.pdf'),
      'send': (t) => t.send,
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.average, 'Durchschnitt');
    expect(words.removeFile('Plan.pdf'), 'Plan.pdf entfernen');
    expect(words.rangeFrom('Preis'), 'Preis, Minimum');
    expect(words.rating(3, 5), '3 von 5');
    expect(words.rate(3, 5), 'Mit 3 von 5 bewerten');
    words = await _in(tester, const Locale('en'));
    expect(words.average, 'Average');
    expect(words.rangeFrom('Price'), 'Price, from');
  });
}

/// An app's own words for one text.
class _AppTexts extends ComicLocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}
