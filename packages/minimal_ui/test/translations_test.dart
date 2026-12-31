// Minimal in another language: every text of its own has a translation in the 30
// languages of ui_core, and a page shows and reads out no English. The
// documentation's examples of every component are looked through in
// site/examples/test/no_english_left_test.dart; here are those that no example
// shows.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:minimal_ui/src/minimal/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<MinimalLocalizations> _in(WidgetTester tester, Locale locale) async {
  late MinimalLocalizations words;
  await tester.pumpWidget(
    MinimalApp(
      key: UniqueKey(),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          words = MinimalLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

void main() {
  testTextsTranslated(
    source: 'lib/src/minimal/localizations.dart',
    english: {'MinimalLocalizations', 'MinimalLocalizationsEn'},
    translated: {'_MinimalLocalizationsShared'},
    texts: minimalTexts,
  );

  testNoEnglishLeft(
    library: 'lib',
    app: (locale, child) => MinimalApp(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: Center(child: child),
    ),
    // Words that German has too.
    allowed: const {'Backlog', 'Code', 'Information', 'Filter'},
    parts: {
      'composer': () =>
          MinimalComposer(onSend: (_) {}, onAttach: () {}, onVoice: () {}),
      'priorities': () => Column(
        children: [
          for (final priority in MinimalPriority.values)
            MinimalPriorityIcon(priority),
        ],
      ),
      'statuses': () => Column(
        children: [
          for (final status in MinimalTaskStatus.values)
            MinimalStatusBadge.status(status),
        ],
      ),
      'heatmap': () => const MinimalHeatmap(levels: [0, 1, 2, 2, 1, 0, 2]),
      'steps': () =>
          const MinimalStepProgress(steps: ['Uno', 'Dos', 'Tres'], current: 1),
      'file upload': () => MinimalFileUpload(
        title: 'Uno',
        files: const [MinimalUploadFile(name: 'uno.csv', bytes: 1200)],
        onBrowse: () {},
        onRemove: (_) {},
      ),
    },
  );

  testOneTextChanged<MinimalLocalizations>(
    source: 'lib/src/minimal/localizations.dart',
    english: {'MinimalLocalizations', 'MinimalLocalizationsEn'},
    translated: {'_MinimalLocalizationsShared'},
    app: _AppTexts.new,
    of: MinimalLocalizations.of,
    texts: {
      'noActivity': (t) => t.noActivity,
      'done': (t) => t.done,
      'pageOf': (t) => t.pageOf(1, 3),
      'nothingMatches': (t) => t.nothingMatches('Käse'),
      'fullDate': (t) => t.fullDate(DateTime(2026, 11, 9)),
    },
  );

  testWidgets('English is as it was', (tester) async {
    final en = await _in(tester, const Locale('en', 'GB'));
    expect(en.sendMessage, 'Send message');
    expect(en.pageOf(1, 3), 'Page 1 of 3');
    expect(en.relativeDay(-3), '3 days ago');
    expect(en.priorityNamed('High'), 'High priority');
  });

  testWidgets('a name, a number and a sentence stand where the language puts '
      'them', (tester) async {
    final de = await _in(tester, const Locale('de'));
    expect(de.removeFile('Plan.pdf'), 'Plan.pdf entfernen');
    expect(de.nothingMatches('Käse'), 'Nichts passt zu „Käse“.');
    expect(de.relativeDay(3), 'In 3 Tagen');
    expect(de.relativeDay(9), '');
    expect(de.daysKept(4), 'Geschaffte Tage: 4 von 7');
    expect(de.clear('Name'), 'Leeren');
    final ja = await _in(tester, const Locale('ja'));
    expect((ja as MinimalLocalizationsEn).heatmapWeek(3), '第 3 週');
    expect(ja.priorityNamed(ja.priorityHigh), '優先度: 高');
    final ar = await _in(tester, const Locale('ar'));
    expect(ar.relativeDay(-2), 'قبل يومين');
    expect(
      ar.continueWith('Google'),
      'المتابعة باستخدام \u{2068}Google\u{2069}',
    );
  });
}

/// An app's own words for one text.
class _AppTexts extends MinimalLocalizationsEn {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get noActivity => 'Nothing yet';
}
