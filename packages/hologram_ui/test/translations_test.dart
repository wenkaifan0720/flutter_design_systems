// Hologram in another language: every text of its own has a translation in the 30
// languages of ui_core. What its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<HologramLocalizations> _in(WidgetTester tester, Locale locale) async {
  late HologramLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = HologramLocalizations.of(context);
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
    english: {'HologramLocalizations'},
    translated: {'_HologramLocalizationsShared'},
  );

  testOneTextChanged<HologramLocalizations>(
    source: 'lib/src/parts/localizations.dart',
    english: {'HologramLocalizations'},
    translated: {'_HologramLocalizationsShared'},
    app: _AppTexts.new,
    of: HologramLocalizations.of,
    texts: {'playLabel': (t) => t.playLabel, 'pauseLabel': (t) => t.pauseLabel},
  );

  testWidgets('in German, and in English as before', (tester) async {
    var words = await _in(tester, const Locale('de'));
    expect(words.playLabel, 'Abspielen');
    words = await _in(tester, const Locale('en'));
    expect(words.playLabel, 'Play');
  });
}

/// An app's own words for one text.
class _AppTexts extends HologramLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get playLabel => 'Start';
}
