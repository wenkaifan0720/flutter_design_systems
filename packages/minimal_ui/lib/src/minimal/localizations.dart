/// Every word Minimal's parts say on their own: a back and a close, a
/// loading line, a search field's hint, a date picker's months. A part
/// takes the caller's words when given and these otherwise.
library;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

// The words every look shares are ui_core's: an app translates them by
// extending DefaultRawWidgetsLocalizations, so they are exported with the
// package.
export 'package:ui_core/ui_core.dart'
    show DefaultRawWidgetsLocalizations, RawWidgetsLocalizations;

/// The strings Minimal's parts say when the caller gives none.
///
/// The strings every look shares (Back, Close, Search, Today, Next month,
/// the month and weekday names, the first day of the week) come from
/// [RawWidgetsLocalizations.of]: an app in another language extends
/// [DefaultRawWidgetsLocalizations], overrides the strings it translates and adds
/// a delegate for it to `localizationsDelegates`, and every part speaks
/// them. The strings only Minimal says (Try again, Copy, the composer's
/// buttons) are translated the same way: extend [MinimalLocalizationsEn],
/// override them, and add [MinimalLocalizations.delegateOf] your words.
///
/// ```dart
/// Text(MinimalLocalizations.of(context).back)
/// ```
abstract class MinimalLocalizations {
  /// Const constructor, for subclasses.
  const MinimalLocalizations();

  /// The strings in force at [context]: the app's own, when its
  /// `localizationsDelegates` load a [MinimalLocalizations]
  /// ([delegateOf]); else the shared words of [RawWidgetsLocalizations.of], and
  /// Minimal's own in English ([delegate], or no delegate at all).
  static MinimalLocalizations of(BuildContext context) {
    final words = Localizations.of<MinimalLocalizations>(
      context,
      MinimalLocalizations,
    );
    if (words != null && words is! _SharedWords) return words;
    final shared = RawWidgetsLocalizations.of(context);
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    return language == null || language == 'en'
        ? MinimalLocalizationsEn(shared)
        : _MinimalLocalizationsShared(shared);
  }

  /// Loads Minimal's words for every locale: the strings every look shares in
  /// the locale's language, from the [RawWidgetsLocalizations] in force (ui_core's
  /// translations, or an app's own), and Minimal's own in English. The
  /// same words [of] gives with no delegate registered.
  ///
  /// ```dart
  /// MaterialApp(localizationsDelegates: const [MinimalLocalizations.delegate, RawWidgetsLocalizations.delegate])
  /// ```
  static const LocalizationsDelegate<MinimalLocalizations> delegate =
      _SharedWordsDelegate();

  /// A delegate that loads [words] for the locales [isSupported] accepts
  /// (every locale when null), for an app's `localizationsDelegates`.
  ///
  /// ```dart
  /// MaterialApp(localizationsDelegates: [MinimalLocalizations.delegateOf(const MinimalLocalizationsEn(), isSupported: (l) => l.languageCode == 'en'), RawWidgetsLocalizations.delegate])
  /// ```
  static LocalizationsDelegate<MinimalLocalizations> delegateOf(
    MinimalLocalizations words, {
    bool Function(Locale locale)? isSupported,
  }) => _MinimalWordsDelegate(words, isSupported);

  /// A month and its year, as a calendar heads its grid ("August 2026").
  String monthYear(DateTime month);

  /// A day in full, as a screen reader hears a calendar's day
  /// ("Friday, 28 August 2026").
  String fullDate(DateTime day);

  /// A top bar's way back a page.
  String get back;

  /// What closes a raised card: a sheet, a page raised as one.
  String get close;

  /// What a scrim is called: a tap on it dismisses.
  String get dismiss;

  /// The loading state's line, and what a screen reader hears meanwhile.
  String get loading;

  /// The error state's way to try again.
  String get tryAgain;

  /// A search field's hint.
  String get search;

  /// A search field's clear glyph.
  String get clearSearch;

  /// A text field's clear glyph, for the field [name] names (null: "text").
  String clear(String? name);

  /// A search's or a picker's way out without a change.
  String get cancel;

  /// A picker's confirming button.
  String get done;

  /// A dialog's confirming button, when the caller names none.
  String get ok;

  /// A select's prompt.
  String get choose;

