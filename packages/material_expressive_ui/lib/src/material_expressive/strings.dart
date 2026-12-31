/// The texts that the components have by themselves, and their translations.
///
/// The texts that all design systems share are in ui_core's
/// [RawWidgetsLocalizations].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/date_layout.dart';
import 'internal/texts.dart';

export 'package:ui_core/ui_core.dart'
    show DefaultRawWidgetsLocalizations, RawWidgetsLocalizations;

/// The texts of the components that ui_core's [RawWidgetsLocalizations] doesn't
/// have, in each of its languages.
///
/// To change them, or for another language, give the texts to the constructor,
/// and load them with a `LocalizationsDelegate<ExpressiveLocalizations>` of
/// your own.
///
/// ```dart
/// import 'package:flutter/foundation.dart';
/// import 'package:flutter/widgets.dart';
/// import 'package:material_expressive_ui/material_expressive_ui.dart';
///
/// class FrenchWords extends DefaultRawWidgetsLocalizations {
///   const FrenchWords();
///
///   @override
///   String get cancelButtonLabel => 'Annuler';
/// }
///
/// class French<T> extends LocalizationsDelegate<T> {
///   const French(this.words);
///
///   final T words;
///
///   @override
///   bool isSupported(Locale locale) => locale.languageCode == 'fr';
///
///   @override
///   Future<T> load(Locale locale) => SynchronousFuture(words);
///
///   @override
///   bool shouldReload(French<T> old) => false;
/// }
///
/// const frenchDelegates = <LocalizationsDelegate<dynamic>>[
///   French<RawWidgetsLocalizations>(FrenchWords()),
///   French<ExpressiveLocalizations>(
///     ExpressiveLocalizations(selectDate: 'Choisir une date'),
///   ),
/// ];
/// ```
@immutable
class ExpressiveLocalizations {
  /// The texts in English, with those you give in their place.
  const ExpressiveLocalizations({
    this.cancelSearch = 'Cancel search',
    this.showSuggestions = 'Show suggestions',
    this.sheetDragHandle = 'Drag handle',
    this.toolbarExpand = 'Expand toolbar',
    this.toolbarCollapse = 'Collapse toolbar',
    this.fabMenu = 'FAB menu',
    this.toastDismiss = 'Dismiss',
    this.tryAgain = 'Try again',
    this.reorder = 'Reorder',
    this.quantity = 'Quantity',
    this.messageSending = 'Sending',
    this.messageSent = 'Sent',
    this.messageRead = 'Read',
    this.messageFailed = 'Not sent',
    this.messageFromYou = 'You',
    this.removeChip = _removeChip,
    this.rated = _rated,
    this.rate = _rate,
    this.codeInput = _codeInput,
    this.decrease = _decrease,
    this.increase = _increase,
    this.stepOf = _stepOf,
    this.allStepsDone = _allStepsDone,
    this.selectDate = 'Select date',
    this.selectDates = 'Select dates',
    this.enterDates = 'Enter dates',
    this.selectedDate = 'Selected date',
    this.enteredDate = 'Entered date',
    this.startDate = 'Start date',
    this.endDate = 'End date',
    this.date = 'Date',
    this.datePattern = 'MM/DD/YYYY',
    this.inRange = 'In range',
    this.toDateInput = 'Type a date',
    this.toCalendar = 'Pick from the calendar',
    this.toYears = 'Choose a year',
    this.toDays = 'Back to the days',
    this.badDatePattern = 'Use the form MM/DD/YYYY',
    this.dateNotAllowed = "This date can't be chosen",
    this.endBeforeStart = 'The end comes before the start',
    this.outOfYears = _outOfYears,
    this.goToYear = _goToYear,
    this.selectTime = 'Select time',
    this.enterTime = 'Enter time',
    this.am = 'AM',
    this.pm = 'PM',
    this.period = 'AM or PM',
    this.hour = 'Hour',
    this.minute = 'Minute',
    this.selectHour = 'Select hour',
    this.selectMinute = 'Select minutes',
    this.toKeyboard = 'Type the time',
    this.toDial = 'Pick on the dial',
    this.toScroll = 'Scroll to the time',
    this.badHour = 'Enter a valid hour',
    this.badMinute = 'Enter a valid minute',
    this.hours = _hours,
    this.oClock = _oClock,
    this.minutes = _minutes,
    this.breadcrumbs = 'Breadcrumbs',
    this.moreBreadcrumbs = 'Show the folded steps',
    this.pagination = 'Pagination',
    this.goToPage = _goToPage,
    this.pageOf = _carouselPage,
    this.chartEmpty = 'No data yet',
    this.fileInput = 'File input',
    this.chooseFiles = 'Choose files',
    this.removeFile = _removeFile,
    this.selectPage = 'Select every row on this page',
    this.selectRow = 'Select row',
    this.colorHex = 'Hex',
    this.weekdayName = _weekdayName,
    this.chartBand = _chartBand,
    this.chartSeries = _chartSeries,
    this.chartSeriesEmpty = _chartSeriesEmpty,
    this.amountWas = _amountWas,
  }) : _shared = const DefaultRawWidgetsLocalizations(),
       _time = null,
       _material = null;

