// Clay in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<ClayLocalizations> _in(WidgetTester tester, Locale locale) async {
  late ClayLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = ClayLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/clay/localizations.dart',
    english: {'ClayLocalizations'},
    translated: {'_ClayLocalizationsShared'},
  );

  testOneTextChanged<ClayLocalizations>(
    source: 'lib/src/clay/localizations.dart',
    english: {'ClayLocalizations'},
    translated: {'_ClayLocalizationsShared'},
    app: _AppTexts.new,
    of: ClayLocalizations.of,
    texts: {
      'chooseFilesLabel': (t) => t.chooseFilesLabel,
      'newActionLabel': (t) => t.newActionLabel,
      'newCount': (t) => t.newCount(3),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.newActionLabel, 'Erstellen');
    expect(words.newCount(3), '3 neu');
    words = await _in(tester, const Locale('en'));
    expect(words.newActionLabel, 'New');
  });
}

/// An app's own words for one text.
class _AppTexts extends ClayLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFilesLabel => 'Browse';
}
