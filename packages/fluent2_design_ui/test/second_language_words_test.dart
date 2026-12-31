// Fluent 2's parts in a second language: with the app's own words for
// Fluent 2 (a Fluent2Localizations of its own) beside ui_core's, a navigation
// drawer's account, a calendar's marked day, a sparkline, a line chart, a
// required label, a tag's remove key and a breadcrumb's current page show and
// say no English. With no words of the app's, ui_core's stand in where it has
// them.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _German extends Fluent2LocalizationsEn {
  const _German();

  @override
  String accountSettings(String name) => '$name, Profil und Einstellungen';
  @override
  String markedDay(String day) => '$day, markiert';
  @override
  String fromTo(String from, String to) => 'von $from bis $to';
  @override
  String requiredLabel(String label) => '$label, Pflichtfeld';
  @override
  String removeLabel(String label) => '$label, entfernen';
  @override
  String currentPage(String label) => '$label, aktuelle Seite';
  @override
  String get breadcrumb => 'Pfad';
}

class _GermanDelegate extends LocalizationsDelegate<Fluent2Localizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<Fluent2Localizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(profile and settings|marked|from|to|required|remove|current page)\b',
  caseSensitive: false,
);

Widget _parts() => ListView(
  children: [
    Fluent2AccountScope(
      account: Fluent2Account(
        name: 'Ines Duarte',
        initials: 'ID',
        onProfile: (_) {},
      ),
      child: SizedBox(
        height: 240,
        child: Fluent2NavigationDrawer(
          items: const [],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
    ),
    Fluent2Calendar(
      value: DateTime(2026, 6, 3),
      marks: {DateTime(2026, 6, 10)},
      onChanged: (_) {},
    ),
    const Fluent2Sparkline(values: [3, 5, 9], semanticLabel: 'Dateien'),
    const Fluent2LineChart(
      semanticLabel: 'Dateien',
      labels: ['Mo', 'Di', 'Mi'],
      series: [
        Fluent2ChartSeries('Du', [3, 5, 4]),
      ],
    ),
    const Fluent2Label(Text('Anzeigename'), required: true),
    Fluent2Tag(const Text('Start'), onDeleted: () {}),
    const Fluent2Breadcrumb(
      items: [
        Fluent2BreadcrumbItem('Northwind'),
        Fluent2BreadcrumbItem('Richtlinien.pdf'),
      ],
    ),
  ],
);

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
    Fluent2App(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: [if (appWords) const _GermanDelegate()],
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

// The words a dialog or a part prints, whole on a phone at 200 % text. A
// dialog stands under the app's own text scale, not _show's. The month over a
// calendar stays on one line and is cut at this size in English too.
Future<void> _fitsPhone(
  WidgetTester tester,
  String language,
  Widget home, {
  required String word,
  bool opens = false,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 844 * 2);
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    Fluent2App(
      locale: Locale(language),
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: home,
    ),
  );
  if (opens) await tester.tap(find.text('X'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text(word), findsOne);
  final month = RawWidgetsLocalizations.forLocale(Locale(language))
      .formatMonthYear(DateTime(2026, 9));
  for (final text in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final words = text.text.toPlainText();
    if (words == month) continue;
    expect(text.didExceedMaxLines, isFalse, reason: words);
  }
  if (opens) {
    Navigator.of(tester.element(find.text(word))).pop();
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('in German with the app\'s words for Fluent 2, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(
      find.bySemanticsLabel('Ines Duarte, Profil und Einstellungen'),
      findsOne,
    );
    expect(find.bySemanticsLabel(RegExp(r', markiert$')), findsOne);
    expect(find.bySemanticsLabel('Dateien, von 3 bis 9'), findsOne);
    expect(find.bySemanticsLabel('Anzeigename, Pflichtfeld'), findsOne);
    expect(find.bySemanticsLabel('Start, entfernen'), findsOne);
    expect(find.bySemanticsLabel('Richtlinien.pdf, aktuelle Seite'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      expect(find.bySemanticsLabel('Dateien, 3 bis 9'), findsOne);
      expect(find.bySemanticsLabel('Anzeigename, erforderlich'), findsOne);
      expect(find.bySemanticsLabel('Start, Entfernen'), findsOne);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: the date, range and time pickers\' titles and '
        'dates fit at 390 px and at 200 % text', (tester) async {
      final words = RawWidgetsLocalizations.forLocale(Locale(language));
      for (final (word, open) in <(String, void Function(BuildContext))>[
        (
          words.datePickerHelpText,
          (context) => showFluent2DatePicker(
            context,
            value: DateTime(2026, 9, 16),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
          ),
        ),
        (
          words.dateRangePickerHelpText,
          (context) => showFluent2DateRangePicker(
            context,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            initial: RawDateRange(DateTime(2026, 9, 12), DateTime(2026, 9, 19)),
          ),
        ),
        (
          words.timePickerDialHelpText,
          (context) => showFluent2TimePicker(context),
        ),
      ]) {
        await _fitsPhone(
          tester,
          language,
          Builder(
            builder: (context) => Center(
              child: Fluent2Button(
                onPressed: () => open(context),
                child: const Text('X'),
              ),
            ),
          ),
          word: word,
          opens: true,
        );
      }
    });
  }

  testWidgets("Fluent 2's own words that ui_core has: ui_core's in German, "
      "Fluent 2's in English, the app's when it gives them", (tester) async {
    late Fluent2Localizations words;
    Widget read() => Builder(
      builder: (context) {
        words = Fluent2Localizations.of(context);
        return const SizedBox();
      },
    );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await _show(tester, read());
    expect(words.backTo('Start'), de.backToLabel('Start'));
    expect(words.pageNumber(4), 'Seite 4');
    expect(words.dismiss, de.modalBarrierDismissLabel);
    expect(words.tryAgain, de.retryButtonLabel);
    expect(words.error, 'Fehler');
    expect(words.removeAction, de.tagInputDeleteLabel);
    expect(words.selectAllRows, de.selectAllButtonLabel);
    expect(words.notifications, de.toasterRegionLabel);
    expect(words.pageOf(2, 5), de.positionLabel(2, 5));
    expect(words.chooseTime, de.timePickerDialHelpText);
    expect(words.chooseDate, de.datePickerHelpText);
    expect(words.chooseDates, de.dateRangePickerHelpText);
    expect(words.selectADate, de.datePickerHelpText);
    expect(words.previousSlide, de.previousPageTooltip);
    expect(words.nextSlide, de.nextPageTooltip);
    expect(words.cut, de.cutButtonLabel);
    expect(words.copy, de.copyButtonLabel);
    expect(words.paste, de.pasteButtonLabel);
    expect(words.selectAll, de.selectAllButtonLabel);
    expect(words.lookUp, de.lookUpButtonLabel);
    expect(words.searchWeb, de.searchWebButtonLabel);
    expect(words.share, de.shareButtonLabel);
    expect(words.scanText, de.scanTextButtonLabel);
    expect(words.menu, de.popupMenuLabel);
    expect(words.months[9], de.formatMonth(DateTime(2000, 10)));
    expect(words.monthsShort[9], de.formatShortMonth(DateTime(2000, 10)));
    expect(
      words.shortDate(DateTime(2026, 3, 4)),
      de.formatMediumDate(DateTime(2026, 3, 4)),
    );
    expect(
      words.fullDate(DateTime(2026, 3, 4)),
      de.formatFullDate(DateTime(2026, 3, 4)),
    );
    expect(words.ratingValue('3', 5), de.ratingValueLabel(3, 5));
    expect(words.send, de.sendButtonLabel);
    await _show(tester, read(), locale: const Locale('en'));
    expect(words.backTo('Start'), 'Back to Start');
    expect(words.dismiss, 'Dismiss');
    expect(words.tryAgain, 'Try again');
    expect(words.error, 'Error');
    expect(words.removeAction, 'Remove');
    expect(words.selectAllRows, 'Select all rows');
    expect(words.notifications, 'Notifications');
    expect(words.pageOf(2, 5), 'Page 2 of 5');
    expect(words.chooseTime, 'Choose a time');
    expect(words.chooseDate, 'Choose a date');
    expect(words.chooseDates, 'Choose dates');
    expect(words.selectADate, 'Select a date...');
    expect(words.previousSlide, 'Previous slide');
    expect(words.nextSlide, 'Next slide');
    expect(words.cut, 'Cut');
    expect(words.copy, 'Copy');
    expect(words.paste, 'Paste');
    expect(words.selectAll, 'Select all');
    expect(words.lookUp, 'Look up');
    expect(words.searchWeb, 'Search the web');
    expect(words.share, 'Share');
    expect(words.scanText, 'Scan text');
    expect(words.menu, 'Menu');
    expect(words.months[9], 'October');
    expect(words.monthsShort[9], 'Oct');
    expect(words.shortDate(DateTime(2026, 3, 4)), 'Mar 4, 2026');
    expect(words.fullDate(DateTime(2026, 3, 4)), 'March 4, 2026');
    await _show(tester, read(), appWords: true);
    expect(words, isA<_German>());
  });
}