  /// The texts of [own], with those of the app's language where [own] is in
  /// English.
  ExpressiveLocalizations._bound(
    ExpressiveLocalizations own,
    this._shared, [
    RawWidgetsLocalizations? time,
    _MaterialWords? material,
    bool english = true,
  ]) : _time = time,
       _material = material,
       cancelSearch = _MaterialWords.pick(
         material,
         own.cancelSearch,
         (l) => l.cancelButtonLabel,
       ),
       showSuggestions = _MaterialWords.text(
         material,
         'showSuggestions',
         own.showSuggestions,
       ),
       sheetDragHandle = _MaterialWords.pick(
         material,
         own.sheetDragHandle,
         (l) => l.dragHandleLabel,
       ),
       toolbarExpand = _MaterialWords.pick(
         material,
         own.toolbarExpand,
         (l) => l.collapsedIconTapHint,
       ),
       toolbarCollapse = _MaterialWords.pick(
         material,
         own.toolbarCollapse,
         (l) => l.expandedIconTapHint,
       ),
       fabMenu = _MaterialWords.pick(
         material,
         own.fabMenu,
         (l) => l.popupMenuLabel,
       ),
       toastDismiss = _MaterialWords.pick(
         material,
         own.toastDismiss,
         (l) => l.modalBarrierDismissLabel,
       ),
       tryAgain = _MaterialWords.pick(
         material,
         own.tryAgain,
         (l) => l.retryButtonLabel,
       ),
       reorder = _MaterialWords.pick(
         material,
         own.reorder,
         (l) => l.dragHandleLabel,
       ),
       quantity = _MaterialWords.text(material, 'quantity', own.quantity),
       messageSending = _MaterialWords.pick(
         material,
         own.messageSending,
         (l) => l.chatMessageSendingLabel,
       ),
       messageSent = _MaterialWords.pick(
         material,
         own.messageSent,
         (l) => l.chatMessageSentLabel,
       ),
       messageRead = _MaterialWords.pick(
         material,
         own.messageRead,
         (l) => l.chatMessageReadLabel,
       ),
       messageFailed = _MaterialWords.pick(
         material,
         own.messageFailed,
         (l) => l.chatMessageFailedLabel,
       ),
       messageFromYou = _MaterialWords.pick(
         material,
         own.messageFromYou,
         (l) => l.chatMessageFromYouLabel,
       ),
       removeChip = _MaterialWords.pick(
         material,
         own.removeChip,
         (l) => l.removeForLabel,
       ),
       rated = _MaterialWords.pick(
         material,
         own.rated,
         (l) =>
             (value, max) => l.ratingValueLabel(
               l.parseDecimal(value)?.toDouble() ?? 0,
               max,
             ),
       ),
       rate = _MaterialWords.pick(
         material,
         own.rate,
         (l) =>
             (index, max) => l.ratingValueLabel(index.toDouble(), max),
       ),
       codeInput = material == null
           ? own.codeInput
           : ((length) => material.texts.text(
               'codeInput',
               own.codeInput(length),
               {'length': material.words.formatDecimal(length)},
             )),
       decrease = _MaterialWords.pick(
         material,
         own.decrease,
         (l) => l.decreaseForLabel,
       ),
       increase = _MaterialWords.pick(
         material,
         own.increase,
         (l) => l.increaseForLabel,
       ),
       stepOf = _MaterialWords.pick(
         material,
         own.stepOf,
         (l) => l.tourStepLabel,
       ),
       allStepsDone = _MaterialWords.pick(
         material,
         own.allStepsDone,
         (l) =>
             (count) => [
               l.tourStepLabel(count, count),
               l.workStateLabel(RawWorkState.done),
             ].join(l.listSeparator),
       ),
       selectDate = _MaterialWords.say(
         material,
         (l) => l.datePickerHelpText,
         own.selectDate,
       ),
       selectDates = _MaterialWords.say(
         material,
         (l) => l.dateRangePickerHelpText,
         own.selectDates,
       ),
       enterDates = _MaterialWords.say(
         material,
         (l) => l.dateRangePickerHelpText,
         own.enterDates,
       ),
       selectedDate = _MaterialWords.text(
         material,
         'selectedDate',
         own.selectedDate,
       ),
       enteredDate = _MaterialWords.text(
         material,
         'enteredDate',
         own.enteredDate,
       ),
       startDate = _MaterialWords.say(
         material,
         (l) => l.dateRangeStartLabel,
         own.startDate,
       ),
       endDate = _MaterialWords.say(
         material,
         (l) => l.dateRangeEndLabel,
         own.endDate,
       ),
       date = _MaterialWords.say(material, (l) => l.unspecifiedDate, own.date),
       datePattern = material == null
           ? own.datePattern
           : DateLayout(material.words).hint,
       inRange = _MaterialWords.text(material, 'inRange', own.inRange),
       toDateInput = _MaterialWords.say(
         material,
         (l) => l.inputDateModeButtonLabel,
         own.toDateInput,
       ),
       toCalendar = _MaterialWords.say(
         material,
         (l) => l.calendarModeButtonLabel,
         own.toCalendar,
       ),
       toYears = _MaterialWords.say(
         material,
         (l) => l.selectYearSemanticsLabel,
         own.toYears,
       ),
       toDays = _MaterialWords.text(material, 'toDays', own.toDays),
       badDatePattern = material == null
           ? own.badDatePattern
           : material.texts.text(
               'badDatePattern',
               own.badDatePattern.replaceAll(
                 own.datePattern,
                 DateLayout(material.words).hint,
               ),
               {'pattern': DateLayout(material.words).hint},
             ),
       dateNotAllowed = _MaterialWords.say(
         material,
         (l) => l.dateOutOfRangeLabel,
         own.dateNotAllowed,
       ),
       endBeforeStart = _MaterialWords.say(
         material,
         (l) => l.invalidDateRangeLabel,
         own.endBeforeStart,
       ),
       outOfYears = material == null
           ? own.outOfYears
           : ((first, last) => material.texts.text(
               'outOfYears',
               own.outOfYears(first, last),
               {'first': material.figure(first), 'last': material.figure(last)},
             )),
       goToYear = material == null
           ? own.goToYear
           : ((year) => material.texts.text('goToYear', own.goToYear(year), {
               'year': material.figure(year),
             })),
       selectTime = _MaterialWords.say(
         material,
         (l) => l.timePickerDialHelpText,
         own.selectTime,
       ),
       enterTime = _MaterialWords.say(
         material,
         (l) => l.timePickerInputHelpText,
         own.enterTime,
       ),
       am = _timeWord(time, english, (l) => l.anteMeridiemAbbreviation, own.am),
       pm = _timeWord(time, english, (l) => l.postMeridiemAbbreviation, own.pm),
       period = _timeWord(
         time,
         english,
         (l) => l.timeFieldDayPeriodLabel,
         own.period,
       ),
       hour = _timeWord(time, english, (l) => l.timePickerHourLabel, own.hour),
       minute = _timeWord(
         time,
         english,
         (l) => l.timePickerMinuteLabel,
         own.minute,
       ),
       selectHour = _MaterialWords.say(
         material,
         (l) => l.timePickerHourModeAnnouncement,
         own.selectHour,
       ),
       selectMinute = _MaterialWords.say(
         material,
         (l) => l.timePickerMinuteModeAnnouncement,
         own.selectMinute,
       ),
       toKeyboard = _MaterialWords.say(
         material,
         (l) => l.inputTimeModeButtonLabel,
         own.toKeyboard,
       ),
       toDial = _MaterialWords.say(
         material,
         (l) => l.dialModeButtonLabel,
         own.toDial,
       ),
       toScroll = _MaterialWords.text(material, 'toScroll', own.toScroll),
       badHour = _MaterialWords.text(material, 'badHour', own.badHour),
       badMinute = _MaterialWords.text(material, 'badMinute', own.badMinute),
       hours = _MaterialWords.pick(
         material,
         own.hours,
         (l) =>
             (n) => '${l.timePickerHourLabel} ${l.formatDecimal(n)}',
       ),
       oClock = _MaterialWords.pick(
         material,
         own.oClock,
         (l) =>
             (n) => '${l.timePickerHourLabel} ${l.formatDecimal(n)}',
       ),
       minutes = _MaterialWords.pick(
         material,
         own.minutes,
         (l) =>
             (n) => '${l.timePickerMinuteLabel} ${l.formatDecimal(n)}',
       ),
       breadcrumbs = _MaterialWords.pick(
         material,
         own.breadcrumbs,
         (l) => l.breadcrumbLabel,
       ),
       moreBreadcrumbs = _MaterialWords.pick(
         material,
         own.moreBreadcrumbs,
         (l) => l.showMoreLabel,
       ),
       pagination = _MaterialWords.pick(
         material,
         own.pagination,
         (l) => l.paginationLabel,
       ),
       goToPage = material == null
           ? own.goToPage
           : ((page) => material.texts.text('goToPage', own.goToPage(page), {
               'page': material.words.formatDecimal(page),
             })),
       pageOf = _MaterialWords.pick(
         material,
         own.pageOf,
         (l) => l.positionLabel,
       ),
       chartEmpty = _MaterialWords.pick(
         material,
         own.chartEmpty,
         (l) => l.noDataLabel,
       ),
       fileInput = _MaterialWords.pick(
         material,
         own.fileInput,
         (l) => l.dropFilesLabel,
       ),
       chooseFiles = _MaterialWords.pick(
         material,
         own.chooseFiles,
         (l) => l.chooseFilesButtonLabel,
       ),
       removeFile = _MaterialWords.pick(
         material,
         own.removeFile,
         (l) => l.removeForLabel,
       ),
       selectPage = _MaterialWords.pick(
         material,
         own.selectPage,
         (l) => l.selectAllButtonLabel,
       ),
       selectRow = _MaterialWords.pick(
         material,
         own.selectRow,
         (l) => l.selectRowLabel,
       ),
       colorHex = _MaterialWords.pick(
         material,
         own.colorHex,
         (l) => l.hexColorLabel,
       ),
       weekdayName = material == null || material.english
           ? own.weekdayName
           : material.words.formatShortWeekday,
       chartBand = material == null
           ? own.chartBand
           : ((band, low, high) => _MaterialWords.say(
               material,
               (l) => '$band: ${l.chartRangeLabel(low, high)}',
               own.chartBand(band, low, high),
             )),
       chartSeries = _MaterialWords.pick(
         material,
         own.chartSeries,
         (l) =>
             (series, count, low, high) => [
               '$series: ${l.chartPointCountLabel(count)}',
               l.chartRangeLabel(low, high),
             ].join(l.listSeparator),
       ),
       chartSeriesEmpty = _MaterialWords.pick(
         material,
         own.chartSeriesEmpty,
         (l) =>
             (series) => '$series: ${l.noDataLabel}',
       ),
       amountWas = material == null
           ? own.amountWas
           : ((amount, was) => material.texts.text(
               'amountWas',
               own.amountWas(amount, was),
               {'amount': amount, 'was': was},
             ));

