// The words a design system reads from RawWidgetsLocalizations in place of
// MaterialLocalizations': each one Material's, in English
// (DefaultMaterialLocalizations) and in every locale ui_core speaks, its
// English regions too (GlobalMaterialLocalizations), one test a word.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        DefaultMaterialLocalizations,
        GlobalMaterialLocalizations,
        MaterialLocalizations;
import 'package:ui_core/ui_core.dart';

typedef _Word = ({
  Object? Function(MaterialLocalizations m) material,
  Object? Function(RawWidgetsLocalizations r) raw,
});

final List<DateTime> _days = [
  DateTime(2025, 3, 3),
  DateTime(2026, 12, 31),
  DateTime(2024, 7, 9),
];

// Material lists the weekdays from Sunday; ui_core takes DateTime's weekday.
const List<int> _fromSunday = [7, 1, 2, 3, 4, 5, 6];

// Each MaterialLocalizations member the design systems read (the 3.2.0
// census), beside the RawWidgetsLocalizations member that says it.
final Map<String, _Word> _words = {
  // Added in 3.2.0.
  'calendarModeButtonLabel': (
    material: (m) => m.calendarModeButtonLabel,
    raw: (r) => r.calendarModeButtonLabel,
  ),
  'closeButtonTooltip': (
    material: (m) => m.closeButtonTooltip,
    raw: (r) => r.closeButtonTooltip,
  ),
  'dateRangeEndLabel': (
    material: (m) => m.dateRangeEndLabel,
    raw: (r) => r.dateRangeEndLabel,
  ),
  'dateRangePickerHelpText': (
    material: (m) => m.dateRangePickerHelpText,
    raw: (r) => r.dateRangePickerHelpText,
  ),
  'dateRangeStartLabel': (
    material: (m) => m.dateRangeStartLabel,
    raw: (r) => r.dateRangeStartLabel,
  ),
  'dialModeButtonLabel': (
    material: (m) => m.dialModeButtonLabel,
    raw: (r) => r.dialModeButtonLabel,
  ),
  'inputDateModeButtonLabel': (
    material: (m) => m.inputDateModeButtonLabel,
    raw: (r) => r.inputDateModeButtonLabel,
  ),
  'inputTimeModeButtonLabel': (
    material: (m) => m.inputTimeModeButtonLabel,
    raw: (r) => r.inputTimeModeButtonLabel,
  ),
  'invalidDateRangeLabel': (
    material: (m) => m.invalidDateRangeLabel,
    raw: (r) => r.invalidDateRangeLabel,
  ),
  'popupMenuLabel': (
    material: (m) => m.popupMenuLabel,
    raw: (r) => r.popupMenuLabel,
  ),
  'scrimLabel': (material: (m) => m.scrimLabel, raw: (r) => r.scrimLabel),
  'selectYearSemanticsLabel': (
    material: (m) => m.selectYearSemanticsLabel,
    raw: (r) => r.selectYearSemanticsLabel,
  ),
  'timePickerHourModeAnnouncement': (
    material: (m) => m.timePickerHourModeAnnouncement,
    raw: (r) => r.timePickerHourModeAnnouncement,
  ),
  'timePickerInputHelpText': (
    material: (m) => m.timePickerInputHelpText,
    raw: (r) => r.timePickerInputHelpText,
  ),
  'timePickerMinuteModeAnnouncement': (
    material: (m) => m.timePickerMinuteModeAnnouncement,
    raw: (r) => r.timePickerMinuteModeAnnouncement,
  ),
  'unspecifiedDate': (
    material: (m) => m.unspecifiedDate,
    raw: (r) => r.unspecifiedDate,
  ),
  'narrowWeekdays': (
    material: (m) => m.narrowWeekdays,
    raw: (r) => [for (final d in _fromSunday) r.formatNarrowWeekday(d)],
  ),
  // ui_core's already, under Material's names.
  'backButtonTooltip': (
    material: (m) => m.backButtonTooltip,
    raw: (r) => r.backButtonTooltip,
  ),
  'bottomSheetLabel': (
    material: (m) => m.bottomSheetLabel,
    raw: (r) => r.bottomSheetLabel,
  ),
  'cutButtonLabel': (
    material: (m) => m.cutButtonLabel,
    raw: (r) => r.cutButtonLabel,
  ),
  'copyButtonLabel': (
    material: (m) => m.copyButtonLabel,
    raw: (r) => r.copyButtonLabel,
  ),
  'pasteButtonLabel': (
    material: (m) => m.pasteButtonLabel,
    raw: (r) => r.pasteButtonLabel,
  ),
  'selectAllButtonLabel': (
    material: (m) => m.selectAllButtonLabel,
    raw: (r) => r.selectAllButtonLabel,
  ),
  'lookUpButtonLabel': (
    material: (m) => m.lookUpButtonLabel,
    raw: (r) => r.lookUpButtonLabel,
  ),
  'searchWebButtonLabel': (
    material: (m) => m.searchWebButtonLabel,
    raw: (r) => r.searchWebButtonLabel,
  ),
  'shareButtonLabel': (
    material: (m) => m.shareButtonLabel,
    raw: (r) => r.shareButtonLabel,
  ),
  'scanTextButtonLabel': (
    material: (m) => m.scanTextButtonLabel,
    raw: (r) => r.scanTextButtonLabel,
  ),
  'dateOutOfRangeLabel': (
    material: (m) => m.dateOutOfRangeLabel,
    raw: (r) => r.dateOutOfRangeLabel,
  ),
  'datePickerHelpText': (
    material: (m) => m.datePickerHelpText,
    raw: (r) => r.datePickerHelpText,
  ),
  'deleteButtonTooltip': (
    material: (m) => m.deleteButtonTooltip,
    raw: (r) => r.deleteButtonTooltip,
  ),
  'drawerLabel': (material: (m) => m.drawerLabel, raw: (r) => r.drawerLabel),
  'modalBarrierDismissLabel': (
    material: (m) => m.modalBarrierDismissLabel,
    raw: (r) => r.modalBarrierDismissLabel,
  ),
  'searchFieldLabel': (
    material: (m) => m.searchFieldLabel,
    raw: (r) => r.searchFieldLabel,
  ),
  'showMenuTooltip': (
    material: (m) => m.showMenuTooltip,
    raw: (r) => r.showMenuTooltip,
  ),
  'timePickerDialHelpText': (
    material: (m) => m.timePickerDialHelpText,
    raw: (r) => r.timePickerDialHelpText,
  ),
  'formatFullDate': (
    material: (m) => _days.map(m.formatFullDate).toList(),
    raw: (r) => _days.map(r.formatFullDate).toList(),
  ),
  'formatMonthYear': (
    material: (m) => _days.map(m.formatMonthYear).toList(),
    raw: (r) => _days.map(r.formatMonthYear).toList(),
  ),
  // Under another name: Material's short date (yMMMd) is ui_core's medium one.
  'formatShortDate': (
    material: (m) => _days.map(m.formatShortDate).toList(),
    raw: (r) => _days.map(r.formatMediumDate).toList(),
  ),
  // Arabic aside (below).
  'formatDecimal': (
    material: (m) => [0, 7, 1234, 1234567].map(m.formatDecimal).toList(),
    raw: (r) => [0, 7, 1234, 1234567].map(r.formatDecimal).toList(),
  ),
  // One left; other counts below.
  'remainingTextFieldCharacterCount': (
    material: (m) => m.remainingTextFieldCharacterCount(1),
    raw: (r) => r.remainingTextFieldCharacterCount(1),
  ),
};

