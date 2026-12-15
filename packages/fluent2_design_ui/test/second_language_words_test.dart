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
}