  /// The texts in English.
  static const ExpressiveLocalizations english = ExpressiveLocalizations();

  /// Loads the texts for the app's language. An `ExpressiveApp` has it already.
  ///
  /// It has the languages of [RawWidgetsLocalizations]. Texts that you give in
  /// a delegate of your own come first.
  static const LocalizationsDelegate<ExpressiveLocalizations> delegate =
      _ExpressiveLocalizationsDelegate();

  /// The texts for [context], in English when there is no delegate.
  static ExpressiveLocalizations of(BuildContext context) {
    final installed = Localizations.of<RawWidgetsLocalizations>(
      context,
      RawWidgetsLocalizations,
    );
    final shared = installed ?? const DefaultRawWidgetsLocalizations();
    final loaded = Localizations.of<ExpressiveLocalizations>(
      context,
      ExpressiveLocalizations,
    );
    final own =
        context
            .dependOnInheritedWidgetOfExactType<ExpressiveLocalizationsScope>()
            ?.strings ??
        loaded ??
        english;
    final time = !identical(own, english)
        ? null
        : installed ??
              (loaded == null
                  ? null
                  : _inLanguage(Localizations.localeOf(context)));
    // Over [english], the pickers' words Material says too, in the app's
    // language as its RawWidgetsLocalizations say them under Material's
    // names, as Material's own pickers read them.
    final material = !identical(own, english) ? null : installed;
    if (identical(own._shared, shared) && time == null && material == null) {
      return own;
    }
    final last = _bindings[own];
    if (last != null &&
        identical(last._shared, shared) &&
        identical(last._time, time) &&
        identical(last._material?.words, material)) {
      return last;
    }
    return _bindings[own] = ExpressiveLocalizations._bound(
      own,
      shared,
      time,
      material == null
          ? null
          : _MaterialWords(
              material,
              texts: RawTranslations.of(context, expressiveTexts),
              english:
                  Localizations.maybeLocaleOf(context)?.languageCode == 'en',
            ),
      time.runtimeType == DefaultRawWidgetsLocalizations ||
          Localizations.maybeLocaleOf(context)?.languageCode == 'en',
    );
  }

