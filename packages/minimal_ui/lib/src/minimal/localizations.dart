/// The texts Minimal's components show when you give none, such as Back, Loading
/// or the hint of a search field.
library;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

// The words every look shares are ui_core's: an app translates them by
// extending DefaultRawWidgetsLocalizations, so they are exported with the
// package.
export 'package:ui_core/ui_core.dart'
    show DefaultRawWidgetsLocalizations, RawWidgetsLocalizations;

/// The texts Minimal's components show when you give none. They are in the 30
/// languages of [RawWidgetsLocalizations], which has the common ones such as
/// Back, Close, Search and the names of months.
///
/// To change some of them and keep the others in the user's language, extend
/// [MinimalLocalizationsEn] with [MinimalLocalizationsEn.forLocale]. Load your
/// class with a `LocalizationsDelegate<MinimalLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends MinimalLocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get noActivity => 'Nothing yet';
/// }
/// ```
abstract class MinimalLocalizations {
  /// For subclasses.
  const MinimalLocalizations() : _translated = null;

  const MinimalLocalizations._(MinimalLocalizationsEn this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final MinimalLocalizationsEn? _translated;

  /// The texts at [context]: your app's, when a delegate of
  /// `localizationsDelegates` loads them, or else Minimal's own.
  static MinimalLocalizations of(BuildContext context) {
    final words = Localizations.of<MinimalLocalizations>(
      context,
      MinimalLocalizations,
    );
    if (words != null && words is! _SharedWords) return words;
    return _in(
      RawWidgetsLocalizations.of(context),
      RawTranslations.of(context, minimalTexts),
    );
  }

  /// Minimal's own texts for [locale], the same that [of] gives without a
  /// delegate.
  static MinimalLocalizationsEn forLocale(Locale locale) => _in(
    RawWidgetsLocalizations.forLocale(locale),
    RawTranslations.forLocale(locale, minimalTexts),
  );

  static MinimalLocalizationsEn _in(
    RawWidgetsLocalizations shared,
    RawTranslations own,
  ) => own.isEnglish
      ? MinimalLocalizationsEn(shared)
      : _MinimalLocalizationsShared(shared, own);

  /// Loads Minimal's own texts for every locale, the same that [of] gives
  /// without a delegate.
  ///
  /// ```dart
  /// MaterialApp(localizationsDelegates: const [MinimalLocalizations.delegate, RawWidgetsLocalizations.delegate])
  /// ```
  static const LocalizationsDelegate<MinimalLocalizations> delegate =
      _SharedWordsDelegate();

  /// A delegate for your own [words], for the locales that [isSupported]
  /// accepts; null accepts every locale.
  ///
  /// ```dart
  /// MaterialApp(localizationsDelegates: [MinimalLocalizations.delegateOf(const MinimalLocalizationsEn(), isSupported: (l) => l.languageCode == 'en'), RawWidgetsLocalizations.delegate])
  /// ```
  static LocalizationsDelegate<MinimalLocalizations> delegateOf(
    MinimalLocalizations words, {
    bool Function(Locale locale)? isSupported,
  }) => _MinimalWordsDelegate(words, isSupported);

  /// The month and year above a calendar: "August 2026".
  String monthYear(DateTime month);

  /// A day in full, for a screen reader: "Friday, 28 August 2026".
  String fullDate(DateTime day);

  /// The back button.
  String get back;

  /// The button that closes a sheet.
  String get close;

  /// What covers the page behind a dialog or a sheet, for a screen reader.
  String get dismiss;

  /// Something that is loading.
  String get loading;

  /// The button that tries again after an error.
  String get tryAgain;

  /// The hint of a search field.
  String get search;

  /// The button that clears a search field.
  String get clearSearch;

  /// The button that clears the field called [name]; "text" when null.
  String clear(String? name);

  /// The button that cancels a search or a picker.
  String get cancel;

  /// The button that confirms a picker.
  String get done;

  /// The button that confirms a dialog.
  String get ok;

  /// The hint of a select with no value.
  String get choose;

  /// The button that opens a menu.
  String get moreActions;

  /// The name of a menu.
  String get actions;

  /// The app shell's main action.
  String get create;

  /// The name of a stepper.
  String get quantity;

  /// The button that lowers the value [name].
  String decrease(String name);

  /// The button that raises the value [name].
  String increase(String name);

  /// The delete action of a swiped row.
  String get delete;

  /// A table with no rows.
  String get noRows;

  /// An activity list with no entries.
  String get noActivity;

  /// A property with no value.
  String get empty;

  /// An action bar while its action runs.
  String get working;

  /// The copy button of a code block.
  String get copy;

  /// The message after copying.
  String get copied;

  /// The name of a code block in [language].
  String code(String? language);

  /// The name of the shortcut [keys].
  String shortcut(String keys);

  /// The name of a breadcrumb.
  String get breadcrumb;

  /// A bar without a label in a bar chart, by its [position] from 1.
  String bar(int position);

  /// The low end of a heatmap's legend.
  String get less;

  /// The high end of a heatmap's legend.
  String get more;

  /// The name of the menu that chooses where to search.
  String get searchScope;

  /// The filter button of a search field. [active] says whether filters are on.
  String filters({required bool active});

  /// The title of the command palette.
  String get commands;

  /// The hint of the command palette's field.
  String get commandHint;

  /// The command palette with no results.
  String get noMatchingCommands;

  /// The line under [noMatchingCommands] for what was typed.
  String nothingMatches(String query);

  /// The hint of a composer: for a comment to an [assistant], or for a message.
  String composerHint({required bool assistant});

  /// The composer's button that adds an attachment.
  String get addAttachment;

  /// The button that removes an attachment.
  String get removeAttachment;

  /// The composer's button that stops the assistant's answer.
  String get stopResponse;

  /// The composer's button for a voice message.
  String get voiceMessage;

  /// The composer's button for dictation.
  String get dictateMessage;

  /// The composer's send button.
  String get sendMessage;

  /// A sign-in button for [provider].
  String continueWith(String provider);

  /// The button for the previous month.
  String get previousMonth;

  /// The button for the next month.
  String get nextMonth;

  /// The hours of a time picker.
  String get hour;

  /// The minutes of a time picker.
  String get minute;

  /// The date in a picker for date and time, read after its name: "Due, date".
  String get date => _translated?.date ?? 'date';

  /// The time in a picker for date and time, read after its name: "Due, time".
  String get time => _translated?.time ?? 'time';

  /// The sort action of a table column that isn't sorted, read after its name:
  /// "Due, sort".
  String get sort => _translated?.sort ?? 'sort';

  /// A stat's change for a screen reader: "up 12%".
  @Deprecated(
    "MinimalStat says its change in ui_core's words: "
    'RawWidgetsLocalizations.statIncreaseLabel and statDecreaseLabel. '
    'Deprecated in 5.2.0.',
  )
  String trend(String change, {required bool up}) =>
      '${up ? 'up' : 'down'} $change';

  /// Before noon on a 12-hour clock.
  String get anteMeridiem => 'AM';

  /// After noon on a 12-hour clock.
  String get postMeridiem => 'PM';

  /// [value] with at least [width] digits and no separators: "07". [value]
  /// can't be negative. Here in ASCII digits, in [MinimalLocalizationsEn] in
  /// the app's own.
  String digits(int value, {int width = 1}) =>
      value.toString().padLeft(width, '0');

  /// The months, from January.
  List<String> get months;

  /// The months in short, from January.
  List<String> get monthsShort;

  /// The weekdays, from Monday.
  List<String> get weekdays;

  /// The weekdays in short, from Monday, above a calendar.
  List<String> get weekdaysShort;

  /// The first day of the week, [DateTime.monday] to [DateTime.sunday], for a
  /// calendar that sets none.
  int get firstDayOfWeek;

  /// The day [days] from today, negative for the past; empty from a week on.
  String relativeDay(int days);

  /// The button for the previous page.
  String get previousPage;

  /// The button for the next page.
  String get nextPage;

  /// Page [page] of [count], from 1.
  String pageOf(int page, int count);

  /// Step [step] of [count], from 1.
  String stepOf(int step, int count);

  /// A finished step, read after its name.
  String get completed;

  /// The current step, read after its name.
  String get current;

  /// A rating of [value] out of [max].
  String ratingOf(String value, int max);

  /// The button that removes the file [name].
  String removeFile(String name);

  /// The button that closes a banner.
  String get dismissAlert;

  /// A chart with no values.
  String get noData;

  /// Whether a disclosure is open, read after its title.
  String expandedState({required bool expanded});

  /// The button that shows the password.
  String get showPassword;

  /// The button that hides the password.
  String get hidePassword;

  /// The name of a field for a one-time code.
  String get oneTimeCode;

  /// The button that removes the tag [name].
  String removeItem(String name);

  /// The action that removes a tag, for a screen reader.
  String get remove;

  /// The lower thumb of a range slider, read after its label.
  String get minimum;

  /// The upper thumb of a range slider, read after its label.
  String get maximum;

  /// The name of a colour picker's hex field.
  String get hexColour;

  /// A required field, read after its label.
  String get required;

  /// Read when a form is sent with [count] fields that are wrong.
  String fieldsNeedAttention(int count);

  /// The name of a menu bar.
  String get menuBar;

  /// A column sorted from the lowest, for a screen reader.
  String get sortedAscending;

  /// A column sorted from the highest, for a screen reader.
  String get sortedDescending;

  /// The checkbox that selects every row of a data table.
  String get selectAllRows;

  /// Rows [first] to [last] of [count], below a data table.
  String rowsOf(int first, int last, int count);

  /// The name of a divider that resizes two panes.
  String get resize;

  /// The name of a carousel.
  String get carousel;

  /// Slide [index] of [count]; [index] counts from 0.
  String slideOf(int index, int count);

  /// The button for the previous slide.
  String get previousSlide;

  /// The button for the next slide.
  String get nextSlide;

  /// The button that pauses a carousel.
  String get pause;

  /// The button that starts a carousel.
  String get play;

  /// The handle that moves a row.
  String get reorder;

  /// Read when [label] has moved to [position] of [count], from 1.
  String movedTo(String label, int position, int count);

  /// The action that refreshes a list.
  String get refresh;

  /// Read when a refresh starts.
  String get refreshing;

  /// Read when a refresh is done.
  String get refreshed;

  /// Where a row stands in a tree: its [level], and [position] of [count], all
  /// from 1.
  String treeLevel(int level, int position, int count);

  /// The name of the area with the toasts.
  String get notifications;

  /// Read when a command palette's results change: how many there are.
  String results(int count);

  // A status's and a priority's names are words of their own, not a method
  // on the enum: a component copied into an app (its enums renamed) still
  // speaks the app's words through them.

  /// A task in the backlog.
  String get taskBacklog => _translated?.taskBacklog ?? 'Backlog';

  /// A task that hasn't started.
  String get taskTodo => _translated?.taskTodo ?? 'Todo';

  /// A task in progress.
  String get taskActive => _translated?.taskActive ?? 'In progress';

  /// A task that is done.
  String get taskDone => _translated?.taskDone ?? 'Done';

  /// A task that is paused.
  String get taskPaused => _translated?.taskPaused ?? 'Paused';

  /// A task that was cancelled.
  String get taskCancelled => _translated?.taskCancelled ?? 'Cancelled';

  /// The highest priority.
  String get priorityUrgent => _translated?.priorityUrgent ?? 'Urgent';

  /// The second priority.
  String get priorityHigh => _translated?.priorityHigh ?? 'High';

  /// The third priority.
  String get priorityMedium => _translated?.priorityMedium ?? 'Medium';

  /// The lowest priority.
  String get priorityLow => _translated?.priorityLow ?? 'Low';

  /// A task with no priority.
  String get priorityNone => _translated?.priorityNone ?? 'No priority';

  /// A number out of a total, for a screen reader: "4 of 5", with a [noun] "4
  /// of 5 kept".
  String countOf(int value, int total, {String? noun}) =>
      '$value of $total${noun == null ? '' : ' $noun'}';

  /// Days kept out of a total, for a screen reader: "71 of 81 days kept".
  String daysKeptOf(int kept, int total) =>
      '$kept of $total ${total == 1 ? 'day' : 'days'} kept';

  /// Days kept in a week, for a screen reader: "4 of 7 days kept".
  String daysKept(int count) => daysKeptOf(count, 7);

  /// The people in a group of avatars, for a screen reader: "Ana, Ben and 3
  /// more".
  String namesAndMore(List<String> names, int more) =>
      more > 0 ? '${names.join(', ')} and $more more' : names.join(', ');

  /// A priority's icon, for a screen reader: "High priority".
  String priorityNamed(String priority) =>
      _translated?.priorityNamed(priority) ?? '$priority priority';

  /// A [key] of a shortcut, for a screen reader: "Command" for ⌘.
  String keyName(String key) =>
      _translated?.keyName(key) ??
      switch (key) {
        '⌘' => 'Command',
        '⇧' => 'Shift',
        '⌥' => 'Option',
        '⌃' => 'Control',
        _ => key,
      };

  /// A property with no value, for a screen reader: "Due date, not set".
  String notSet(String label) =>
      _translated?.notSet(label) ?? '$label, not set';
}

/// Minimal's texts in English, with the common ones from [shared]. Extend it to
/// translate them.
class MinimalLocalizationsEn extends MinimalLocalizations {
  /// Minimal's texts in English, with [shared] for the common ones.
  const MinimalLocalizationsEn([
    this.shared = const DefaultRawWidgetsLocalizations(),
  ]);

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  MinimalLocalizationsEn.forLocale(Locale locale)
    : shared = RawWidgetsLocalizations.forLocale(locale),
      super._(MinimalLocalizations.forLocale(locale));

