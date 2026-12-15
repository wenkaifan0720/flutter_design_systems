// Ledger's parts in a second language: with the app's own words for Ledger
// (a LedgerLocalizations of its own) beside ui_core's, a range's ends and
// nights, a week, a timeline, a back key, the pages, an avatar stack, a
// wordmark, a note, a badge, a day's net, a file, a bell, a search's filters
// and a pie's whole show and say no English. With no words of the app's,
// ui_core's stand in where it has the word: From and To, Back, a page's
// place, the days, a file's size and remove key, and a pie shows its figure
// alone. Where a printed word gets longer (From and To, sizes), the parts
// fit at 390 px and at 200 % text in German, Arabic and Hindi.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends LedgerLocalizations {
  const _German();

  @override
  String get rangeFrom => 'Von';
  @override
  String get rangeTo => 'Bis';
  @override
  String nightsLabel(int nights) => '$nights Nächte';
  @override
  String dayMarkLabel(String day, LedgerDayMark mark) => switch (mark) {
    LedgerDayMark.kept => '$day erledigt',
    LedgerDayMark.missed => '$day verpasst',
    LedgerDayMark.today => '$day heute, noch offen',
    LedgerDayMark.upcoming => '$day folgt',
  };
  @override
  String get thisWeek => 'Diese Woche';
  @override
  String get timelineDone => 'erledigt';
  @override
  String get timelineUnderWay => 'läuft';
  @override
  String get timelineToCome => 'folgt';
  @override
  String backTo(String place) => 'Zurück zu $place';
  @override
  String pageLabel(int page, int count) => 'Seite $page von $count';
  @override
  String get pages => 'Seiten';
  @override
  String get currentPage => 'Aktuelle Seite';
  @override
  String get choosePage => 'Seite wählen';
  @override
  String avatarsLabel(List<String> names, int more) =>
      more > 0 ? '${names.join(', ')} und $more weitere' : names.join(' und ');
  @override
  String homeLabel(String name) => '$name, Startseite';
  @override
  String get unreadState => 'ungelesen';
  @override
  String unreadCount(int count) => '$count ungelesen';
  @override
  String netLabel(String amount) => 'Netto $amount';
  @override
  String removeFile(String name) => '$name entfernen';
  @override
  String get attachHint => 'Foto oder PDF anhängen';
  @override
  String notificationsLabel(int unread) => 'Mitteilungen, $unread ungelesen';
  @override
  String get filters => 'Filter';
  @override
  String filtersInForce(int count) => '$count aktiv';
  @override
  String? get pieTotal => 'Gesamt';
}

class _GermanDelegate extends LocalizationsDelegate<LedgerLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<LedgerLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(From|To|nights|kept|missed|still to do|to come|done|under way|Back to|Page|and|more|home|unread|Net|Remove|Notifications|in force|Total|This week|Current page|Choose the page|Pages|Filters|Attach)\b',
  caseSensitive: false,
);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

Widget _range() => LedgerDateRangePicker(
  firstDate: DateTime(2026),
  lastDate: DateTime(2027),
  value: LedgerDateRange(DateTime(2026, 10, 12), DateTime(2026, 10, 19)),
  onChanged: (r) {},
);

Widget _file() => LedgerFileUpload(
  labelText: 'Belege',
  files: const [LedgerFile('Beleg.jpg', bytes: 1820000)],
  onPick: () {},
  onRemove: (f) {},
);

Widget _pie() => LedgerPieChart(
  label: const Text('Oktober'),
  format: (v) => v.toStringAsFixed(0),
  shares: const [LedgerShare('Miete', 1150), LedgerShare('Essen', 486)],
);

Widget _week() => const LedgerWeekStrip(
  days: [
    LedgerDayMark.kept,
    LedgerDayMark.missed,
    LedgerDayMark.today,
    LedgerDayMark.upcoming,
    LedgerDayMark.upcoming,
    LedgerDayMark.upcoming,
    LedgerDayMark.upcoming,
  ],
);

