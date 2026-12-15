// Civic's parts in a second language: with the app's own words for Civic (a
// CivicLocalizations of its own) beside ui_core's, page dots, a step
// indicator, an avatar group and an amount show and say no English. With no
// words of the app's, a page's and a step's place are ui_core's, an avatar
// group's names are a list, and an amount is read as the page shows it. The
// step indicator's longer words fit at 390 px and at 200 % text in German,
// Arabic and Hindi.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _German extends CivicLocalizations {
  const _German();

  @override
  String pageOf(int page, int count) => 'Seite $page von $count';
  @override
  String stepOf(int step, int count) => 'Schritt $step von $count';
  @override
  String avatarsLabel(List<String> shown, int others) =>
      '${shown.join(', ')} und $others weitere';
}

class _GermanDelegate extends LocalizationsDelegate<CivicLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<CivicLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Page|Step|of|and|others?|euros?|cents?)\b',
  caseSensitive: false,
);

Widget _parts() => ListView(
  children: const [
    CivicPageDots(pageCount: 4, selectedIndex: 1),
    _Steps(),
    CivicAvatarGroup(names: ['Ana', 'Ben', 'Cem', 'Dora', 'Eli'], max: 2),
    CivicAmount(6250),
  ],
);

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) => const CivicStepIndicator(
    steps: ['Angaben', 'Adresse', 'Zahlung', 'Prüfen', 'Senden'],
    currentStep: 1,
  );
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
    CivicApp(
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

  visit(tester.getSemantics(find.byType(ListView)));
  return words.where((word) => word.isNotEmpty).toList();
}

void main() {
  testWidgets('in German with the app\'s words for Civic, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel('Seite 2 von 4'), findsOne);
    expect(find.textContaining('Schritt 2 von 5'), findsOne);
    expect(find.bySemanticsLabel('Ana, Ben und 3 weitere'), findsOne);
    semantics.dispose();
  });

  testWidgets('in German with no words of the app\'s, ui_core\'s stand in '
      'where it has them', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      ListView(
        children: const [
          CivicPageDots(pageCount: 4, selectedIndex: 1),
          _Steps(),
          CivicAvatarGroup(names: ['Ana', 'Ben', 'Cem']),
          CivicAmount(6250),
        ],
      ),
    );
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel('2 von 4'), findsOne);
    expect(find.textContaining('Schritt 2 von 5'), findsOne);
    expect(find.bySemanticsLabel('Ana, Ben, Cem'), findsOne);
    expect(find.bySemanticsLabel('€62,50'), findsOne);
    semantics.dispose();
  });

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: the step indicator fits at 390 px and at 200 % '
        'text', (tester) async {
      await _show(
        tester,
        ListView(children: const [_Steps()]),
        locale: Locale(language),
        textScale: 2,
      );
      final step = RawWidgetsLocalizations.forLocale(Locale(language))
          .tourStepLabel(2, 5);
      expect(find.textContaining(step), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