  /// The texts that ui_core has, in the app's language.
  final RawWidgetsLocalizations shared;

  // A count in the reader's digits.
  String _n(int count) => shared.formatDecimal(count);

  @override
  String countOf(int value, int total, {String? noun}) =>
      _translated?.countOf(value, total, noun: noun) ??
      '${_n(value)} of ${_n(total)}${noun == null ? '' : ' $noun'}';

  @override
  String daysKeptOf(int kept, int total) =>
      _translated?.daysKeptOf(kept, total) ??
      '${_n(kept)} of ${_n(total)} ${total == 1 ? 'day' : 'days'} kept';

  @override
  String namesAndMore(List<String> names, int more) =>
      _translated?.namesAndMore(names, more) ??
      (more > 0
          ? '${names.join(', ')} and ${_n(more)} more'
          : names.join(', '));

  // A contribution grid's words live here, not on [MinimalLocalizations]:
  // an app translates them as every Minimal word, by extending this class.
  // MinimalHeatmap reads them from the app's words when they extend it and
  // in English otherwise.

  /// A week of a heatmap, for a screen reader: "Week 3", from the oldest.
  String heatmapWeek(int week) =>
      _translated?.heatmapWeek(week) ?? 'Week ${_n(week)}';

  /// The length of a heatmap, for a screen reader: "4 weeks".
  String heatmapWeeks(int weeks) =>
      _translated?.heatmapWeeks(weeks) ??
      '${_n(weeks)} ${weeks == 1 ? 'week' : 'weeks'}';