Widget _parts() => ListView(
  children: [
    _range(),
    _week(),
    const LedgerTimeline(
      entries: [
        LedgerTimelineEntry(when: '26. Okt.', title: 'Gesendet'),
        LedgerTimelineEntry(
          when: '28. Okt.',
          title: 'Gebucht',
          state: LedgerTimelineState.current,
        ),
      ],
    ),
    LedgerBack(label: const Text('Konto'), onPressed: () {}),
    LedgerPagination(page: 3, pageCount: 9, onChanged: (p) {}),
    const LedgerAvatarStack(
      names: ['Maren Holt', 'Jonas Ahn', 'Priya Rao', 'Lee Wong'],
      total: 9,
    ),
    const LedgerAvatarStack(names: ['Maren Holt', 'Jonas Ahn']),
    LedgerWordmark(const Text('Wren'), onTap: () {}),
    LedgerNoteRow(
      icon: const SizedBox.square(dimension: 16),
      title: const Text('Miete fällig'),
      body: const Text('In vier Tagen.'),
      when: const Text('9:00'),
      unread: true,
      onTap: () {},
    ),
    const LedgerBadge(count: 3, child: SizedBox.square(dimension: 24)),
    const LedgerDayGroup(
      Text('Heute'),
      net: -9.65,
      rows: [
        LedgerTransactionRow(
          title: Text('Café'),
          category: Text('Essen'),
          when: Text('8:12'),
          account: Text('Giro'),
          amount: -9.65,
        ),
      ],
    ),
    _file(),
    LedgerBell(unread: 2, onPressed: () {}),
    LedgerSearchEntry(
      hintText: 'Einträge suchen',
      onTap: () {},
      onFilterPressed: () {},
      filterCount: 2,
    ),
    _pie(),
  ],
);

Widget _fitParts() => ListView(children: [_range(), _week(), _file(), _pie()]);

// A range's dates and month are set on one line and cut at 200 % text in
// English too; what is checked here is that nothing overflows and that a
// size and a pie's whole are not cut.
void _fits(WidgetTester tester) {
  for (final part in [
    find.byType(LedgerWeekStrip),
    find.byType(LedgerFileUpload),
    find.byType(LedgerPieChart),
  ]) {
    for (final text in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: part, matching: find.byType(RichText)),
    )) {
      expect(text.didExceedMaxLines, isFalse, reason: text.text.toPlainText());
    }
  }
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('de'),
  bool appWords = false,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: [if (appWords) const _GermanDelegate()],
      currency: 'EUR',
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Every word the screen shows, and every label, value, hint and tooltip a
// screen reader hears.
List<String> _words(WidgetTester tester) {
  final words = [
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
  ];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    words.addAll([data.label, data.value, data.hint, data.tooltip]);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(ListView).first));
  return words.where((word) => word.isNotEmpty).toList();
}

