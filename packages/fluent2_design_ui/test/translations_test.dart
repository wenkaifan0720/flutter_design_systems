// Fluent 2 in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/internal/texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<Fluent2Localizations> _in(WidgetTester tester, Locale locale) async {
  late Fluent2Localizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = Fluent2Localizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/fluent2_design/localizations.dart',
    english: {'Fluent2Localizations', 'Fluent2LocalizationsEn'},
    translated: {'_Fluent2LocalizationsShared'},
    texts: fluent2Texts,
    // In English too, they are ui_core's or a format.
    stayEnglish: {'hour', 'minute', 'am', 'pm', 'weekdaysShort'},
  );

  testOneTextChanged<Fluent2Localizations>(
    source: 'lib/src/fluent2_design/localizations.dart',
    english: {'Fluent2Localizations', 'Fluent2LocalizationsEn'},
    translated: {'_Fluent2LocalizationsShared'},
    app: _AppTexts.new,
    of: Fluent2Localizations.of,
    texts: {
      'typeAMessage': (t) => t.typeAMessage,
      'opensMenu': (t) => t.opensMenu,
      'sortBy': (t) => t.sortBy('Name'),
      'fullDate': (t) => t.fullDate(DateTime(2026, 11, 9)),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.opensMenu, 'Öffnet ein Menü');
    expect(words.sortBy('Name'), 'Nach Name sortieren');
    expect(words.presenceBusy, 'beschäftigt');
    expect(words.currentPage('Start'), 'Start, Aktuelle Seite');
    words = await _in(tester, const Locale('en'));
    expect(words.opensMenu, 'Opens a menu');
    expect(words.sortBy('Name'), 'Sort by Name');
  });
}

/// An app's own words for one text.
class _AppTexts extends Fluent2LocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get typeAMessage => 'Write to the team';
}