  /// A day's level in a heatmap, for a screen reader: 0 not kept, 1 partly, 2
  /// kept.
  String heatmapLevel(int level) =>
      _translated?.heatmapLevel(level) ??
      switch (level) {
        <= 0 => 'Not kept',
        1 => 'Partly kept',
        _ => 'Kept',
      };

  @override
  String monthYear(DateTime month) => shared.formatMonthYear(month);
  @override
  String fullDate(DateTime day) => shared.formatFullDate(day);

  @override
  String get back => shared.backButtonTooltip;
  @override
  String get close => shared.closeButtonLabel;
  @override
  String get dismiss => shared.modalBarrierDismissLabel;
  @override
  String get loading => shared.loadingLabel;
  @override
  String get tryAgain => shared.retryButtonLabel;
  @override
  String get search => shared.searchFieldLabel;
  @override
  String get clearSearch => shared.clearButtonTooltip;
  @override
  String clear(String? name) =>
      _translated?.clear(name) ?? 'Clear ${name ?? 'text'}';
  @override
  String get cancel => shared.cancelButtonLabel;
  @override
  String get done => _translated?.done ?? 'Done';
  @override
  String get ok => shared.okButtonLabel;
  @override
  String get choose => _translated?.choose ?? 'Choose';
  @override
  String get moreActions => shared.moreButtonTooltip;
  @override
  String get actions => _translated?.actions ?? 'Actions';
  @override
  String get create => _translated?.create ?? 'New';
  @override
  String get quantity => _translated?.quantity ?? 'Quantity';
  @override
  String decrease(String name) =>
      _translated?.decrease(name) ?? 'Decrease $name';
  @override
  String increase(String name) =>
      _translated?.increase(name) ?? 'Increase $name';
  @override
  String get delete => shared.deleteButtonTooltip;
  @override
  String get noRows => _translated?.noRows ?? 'No rows';
  @override
  String get noActivity => _translated?.noActivity ?? 'No activity yet';
  @override
  String get empty => _translated?.empty ?? 'Empty';
  @override
  String get working => _translated?.working ?? 'Working…';
  @override
  String get copy => _translated?.copy ?? 'Copy';
  @override
  String get copied => _translated?.copied ?? 'Copied to clipboard';
  @override
  String code(String? language) =>
      _translated?.code(language) ??
      (language == null ? 'Code' : '$language code');
  @override
  String shortcut(String keys) =>
      _translated?.shortcut(keys) ?? 'Shortcut $keys';
  @override
  String get breadcrumb => _translated?.breadcrumb ?? 'Breadcrumb';
  @override
  String bar(int position) =>
      _translated?.bar(position) ?? 'Bar ${_n(position)}';
  @override
  String get less => _translated?.less ?? 'Less';
  @override
  String get more => _translated?.more ?? 'More';
  @override
  String get searchScope => _translated?.searchScope ?? 'Search scope';
  @override
  String filters({required bool active}) =>
      _translated?.filters(active: active) ??
      (active ? 'Filters, active' : 'Filters');
  @override
  String get commands => shared.commandPaletteLabel;
  @override
  String get commandHint =>
      _translated?.commandHint ?? 'Type a command or search';
  @override
  String get noMatchingCommands => shared.noResultsLabel;
  @override
  String nothingMatches(String query) =>
      _translated?.nothingMatches(query) ?? 'Nothing matches “$query”.';
  @override
  String composerHint({required bool assistant}) =>
      _translated?.composerHint(assistant: assistant) ??
      (assistant ? 'Leave a comment…' : 'Message');
  @override
  String get addAttachment => _translated?.addAttachment ?? 'Add attachment';
  @override
  String get removeAttachment =>
      _translated?.removeAttachment ?? 'Remove attachment';
  @override
  String get stopResponse => _translated?.stopResponse ?? 'Stop response';
  @override
  String get voiceMessage => _translated?.voiceMessage ?? 'Voice message';
  @override
  String get dictateMessage => _translated?.dictateMessage ?? 'Dictate message';
  @override
  String get sendMessage => _translated?.sendMessage ?? 'Send message';
  @override
  String continueWith(String provider) =>
      _translated?.continueWith(provider) ?? 'Continue with $provider';
  @override
  String get previousMonth => shared.previousMonthTooltip;
  @override
  String get nextMonth => shared.nextMonthTooltip;
  @override
  String get hour => shared.timePickerHourLabel;
  @override
  String get minute => shared.timePickerMinuteLabel;
  @override
  String get anteMeridiem => shared.anteMeridiemAbbreviation;
  @override
  String get postMeridiem => shared.postMeridiemAbbreviation;
  @override
  String digits(int value, {int width = 1}) => [
    // Figure by figure, so a year or a long count takes no separator.
    for (final c in super.digits(value, width: width).codeUnits)
      c >= 0x30 && c <= 0x39
          ? shared.formatDecimal(c - 0x30)
          : String.fromCharCode(c),
  ].join();
  // The months in the shared words' language, as the weekdays below:
  // "November" and "Nov" in English, نوفمبر in Arabic.
  @override
  List<String> get months => [
    for (var month = 1; month <= 12; month++)
      shared.formatMonth(DateTime(2026, month)),
  ];
  @override
  List<String> get monthsShort => [
    for (var month = 1; month <= 12; month++)
      shared.formatShortMonth(DateTime(2026, month)),
  ];
  @override
  List<String> get weekdays => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      shared.formatWeekday(day),
  ];
  @override
  List<String> get weekdaysShort => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      shared.formatShortWeekday(day),
  ];
  @override
  int get firstDayOfWeek => shared.firstDayOfWeek;
  @override
  String relativeDay(int days) =>
      _translated?.relativeDay(days) ??
      switch (days) {
        0 => shared.currentDateLabel,
        -1 => 'Yesterday',
        1 => 'Tomorrow',
        _ when days > 1 && days < 7 => 'In ${_n(days)} days',
        _ when days < -1 && days > -7 => '${_n(-days)} days ago',
        _ => '',
      };
  @override
  String get previousPage => shared.previousPageTooltip;
  @override
  String get nextPage => shared.nextPageTooltip;
  @override
  String pageOf(int page, int count) =>
      _translated?.pageOf(page, count) ?? 'Page ${_n(page)} of ${_n(count)}';
  @override
  String stepOf(int step, int count) {
    if (_translated case final words?) return words.stepOf(step, count);
    return 'Step ${_n(step)} of ${_n(count)}';
  }

  @override
  String get completed => _translated?.completed ?? 'completed';
  @override
  String get current => _translated?.current ?? 'current';
  @override
  String ratingOf(String value, int max) =>
      _translated?.ratingOf(value, max) ?? '$value of ${_n(max)}';
  @override
  String removeFile(String name) =>
      _translated?.removeFile(name) ?? 'Remove $name';
  @override
  String get dismissAlert => shared.closeButtonLabel;
  @override
  String get noData => _translated?.noData ?? 'No data';
  @override
  String expandedState({required bool expanded}) =>
      _translated?.expandedState(expanded: expanded) ??
      (expanded ? 'expanded' : 'collapsed');
  @override
  String get showPassword => shared.showPasswordLabel;
  @override
  String get hidePassword => shared.hidePasswordLabel;
  @override
  String get oneTimeCode => _translated?.oneTimeCode ?? 'One-time code';
  @override
  String removeItem(String name) =>
      _translated?.removeItem(name) ?? 'Remove $name';
  @override
  String get remove => shared.tagInputDeleteLabel;
  @override
  String get minimum => shared.rangeSliderStartLabel;
  @override
  String get maximum => shared.rangeSliderEndLabel;
  @override
  String get hexColour => _translated?.hexColour ?? 'Hex colour';
  @override
  String get required => shared.requiredHint;
  @override
  String fieldsNeedAttention(int count) => shared.formProblemsMessage(count);
  @override
  String get menuBar => shared.menuBarLabel;
  @override
  String get sortedAscending =>
      shared.dataTableSortedHint(RawSortDirection.ascending);
  @override
  String get sortedDescending =>
      shared.dataTableSortedHint(RawSortDirection.descending);
  @override
  String get selectAllRows => _translated?.selectAllRows ?? 'Select all rows';
  @override
  String rowsOf(int first, int last, int count) =>
      _translated?.rowsOf(first, last, count) ??
      '${_n(first)}–${_n(last)} of ${_n(count)}';
  @override
  String get resize => shared.splitViewHandleLabel;
  @override
  String get carousel => shared.carouselLabel;
  @override
  String slideOf(int index, int count) =>
      shared.carouselSlideLabel(index, count);
  @override
  String get previousSlide => _translated?.previousSlide ?? 'Previous slide';
  @override
  String get nextSlide => _translated?.nextSlide ?? 'Next slide';
  @override
  String get pause => _translated?.pause ?? 'Pause';
  @override
  String get play => _translated?.play ?? 'Play';
  @override
  String get reorder => _translated?.reorder ?? 'Reorder';
  @override
  String movedTo(String label, int position, int count) =>
      shared.reorderableListMovedMessage(label, position, count);
  @override
  String get refresh => shared.refreshLabel;
  @override
  String get refreshing => shared.refreshingMessage;
  @override
  String get refreshed => shared.refreshedMessage;
  @override
  String treeLevel(int level, int position, int count) =>
      shared.treeLevelHint(level, position, count);
  @override
  String get notifications => shared.toasterRegionLabel;
  @override
  String results(int count) => shared.commandPaletteResultsMessage(count);
}

