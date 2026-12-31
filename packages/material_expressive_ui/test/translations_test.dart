// Material Expressive in another language: every text has a translation in the 30
// languages of ui_core, and a date is typed in the language's own order. What
// its components show is looked through in
// site/examples/test/no_english_left_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/date_layout.dart';
import 'package:material_expressive_ui/src/material_expressive/internal/texts.dart';
import 'package:ui_core_test/no_english_left.dart';

Future<ExpressiveLocalizations> _in(WidgetTester tester, Locale locale) async {
  late ExpressiveLocalizations words;
  await tester.pumpWidget(
    Localizations(
      key: UniqueKey(),
      locale: locale,
      delegates: RawWidgetsLocalizations.delegates,
      child: Builder(
        builder: (context) {
          words = ExpressiveLocalizations.of(context);
          return const SizedBox();
        },
      ),
    ),
  );
  return words;
}

Map<String, String> _said(ExpressiveLocalizations l) => {
  'cancelSearch': l.cancelSearch,
  'showSuggestions': l.showSuggestions,
  'sheetDragHandle': l.sheetDragHandle,
  'toolbarExpand': l.toolbarExpand,
  'toolbarCollapse': l.toolbarCollapse,
  'fabMenu': l.fabMenu,
  'toastDismiss': l.toastDismiss,
  'tryAgain': l.tryAgain,
  'reorder': l.reorder,
  'quantity': l.quantity,
  'messageSending': l.messageSending,
  'messageSent': l.messageSent,
  'messageRead': l.messageRead,
  'messageFailed': l.messageFailed,
  'messageFromYou': l.messageFromYou,
  'removeChip': l.removeChip('1'),
  'codeInput': l.codeInput(6),
  'decrease': l.decrease('1'),
  'increase': l.increase('1'),
  'stepOf': l.stepOf(1, 3),
  'allStepsDone': l.allStepsDone(3),
  'selectDate': l.selectDate,
  'selectDates': l.selectDates,
  'enterDates': l.enterDates,
  'selectedDate': l.selectedDate,
  'enteredDate': l.enteredDate,
  'startDate': l.startDate,
  'endDate': l.endDate,
  'date': l.date,
  'inRange': l.inRange,
  'toDateInput': l.toDateInput,
  'toCalendar': l.toCalendar,
  'toYears': l.toYears,
  'toDays': l.toDays,
  'badDatePattern': l.badDatePattern,
  'dateNotAllowed': l.dateNotAllowed,
  'endBeforeStart': l.endBeforeStart,
  'outOfYears': l.outOfYears(1900, 2100),
  'goToYear': l.goToYear(2030),
  'selectTime': l.selectTime,
  'enterTime': l.enterTime,
  'period': l.period,
  'hour': l.hour,
  'minute': l.minute,
  'selectHour': l.selectHour,
  'selectMinute': l.selectMinute,
  'toKeyboard': l.toKeyboard,
  'toDial': l.toDial,
  'toScroll': l.toScroll,
  'badHour': l.badHour,
  'badMinute': l.badMinute,
  'breadcrumbs': l.breadcrumbs,
  'moreBreadcrumbs': l.moreBreadcrumbs,
  'pagination': l.pagination,
  'goToPage': l.goToPage(3),
  'chartEmpty': l.chartEmpty,
  'fileInput': l.fileInput,
  'chooseFiles': l.chooseFiles,
  'removeFile': l.removeFile('1'),
  'selectPage': l.selectPage,
  'selectRow': l.selectRow,
  'colorHex': l.colorHex,
  'chartSeries': l.chartSeries('1', 3, '1', '9'),
  'chartSeriesEmpty': l.chartSeriesEmpty('1'),
  'amountWas': l.amountWas('1', '2'),
};

// The text is the same in some languages: "Minute" in German, "Date" in
// French, "5, was 7" in Dutch.
const _alike = {'minute', 'date', 'amountWas'};

void main() {
  testWidgets('no text is English in another language', (tester) async {
    final english = _said(await _in(tester, const Locale('en')));
    expect(english, _said(ExpressiveLocalizations.english));
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      if (locale.languageCode == 'en') continue;
      final said = _said(await _in(tester, locale));
      expect(
        [
          for (final MapEntry(:key, :value) in said.entries)
            if (value == english[key] && !_alike.contains(key)) key,
        ],
        isEmpty,
        reason: '$locale',
      );
    }
  });

  testOneTextChanged<ExpressiveLocalizations>(
    app: _AppTexts.new,
    of: ExpressiveLocalizations.of,
    texts: {
      'tryAgain': (t) => t.tryAgain,
      'back': (t) => t.back,
      'cancel': (t) => t.cancel,
      for (final name in _said(ExpressiveLocalizations.english).keys)
        name: (t) => _said(t)[name]!,
    },
  );

  test('every language has every text of the package', () {
    expect(expressiveTexts, hasLength(29));
    final names = expressiveTexts['de']!.keys.toSet();
    for (final MapEntry(:key, :value) in expressiveTexts.entries) {
      expect(value.keys.toSet(), names, reason: key);
    }
  });

  testWidgets('the words round a value', (tester) async {
    final de = await _in(tester, const Locale('de'));
    expect(de.goToYear(2030), 'Zum Jahr 2030');
    expect(de.datePattern, 'TT.MM.JJJJ');
    expect(de.badDatePattern, 'Format TT.MM.JJJJ verwenden');
    expect(de.increase('Menge'), 'Menge erhöhen');
    final ar = await _in(tester, const Locale('ar'));
    expect(ar.goToYear(2030), 'الانتقال إلى ٢٠٣٠');
    expect(ar.badDatePattern, 'استخدم الصيغة ${ar.datePattern}');
    final gb = await _in(tester, const Locale('en', 'GB'));
    expect(gb.datePattern, 'DD/MM/YYYY');
    expect(gb.badDatePattern, 'Use the form DD/MM/YYYY');
  });

  test('a date is typed in the order of the language', () {
    DateLayout layout(String language, [String? country]) => DateLayout(
      RawWidgetsLocalizations.forLocale(Locale(language, country)),
    );
    final day = DateTime(2026, 5, 4);
    expect(layout('en').hint, 'MM/DD/YYYY');
    expect(layout('en').text(day), '05/04/2026');
    expect(layout('en').read('05042026'), (2026, 5, 4));
    expect(layout('en').spaced('050'), '05/0');
    expect(layout('de').text(day), '04.05.2026');
    expect(layout('de').read('04052026'), (2026, 5, 4));
    expect(layout('de').spaced('04'), '04');
    expect(layout('de').spaced('04052026'), '04.05.2026');
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      final own = DateLayout(RawWidgetsLocalizations.forLocale(locale));
      final digits = own.text(day).replaceAll(RegExp(r'\D'), '');
      expect(digits, hasLength(DateLayout.digits), reason: '$locale');
      expect(own.read(digits), (2026, 5, 4), reason: '$locale');
      expect(own.spaced(digits), own.text(day), reason: '$locale');
    }
  });
}

/// An app's own words for one text.
class _AppTexts extends ExpressiveLocalizations {
  _AppTexts(super.locale) : super.forLocale();

  @override
  String get tryAgain => 'Once more';
}
