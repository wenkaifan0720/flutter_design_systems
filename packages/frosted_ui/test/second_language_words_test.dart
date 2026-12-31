// Frosted's parts in a second language: a week strip's day names, a date
// block's month and date, an avatar group and a file's size. With the app's
// own words for Frosted (a FrostedLocalizations of its own) beside ui_core's,
// they show and say no English; with none of the app's, the names and sizes
// are ui_core's. Day and month names and sizes, longer in another language,
// fit at 390 px and at 200 % text in German, Arabic and Hindi.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends FrostedLocalizationsEn {
  const _German();

  static const _months = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];

  @override
  String monthName(int month) => _months[month - 1];
  @override
  String namesAndMore(String names, int more) => '$names und $more weitere';
}

class _GermanDelegate extends LocalizationsDelegate<FrostedLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<FrostedLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Mon|Tue|Wed|Thu|Fri|Sat|Sun|Oct|and \d+ more|KB)\b',
  caseSensitive: false,
);

Widget _parts() => ListView(
  children: [
    FrostedWeekStrip(
      start: DateTime(2026, 10, 26),
      days: const [
        FrostedDayStatus.complete,
        FrostedDayStatus.complete,
        FrostedDayStatus.missed,
        FrostedDayStatus.current,
        FrostedDayStatus.upcoming,
        FrostedDayStatus.upcoming,
        FrostedDayStatus.upcoming,
      ],
    ),
    FrostedDateBlock(DateTime(2026, 10, 1)),
    const FrostedAvatarGroup([
      'Maren Holt',
      'Jonas Reyes',
      'Ines Park',
    ], total: 7),
    FrostedFileUpload(
      labelText: 'Anhänge',
      onPressed: () {},
      files: const [FrostedUploadFile(Text('vertrag.pdf'), bytes: 1572864)],
    ),
  ],
);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

String _wednesday() => upperCaseFor(
  _german.formatShortWeekday(DateTime.wednesday),
  const Locale('de'),
);