/// The delegate of [MinimalLocalizations.delegateOf].
class _MinimalWordsDelegate
    extends LocalizationsDelegate<MinimalLocalizations> {
  const _MinimalWordsDelegate(this.words, this.supports);

  final MinimalLocalizations words;
  final bool Function(Locale locale)? supports;

  @override
  bool isSupported(Locale locale) => supports?.call(locale) ?? true;

  @override
  Future<MinimalLocalizations> load(Locale locale) =>
      SynchronousFuture<MinimalLocalizations>(words);

  @override
  bool shouldReload(_MinimalWordsDelegate old) => !identical(old.words, words);

  @override
  String toString() => 'MinimalLocalizations.delegateOf(${words.runtimeType})';
}

/// Minimal's texts in a language the app hasn't translated: ui_core's where it
/// has them, or else Minimal's own.
class _MinimalLocalizationsShared extends MinimalLocalizationsEn {
  const _MinimalLocalizationsShared(super.shared, this._own);

  final RawTranslations _own;

  // A button inside the field, whose name is read before it.
  @override
  String clear(String? name) => shared.clearButtonTooltip;

  @override
  String get done => shared.doneButtonLabel;

  @override
  String get choose => shared.chooseOptionHint;

  @override
  String get actions => shared.popupMenuLabel;

