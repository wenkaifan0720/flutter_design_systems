// Brutalism in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<BrutalLocalizations> _in(WidgetTester tester, Locale locale) async {
  late BrutalLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = BrutalLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/brutal/localizations.dart',
    english: {'BrutalLocalizations'},
    translated: {'_BrutalLocalizationsShared'},
  );

  testOneTextChanged<BrutalLocalizations>(
    source: 'lib/src/brutal/localizations.dart',
    english: {'BrutalLocalizations'},
    translated: {'_BrutalLocalizationsShared'},
    app: _AppTexts.new,
    of: BrutalLocalizations.of,
    texts: {
      'chooseFileLabel': (t) => t.chooseFileLabel,
      'newActionTooltip': (t) => t.newActionTooltip,
      'rowCount': (t) => t.rowCount(3),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.rowCount(1), '1 Zeile');
    expect(words.rowCount(3), '3 Zeilen');
    expect(words.newActionTooltip, 'Erstellen');
    words = await _in(tester, const Locale('en'));
    expect(words.rowCount(3), '3 rows');
    expect(words.newActionTooltip, 'New');
  });
}

/// An app's own words for one text.
class _AppTexts extends BrutalLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}
