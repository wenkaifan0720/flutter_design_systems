part of '../stint_minimal.dart';

final _stintControls = [
  for (final language in [StintLanguage.ar, StintLanguage.ja, StintLanguage.de])
    MinimalLocalizations.delegateOf(
      _StintControls(
        RawWidgetsLocalizations.forLocale(language.locale),
        StintWords(language),
      ),
      isSupported: (locale) => locale.languageCode == language.name,
    ),
];

// Minimal's own words are English in every locale; the words every look
// shares (the time columns, AM and PM, months, weekdays, digits) come from
// ui_core's translations, and Stint's from its own.
class _StintControls extends MinimalLocalizationsEn {
  _StintControls(super.shared, this.words);
  final StintWords words;

  @override
  String get done => shared.doneButtonLabel;
  @override
  String get breadcrumb => words.breadcrumb;
  @override
  String pageOf(int page, int count) => words.pageOf(page, count);
  // A project's stages.
  @override
  String stepOf(int step, int count) => shared.tourStepLabel(step, count);
  @override
  String get completed => words.stepDone;
  @override
  String get current => words.stepUnderWay;
  // Stint's one carousel turns a task's files.
  @override
  String get previousSlide => words.previousFile;
  @override
  String get nextSlide => words.nextFile;
  @override
  String get sendMessage => words.send;
  @override
  String get reorder => words.dragToMove;
  @override
  String get date => words.date;
  @override
  String get time => words.timeOfDay;
  @override
  List<String> get weekdays => words.weekdayNames;
  @override
  String relativeDay(int days) => words.relativeDay(days);
  @override
  String decrease(String name) => words.adjust(name, increase: false);
  @override
  String increase(String name) => words.adjust(name, increase: true);
  @override
  String clear(String? name) => [shared.clearButtonTooltip, ?name].join(' ');
  @override
  String rowsOf(int first, int last, int count) {
    final range = '${words.number(first)}–${words.number(last)}';
    return switch (words.language) {
      StintLanguage.ar => '$range من ${words.number(count)}',
      StintLanguage.ja => '${words.number(count)}件中 $range件',
      StintLanguage.de => '$range von ${words.number(count)}',
      _ => super.rowsOf(first, last, count),
    };
  }

  @override
  String nothingMatches(String query) => switch (words.language) {
    StintLanguage.ja => '${shared.noResultsLabel}「$query」',
    StintLanguage.de => '${shared.noResultsLabel}: „$query“',
    _ => '${shared.noResultsLabel} «$query»',
  };
}