void main() {
  testWidgets('in German with the app\'s words for Ledger, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.text('VON'), findsOne);
    expect(find.text('7 NÄCHTE'), findsOne);
    expect(find.bySemanticsLabel('Gesendet, 26. Okt., erledigt'), findsOne);
    expect(find.bySemanticsLabel('Zurück zu Konto'), findsOne);
    expect(find.bySemanticsLabel('Seite 3 von 9'), findsOne);
    expect(
      find.bySemanticsLabel('Maren Holt, Jonas Ahn, Priya Rao und 6 weitere'),
      findsOne,
    );
    expect(find.bySemanticsLabel('Wren, Startseite'), findsOne);
    expect(find.bySemanticsLabel('Miete fällig, ungelesen'), findsOne);
    expect(find.bySemanticsLabel('Beleg.jpg entfernen'), findsOne);
    expect(find.text('GESAMT'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      final words = _words(tester);
      for (final shared in [
        _german.dateRangeStartLabel,
        _german.dateRangeEndLabel,
      ]) {
        expect(find.text(upperCaseFor(shared, const Locale('de'))), findsOne);
      }
      expect(find.bySemanticsLabel(_german.backButtonTooltip), findsOne);
      expect(find.bySemanticsLabel(_german.positionLabel(3, 9)), findsOne);
      expect(
        find.bySemanticsLabel('Maren Holt${_german.listSeparator}Jonas Ahn'),
        findsOne,
      );
      expect(
        find.bySemanticsLabel(
          [
            _german.tagInputDeleteLabel,
            'Beleg.jpg',
          ].join(_german.listSeparator),
        ),
        findsOne,
      );
      expect(words, contains(contains(_german.formatFileSize(1820000))));
      expect(
        words,
        contains(contains(_german.formatShortWeekday(DateTime.monday))),
      );
      expect(find.text('TOTAL'), findsNothing);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets(
      '$language: a range\'s ends, a week\'s days, a size and a pie\'s whole fit at 390 px and at 200 % text',
      (tester) async {
        await _show(
          tester,
          _fitParts(),
          locale: Locale(language),
          textScale: 2,
        );
        _fits(tester);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets("Ledger's own words that ui_core has: ui_core's in German, "
      "Ledger's in English, the app's when it gives them", (tester) async {
    late LedgerLocalizations words;
    Widget read() => Builder(
      builder: (context) {
        words = LedgerLocalizations.of(context);
        return const SizedBox();
      },
    );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await _show(tester, read());
    expect(words.date, de.unspecifiedDate);
    expect(words.working, de.loadingLabel);
    expect(words.choosePage, de.selectAllButtonLabel);
    expect(words.fetchAgain, de.refreshLabel);
    expect(words.fetching, de.refreshingMessage);
    expect(words.fetched, de.refreshedMessage);
    expect(words.rangeFrom, de.dateRangeStartLabel);
    expect(words.backTo('Konto'), de.backButtonTooltip);
    expect(words.pageLabel(3, 9), de.positionLabel(3, 9));
    // ui_core has no word for these: English.
    expect(words.statementBalance, 'Statement balance');
    expect(words.pullToFetch, 'Pull to fetch');
    await _show(tester, read(), locale: const Locale('en'));
    expect(words.date, 'Date');
    expect(words.working, 'Working…');
    expect(words.choosePage, 'Choose the page');
    expect(words.fetchAgain, 'Fetch again');
    expect(words.fetching, 'Fetching');
    expect(words.fetched, 'Fetched');
    expect(words.rangeFrom, 'From');
    expect(words.backTo('Konto'), 'Back to Konto');
    expect(words.pageLabel(3, 9), 'Page 3');
    await _show(tester, read(), appWords: true);
    expect(words, isA<_German>());
  });

  testWidgets("a delegate of the app's that leaves German out: German gets "
      "ui_core's words, not the app's or English", (tester) async {
    late LedgerLocalizations words;
    await tester.pumpWidget(
      LedgerApp(
        currency: 'EUR',
        locale: const Locale('de'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: [
          LedgerLocalizations.delegateOf(
            const _German(),
            isSupported: (locale) => locale.languageCode == 'fr',
          ),
        ],
        home: Builder(
          builder: (context) {
            words = LedgerLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    expect(words.rangeFrom, de.dateRangeStartLabel);
    expect(words, isNot(isA<_German>()));
  });
  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: a pull to refresh\'s word fits at 390 px and at '
        '200 % text', (tester) async {
      final done = Completer<void>();
      await _show(
        tester,
        LedgerPullToRefresh(
          onRefresh: () => done.future,
          child: ListView(
            children: [for (var i = 0; i < 30; i++) Text('Zeile $i')],
          ),
        ),
        locale: Locale(language),
        textScale: 2,
      );
      await tester.drag(find.text('Zeile 0'), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final fetching = RawWidgetsLocalizations.forLocale(Locale(language))
          .refreshingMessage;
      final shown = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(upperCaseFor(fetching, Locale(language))),
          matching: find.byType(RichText),
        ),
      );
      expect(shown.didExceedMaxLines, isFalse);
      final word = tester.getRect(
        find.descendant(
          of: find.text(upperCaseFor(fetching, Locale(language))),
          matching: find.byType(RichText),
        ),
      );
      expect(word.left, greaterThanOrEqualTo(0));
      expect(word.right, lessThanOrEqualTo(390));
      expect(tester.takeException(), isNull);
      done.complete();
      await tester.pumpAndSettle();
    });
  }
}
