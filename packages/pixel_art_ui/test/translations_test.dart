// Pixel Art in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<PixelLocalizations> _in(WidgetTester tester, Locale locale) async {
  late PixelLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = PixelLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/parts/localizations.dart',
    english: {'PixelLocalizations'},
    translated: {'_PixelLocalizationsShared'},
  );

  testOneTextChanged<PixelLocalizations>(
    source: 'lib/src/parts/localizations.dart',
    english: {'PixelLocalizations'},
    translated: {'_PixelLocalizationsShared'},
    app: _AppTexts.new,
    of: PixelLocalizations.of,
    texts: {
      'playLabel': (t) => t.playLabel,
      'pauseLabel': (t) => t.pauseLabel,
      'selectAllLabel': (t) => t.selectAllLabel,
    },
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.pauseLabel, 'Pausieren');
    words = await _in(tester, const Locale('en'));
    expect(words.pauseLabel, 'Pause');
  });
}

/// An app's own words for one text.
class _AppTexts extends PixelLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get playLabel => 'Start';
}