  @override
  String get create => shared.createButtonLabel;

  @override
  String get quantity => _own.text('quantity', super.quantity);

  @override
  String decrease(String name) => shared.decreaseForLabel(name);

  @override
  String increase(String name) => shared.increaseForLabel(name);

  @override
  String get noRows => shared.noDataLabel;

  @override
  String get noActivity => _own.text('noActivity', super.noActivity);

  @override
  String get empty => shared.emptyValueLabel;

  @override
  String get working => shared.workStateLabel(RawWorkState.working);

  @override
  String get copy => shared.copyButtonLabel;

  @override
  String get copied => shared.copiedLabel;

  @override
  String code(String? language) => language ?? _own.text('code', 'Code');

  @override
  String shortcut(String keys) =>
      _own.text('shortcut', super.shortcut(keys), {'keys': keys});

  @override
  String get breadcrumb => shared.breadcrumbLabel;

  @override
  String bar(int position) =>
      _own.text('bar', super.bar(position), {'position': _n(position)});

  @override
  String get less => _own.text('less', super.less);

  @override
  String get more => _own.text('more', super.more);

  @override
  String get searchScope => _own.text('searchScope', super.searchScope);

  @override
  String filters({required bool active}) => active
      ? _own.text('filtersActive', super.filters(active: true))
      : shared.filtersButtonLabel;

