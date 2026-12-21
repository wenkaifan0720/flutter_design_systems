part of '../stint_ledger.dart';

// Ledger's own words are English in every locale; Stint's words stand in for
// the ones its screens say, in the app's language.
class _StintControlsDelegate
    extends LocalizationsDelegate<LedgerLocalizations> {
  const _StintControlsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<LedgerLocalizations> load(Locale locale) => SynchronousFuture(
    _StintControls(
      StintWords(
        StintLanguage.values.firstWhere(
          (l) => l.name == locale.languageCode,
          orElse: () => StintLanguage.en,
        ),
      ),
    ),
  );

  @override
  bool shouldReload(_StintControlsDelegate old) => false;
}

class _StintControls extends LedgerLocalizations {
  const _StintControls(this.words);
  final StintWords words;

  @override
  String get breadcrumb => words.breadcrumb;
  @override
  String get currentPage => words.currentPage;
  // Stint's one carousel turns a task's files.
  @override
  String get pages => words.pages;
  @override
  String pageLabel(int page, int count) => words.pageOf(page, count);
  @override
  String backTo(String place) => words.backTo(place);
  // A span's two ends, in the app's language; Ledger's own in English.
  RawWidgetsLocalizations get _shared =>
      RawWidgetsLocalizations.forLocale(Locale(words.language.name));
  @override
  String get rangeFrom => words.language == StintLanguage.en
      ? super.rangeFrom
      : _shared.dateRangeStartLabel;
  @override
  String get rangeTo => words.language == StintLanguage.en
      ? super.rangeTo
      : _shared.dateRangeEndLabel;
}