  /// The shared texts for a [locale].
  static RawWidgetsLocalizations _inLanguage(Locale locale) =>
      _languages.putIfAbsent(
        locale.toLanguageTag(),
        () => RawWidgetsLocalizations.forLocale(locale),
      );

  static final Map<String, RawWidgetsLocalizations> _languages =
      <String, RawWidgetsLocalizations>{};

  /// The shared text in the app's language; in English, [own] where the two
  /// differ.
  static String _timeWord(
    RawWidgetsLocalizations? words,
    bool english,
    String Function(RawWidgetsLocalizations words) word,
    String own,
  ) {
    if (words == null) return own;
    final said = word(words);
    return english && said == word(const DefaultRawWidgetsLocalizations())
        ? own
        : said;
  }

  /// Keeps the texts that were made for a language.
  static final Expando<ExpressiveLocalizations> _bindings =
      Expando<ExpressiveLocalizations>('ExpressiveLocalizations');

  /// The texts that all design systems share.
  final RawWidgetsLocalizations _shared;

  /// The texts of the time picker in the app's language.
  final RawWidgetsLocalizations? _time;

  /// The texts of the pickers in the app's language.
  final _MaterialWords? _material;

  // Chrome.

  /// The back button.
  String get back => _shared.backButtonTooltip;

