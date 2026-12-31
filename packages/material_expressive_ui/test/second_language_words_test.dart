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
import 'package:ui_core/ui_core.dart';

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
    ExpressiveApp(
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

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: the date and time pickers\' titles and an error\'s '
        'key fit at 390 px and at 200 % text', (tester) async {
      final words = RawWidgetsLocalizations.forLocale(Locale(language));
      for (final (word, open) in <(String, void Function(BuildContext))>[
        (
          words.datePickerHelpText,
          (context) => showExpressiveDatePicker(
            context: context,
            initialDate: DateTime(2026, 9, 16),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
          ),
        ),
        (
          words.timePickerDialHelpText,
          (context) =>
              showExpressiveTimePicker(context: context, initialHour: 9),
        ),
      ]) {
        await _fitsPhone(
          tester,
          language,
          Builder(
            builder: (context) => Center(
              child: ExpressiveFilledButton(
                onPressed: () => open(context),
                child: const Text('X'),
              ),
            ),
          ),
          word: word,
          opens: true,
        );
      }
      await _fitsPhone(
        tester,
        language,
        ListView(
          children: [
            ExpressiveErrorState(title: const Text('X'), onRetry: () {}),
          ],
        ),
        word: words.retryButtonLabel,
      );
    });
  }

  testWidgets("Expressive's own words that ui_core has: ui_core's in German, "
      "Expressive's in English, the app's when it gives them", (tester) async {
    late ExpressiveLocalizations words;
    Widget read() => Builder(
      builder: (context) {
        words = ExpressiveLocalizations.of(context);
        return const SizedBox();
      },
    );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await _show(tester, read());
    expect(words.sheetDragHandle, de.dragHandleLabel);
    expect(words.toastDismiss, de.modalBarrierDismissLabel);
    expect(words.tryAgain, de.retryButtonLabel);
    expect(words.messageSending, de.chatMessageSendingLabel);
    expect(words.messageSent, de.chatMessageSentLabel);
    expect(words.messageRead, de.chatMessageReadLabel);
    expect(words.messageFailed, de.chatMessageFailedLabel);
    expect(words.messageFromYou, de.chatMessageFromYouLabel);
    expect(words.removeChip('Tag'), de.removeForLabel('Tag'));
    expect(words.stepOf(2, 4), de.tourStepLabel(2, 4));
    expect(words.pageOf(2, 4), de.positionLabel(2, 4));
    expect(words.removeFile('a.csv'), de.removeForLabel('a.csv'));
    expect(words.selectPage, de.selectAllButtonLabel);
    expect(words.selectDate, de.datePickerHelpText);
    expect(words.cancelSearch, de.cancelButtonLabel);
    expect(words.chartEmpty, de.noDataLabel);
    // ui_core doesn't have this one: the package's own German.
    expect(words.quantity, 'Menge');
    await _show(tester, read(), locale: const Locale('en'));
    expect(words.cancelSearch, 'Cancel search');
    expect(words.chartEmpty, 'No data yet');
    expect(words.sheetDragHandle, 'Drag handle');
    expect(words.toastDismiss, 'Dismiss');
    expect(words.tryAgain, 'Try again');
    expect(words.messageSending, 'Sending');
    expect(words.messageSent, 'Sent');
    expect(words.messageRead, 'Read');
    expect(words.messageFailed, 'Not sent');
    expect(words.messageFromYou, 'You');
    expect(words.removeChip('Tag'), 'Remove Tag');
    expect(words.stepOf(2, 4), 'Step 2 of 4');
    expect(words.pageOf(2, 4), 'Page 2 of 4');
    expect(words.removeFile('a.csv'), 'Remove a.csv');
    expect(words.selectPage, 'Select every row on this page');
    expect(words.selectDate, 'Select date');
    await _show(tester, read(), appWords: true);
    expect(words.weekdayName(1), 'Wochentag 1');
  });
}
