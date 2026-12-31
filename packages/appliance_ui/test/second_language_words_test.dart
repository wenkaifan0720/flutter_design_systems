// Appliance's parts in a second language: with the app's own words for
// Appliance (an ApplianceLocalizations of its own) beside ui_core's, a
// timeline, a step progress and a row of page dots show and say no English.
// With no words of the app's, a step's and a page's place are ui_core's.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _German extends ApplianceLocalizations {
  const _German();

  @override
  String stepOf(int step, int count) => 'Schritt $step von $count';

  @override
  String pageOf(int page, int count) => 'Seite $page von $count';

  @override
  String get doneLabel => 'erledigt';

  @override
  String get underWayLabel => 'läuft';

  @override
  String get toComeLabel => 'folgt';
}

class _GermanDelegate extends LocalizationsDelegate<ApplianceLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ApplianceLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());

  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Step|Page|of|done|under way|to come)\b',
  caseSensitive: false,
);

Future<void> _show(WidgetTester tester, {required bool appWords}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 1600);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      brightness: Brightness.light,
      home: Localizations(
        locale: const Locale('de'),
        delegates: [
          RawWidgetsLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
          if (appWords) const _GermanDelegate(),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              ApplianceTimeline(
                entries: [
                  ApplianceTimelineEntry(
                    title: Text('Bestellt'),
                    state: ApplianceTimelineState.done,
                  ),
                  ApplianceTimelineEntry(
                    title: Text('Unterwegs'),
                    state: ApplianceTimelineState.current,
                  ),
                  ApplianceTimelineEntry(title: Text('Zugestellt')),
                ],
              ),
              ApplianceStepProgress(
                steps: [
                  Text('Korb'),
                  Text('Lieferung'),
                  Text('Zahlung'),
                  Text('Fertig'),
                ],
                current: 1,
              ),
              AppliancePageDots(count: 4, index: 1),
            ],
          ),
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

  visit(tester.getSemantics(find.byType(Column).first));
  return words.where((word) => word.isNotEmpty).toList();
}

void main() {
  testWidgets('in German with the app\'s words for Appliance, nothing shows '
      'or says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel(RegExp('^Bestellt, erledigt')), findsOne);
    expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 4')), findsOne);
    expect(find.bySemanticsLabel('Seite 2 von 4'), findsOne);
    semantics.dispose();
  });

  testWidgets('in German with no words of the app\'s, a step\'s and a page\'s '
      'place are ui_core\'s', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, appWords: false);
    expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 4')), findsOne);
    expect(find.bySemanticsLabel('2 von 4'), findsOne);
    semantics.dispose();
  });

  testWidgets("Appliance's own words that ui_core has: ui_core's in German, "
      "Appliance's in English, the app's when it gives them", (tester) async {
    late ApplianceLocalizations words;
    Future<void> read(Locale locale, {bool appWords = false}) =>
        tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: [
              RawWidgetsLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
              if (appWords) const _GermanDelegate(),
            ],
            child: Builder(
              builder: (context) {
                words = ApplianceLocalizations.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await read(const Locale('de'));
    expect(words.selectPageLabel, de.selectAllButtonLabel);
    expect(words.stepOf(2, 4), de.tourStepLabel(2, 4));
    expect(words.pageOf(2, 4), de.positionLabel(2, 4));
    expect(words.totalLabel, de.totalLabel);
    // ui_core doesn't have this one: Appliance's own German.
    expect(words.passwordLabel, 'Passwort');
    await read(const Locale('en'));
    expect(words.totalLabel, 'Total');
    expect(words.passwordLabel, 'Password');
    expect(words.selectPageLabel, 'Select every row on the page');
    expect(words.stepOf(2, 4), 'Step 2 of 4');
    await read(const Locale('de'), appWords: true);
    expect(words, isA<_German>());
  });
}