  /// The button that closes something.
  String get close => _shared.closeButtonLabel;

  /// The button that opens a menu with more actions.
  String get moreOptions => _shared.splitButtonMenuLabel;

  /// The hint of a search field.
  String get search => _shared.searchFieldLabel;

  /// The back button of the search page.
  final String cancelSearch;

  /// The button that clears a search field.
  String get clearSearch => _shared.clearButtonTooltip;

  /// The button that shows the password.
  String get showPassword => _shared.showPasswordLabel;

  /// The button that hides the password.
  String get hidePassword => _shared.hidePasswordLabel;

  /// The button that opens the list of a combobox.
  final String showSuggestions;

  /// The handle of a bottom sheet.
  final String sheetDragHandle;

  /// The action that closes a bottom sheet.
  String get sheetDismiss => _shared.modalBarrierDismissLabel;

  /// The action that opens a bottom sheet fully.
  String get sheetExpand => _shared.collapsedIconTapHint;

  /// The action that makes a bottom sheet half open.
  String get sheetCollapse => _shared.expandedIconTapHint;

  /// The action that opens a floating toolbar.
  final String toolbarExpand;

  /// The action that closes a floating toolbar.
  final String toolbarCollapse;

  /// The menu of a floating action button.
  final String fabMenu;

  /// The button that closes a snack bar.
  final String toastDismiss;

