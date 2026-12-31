// Brutal's parts in a second language: with the app's own words for Brutal
// (a BrutalLocalizations of its own) beside ui_core's, a busy button, a
// timeline, a step progress, a sparkline, an avatar group, a required field
// and a file drop show and say no English. With no words of the app's,
// ui_core's words stand in where it has them. A file's size, longer in
// another language, fits at 390 px and at 200 % text in German, Arabic and
// Hindi.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _German extends BrutalLocalizations {
  const _German();

  @override
  String rowCount(int count) => count == 1 ? '1 Zeile' : '$count Zeilen';
  @override
  String get chooseFileLabel => 'Datei wählen';
  @override
  String get newActionTooltip => 'Neu';
  @override
  String get breadcrumbLabel => 'Pfad';
  @override
  String get paginationLabel => 'Seiten';
  @override
  String get selectPageLabel => 'Seite auswählen';
  @override
  String get busyLabel => 'beschäftigt';
  @override
  String stepOf(int step, int count) => 'Schritt $step von $count';
  @override
  String get doneLabel => 'erledigt';
  @override
  String get currentLabel => 'aktuell';
  @override
  String get toComeLabel => 'folgt';
  @override
  String rangeLabel(String from, String to) => 'von $from bis $to';
  @override
  String andMore(String names, int more) => '$names und $more weitere';
  @override
  String get requiredLabel => '(Pflichtfeld)';
}

class _GermanDelegate extends LocalizationsDelegate<BrutalLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<BrutalLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(busy|Step|of|done|current|to come|from|and \d+ more|required|'
  r'Choose a file|KB)\b',
  caseSensitive: false,
);

Widget _parts() => ListView(
  children: [
    BrutalButton(busy: true, onPressed: () {}, child: const Text('Senden')),
    const BrutalTimeline(
      entries: [
        BrutalTimelineEntry(title: Text('Einlass'), done: true),
        BrutalTimelineEntry(title: Text('Konzert')),
      ],
    ),
    const BrutalStepProgress(
      steps: ['Karten', 'Daten', 'Zahlen'],
      currentStep: 1,
    ),
    const BrutalSparkline(values: [3, 5, 9], semanticLabel: 'Umsatz'),
    BrutalAvatarGroup(
      avatars: [
        for (final name in ['Ana', 'Ben', 'Cem', 'Dora', 'Eli', 'Fynn'])
          BrutalAvatar(name: name),
      ],
    ),
    const BrutalFormField(
      labelText: 'Plätze',
      required: true,
      child: SizedBox(height: 40),
    ),
    _drop(),
  ],
);

Widget _drop() => BrutalFileDrop(
  labelText: 'Nachweis',
  files: const [BrutalFile(name: 'ausweis.pdf', bytes: 1572864)],
  onChoose: () {},
  onRemove: (_) {},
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
    BrutalApp(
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
  // A busy button turns for as long as it is busy: no settling.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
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

  visit(tester.getSemantics(find.byType(ListView)));
  return words.where((word) => word.isNotEmpty).toList();
}

void main() {
  testWidgets('in German with the app\'s words for Brutal, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 3')), findsOne);
    expect(find.text('1,5 MB'), findsOne);
    expect(find.textContaining('(Pflichtfeld)'), findsOne);
    semantics.dispose();
  });

  testWidgets('in German with no words of the app\'s, ui_core\'s stand in '
      'where it has them', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts());
    expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 3')), findsOne);
    expect(
      tester.getSemantics(find.byType(BrutalButton)),
      matchesSemantics(
        label: 'Senden',
        value: 'Wird geladen',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.textContaining('(erforderlich)'), findsOne);
    expect(find.text('1,5 MB'), findsOne);
    semantics.dispose();
  });

  for (final (language, size) in [
    ('de', '1,5 MB'),
    ('ar', '١٫٥ م.ب'),
    ('hi', '1.5 MB'),
  ]) {
    testWidgets('$language: a file\'s size ($size) fits at 390 px and at '
        '200 % text', (tester) async {
      await _show(
        tester,
        ListView(children: [_drop()]),
        locale: Locale(language),
        textScale: 2,
      );
      expect(find.textContaining(size), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("Brutal's own words that ui_core has: ui_core's in German, "
      "Brutal's in English, the app's when it gives them", (tester) async {
    late BrutalLocalizations words;
    Widget read() => Builder(
      builder: (context) {
        words = BrutalLocalizations.of(context);
        return const SizedBox();
      },
    );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await _show(tester, read());
    expect(words.selectPageLabel, de.selectAllButtonLabel);
    expect(words.busyLabel, de.loadingLabel);
    expect(words.stepOf(2, 4), de.tourStepLabel(2, 4));
    expect(words.rowCount(3), de.rowCountLabel(3));
    expect(words.chooseFileLabel, de.chooseFileButtonLabel);
    await _show(tester, read(), locale: const Locale('en'));
    expect(words.rowCount(3), '3 rows');
    expect(words.chooseFileLabel, 'Choose a file');
    expect(words.selectPageLabel, 'Select the page');
    expect(words.busyLabel, 'busy');
    await _show(tester, read(), appWords: true);
    expect(words, isA<_German>());
  });
}
