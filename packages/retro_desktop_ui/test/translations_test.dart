// Retro Desktop in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<RetroDesktopLocalizations> _in(
  WidgetTester tester,
  Locale locale,
) async {
  late RetroDesktopLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = RetroDesktopLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/retro_desktop/localizations.dart',
    english: {'RetroDesktopLocalizations', 'RetroDesktopLocalizationsEn'},
    translated: {'_WidgetWords'},
    texts: retroDesktopTexts,
    // In English too, they are ui_core's or a format.
    stayEnglish: {'localeName', 'weekdays'},
  );

  testOneTextChanged<RetroDesktopLocalizations>(
    source: 'lib/src/retro_desktop/localizations.dart',
    english: {'RetroDesktopLocalizations', 'RetroDesktopLocalizationsEn'},
    translated: {'_WidgetWords'},
    app: _AppTexts.new,
    of: RetroDesktopLocalizations.of,
    texts: {
      'noData': (t) => t.noData,
      'earlierTabs': (t) => t.earlierTabs,
      'priorityLabel': (t) => t.priorityLabel(2),
      'cut': (t) => t.cut,
      'formatDate': (t) => t.formatDate(DateTime(2026, 11, 9)),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.earlierTabs, 'Vorherige Tabs');
    expect(words.priorityLabel(2), 'Priorität: 2');
    expect(words.dropFiles, 'Dateien hier ablegen');
    // Italian writes it as ui_core's English does.
    words = await _in(tester, const Locale('it'));
    expect(words.period, 'AM/PM');
    words = await _in(tester, const Locale('en'));
    expect(words.period, 'AM or PM');
    expect(words.earlierTabs, 'Earlier tabs');
    expect(words.priorityLabel(2), 'Priority 2');
  });
}

/// An app's own words for one text.
class _AppTexts extends RetroDesktopLocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get noData => 'No files yet';
}