  /// A menu's trigger, when the caller names none.
  String get moreActions;

  /// An anchored menu's name, when the caller gives none.
  String get actions;

  /// The shell's create action, when the app names none.
  String get create;

  /// A stepper's name, when the caller gives none.
  String get quantity;

  /// A stepper's two buttons, for the value [name] names.
  String decrease(String name);

  /// A stepper's more button.
  String increase(String name);

  /// A swipe's destructive act.
  String get delete;

  /// An empty table's line.
  String get noRows;

  /// An empty activity feed's line.
  String get noActivity;

  /// An empty property's placeholder.
  String get empty;

  /// An action bar's busy line.
  String get working;

  /// A code block's copy button.
  String get copy;

  /// What a copy confirms.
  String get copied;

  /// A code block's name, after its [language] when given.
  String code(String? language);

  /// A key cap chord's name, its [keys] spoken.
  String shortcut(String keys);

  /// A breadcrumb trail's name.
  String get breadcrumb;

  /// A bar of a bar chart with no name, by its [position] from 1.
  String bar(int position);

  /// A heatmap legend's two ends.
  String get less;

  /// A heatmap legend's far end.
  String get more;

  /// A search scope menu's name.
  String get searchScope;

  /// A search field's filters button, with filters on or off.
  String filters({required bool active});

  /// The command palette's sheet title.
  String get commands;

  /// The command palette's search hint.
  String get commandHint;

  /// The command palette's empty title.
  String get noMatchingCommands;

  /// The command palette's empty line, for what was typed.
  String nothingMatches(String query);

  /// A composer's hint: a message, or a comment to the assistant.
  String composerHint({required bool assistant});

  /// A composer's attach button.
  String get addAttachment;

  /// An attachment's remove button.
  String get removeAttachment;

  /// A composer's stop button while the assistant answers.
  String get stopResponse;

  /// A composer's voice button.
  String get voiceMessage;

  /// A composer's dictation button.
  String get dictateMessage;

  /// A composer's send button.
  String get sendMessage;

  /// A sign-in button, for the [provider] it names.
  String continueWith(String provider);

  /// A date picker's step back a month.
  String get previousMonth;

  /// A date picker's step on a month.
  String get nextMonth;

  /// A time picker's hours column.
  String get hour;

  /// A time picker's minutes column.
  String get minute;

  /// The date part of a date picker, after its name ("Due, date"), as a
  /// screen reader says it. Concrete, so a subclass written before it still
  /// builds.
  String get date => 'date';

  /// The time part of a date picker, after its name ("Due, time").
  String get time => 'time';

  /// A table column's sort action, after its name ("Due, sort"), while the
  /// table is sorted by another column.
  String get sort => 'sort';

  /// A stat's change as a screen reader says it: "up 12%", "down 3".
  @Deprecated(
    "MinimalStat says its change in ui_core's words: "
    'RawWidgetsLocalizations.statIncreaseLabel and statDecreaseLabel. '
    'Deprecated in 5.2.0.',
  )
  String trend(String change, {required bool up}) =>
      '${up ? 'up' : 'down'} $change';

  /// A 12-hour clock's mark before noon ("AM").
  String get anteMeridiem => 'AM';

  /// A 12-hour clock's mark from noon ("PM").
  String get postMeridiem => 'PM';

  /// [value] (zero or more) in the reader's digits, at least [width] of
  /// them, with no separators: an hour (7), a minute (07), a calendar's day.
  /// ASCII digits here; [MinimalLocalizationsEn] writes the shared words'
  /// (Arabic's ٧ and ٠٧).
  String digits(int value, {int width = 1}) =>
      value.toString().padLeft(width, '0');

  /// The months, January first.
  List<String> get months;

  /// The months short, January first ("Nov").
  List<String> get monthsShort;

  /// The weekdays, Monday first.
  List<String> get weekdays;

  /// The weekdays in two letters, Monday first: a calendar's head.
  List<String> get weekdaysShort;

  /// The day a week starts on here ([DateTime.monday] … [DateTime.sunday]),
  /// which a calendar and a date picker show first unless told otherwise:
  /// Sunday in English.
  int get firstDayOfWeek;

  /// A day relative to today: today, yesterday, tomorrow, or [days] on.
  String relativeDay(int days);