  @override
  String get commandHint => shared.commandPaletteHint;

  @override
  String nothingMatches(String query) => _own.text(
    'nothingMatches',
    super.nothingMatches(query),
    {'query': query},
  );

  @override
  String composerHint({required bool assistant}) => assistant
      ? _own.text('comment', super.composerHint(assistant: true))
      : shared.messageFieldLabel;

  @override
  String get addAttachment => shared.attachFileButtonLabel;

  @override
  String get removeAttachment => shared.tagInputDeleteLabel;

  @override
  String get stopResponse => shared.stopButtonLabel;

  @override
  String get voiceMessage => shared.voiceMessageLabel;

  @override
  String get dictateMessage => shared.dictateButtonLabel;

  @override
  String get sendMessage => shared.sendButtonLabel;

  @override
  String continueWith(String provider) => _own.text(
    'continueWith',
    super.continueWith(provider),
    {'provider': provider},
  );

  @override
  String get date => shared.datePickerHelpText;

  @override
  String get time => shared.timePickerDialHelpText;

  @override
  String get sort => shared.sortButtonLabel;

  @override
  String relativeDay(int days) =>
      days.abs() < 7 ? shared.relativeDayLabel(days) : '';

  @override
  String get completed => shared.workStateLabel(RawWorkState.done);