final List<Locale> _locales = [
  ...RawWidgetsLocalizations.supportedLocales,
  for (final region in ['AU', 'CA', 'GB', 'IE', 'IN', 'NZ', 'SG', 'ZA'])
    Locale('en', region),
];

// Where Material's translation says something else, ui_core has the right words: a
// "date of payment" in Hindi, and no phone "coverage" in Romanian and Turkish.
// In Hindi's count of characters a letter is written in two signs.
const Map<String, Set<String>> _mended = {
  'fa': {'popupMenuLabel'},
  'hi': {'dateRangeStartLabel', 'remainingTextFieldCharacterCount'},
  'ro': {'dateOutOfRangeLabel'},
  'tr': {'dateOutOfRangeLabel'},
};

// A design system's own words that extend RawWidgetsLocalizations itself,
// written before 3.2.0: the words added since say English.
class _Older extends RawWidgetsLocalizations {
  const _Older();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final material = <Locale, MaterialLocalizations>{};
  setUpAll(() async {
    for (final locale in _locales) {
      material[locale] = await GlobalMaterialLocalizations.delegate.load(
        locale,
      );
    }
  });

  for (final MapEntry(key: name, value: word) in _words.entries) {
    test('$name: Material\'s, in English and in every locale', () {
      expect(
        word.raw(const DefaultRawWidgetsLocalizations()),
        word.material(const DefaultMaterialLocalizations()),
        reason: 'English',
      );
      for (final locale in _locales) {
        // Arabic's numbers: ui_core writes Arabic's digits, as its dates and
        // Material's dates do; Material's numbers are in Latin digits.
        if (name == 'formatDecimal' && locale.languageCode == 'ar') continue;
        expect(
          word.raw(RawWidgetsLocalizations.forLocale(locale)),
          _mended[locale.languageCode]?.contains(name) ?? false
              ? isNot(word.material(material[locale]!))
              : word.material(material[locale]!),
          reason: '$locale',
        );
      }
    });
  }

