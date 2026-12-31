// Appliance in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';
import 'package:appliance_ui/src/appliance/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<ApplianceLocalizations> _in(WidgetTester tester, Locale locale) async {
  late ApplianceLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = ApplianceLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/appliance/localizations.dart',
    english: {'ApplianceLocalizations'},
    translated: {'_ApplianceLocalizationsShared'},
    texts: applianceTexts,
  );

  testOneTextChanged<ApplianceLocalizations>(
    source: 'lib/src/appliance/localizations.dart',
    english: {'ApplianceLocalizations'},
    translated: {'_ApplianceLocalizationsShared'},
    app: _AppTexts.new,
    of: ApplianceLocalizations.of,
    texts: {
      'chooseFileLabel': (t) => t.chooseFileLabel,
      'passwordLabel': (t) => t.passwordLabel,
      'totalLabel': (t) => t.totalLabel,
      'stepLabel': (t) => t.stepLabel('Tassen', up: true),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.totalLabel, 'Gesamt');
    expect(words.passwordLabel, 'Passwort');
    expect(words.stepLabel('Tassen', up: true), 'Tassen erhöhen');
    words = await _in(tester, const Locale('en'));
    expect(words.totalLabel, 'Total');
    expect(words.stepLabel('cups', up: false), 'Fewer cups');
  });
}

/// An app's own words for one text.
class _AppTexts extends ApplianceLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get chooseFileLabel => 'Browse';
}