  /// A pagination's step back.
  String get previousPage;

  /// A pagination's step on.
  String get nextPage;

  /// A page's place: page [page] of [count] (both from 1).
  String pageOf(int page, int count);

  /// A step's place in a step progress: step [step] of [count] (from 1).
  String stepOf(int step, int count);

  /// A finished step, after its name.
  String get completed;

  /// The step being worked on, after its name.
  String get current;

  /// A rating's value: [value] of [max].
  String ratingOf(String value, int max);

  /// A file's remove button, for the file [name] names.
  String removeFile(String name);

  /// An inline alert's close button.
  String get dismissAlert;

  /// A chart's line with no data.
  String get noData;

  /// A disclosure's state, said after its title.
  String expandedState({required bool expanded});

  /// A password field's button that shows the password.
  String get showPassword;

  /// A password field's button that hides it again.
  String get hidePassword;

  /// What a screen reader calls a one-time code field.
  String get oneTimeCode;

  /// A tag's remove button, for the tag [name] names.
  String removeItem(String name);

  /// What a screen reader calls a tag's remove action.
  String get remove;

  /// A range slider's lower thumb, after its label.
  String get minimum;

  /// A range slider's upper thumb, after its label.
  String get maximum;

  /// What a screen reader calls a colour picker's hex field.
  String get hexColour;

  /// A required field's hint, after its label.
  String get required;

  /// Said when a form is sent with [count] fields still wrong.
  String fieldsNeedAttention(int count);

  /// What a screen reader calls a menu bar.
  String get menuBar;

  /// A sorted column's hint.
  String get sortedAscending;

  /// A column sorted the other way.
  String get sortedDescending;

  /// A data table's select-all box.
  String get selectAllRows;

  /// A data table's pager: rows [first] to [last] of [count].
  String rowsOf(int first, int last, int count);

  /// What a screen reader calls a divider that resizes two panes.
  String get resize;

  /// What a screen reader calls a carousel.
  String get carousel;

  /// A carousel's slide [index] (from 0) of [count].
  String slideOf(int index, int count);

  /// A carousel's step back.
  String get previousSlide;

  /// A carousel's step on.
  String get nextSlide;

  /// A carousel's pause.
  String get pause;

  /// A carousel's play.
  String get play;

  /// A reorderable row's grip.
  String get reorder;

  /// Said when [label] moved to [position] of [count] (from 1).
  String movedTo(String label, int position, int count);

  /// A list's refresh action.
  String get refresh;

  /// Said when a refresh starts.
  String get refreshing;

  /// Said when it is done.
  String get refreshed;

  /// A tree row's place: [level] (from 1), [position] of [count].
  String treeLevel(int level, int position, int count);

  /// What a screen reader calls the toasts' region.
  String get notifications;

  /// Said when a palette's results change: how many match.
  String results(int count);

  // A status's and a priority's names are words of their own, not a method
  // on the enum: a component copied into an app (its enums renamed) still
  // speaks the app's words through them.

  /// A backlog task's name, as a row, a badge or a screen reader says it
  /// (MinimalTaskStatus.labelIn picks a status's word).
  String get taskBacklog => 'Backlog';

  /// A task's name while it is planned, not started.
  String get taskTodo => 'Todo';

  /// A task's name while it is worked on.
  String get taskActive => 'In progress';

  /// A finished task's name.
  String get taskDone => 'Done';

  /// A task's name once started, then put aside.
  String get taskPaused => 'Paused';

  /// A dropped task's name.
  String get taskCancelled => 'Cancelled';

  /// The urgent priority's name, as a menu or a row prints it
  /// (MinimalPriority.labelIn picks a priority's word).
  String get priorityUrgent => 'Urgent';

  /// The high priority's name.
  String get priorityHigh => 'High';

  /// The medium priority's name.
  String get priorityMedium => 'Medium';

  /// The low priority's name.
  String get priorityLow => 'Low';

  /// What a task with no priority set says, in a menu and to a screen
  /// reader.
  String get priorityNone => 'No priority';

  /// What a screen reader hears for a count out of a total: "4 of 5
  /// kept", with the [noun] when given.
  String countOf(int value, int total, {String? noun}) =>
      '$value of $total${noun == null ? '' : ' $noun'}';

