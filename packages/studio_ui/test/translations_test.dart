// Studio in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<StudioLocalizations> _in(WidgetTester tester, Locale locale) async {
  late StudioLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = StudioLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/studio/words.dart',
    english: {'StudioLocalizations', 'DefaultStudioLocalizations'},
    translated: {'_StudioLocalizationsShared'},
  );

  testOneTextChanged<StudioLocalizations>(
    source: 'lib/src/studio/words.dart',
    english: {'StudioLocalizations', 'DefaultStudioLocalizations'},
    translated: {'_StudioLocalizationsShared'},
    app: _AppTexts.new,
    of: StudioLocalizations.of,
    texts: {
      'dataTableEmptyLabel': (t) => t.dataTableEmptyLabel,
      'cancelLabel': (t) => t.cancelLabel,
      'rowCount': (t) => t.rowCount(3),
      'stepOf': (t) => t.stepOf(2, 4),
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.rowCount(3), '3 Zeilen');
    expect(words.stepperDecreaseLabel, 'Verringern');
    words = await _in(tester, const Locale('en'));
    expect(words.rowCount(1), '1 row');
    expect(words.stepperDecreaseLabel, 'Fewer');
  });
}

/// An app's own words for one text.
class _AppTexts extends DefaultStudioLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get dataTableEmptyLabel => 'No files yet';
}
