/// The strings Expressive's components say on their own: semantics labels,
/// custom accessibility actions, default placeholders and the pickers'
/// chrome. Compose keeps these in `Strings` (material3 `internal/Strings.kt`,
/// resolved per locale); here they are [ExpressiveLocalizations].
///
/// The strings every look shares (Back, Close, Cancel, OK, Today, Next month,
/// "Slide 2 of 5", ...) come from ui_core's [RawWidgetsLocalizations], under
/// `MaterialLocalizations`' names, so an app translates them once for every
/// look by extending [DefaultRawWidgetsLocalizations]. The look's own strings (the
/// pickers' titles and modes, a chat bubble's status, ...) are
/// [ExpressiveLocalizations]' parameters: English defaults, loaded through
/// [ExpressiveLocalizations.delegate] or a delegate of the app's own, and
/// replaced for a subtree with [ExpressiveLocalizationsScope].
///
/// A component reads them at build with [ExpressiveLocalizations.of], which
/// falls back to English with nothing registered, so an app that registers
/// nothing still reads; a caller that passes its own label (every component
/// that takes one) still wins.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart'
    show DefaultRawWidgetsLocalizations, RawWidgetsLocalizations;

/// Every word a component says without being told.
///
/// Another language gives both kinds of strings: the shared ones in a
/// [DefaultRawWidgetsLocalizations] of its own, the look's in an
/// [ExpressiveLocalizations] with its strings given, each loaded by a
/// delegate:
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
  /// The look's own strings in English, unless given; the shared ones
  /// English until [of] reads them in context.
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

  /// [own]'s strings, with [_shared] for the strings every look shares and,
  /// where [time] is given, its time picker strings over [own]'s English ones;
  /// where [material] is given, the pickers' strings Material says too in its
  /// language over [own]'s English ones.
  ExpressiveLocalizations._bound(
    ExpressiveLocalizations own,
    this._shared, [
    RawWidgetsLocalizations? time,
    _MaterialWords? material,
  ]) : _time = time,
       _material = material,
       cancelSearch = own.cancelSearch,
       showSuggestions = own.showSuggestions,
       sheetDragHandle = _MaterialWords.pick(
         material,
         own.sheetDragHandle,
         (l) => l.dragHandleLabel,
       ),
       toolbarExpand = own.toolbarExpand,
       toolbarCollapse = own.toolbarCollapse,
       fabMenu = own.fabMenu,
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
       reorder = own.reorder,
       quantity = own.quantity,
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
         (l) =>
             (label) => [l.tagInputDeleteLabel, label].join(l.listSeparator),
       ),
       rated = own.rated,
       rate = own.rate,
       codeInput = own.codeInput,
       decrease = own.decrease,
       increase = own.increase,
       stepOf = _MaterialWords.pick(
         material,
         own.stepOf,
         (l) => l.tourStepLabel,
       ),
       allStepsDone = own.allStepsDone,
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
       selectedDate = own.selectedDate,
       enteredDate = own.enteredDate,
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
       datePattern = own.datePattern,
       inRange = own.inRange,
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
       toDays = own.toDays,
       badDatePattern = own.badDatePattern,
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
       outOfYears = own.outOfYears,
       goToYear = own.goToYear,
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
       am = _timeWord(time, (l) => l.anteMeridiemAbbreviation, own.am),
       pm = _timeWord(time, (l) => l.postMeridiemAbbreviation, own.pm),
       period = _timeWord(time, (l) => l.timeFieldDayPeriodLabel, own.period),
       hour = _timeWord(time, (l) => l.timePickerHourLabel, own.hour),
       minute = _timeWord(time, (l) => l.timePickerMinuteLabel, own.minute),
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
       toScroll = own.toScroll,
       badHour = own.badHour,
       badMinute = own.badMinute,
       hours = own.hours,
       oClock = own.oClock,
       minutes = own.minutes,
       breadcrumbs = own.breadcrumbs,
       moreBreadcrumbs = own.moreBreadcrumbs,
       pagination = own.pagination,
       goToPage = own.goToPage,
       pageOf = _MaterialWords.pick(
         material,
         own.pageOf,
         (l) => l.positionLabel,
       ),
       chartEmpty = own.chartEmpty,
       fileInput = own.fileInput,
       chooseFiles = own.chooseFiles,
       removeFile = _MaterialWords.pick(
         material,
         own.removeFile,
         (l) =>
             (name) => [l.tagInputDeleteLabel, name].join(l.listSeparator),
       ),
       selectPage = _MaterialWords.pick(
         material,
         own.selectPage,
         (l) => l.selectAllButtonLabel,
       ),
       selectRow = own.selectRow,
       colorHex = own.colorHex,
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
       chartSeries = own.chartSeries,
       chartSeriesEmpty = own.chartSeriesEmpty,
       amountWas = own.amountWas;

  /// The defaults.
  static const ExpressiveLocalizations english = ExpressiveLocalizations();

  /// Loads [english] for every locale: add it to an app's
  /// `localizationsDelegates`. A language with strings of the app's own comes
  /// from a delegate of its own (see the class's example); with neither,
  /// [of] reads English. Where the strings are [english] in another language,
  /// a time picker's ([hour], [minute], [period], [am], [pm]) are the app's
  /// `RawWidgetsLocalizations`' (ui_core's in the app's language with this
  /// delegate and none of those installed), and the pickers' strings that
  /// Material's pickers say too are the app's `RawWidgetsLocalizations`'
  /// (Material's words, under Material's names), as Material's are: their titles ([selectDate], [selectDates],
  /// [enterDates], [selectTime], [enterTime]), their modes ([toDateInput],
  /// [toCalendar], [toYears], [toKeyboard], [toDial], [selectHour],
  /// [selectMinute]), their fields ([date], [startDate], [endDate]) and two
  /// of their errors ([dateNotAllowed], [endBeforeStart]). An app that lists
  /// ui_core's `RawWidgetsLocalizations.delegate` (ExpressiveApp's) has them in
  /// each of its languages.
  static const LocalizationsDelegate<ExpressiveLocalizations> delegate =
      _ExpressiveLocalizationsDelegate();

  /// The strings in force at [context]: the look's own from the nearest
  /// [ExpressiveLocalizationsScope], else the app's localizations for its
  /// locale (a delegate's), else [english]; the shared ones from
  /// [RawWidgetsLocalizations.of] (English with none registered). Over
  /// [english], a time picker's strings are the shared ones in the app's
  /// language, and the pickers' strings Material says too are the app's
  /// `RawWidgetsLocalizations`' (see [delegate]); so, in a language other than
  /// English, are the look's strings ui_core has too (a drag handle, Dismiss,
  /// Try again, a chat bubble's status, Remove, a step's and a page's place,
  /// a select-all box, a weekday's name, a chart's range).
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
              english:
                  Localizations.maybeLocaleOf(context)?.languageCode == 'en',
            ),
    );
  }

  /// ui_core's strings for [locale], one object a locale.
  static RawWidgetsLocalizations _inLanguage(Locale locale) =>
      _languages.putIfAbsent(
        locale.toLanguageTag(),
        () => RawWidgetsLocalizations.forLocale(locale),
      );

  static final Map<String, RawWidgetsLocalizations> _languages =
      <String, RawWidgetsLocalizations>{};

  /// [words]' [word] where it says other than ui_core's English, else [own].
  static String _timeWord(
    RawWidgetsLocalizations? words,
    String Function(RawWidgetsLocalizations words) word,
    String own,
  ) {
    if (words == null) return own;
    final said = word(words);
    return said == word(const DefaultRawWidgetsLocalizations()) ? own : said;
  }

  /// Each set of the look's own strings, bound to the shared strings last read
  /// with it, so a build reads one object.
  static final Expando<ExpressiveLocalizations> _bindings =
      Expando<ExpressiveLocalizations>('ExpressiveLocalizations');

  /// The strings every look shares: ui_core's.
  final RawWidgetsLocalizations _shared;

  /// The strings a time picker says over [english]'s, where they are another
  /// language's.
  final RawWidgetsLocalizations? _time;

  /// The app's words for what Material's pickers say, which the pickers say
  /// over [english]'s where they are another language's.
  final _MaterialWords? _material;

  // Chrome.

  /// The back button ([RawWidgetsLocalizations.backButtonTooltip]).
  String get back => _shared.backButtonTooltip;

  /// The close button ([RawWidgetsLocalizations.closeButtonLabel]).
  String get close => _shared.closeButtonLabel;

  /// An overflow menu or a split button's menu half
  /// ([RawWidgetsLocalizations.splitButtonMenuLabel]).
  String get moreOptions => _shared.splitButtonMenuLabel;

  /// A search bar's placeholder and its field's label
  /// ([RawWidgetsLocalizations.searchFieldLabel]).
  String get search => _shared.searchFieldLabel;

  /// The expanded search view's leading back button.
  final String cancelSearch;

  /// The expanded search view's clear button
  /// ([RawWidgetsLocalizations.clearButtonTooltip]).
  String get clearSearch => _shared.clearButtonTooltip;

  /// A password field's reveal toggle, while hidden
  /// ([RawWidgetsLocalizations.showPasswordLabel]).
  String get showPassword => _shared.showPasswordLabel;

  /// A password field's reveal toggle, while shown
  /// ([RawWidgetsLocalizations.hidePasswordLabel]).
  String get hidePassword => _shared.hidePasswordLabel;

  /// A combobox's menu toggle: its one name, open or closed (its expanded
  /// state says which).
  final String showSuggestions;

  /// A sheet's drag handle (Compose `Strings.BottomSheetDragHandleDescription`).
  final String sheetDragHandle;

  /// A sheet's dismiss action (Compose `Strings.BottomSheetDismissDescription`)
  /// ([RawWidgetsLocalizations.modalBarrierDismissLabel]).
  String get sheetDismiss => _shared.modalBarrierDismissLabel;

  /// A sheet's expand action (Compose `Strings.BottomSheetExpandDescription`)
  /// ([RawWidgetsLocalizations.collapsedIconTapHint]).
  String get sheetExpand => _shared.collapsedIconTapHint;

  /// A sheet's collapse action (Compose
  /// `Strings.BottomSheetPartialExpandDescription`)
  /// ([RawWidgetsLocalizations.expandedIconTapHint]).
  String get sheetCollapse => _shared.expandedIconTapHint;

  /// A floating toolbar's expand action.
  final String toolbarExpand;

  /// A floating toolbar's collapse action.
  final String toolbarCollapse;

  /// A FAB menu's list.
  final String fabMenu;

  /// A snackbar's close button (Compose `Strings.SnackbarDismiss`).
  final String toastDismiss;

  // Feedback and content.

  /// Pull-to-refresh while it refreshes
  /// ([RawWidgetsLocalizations.refreshingMessage]).
  String get refreshing => _shared.refreshingMessage;

  /// The loading screen state's message
  /// ([RawWidgetsLocalizations.loadingLabel]).
  String get loading => _shared.loadingLabel;

  /// The error screen state's retry action.
  final String tryAgain;

  /// A reorderable row's handle.
  final String reorder;

  /// A swipe-to-dismiss row's action
  /// ([RawWidgetsLocalizations.deleteButtonTooltip]).
  String get delete => _shared.deleteButtonTooltip;

  /// A range slider's start thumb
  /// ([RawWidgetsLocalizations.rangeSliderStartLabel]).
  String get rangeStart => _shared.rangeSliderStartLabel;

  /// A range slider's end thumb
  /// ([RawWidgetsLocalizations.rangeSliderEndLabel]).
  String get rangeEnd => _shared.rangeSliderEndLabel;

  /// A quantity stepper's value.
  final String quantity;

  /// A chat message still sending.
  final String messageSending;

  /// A chat message sent.
  final String messageSent;

  /// A chat message read.
  final String messageRead;

  /// A chat message that failed.
  final String messageFailed;

  /// Who sent an outgoing chat message.
  final String messageFromYou;

  /// An input chip's remove button, for the chip's `label`.
  final String Function(String label) removeChip;

  /// A read-only rating: `value` (already formatted) of [max].
  final String Function(String value, int max) rated;

  /// A rating's star `index` of [max].
  final String Function(int index, int max) rate;

  /// A carousel's page indicator: page [page] (1-based) of [count]
  /// ([RawWidgetsLocalizations.carouselSlideLabel]).
  String carouselPage(int page, int count) =>
      _shared.carouselSlideLabel(page - 1, count);

  /// A code input of `length` characters. Given the count, so a language
  /// picks its plural form (English: 1 character, 2 characters).
  final String Function(int length) codeInput;

  /// A quantity stepper's minus button, for what it counts (`label`).
  final String Function(String label) decrease;

  /// A quantity stepper's plus button, for what it counts (`label`).
  final String Function(String label) increase;

  /// A step indicator on step `step` (1-based) of [count].
  final String Function(int step, int count) stepOf;

  /// A step indicator past its last of [count] steps. Given the count, so a
  /// language picks its plural form.
  final String Function(int count) allStepsDone;

  // Date pickers.

  /// A date picker's title.
  final String selectDate;

  /// A date range picker's title.
  final String selectDates;

  /// A date range picker's title while typing.
  final String enterDates;

  /// The headline's label for a picked date.
  final String selectedDate;

  /// The headline's label for a typed date.
  final String enteredDate;

  /// A range's start.
  final String startDate;

  /// A range's end.
  final String endDate;

  /// The day a week starts on in this locale ([DateTime.monday] …
  /// [DateTime.sunday]; English: Sunday), which the date pickers and the
  /// calendar show first unless given their own `firstDayOfWeek`
  /// ([RawWidgetsLocalizations.firstDayOfWeek]).
  int get firstDayOfWeek => _shared.firstDayOfWeek;

  /// A date field's label.
  final String date;

  /// A date field's placeholder.
  final String datePattern;

  /// Today's cell
  /// ([RawWidgetsLocalizations.currentDateLabel]).
  String get today => _shared.currentDateLabel;

  /// A cell inside a picked range.
  final String inRange;

  /// The mode toggle to typing.
  final String toDateInput;

  /// The mode toggle to the calendar.
  final String toCalendar;

  /// The year menu, closed.
  final String toYears;

  /// The year menu, open.
  final String toDays;

  /// The previous-month button
  /// ([RawWidgetsLocalizations.previousMonthTooltip]).
  String get previousMonth => _shared.previousMonthTooltip;

  /// The next-month button
  /// ([RawWidgetsLocalizations.nextMonthTooltip]).
  String get nextMonth => _shared.nextMonthTooltip;

  /// A typed date that does not parse.
  final String badDatePattern;

  /// A typed date the picker does not allow.
  final String dateNotAllowed;

  /// A typed range that ends before it starts.
  final String endBeforeStart;

  /// A typed date outside `first`–`last`.
  final String Function(int first, int last) outOfYears;

  /// A year in the year grid.
  final String Function(int year) goToYear;

  /// A picker dialog's dismiss button
  /// ([RawWidgetsLocalizations.cancelButtonLabel]).
  String get cancel => _shared.cancelButtonLabel;

  /// A picker dialog's confirm button
  /// ([RawWidgetsLocalizations.okButtonLabel]).
  String get ok => _shared.okButtonLabel;

  // Time pickers.

  /// A time picker's title.
  final String selectTime;

  /// A time picker's title while typing.
  final String enterTime;

  /// The morning period.
  final String am;

  /// The afternoon period.
  final String pm;

  /// The period selector.
  final String period;

  /// The hour field.
  final String hour;

  /// The minute field.
  final String minute;

  /// The hour dial or wheel.
  final String selectHour;

  /// The minute dial or wheel.
  final String selectMinute;

  /// The mode toggle to typing.
  final String toKeyboard;

  /// The mode toggle to the dial.
  final String toDial;

  /// The mode toggle to the wheels.
  final String toScroll;

  /// A typed hour out of range.
  final String badHour;

  /// A typed minute out of range.
  final String badMinute;

  /// A 24-hour dial number. Given the count, so a language picks its
  /// plural form (English: 1 hour, 2 hours; Arabic has six).
  final String Function(int hours) hours;

  /// A 12-hour dial number.
  final String Function(int hour) oClock;

  /// A minute dial number. Given the count, so a language picks its plural
  /// form (English: 1 minute, 2 minutes).
  final String Function(int minutes) minutes;

  // Wayfinding.

  /// What a screen reader calls a breadcrumb trail.
  final String breadcrumbs;

  /// A breadcrumb trail's button for the steps it folds.
  final String moreBreadcrumbs;

  /// What a screen reader calls a pagination control.
  final String pagination;

  /// Pagination's previous-page button
  /// ([RawWidgetsLocalizations.previousPageTooltip]).
  String get previousPage => _shared.previousPageTooltip;

  /// Pagination's next-page button
  /// ([RawWidgetsLocalizations.nextPageTooltip]).
  String get nextPage => _shared.nextPageTooltip;

  /// Pagination's button for page [page] (1-based).
  final String Function(int page) goToPage;

  /// Where pagination stands: page [page] (1-based) of [count].
  final String Function(int page, int count) pageOf;

  // Data and files.

  /// A chart with no points.
  final String chartEmpty;

  /// What a screen reader calls a file input's drop area.
  final String fileInput;

  /// A file input's button that opens the platform's picker.
  final String chooseFiles;

  /// A chosen file's remove button, for its `name`.
  final String Function(String name) removeFile;

  // Behaviours from ui_core.

  /// A search with no match (the command palette's results)
  /// ([RawWidgetsLocalizations.noResultsLabel]).
  String get noResults => _shared.noResultsLabel;

  /// A split view's divider, to assistive technology
  /// ([RawWidgetsLocalizations.splitViewHandleLabel]).
  String get resize => _shared.splitViewHandleLabel;

  /// A multi-select chip's remove action, before the chip's label
  /// ([RawWidgetsLocalizations.tagInputDeleteLabel]).
  String get removeTag => _shared.tagInputDeleteLabel;

  /// A data table's select-all checkbox.
  final String selectPage;

  /// A data table row's checkbox.
  final String selectRow;

  /// The colour picker's hex field.
  final String colorHex;

  // Dates, charts and amounts read aloud.

  /// A calendar's weekday head read aloud, for its `weekday`
  /// ([DateTime.monday] is 1) (English: Monday). Over [english] in another
  /// language, the app's short name for it
  /// ([RawWidgetsLocalizations.formatShortWeekday]).
  final String Function(int weekday) weekdayName;

  /// A chart's band from `low` to `high`, both written already (English:
  /// Goal: 40 to 60). Over [english] in another language, the band's name
  /// with [RawWidgetsLocalizations.chartRangeLabel].
  final String Function(String band, String low, String high) chartBand;

  /// One of a paired chart's two series: its `count` points from `low` to
  /// `high`, both written already (English: Sleep: 7 points, 5 to 9).
  final String Function(String series, int count, String low, String high)
  chartSeries;

  /// One of a paired chart's two series that has no points (English: Sleep:
  /// no points).
  final String Function(String series) chartSeriesEmpty;

  /// An amount that was another, both written already (English: $12.00, was
  /// $15.00).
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