  @override
  String get current => shared.currentStepLabel;

  @override
  String removeFile(String name) => shared.removeForLabel(name);

  @override
  String get noData => shared.noDataLabel;

  // What the button does, where English says how things are.
  @override
  String expandedState({required bool expanded}) =>
      expanded ? shared.expandedIconTapHint : shared.collapsedIconTapHint;

  @override
  String get oneTimeCode => shared.oneTimeCodeLabel;

  @override
  String removeItem(String name) => shared.removeForLabel(name);

  @override
  String get hexColour => shared.hexColorLabel;

  @override
  String get selectAllRows => shared.selectAllButtonLabel;

  @override
  String rowsOf(int first, int last, int count) =>
      '${_n(first)}–${_n(last)} / ${_n(count)}';

  @override
  String get previousSlide => shared.previousPageTooltip;

  @override
  String get nextSlide => shared.nextPageTooltip;

  @override
  String get pause => shared.pauseButtonLabel;

  @override
  String get play => shared.playButtonLabel;

  @override
  String get reorder => shared.dragHandleLabel;

  @override
  String get taskBacklog => _own.text('backlog', super.taskBacklog);

  @override
  String get taskTodo => shared.notStartedLabel;

  @override
  String get taskActive => shared.workStateLabel(RawWorkState.working);