void _fits(WidgetTester tester) {
  for (final part in [
    find.byType(FrostedDateBlock),
    find.byType(FrostedWeekStrip),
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
    FrostedApp(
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
  testWidgets('in German with the app\'s words for Frosted, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.text('Okt'), findsOne);
    // The app's months are German's own, so the date has German's order.
    expect(find.bySemanticsLabel('1. Okt.'), findsOne);
    expect(find.text(_wednesday()), findsOne);
    expect(find.text('1,5 MB'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, the day and month names and sizes are ui_core\'s',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      final words = _words(tester);
      expect(
        words.where(
          RegExp(r'\b(Mon|Tue|Wed|Thu|Fri|Sat|Sun|Oct|KB)\b').hasMatch,
        ),
        isEmpty,
        reason: '$words',
      );
      expect(find.text(_german.formatShortMonth(DateTime(2026, 10))), findsOne);
      expect(
        find.bySemanticsLabel(_german.formatShortMonthDay(DateTime(2026, 10))),
        findsOne,
      );
      expect(find.text(_wednesday()), findsOne);
      expect(find.text('1,5 MB'), findsOne);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets(
      '$language: day and month names and sizes fit at 390 px and at 200 % text',
      (tester) async {
        await _show(tester, _parts(), locale: Locale(language), textScale: 2);
        final words = RawWidgetsLocalizations.forLocale(Locale(language));
        expect(
          find.text(words.formatFileSize(1572864, binary: true)),
          findsOne,
        );
        expect(find.text(words.formatShortMonth(DateTime(2026, 10))), findsOne);
        _fits(tester);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets("Frosted's own words that ui_core has: ui_core's in German, "
      "Frosted's in English, the app's when it gives them", (tester) async {
    late FrostedLocalizations words;
    Widget read() => Builder(
      builder: (context) {
        words = FrostedLocalizations.of(context);
        return const SizedBox();
      },
    );
    final de = RawWidgetsLocalizations.forLocale(const Locale('de'));
    await _show(tester, read());
    expect(words.done, de.doneButtonLabel);
    expect(words.tryAgain, de.retryButtonLabel);
    expect(words.notifications, de.toasterRegionLabel);
    expect(words.month, de.dateFieldMonthLabel);
    expect(words.selectAll, de.selectAllButtonLabel);
    expect(words.unreadNotifications(0), de.toasterRegionLabel);
    expect(words.working, de.loadingLabel);
    expect(words.backTo('Konto'), 'Zurück zu Konto');
    expect(words.dayCurrent, de.currentDateLabel);
    expect(words.previous, de.previousPageTooltip);
    expect(words.next, de.nextPageTooltip);
    expect(words.page(2, 5), de.positionLabel(2, 5));
    expect(words.step(2, 5), de.tourStepLabel(2, 5));
    expect(words.remove, de.tagInputDeleteLabel);
    expect(words.rating(4, 5), de.ratingValueLabel(4, 5));
    expect(words.selectDate, de.datePickerHelpText);
    expect(words.selectTime, de.timePickerDialHelpText);
    expect(words.hour, de.timePickerHourLabel);
    expect(words.minute, de.timePickerMinuteLabel);
    expect(words.am, de.anteMeridiemAbbreviation);
    expect(words.pm, de.postMeridiemAbbreviation);
    expect(
      words.fullDate(DateTime(2026, 11, 9)),
      de.formatFullDate(DateTime(2026, 11, 9)),
    );
    expect(
      words.shortDate(DateTime(2026, 11, 9)),
      de.formatMediumDate(DateTime(2026, 11, 9)),
    );
    expect(words.oneTimeCode, de.oneTimeCodeLabel);
    expect(words.resize, de.splitViewHandleLabel);
    expect(words.hue, de.colorChannelLabel(RawColorChannel.hue));
    expect(words.opacity, de.colorChannelLabel(RawColorChannel.alpha));
    expect(words.send, de.sendButtonLabel);
    expect(words.pullToRefresh, de.pullToRefreshLabel);
    // ui_core doesn't have this one: Frosted's own German.
    expect(words.quickActions, 'Schnellaktionen');
    await _show(tester, read(), locale: const Locale('en'));
    expect(words.send, 'Send');
    expect(words.pullToRefresh, 'Pull to refresh');
    expect(words.quickActions, 'Quick actions');
    expect(words.done, 'Done');
    expect(words.tryAgain, 'Try again');
    expect(words.notifications, 'Notifications');
    expect(words.month, 'Month');
    expect(words.selectAll, 'Select all');
    expect(words.unreadNotifications(0), 'Notifications');
    expect(words.working, 'Working…');
    expect(words.backTo('Konto'), 'Back to Konto');
    expect(words.dayCurrent, 'today');
    expect(words.previous, 'Previous');
    expect(words.next, 'Next');
    expect(words.page(2, 5), 'Page 2 of 5');
    expect(words.step(2, 5), 'Step 2 of 5');
    expect(words.remove, 'Remove');
    expect(words.rating(4, 5), '4 of 5');
    expect(words.selectDate, 'Select a date');
    expect(words.selectTime, 'Select a time');
    expect(words.hour, 'Hour');
    expect(words.minute, 'Minute');
    expect(words.am, 'AM');
    expect(words.pm, 'PM');
    expect(words.fullDate(DateTime(2026, 11, 9)), 'Monday, November 9, 2026');
    expect(words.shortDate(DateTime(2026, 11, 9)), 'Nov 9, 2026');
    expect(words.oneTimeCode, 'One-time code');
    expect(words.resize, 'Resize');
    expect(words.hue, 'Hue');
    expect(words.opacity, 'Opacity');
    await _show(tester, read(), appWords: true);
    expect(words, isA<_German>());
  });
}
