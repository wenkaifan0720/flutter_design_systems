// Terminal in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:terminal_ui/src/terminal/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<TermLocalizations> _in(WidgetTester tester, Locale locale) async {
  late TermLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = TermLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/terminal/localizations.dart',
    english: {'DefaultTermLocalizations'},
    translated: {'_SharedTermLocalizations'},
    texts: termTexts,
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.breadcrumbLabel, 'Pfad');
    words = await _in(tester, const Locale('en'));
    expect(words.breadcrumbLabel, 'path');
  });
}