  // Feedback and content.

  /// Read while a page is refreshed.
  String get refreshing => _shared.refreshingMessage;

  /// Something that is loading.
  String get loading => _shared.loadingLabel;

  /// The button that tries again after an error.
  final String tryAgain;

  /// "Reorder", for the handle of a list row.
  final String reorder;

  /// The action that deletes a swiped row.
  String get delete => _shared.deleteButtonTooltip;

  /// The lower handle of a range slider.
  String get rangeStart => _shared.rangeSliderStartLabel;

  /// The higher handle of a range slider.
  String get rangeEnd => _shared.rangeSliderEndLabel;

  /// The name of a number field.
  final String quantity;

  /// A message that is being sent.
  final String messageSending;

  /// A message that was sent.
  final String messageSent;

  /// A message that was read.
  final String messageRead;

  /// A message that could not be sent.
  final String messageFailed;

  /// The user, as the one who sent a message.
  final String messageFromYou;

  /// The button that removes the chip with this label.
  final String Function(String label) removeChip;

  /// A rating that is only shown: its value, and the number of stars.
  final String Function(String value, int max) rated;

  /// A star to press: its number, and the number of stars.
  final String Function(int index, int max) rate;

  /// The place of a [page] of a carousel, counted from 1, and the [count] of
  /// pages.
  String carouselPage(int page, int count) =>
      _shared.carouselSlideLabel(page - 1, count);

  /// The name of a field for a code with this length.
  final String Function(int length) codeInput;

  /// The button of a number field for less, with the name of the field.
  final String Function(String label) decrease;

  /// The button of a number field for more, with the name of the field.
  final String Function(String label) increase;

  /// The current step, counted from 1, and the number of steps.
  final String Function(int step, int count) stepOf;

  /// Read when all steps are done, with their number.
  final String Function(int count) allStepsDone;

  // Date pickers.

  /// "Choose a date", for the date picker.
  final String selectDate;

  /// "Choose dates", for the date range picker.
  final String selectDates;

  /// The title of the date range picker while the user types.
  final String enterDates;

  /// The label of the chosen date.
  final String selectedDate;

  /// The label of the typed date.
  final String enteredDate;

  /// The first day of a range.
  final String startDate;

  /// The last day of a range.
  final String endDate;

  /// The first day of the week, [DateTime.monday] to [DateTime.sunday], for a
  /// calendar that sets none.
  int get firstDayOfWeek => _shared.firstDayOfWeek;

  /// The label of a date field.
  final String date;

  /// The hint of a date field.
  final String datePattern;