  test('a number in Arabic: in Arabic\'s digits, as Material\'s dates are', () {
    final arabic = RawWidgetsLocalizations.forLocale(const Locale('ar'));
    expect(arabic.formatDecimal(1234), '١٬٢٣٤');
    expect(material[const Locale('ar')]!.formatDecimal(1234), '1,234');
    expect(
      arabic.formatMediumDate(DateTime(2025, 3, 3)),
      material[const Locale('ar')]!.formatShortDate(DateTime(2025, 3, 3)),
    );
  });

  test('characters remaining: the count itself where Material\'s '
      'translation writes 1 for every count its "one" covers', () {
    String raw(String language, int n) =>
        RawWidgetsLocalizations.forLocale(Locale(language))
            .remainingTextFieldCharacterCount(n);
    String materials(String language, int n) =>
        material[Locale(language)]!.remainingTextFieldCharacterCount(n);
    expect(materials('ru', 21), isNot(contains('21')));
    expect(raw('ru', 21), contains('21'));
    expect(materials('fr', 0), startsWith('1'));
    expect(raw('fr', 0), startsWith('0'));
    expect(materials('fil', 3), startsWith('1'));
    expect(raw('fil', 3), startsWith('3'));
    // Where Material's form is right, the two agree.
    expect(raw('ru', 5), materials('ru', 5));
    expect(raw('de', 7), materials('de', 7));
  });

  test('narrow weekdays: one letter in English, each language\'s own, from '
      'DateTime.monday to DateTime.sunday', () {
    String days(RawWidgetsLocalizations l) => [
      for (var d = DateTime.monday; d <= DateTime.sunday; d++)
        l.formatNarrowWeekday(d),
    ].join(' ');
    RawWidgetsLocalizations l(String language, [String? region]) =>
        RawWidgetsLocalizations.forLocale(Locale(language, region));
    expect(days(const DefaultRawWidgetsLocalizations()), 'M T W T F S S');
    expect(days(l('de')), 'M D M D F S S');
    expect(days(l('zh')), '一 二 三 四 五 六 日');
    expect(days(l('ar')), 'ن ث ر خ ج س ح');
    expect(days(l('en', 'AU')), 'M. Tu. W. Th. F. Sa. Su.');
    for (final locale in _locales) {
      final names = [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          RawWidgetsLocalizations.forLocale(locale).formatNarrowWeekday(d),
      ];
      expect(names.every((n) => n.isNotEmpty), isTrue, reason: '$locale');
    }
  });

  test('British English: Material\'s spelling and case where it differs '
      'from American', () {
    final british = RawWidgetsLocalizations.forLocale(const Locale('en', 'GB'));
    const american = DefaultRawWidgetsLocalizations();
    expect(british.dialogLabel, 'Dialogue');
    expect(american.dialogLabel, 'Dialog');
    expect(british.bottomSheetLabel, 'Bottom sheet');
    expect(british.lookUpButtonLabel, 'Look up');
    expect(british.popupMenuLabel, 'Pop-up menu');
    expect(british.dateRangeStartLabel, 'Start date');
    expect(british.dateRangeEndLabel, 'End date');
    // Canada's are American English's.
    expect(
      RawWidgetsLocalizations.forLocale(const Locale('en', 'CA')).dialogLabel,
      'Dialog',
    );
  });

  test('words that extend RawWidgetsLocalizations itself say the words '
      'added in 3.2.0 in English', () {
    const RawWidgetsLocalizations older = _Older();
    const english = DefaultMaterialLocalizations();
    for (final name in [
      'calendarModeButtonLabel',
      'closeButtonTooltip',
      'dateRangeEndLabel',
      'dateRangePickerHelpText',
      'dateRangeStartLabel',
      'dialModeButtonLabel',
      'inputDateModeButtonLabel',
      'inputTimeModeButtonLabel',
      'invalidDateRangeLabel',
      'popupMenuLabel',
      'scrimLabel',
      'selectYearSemanticsLabel',
      'timePickerHourModeAnnouncement',
      'timePickerInputHelpText',
      'timePickerMinuteModeAnnouncement',
      'unspecifiedDate',
      'narrowWeekdays',
    ]) {
      expect(
        _words[name]!.raw(older),
        _words[name]!.material(english),
        reason: name,
      );
    }
  });
}
