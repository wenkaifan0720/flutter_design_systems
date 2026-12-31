// Keycap in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<KeycapLocalizations> _in(WidgetTester tester, Locale locale) async {
  late KeycapLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = KeycapLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/keycap/localizations.dart',
    english: {'KeycapLocalizations'},
    translated: {'_KeycapLocalizationsShared'},
  );

  testOneTextChanged<KeycapLocalizations>(
    source: 'lib/src/keycap/localizations.dart',
    english: {'KeycapLocalizations'},
    translated: {'_KeycapLocalizationsShared'},
    app: _AppTexts.new,
    of: KeycapLocalizations.of,
    texts: {
      'chooseFileLabel': (t) => t.chooseFileLabel,
      'doneLabel': (t) => t.doneLabel,
      'selectRowLabel': (t) => t.selectRowLabel('Basil')!,
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.doneLabel, 'Fertig');
    expect(words.selectRowLabel('Basilikum'), 'Basilikum auswählen');
    expect(words.selectRowLabel(null), 'Zeile auswählen');
    words = await _in(tester, const Locale('en'));
    expect(words.doneLabel, 'done');
    expect(words.selectRowLabel('Basil'), 'Select Basil');
  });
}

/// An app's own words for one text.
class _AppTexts extends KeycapLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}
