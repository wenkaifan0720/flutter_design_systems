// Gloss in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<GlossLocalizations> _in(WidgetTester tester, Locale locale) async {
  late GlossLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = GlossLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/gloss/localizations.dart',
    english: {'GlossLocalizations'},
    translated: {'_GlossLocalizationsShared'},
  );

  testOneTextChanged<GlossLocalizations>(
    source: 'lib/src/gloss/localizations.dart',
    english: {'GlossLocalizations'},
    translated: {'_GlossLocalizationsShared'},
    app: _AppTexts.new,
    of: GlossLocalizations.of,
    texts: {'chooseFilesLabel': (t) => t.chooseFilesLabel},
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.chooseFilesLabel, 'Dateien auswählen');
    words = await _in(tester, const Locale('en'));
    expect(words.chooseFilesLabel, 'Choose files');
  });
}

/// An app's own words for one text.
class _AppTexts extends GlossLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFilesLabel => 'Browse';
}