  /// The day of today in a calendar.
  String get today => _shared.currentDateLabel;

  /// A day in the chosen range.
  final String inRange;

  /// The button that changes from the calendar to typing.
  final String toDateInput;

  /// The button that changes from typing to the calendar.
  final String toCalendar;

  /// The button that shows the years.
  final String toYears;

  /// The button that shows the days again.
  final String toDays;

  /// The button for the previous month.
  String get previousMonth => _shared.previousMonthTooltip;

  /// The button for the next month.
  String get nextMonth => _shared.nextMonthTooltip;

  /// The error for a text that isn't a date.
  final String badDatePattern;

  /// The error for a date that can't be chosen.
  final String dateNotAllowed;

  /// The error for a range that ends before it starts.
  final String endBeforeStart;

  /// The error for a date outside of these years.
  final String Function(int first, int last) outOfYears;

  /// The button for this year.
  final String Function(int year) goToYear;

  /// The button that cancels a picker.
  String get cancel => _shared.cancelButtonLabel;

  /// The button that confirms a picker.
  String get ok => _shared.okButtonLabel;

  // Time pickers.

  /// "Choose a time", for the time picker.
  final String selectTime;

  /// The title of the time picker while the user types.
  final String enterTime;

  /// "AM", for a time before noon.
  final String am;

  /// "PM", for a time after noon.
  final String pm;

  /// The choice between AM and PM.
  final String period;

  /// The hours of a time picker.
  final String hour;

  /// The minutes of a time picker.
  final String minute;

  /// The dial or the wheel for the hours.
  final String selectHour;

  /// The dial or the wheel for the minutes.
  final String selectMinute;

  /// The button that changes to typing.
  final String toKeyboard;

  /// The button that changes to the dial.
  final String toDial;

  /// The button that changes to the wheels.
  final String toScroll;

  /// The error for a number that isn't an hour.
  final String badHour;

  /// The error for a number that isn't a minute.
  final String badMinute;

  /// A number on the dial for 24 hours.
  final String Function(int hours) hours;

  /// A number on the dial for 12 hours.
  final String Function(int hour) oClock;

  /// A number on the dial for the minutes.
  final String Function(int minutes) minutes;

  // Wayfinding.

  /// The name of a breadcrumb.
  final String breadcrumbs;

  /// The button of a breadcrumb that shows the steps left out.
  final String moreBreadcrumbs;

  /// The name of a pagination.
  final String pagination;

  /// The button for the previous page.
  String get previousPage => _shared.previousPageTooltip;

  /// The button for the next page.
  String get nextPage => _shared.nextPageTooltip;

  /// The button for this page, counted from 1.
  final String Function(int page) goToPage;

  /// The current page, counted from 1, and the number of pages.
  final String Function(int page, int count) pageOf;

  // Data and files.

  /// A chart without values.
  final String chartEmpty;

  /// The name of a place for files.
  final String fileInput;

  /// The button that opens a file picker.
  final String chooseFiles;

  /// The button that removes the file with this name.
  final String Function(String name) removeFile;

  // Behaviours from ui_core.

  /// A search that found nothing.
  String get noResults => _shared.noResultsLabel;

  /// The name of a divider that resizes two panes.
  String get resize => _shared.splitViewHandleLabel;

  /// The action that removes a value from a multi-select.
  String get removeTag => _shared.tagInputDeleteLabel;

  /// The checkbox that selects all rows on a page of a table.
  final String selectPage;

  /// The checkbox of a row in a table.
  final String selectRow;

  /// The field for the hex code in the colour picker.
  final String colorHex;

  // Dates, charts and amounts read aloud.

  /// The name of a weekday, where [DateTime.monday] is 1.
  final String Function(int weekday) weekdayName;

  /// A range of a chart: its name, and its lowest and highest value.
  final String Function(String band, String low, String high) chartBand;

  /// A line of a chart: its name, the number of its points, and their lowest
  /// and highest value.
  final String Function(String series, int count, String low, String high)
  chartSeries;

