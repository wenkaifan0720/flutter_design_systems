// Frosted in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<FrostedLocalizations> _in(WidgetTester tester, Locale locale) async {
  late FrostedLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = FrostedLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/frosted/localizations.dart',
    english: {'FrostedLocalizations', 'FrostedLocalizationsEn'},
    translated: {'_FrostedLocalizationsShared'},
    texts: frostedTexts,
  );

  testOneTextChanged<FrostedLocalizations>(
    source: 'lib/src/frosted/localizations.dart',
    english: {'FrostedLocalizations', 'FrostedLocalizationsEn'},
    translated: {'_FrostedLocalizationsShared'},
    app: _AppTexts.new,
    of: FrostedLocalizations.of,
    texts: {
      'tryAgain': (t) => t.tryAgain,
      'quickActions': (t) => t.quickActions,
      'partOf': (t) => t.partOf('40', '90'),
      'monthName': (t) => t.monthName(10),
      'time': (t) => t.time(9, 5),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.quickActions, 'Schnellaktionen');
    expect(words.partOf('40 €', '90 €'), '40 € von 90 €');
    expect(words.removeFile('Plan.pdf'), 'Plan.pdf entfernen');
    expect(words.monthName(10), 'Oktober');
    words = await _in(tester, const Locale('en'));
    expect(words.quickActions, 'Quick actions');
    expect(words.removeFile('Plan.pdf'), 'Remove Plan.pdf');
    expect(words.time(9, 5), '9:05 AM');
  });
}

/// An app's own words for one text.
class _AppTexts extends FrostedLocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}