  /// What a screen reader hears for a record of days: "71 of 81 days
  /// kept", "1 of 1 day kept". Both counts come as numbers, so a
  /// translation says the days in its own plural forms.
  String daysKeptOf(int kept, int total) =>
      '$kept of $total ${total == 1 ? 'day' : 'days'} kept';

  /// What a screen reader hears for a week's dots: "4 of 7 days kept".
  String daysKept(int count) => daysKeptOf(count, 7);

  /// What a screen reader hears for a row of avatars: the [names] shown, then
  /// how many [more] there are ("Ana, Ben and 3 more"). The count comes as
  /// a number, so a translation says it in its own plural forms.
  String namesAndMore(List<String> names, int more) =>
      more > 0 ? '${names.join(', ')} and $more more' : names.join(', ');

  /// What a screen reader hears for a priority's glyph, [priority] its
  /// name: "High priority" ([priorityNone] is heard alone).
  String priorityNamed(String priority) => '$priority priority';

  /// How a screen reader names a shortcut's [key]: the modifier symbols by
  /// their names (`⌘` is "Command", `⇧` "Shift", `⌥` "Option", `⌃`
  /// "Control"), any other key as it prints.
  String keyName(String key) => switch (key) {
    '⌘' => 'Command',
    '⇧' => 'Shift',
    '⌥' => 'Option',
    '⌃' => 'Control',
    _ => key,
  };

  /// What a screen reader hears for a property pill with no value, [label]
  /// its name ("Due date, not set").
  String notSet(String label) => '$label, not set';
}

/// Minimal's words: the [shared] ones from ui_core, Minimal's own in
/// English.
class MinimalLocalizationsEn extends MinimalLocalizations {
  /// The strings over [shared], English unless given.
  const MinimalLocalizationsEn([
    this.shared = const DefaultRawWidgetsLocalizations(),
  ]);

  /// The strings every look shares, in the app's language.
  final RawWidgetsLocalizations shared;

  // A contribution grid's words live here, not on [MinimalLocalizations]:
  // an app translates them as every Minimal word, by extending this class.
  // MinimalHeatmap reads them from the app's words when they extend it and
  // in English otherwise.

  /// A contribution grid's week, said with a picked day ([MinimalHeatmap]):
  /// `Week 3`, counted from the oldest.
  String heatmapWeek(int week) => 'Week $week';

  /// A contribution grid's length, said after its record: `4 weeks`.
  String heatmapWeeks(int weeks) => weeks == 1 ? '1 week' : '$weeks weeks';

