// Expressive's parts in a second language: with the app's own words for
// Expressive (an ExpressiveLocalizations of its own) beside ui_core's, a
// calendar's weekday heads, a chart's band and series and an amount that was
// another say no English. With no words of the app's, ui_core's stand in
// where it has them: a weekday's short name, a band's range, and in every
// language but English a docked field's date in that language's short form.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

class _German extends ExpressiveLocalizations {
  const _German();

  @override
  String Function(int weekday) get weekdayName =>
      (weekday) => 'Wochentag $weekday';
  @override
  String Function(String band, String low, String high) get chartBand =>
      (band, low, high) => '$band: zwischen $low und $high';
  @override
  String Function(String series, int count, String low, String high)
  get chartSeries =>
      (series, count, low, high) =>
          '$series: $count Werte, zwischen $low und $high';
  @override
  String Function(String series) get chartSeriesEmpty =>
      (series) => '$series: keine Werte';
  @override
  String Function(String amount, String was) get amountWas =>
      (amount, was) => '$amount, vorher $was';
}

class _GermanDelegate extends LocalizationsDelegate<ExpressiveLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<ExpressiveLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|to|points|was|Oct)\b',
  caseSensitive: false,
);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

Widget _parts() => ListView(
  children: [
    ExpressiveDatePicker(
      initialMonth: DateTime(2026, 10),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
    ),
    const ExpressiveChart.line(
      points: [
        ExpressiveChartPoint('Mo', 3),
        ExpressiveChartPoint('Di', 5),
        ExpressiveChartPoint('Mi', 4),
      ],
      band: ExpressiveChartBand(2, 4, label: 'Ziel'),
    ),
    const ExpressiveChart.paired(
      first: ExpressiveChartSeries('Puls', [
        ExpressiveChartPoint('Mo', 70),
        ExpressiveChartPoint('Di', 90),
      ]),
      second: ExpressiveChartSeries('Ruhe', []),
    ),
    const ExpressiveAmount('12,00 €', was: '15,00 €'),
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
    ExpressiveApp(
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
  testWidgets(
    'in German with the app\'s words for Expressive, nothing shows or '
    'says English',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts(), appWords: true);
      final words = _words(tester);
      expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
      expect(find.bySemanticsLabel('Wochentag 1'), findsOne);
      expect(words, contains(contains('Ziel: zwischen')));
      expect(words, contains(contains('Puls: 2 Werte, zwischen')));
      expect(words, contains(contains('Ruhe: keine Werte')));
      expect(find.bySemanticsLabel('12,00 €, vorher 15,00 €'), findsOne);
      semantics.dispose();
    },
  );

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      final words = _words(tester);
      for (var day = DateTime.monday; day <= DateTime.sunday; day++) {
        expect(words, contains(_german.formatShortWeekday(day)));
      }
      expect(words, isNot(contains('Monday')));
      expect(
        words,
        contains(contains('Ziel: ${_german.chartRangeLabel('2', '4')}')),
      );
      // Filipino writes a short date as English does: its field now says it
      // in its own short form, not with an English month.
      await _show(
        tester,
        ExpressiveDockedDatePicker(
          value: DateTime(2026, 10, 3),
          onChanged: (_) {},
        ),
        locale: const Locale('fil'),
      );
      expect(find.text('10/3/2026'), findsOne);
      expect(find.textContaining('Oct'), findsNothing);
      semantics.dispose();
    },
  );
}
