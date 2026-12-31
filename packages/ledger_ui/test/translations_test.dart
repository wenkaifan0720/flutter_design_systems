// Ledger in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ledger_ui/src/ledger/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<LedgerLocalizations> _in(WidgetTester tester, Locale locale) async {
  late LedgerLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = LedgerLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/ledger/localizations.dart',
    english: {'LedgerLocalizations'},
    translated: {'_LedgerLocalizationsShared'},
    texts: ledgerTexts,
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.pending, 'Vorgemerkt');
    expect(words.lower('Menge'), 'Menge verringern');
    expect(words.nightsLabel(1), '1 Nacht');
    expect(words.homeLabel('Quill'), 'Quill, Startseite');
    words = await _in(tester, const Locale('en'));
    expect(words.nightsLabel(1), '1 nights');
    expect(words.pending, 'Pending');
  });
}
