// Neumorphism in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<NeumorphicLocalizations> _in(WidgetTester tester, Locale locale) async {
  late NeumorphicLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = NeumorphicLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/neumorphism/localizations.dart',
    english: {'NeumorphicLocalizations', 'NeumorphicLocalizationsEn'},
    translated: {'_FallbackLocalizations', '_TranslatedLocalizations'},
    texts: neumorphicTexts,
    // In English too, they are ui_core's or a format.
    stayEnglish: {'localeName'},
  );

  testOneTextChanged<NeumorphicLocalizations>(
    source: 'lib/src/neumorphism/localizations.dart',
    english: {'NeumorphicLocalizations', 'NeumorphicLocalizationsEn'},
    translated: {'_FallbackLocalizations', '_TranslatedLocalizations'},
    app: _AppTexts.new,
    of: NeumorphicLocalizations.of,
    texts: {
      'nothingToShow': (t) => t.nothingToShow,
      'forecast': (t) => t.forecast,
      'stepOf': (t) => t.stepOf(2, 4),
      'cut': (t) => t.cut,
      'formatFullDate': (t) => t.formatFullDate(DateTime(2026, 11, 9)),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.forecast, 'Prognose');
    expect(words.nights(1), '1 Nacht');
    expect(words.select('Tinte'), 'Tinte auswählen');
    expect(words.stepOf(2, 4), 'Schritt 2 von 4');
    words = await _in(tester, const Locale('en'));
    expect(words.forecast, 'Forecast');
    expect(words.startDate, 'Start');
  });
}

/// An app's own words for one text.
class _AppTexts extends NeumorphicLocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get nothingToShow => 'No steps yet';
}