  /// A line of a chart without points.
  final String Function(String series) chartSeriesEmpty;

  /// An amount with the old one.
  final String Function(String amount, String was) amountWas;
}

String _goToPage(int page) => 'Go to page $page';
String _removeFile(String name) => 'Remove $name';

String _removeChip(String label) => 'Remove $label';
String _rated(String value, int max) => 'Rated $value of $max';
String _rate(int index, int max) => 'Rate $index of $max';
String _carouselPage(int page, int count) => 'Page $page of $count';
String _codeInput(int length) =>
    length == 1 ? 'Code, 1 character' : 'Code, $length characters';
String _decrease(String label) => 'Decrease $label';
String _increase(String label) => 'Increase $label';
String _stepOf(int step, int count) => 'Step $step of $count';
String _allStepsDone(int count) =>
    count == 1 ? 'The step is done' : 'All $count steps done';
String _outOfYears(int first, int last) => 'Pick a year from $first to $last';
String _goToYear(int year) => 'Go to $year';
String _hours(int n) => n == 1 ? '1 hour' : '$n hours';
String _oClock(int n) => "$n o'clock";
String _minutes(int n) => n == 1 ? '1 minute' : '$n minutes';
String _weekdayName(int weekday) => const <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][weekday - 1];
String _chartBand(String band, String low, String high) =>
    '$band: $low to $high';
String _chartSeries(String series, int count, String low, String high) =>
    '$series: $count points, $low to $high';
String _chartSeriesEmpty(String series) => '$series: no points';
String _amountWas(String amount, String was) => '$amount, was $was';

/// Gives its child other texts than the rest of the app.
class ExpressiveLocalizationsScope extends InheritedWidget {
  /// Gives [child] the texts in [strings].
  const ExpressiveLocalizationsScope({
    required this.strings,
    required super.child,
    super.key,
  });

  /// The texts.
  final ExpressiveLocalizations strings;

  @override
  bool updateShouldNotify(ExpressiveLocalizationsScope oldWidget) =>
      !identical(strings, oldWidget.strings);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ExpressiveLocalizations>('strings', strings),
    );
  }
}

class _ExpressiveLocalizationsDelegate
    extends LocalizationsDelegate<ExpressiveLocalizations> {
  const _ExpressiveLocalizationsDelegate();

  // Every locale: one that says only English would be skipped in a German
  // or Arabic app, with Flutter's warning that no delegate supports it.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ExpressiveLocalizations> load(Locale locale) =>
      SynchronousFuture<ExpressiveLocalizations>(
        ExpressiveLocalizations.english,
      );

  @override
  bool shouldReload(_ExpressiveLocalizationsDelegate old) => false;
}

/// The texts of the pickers in the app's language.
class _MaterialWords {
  const _MaterialWords(
    this.words, {
    required this.texts,
    required this.english,
  });

  final RawWidgetsLocalizations words;

  /// The texts that ui_core doesn't have.
  final RawTranslations texts;

  /// [year] in the language's digits, without a separator.
  String figure(int year) => [
    for (final digit in '$year'.split(''))
      words.formatDecimal(int.parse(digit)),
  ].join();

  /// The text called [name] in the language of [material], or [own].
  static String text(_MaterialWords? material, String name, String own) =>
      material?.texts.text(name, own) ?? own;

  /// Whether the app's language is English.
  final bool english;

  /// The text [own] in English, or the shared [word] in another language.
  static T pick<T>(
    _MaterialWords? material,
    T own,
    T Function(RawWidgetsLocalizations words) word,
  ) => material == null || material.english ? own : word(material.words);

  /// The shared [word] in another language, or [own].
  static String say(
    _MaterialWords? material,
    String Function(RawWidgetsLocalizations words) word,
    String own,
  ) {
    if (material == null) return own;
    final said = word(material.words);
    return material.texts.isEnglish &&
            said == word(const DefaultRawWidgetsLocalizations())
        ? own
        : said;
  }
}