  /// A contribution grid's day level, said with a picked day
  /// ([MinimalHeatmap]): 0 `Not kept`, 1 `Partly kept`, 2 `Kept`.
  String heatmapLevel(int level) => switch (level) {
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
  String clear(String? name) => 'Clear ${name ?? 'text'}';
  @override
  String get cancel => shared.cancelButtonLabel;
  @override
  String get done => 'Done';
  @override
  String get ok => shared.okButtonLabel;
  @override
  String get choose => 'Choose';
  @override
  String get moreActions => shared.moreButtonTooltip;
  @override
  String get actions => 'Actions';
  @override
  String get create => 'New';
  @override
  String get quantity => 'Quantity';
  @override
  String decrease(String name) => 'Decrease $name';
  @override
  String increase(String name) => 'Increase $name';
  @override
  String get delete => shared.deleteButtonTooltip;
  @override
  String get noRows => 'No rows';
  @override
  String get noActivity => 'No activity yet';
  @override
  String get empty => 'Empty';
  @override
  String get working => 'Working…';
  @override
  String get copy => 'Copy';
  @override
  String get copied => 'Copied to clipboard';
  @override
  String code(String? language) => language == null ? 'Code' : '$language code';
  @override
  String shortcut(String keys) => 'Shortcut $keys';
  @override
  String get breadcrumb => 'Breadcrumb';
  @override
  String bar(int position) => 'Bar $position';
  @override
  String get less => 'Less';
  @override
  String get more => 'More';
  @override
  String get searchScope => 'Search scope';
  @override
  String filters({required bool active}) =>
      active ? 'Filters, active' : 'Filters';
  @override
  String get commands => shared.commandPaletteLabel;
  @override
  String get commandHint => 'Type a command or search';
  @override
  String get noMatchingCommands => shared.noResultsLabel;
  @override
  String nothingMatches(String query) => 'Nothing matches “$query”.';
  @override
  String composerHint({required bool assistant}) =>
      assistant ? 'Leave a comment…' : 'Message';
  @override
  String get addAttachment => 'Add attachment';
  @override
  String get removeAttachment => 'Remove attachment';
  @override
  String get stopResponse => 'Stop response';
  @override
  String get voiceMessage => 'Voice message';
  @override
  String get dictateMessage => 'Dictate message';
  @override
  String get sendMessage => 'Send message';
  @override
  String continueWith(String provider) => 'Continue with $provider';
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
  List<String> get weekdays => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  @override
  List<String> get weekdaysShort => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      shared.formatShortWeekday(day),
  ];
  @override
  int get firstDayOfWeek => shared.firstDayOfWeek;
  @override
  String relativeDay(int days) => switch (days) {
    0 => shared.currentDateLabel,
    -1 => 'Yesterday',
    1 => 'Tomorrow',
    _ when days > 1 && days < 7 => 'In $days days',
    _ when days < -1 && days > -7 => '${-days} days ago',
    _ => '',
  };
  @override
  String get previousPage => shared.previousPageTooltip;
  @override
  String get nextPage => shared.nextPageTooltip;
  @override
  String pageOf(int page, int count) => 'Page $page of $count';
  @override
  String stepOf(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get completed => 'completed';
  @override
  String get current => 'current';
  @override
  String ratingOf(String value, int max) => '$value of $max';
  @override
  String removeFile(String name) => 'Remove $name';
  @override
  String get dismissAlert => shared.closeButtonLabel;
  @override
  String get noData => 'No data';
  @override
  String expandedState({required bool expanded}) =>
      expanded ? 'expanded' : 'collapsed';
  @override
  String get showPassword => shared.showPasswordLabel;
  @override
  String get hidePassword => shared.hidePasswordLabel;
  @override
  String get oneTimeCode => 'One-time code';
  @override
  String removeItem(String name) => 'Remove $name';
  @override
  String get remove => shared.tagInputDeleteLabel;
  @override
  String get minimum => shared.rangeSliderStartLabel;
  @override
  String get maximum => shared.rangeSliderEndLabel;
  @override
  String get hexColour => 'Hex colour';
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
  String get selectAllRows => 'Select all rows';
  @override
  String rowsOf(int first, int last, int count) => '$first–$last of $count';
  @override
  String get resize => shared.splitViewHandleLabel;
  @override
  String get carousel => shared.carouselLabel;
  @override
  String slideOf(int index, int count) =>
      shared.carouselSlideLabel(index, count);
  @override
  String get previousSlide => 'Previous slide';
  @override
  String get nextSlide => 'Next slide';
  @override
  String get pause => 'Pause';
  @override
  String get play => 'Play';
  @override
  String get reorder => 'Reorder';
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

/// Loads one set of Minimal's words: [MinimalLocalizations.delegateOf].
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

/// Minimal's words outside English with no translation of the app's own:
/// a page's and a step's place in the shared words' own form ("٦ من ١٢") and
/// a shortcut's modifier keys by the shared words' names, the rest as
/// [MinimalLocalizationsEn] says them.
class _MinimalLocalizationsShared extends MinimalLocalizationsEn {
  const _MinimalLocalizationsShared(super.shared);

  @override
  String pageOf(int page, int count) => shared.positionLabel(page, count);

  @override
  String stepOf(int step, int count) => shared.positionLabel(step, count);

  @override
  String keyName(String key) => switch (key) {
    '⌘' => shared.keyboardKeyMetaMacOs,
    '⇧' => shared.keyboardKeyShift,
    '⌥' => shared.keyboardKeyOption,
    '⌃' => shared.keyboardKeyControl,
    _ => key,
  };
}

/// What [MinimalLocalizations.delegate] loads: a mark that [MinimalLocalizations.of]
/// reads as the shared words in force at its context.
class _SharedWords extends MinimalLocalizationsEn {
  const _SharedWords();
}

/// [MinimalLocalizations.delegate]: every locale.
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
