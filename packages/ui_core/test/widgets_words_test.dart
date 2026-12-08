// RawWidgetsLocalizations.widgetsDelegate: Flutter's WidgetsLocalizations in
// ui_core's languages, word for word as flutter_localizations has them, for
// an app without flutter_localizations; and RawWidgetsLocalizations.delegates.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

/// Every member of WidgetsLocalizations, as text.
Map<String, String> _words(WidgetsLocalizations w) => {
  'textDirection': w.textDirection.name,
  'reorderItemToStart': w.reorderItemToStart,
  'reorderItemToEnd': w.reorderItemToEnd,
  'reorderItemUp': w.reorderItemUp,
  'reorderItemDown': w.reorderItemDown,
  'reorderItemLeft': w.reorderItemLeft,
  'reorderItemRight': w.reorderItemRight,
  'searchResultsFound': w.searchResultsFound,
  'noResultsFound': w.noResultsFound,
  'copyButtonLabel': w.copyButtonLabel,
  'cutButtonLabel': w.cutButtonLabel,
  'pasteButtonLabel': w.pasteButtonLabel,
  'selectAllButtonLabel': w.selectAllButtonLabel,
  'lookUpButtonLabel': w.lookUpButtonLabel,
  'searchWebButtonLabel': w.searchWebButtonLabel,
  'shareButtonLabel': w.shareButtonLabel,
  'radioButtonUnselectedLabel': w.radioButtonUnselectedLabel,
};

/// The locales checked: ui_core's, each region and script Flutter words apart
/// in those languages, and a few Flutter resolves to the language's.
const _locales = <Locale>[
  ...RawWidgetsLocalizations.supportedLocales,
  Locale('de', 'CH'),
  Locale('de', 'AT'),
  Locale('en', 'AU'),
  Locale('en', 'CA'),
  Locale('en', 'GB'),
  Locale('en', 'IE'),
  Locale('en', 'IN'),
  Locale('en', 'NZ'),
  Locale('en', 'SG'),
  Locale('en', 'ZA'),
  Locale('en', 'US'),
  Locale('es', '419'),
  Locale('es', 'AR'),
  Locale('es', 'MX'),
  Locale('es', 'US'),
  Locale('es', 'ES'),
  Locale('fr', 'CA'),
  Locale('fr', 'BE'),
  Locale('pt', 'PT'),
  Locale('pt', 'BR'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
  Locale('zh', 'HK'),
  Locale('zh', 'CN'),
  Locale('zh', 'MO'),
];

void main() {
  test(
    "each locale's words are flutter_localizations', word for word",
    () async {
      Future<Map<String, String>> ours(Locale locale) async =>
          _words(await RawWidgetsLocalizations.widgetsDelegate.load(locale));
      Future<Map<String, String>> flutters(Locale locale) async =>
          _words(await GlobalWidgetsLocalizations.delegate.load(locale));
      final differ = <String>[];
      for (final locale in _locales) {
        expect(
          RawWidgetsLocalizations.widgetsDelegate.isSupported(locale),
          isTrue,
          reason: '$locale',
        );
        final mine = await ours(locale);
        final theirs = await flutters(locale);
        // The copy is one Flutter release's words (the generated file names
        // it). A region Flutter words apart only in another release, as 3.50
        // words es_ES apart from es, takes its language's words on one side
        // and its own on the other; every other word is the same.
        final language = Locale(locale.languageCode);
        final apartHere = !mapEquals(theirs, await flutters(language));
        final apartInCopy = !mapEquals(mine, await ours(language));
        if (apartHere != apartInCopy) continue;
        for (final key in theirs.keys) {
          if (mine[key] != theirs[key]) {
            differ.add('$locale $key: ${mine[key]} for ${theirs[key]}');
          }
        }
      }
      expect(differ, isEmpty);
    },
  );

  test('a language ui_core does not speak is left to the next delegate', () {
    for (final code in ['sw', 'da', 'xx']) {
      expect(
        RawWidgetsLocalizations.widgetsDelegate.isSupported(Locale(code)),
        isFalse,
        reason: code,
      );
    }
  });

  test(
    "Hebrew's, Indonesian's and Filipino's older codes speak them",
    () async {
      for (final (old, now) in [('iw', 'he'), ('in', 'id'), ('tl', 'fil')]) {
        expect(
          _words(
            await RawWidgetsLocalizations.widgetsDelegate.load(Locale(old)),
          ),
          _words(await GlobalWidgetsLocalizations.delegate.load(Locale(now))),
        );
      }
    },
  );

  test('delegates are ui_core\'s and Flutter\'s widgets words', () {
    expect(RawWidgetsLocalizations.delegates, [
      RawWidgetsLocalizations.delegate,
      RawWidgetsLocalizations.widgetsDelegate,
    ]);
  });

  /// A bare app in [locale] with ui_core's delegates after [before].
  Widget app(
    Locale locale,
    void Function(BuildContext context) read, {
    List<LocalizationsDelegate<dynamic>> before = const [],
  }) => WidgetsApp(
    color: const Color(0xFF000000),
    locale: locale,
    supportedLocales: const [Locale('ar'), Locale('de'), Locale('sw')],
    localizationsDelegates: [...before, ...RawWidgetsLocalizations.delegates],
    builder: (context, child) {
      read(context);
      return const SizedBox();
    },
  );

  testWidgets('an Arabic app with no flutter_localizations reads right to '
      "left, in Flutter's Arabic", (tester) async {
    late TextDirection direction;
    late WidgetsLocalizations words;
    await tester.pumpWidget(
      app(const Locale('ar'), (context) {
        direction = Directionality.of(context);
        words = WidgetsLocalizations.of(context);
      }),
    );
    expect(direction, TextDirection.rtl);
    expect(words.reorderItemUp, 'نقل لأعلى');
  });

  testWidgets("a German app's reorder moves are German", (tester) async {
    late WidgetsLocalizations words;
    await tester.pumpWidget(
      app(
        const Locale('de'),
        (context) => words = WidgetsLocalizations.of(context),
      ),
    );
    expect(words.reorderItemToEnd, 'An das Ende verschieben');
  });

  testWidgets('a language ui_core does not speak keeps WidgetsApp\'s English', (
    tester,
  ) async {
    late WidgetsLocalizations words;
    await tester.pumpWidget(
      app(
        const Locale('sw'),
        (context) => words = WidgetsLocalizations.of(context),
      ),
    );
    expect(words.reorderItemUp, 'Move up');
  });

  testWidgets("an app's own WidgetsLocalizations listed first wins", (
    tester,
  ) async {
    late WidgetsLocalizations words;
    await tester.pumpWidget(
      app(
        const Locale('de'),
        (context) => words = WidgetsLocalizations.of(context),
        before: const [_OwnWordsDelegate()],
      ),
    );
    expect(words.reorderItemUp, 'Hoch');
  });
}

class _OwnWords extends DefaultWidgetsLocalizations {
  const _OwnWords();

  @override
  String get reorderItemUp => 'Hoch';
}

class _OwnWordsDelegate extends LocalizationsDelegate<WidgetsLocalizations> {
  const _OwnWordsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(const _OwnWords());

  @override
  bool shouldReload(_OwnWordsDelegate old) => false;
}