/// Gives its subtree [strings] in place of the ones above it (a host's
/// translation, or a product's own wording).
class ExpressiveLocalizationsScope extends InheritedWidget {
  /// Scopes [strings] to [child].
  const ExpressiveLocalizationsScope({
    required this.strings,
    required super.child,
    super.key,
  });

  /// The strings below this widget.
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

/// The app's words for what Material's pickers say (ui_core's, under
/// Material's names), read where the look's pickers say the same.
class _MaterialWords {
  const _MaterialWords(this.words, {required this.english});

  final RawWidgetsLocalizations words;

  /// Whether the app's language is English, where the look's own words stand
  /// even where they differ from ui_core's (a weekday read whole, not short).
  final bool english;

  /// [own] in English or with no shared words to read, else [word] of
  /// [material]'s: the look's word in English, ui_core's in another language.
  static T pick<T>(
    _MaterialWords? material,
    T own,
    T Function(RawWidgetsLocalizations words) word,
  ) => material == null || material.english ? own : word(material.words);

  /// [material]'s [word] where it says other than ui_core's English, else
  /// [own]: the look's word in the app's language, where Material's pickers
  /// say the same thing.
  static String say(
    _MaterialWords? material,
    String Function(RawWidgetsLocalizations words) word,
    String own,
  ) {
    if (material == null) return own;
    final said = word(material.words);
    return said == word(const DefaultRawWidgetsLocalizations()) ? own : said;
  }
}