  @override
  String get taskDone => shared.workStateLabel(RawWorkState.done);

  @override
  String get taskPaused => shared.workStateLabel(RawWorkState.paused);

  @override
  String get taskCancelled => shared.canceledLabel;

  @override
  String get priorityUrgent => _own.text('urgent', super.priorityUrgent);

  @override
  String get priorityHigh => _own.text('high', super.priorityHigh);

  @override
  String get priorityMedium => _own.text('medium', super.priorityMedium);

  @override
  String get priorityLow => _own.text('low', super.priorityLow);

  @override
  String get priorityNone => _own.text('noPriority', super.priorityNone);

  @override
  String priorityNamed(String priority) => shared.priorityLabel(priority);

  @override
  String daysKeptOf(int kept, int total) => _own.text(
    'daysKept',
    super.daysKeptOf(kept, total),
    {'days': countOf(kept, total)},
  );

  @override
  String notSet(String label) =>
      '$label${shared.listSeparator}${shared.emptyValueLabel}';

  @override
  String heatmapWeek(int week) =>
      _own.text('week', super.heatmapWeek(week), {'week': _n(week)});

  @override
  String heatmapWeeks(int weeks) =>
      _own.text('weeks', super.heatmapWeeks(weeks), {'weeks': _n(weeks)});

  @override
  String heatmapLevel(int level) => switch (level) {
    <= 0 => shared.missedLabel,
    1 => _own.text('partlyKept', super.heatmapLevel(1)),
    _ => shared.workStateLabel(RawWorkState.done),
  };

  @override
  String pageOf(int page, int count) => shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => shared.positionLabel(step, count);

  @override
  String countOf(int value, int total, {String? noun}) {
    final count = _own.text('countOf', super.countOf(value, total), {
      'value': _n(value),
      'total': _n(total),
    });
    return noun == null ? count : '$count $noun';
  }

  @override
  String namesAndMore(List<String> names, int more) =>
      [...names, if (more > 0) '+${_n(more)}'].join(shared.listSeparator);

  @override
  String ratingOf(String value, int max) {
    final figure = shared.parseDecimal(value);
    return figure == null
        ? super.ratingOf(value, max)
        : shared.ratingValueLabel(figure.toDouble(), max);
  }

  @override
  String keyName(String key) => switch (key) {
    '⌘' => shared.keyboardKeyMetaMacOs,
    '⇧' => shared.keyboardKeyShift,
    '⌥' => shared.keyboardKeyOption,
    '⌃' => shared.keyboardKeyControl,
    _ => key,
  };
}

/// What [MinimalLocalizations.delegate] loads. [MinimalLocalizations.of]
/// replaces it with the texts for its context.
class _SharedWords extends MinimalLocalizationsEn {
  const _SharedWords();
}

/// [MinimalLocalizations.delegate], for every locale.
class _SharedWordsDelegate extends LocalizationsDelegate<MinimalLocalizations> {
  const _SharedWordsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MinimalLocalizations> load(Locale locale) =>
      SynchronousFuture<MinimalLocalizations>(const _SharedWords());

  @override
  bool shouldReload(_SharedWordsDelegate old) => false;

  @override
  String toString() => 'MinimalLocalizations.delegate';
}
