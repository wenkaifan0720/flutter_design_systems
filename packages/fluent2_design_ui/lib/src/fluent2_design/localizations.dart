// The words Fluent 2's parts say on their own. The common ones (Cancel, Close, Today, Loading) come from ui_core's
// RawWidgetsLocalizations, as English's time words do; the rest are in internal/texts.dart.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The texts of the components, such as "Try again" and "Page 4 of 12", in the
/// 30 languages of [RawWidgetsLocalizations].
///
/// To change some of them and keep the others in the user's language, extend
/// [Fluent2LocalizationsEn] with [Fluent2LocalizationsEn.forLocale]. Load your
/// class with a `LocalizationsDelegate<Fluent2Localizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends Fluent2LocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get typeAMessage => 'Write to the team';
/// }
/// ```
abstract class Fluent2Localizations {
  /// For subclasses.
  const Fluent2Localizations() : _translated = null;

  const Fluent2Localizations._(this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final Fluent2Localizations? _translated;

  /// The texts in the language at [context].
  static Fluent2Localizations of(BuildContext context) {
    final words = Localizations.of<Fluent2Localizations>(
      context,
      Fluent2Localizations,
    );
    if (words != null && !identical(words, const Fluent2LocalizationsEn())) {
      return words;
    }
    return _in(
      RawWidgetsLocalizations.of(context),
      RawTranslations.of(context, fluent2Texts),
    );
  }

  /// Fluent 2's own texts for [locale], the same that [of] gives without a
  /// delegate.
  static Fluent2Localizations forLocale(Locale locale) => _in(
    RawWidgetsLocalizations.forLocale(locale),
    RawTranslations.forLocale(locale, fluent2Texts),
  );

  static Fluent2Localizations _in(
    RawWidgetsLocalizations shared,
    RawTranslations own,
  ) => own.isEnglish
      ? Fluent2LocalizationsEn._time(shared)
      : _Fluent2LocalizationsShared(shared, own);

  /// Loads the texts that come with the package. [Fluent2App] already has it;
  /// in another app, add it to the `localizationsDelegates`.
  static const LocalizationsDelegate<Fluent2Localizations> delegate =
      _Fluent2LocalizationsDelegate();

  /// "Back to [where]", for the back button.
  String backTo(String where);

  /// "Dismiss", for closing a message.
  String get dismiss;

  /// "Try again", after an error.
  String get tryAgain;

  /// "Send", for the button of a [Fluent2Composer].
  String get send;

  /// "Attach a file", for the button of a [Fluent2Composer].
  String get attachFile;

  /// "Emoji", for the button of a [Fluent2Composer].
  String get emoji;

  /// "More options for [label]", for the arrow of a split button.
  String moreOptionsFor(String label);

  /// "Opens a menu", for a screen reader.
  String get opensMenu;

  /// "Opens a list", for a screen reader.
  String get opensList;

  /// "Opens a calendar", for a screen reader.
  String get opensCalendar;

  /// "Opens search", for a screen reader.
  String get opensSearch;

  /// "Filters", for the button of a search bar.
  String get filters;

  /// "Remove [label]", for the close button of a tag.
  String remove(String label);

  /// "Remove", the action of a tag for a screen reader.
  String get removeAction;

  /// "Information about [label]", for the info button of a form field.
  String informationAbout(String label);

  /// "New", for a badge that is a dot.
  String get newItem;

  /// "Select all rows", for the checkbox at the top of a table.
  String get selectAllRows;

  /// "Select [label]", for the checkbox of a table row.
  String selectRow(String label);

  /// "row", for a table row without a name.
  String get row;

  /// "Sort by [column]", for the heading of a table column.
  String sortBy(String column);

  /// "More places", for the button with the hidden pages of a breadcrumb.
  String get morePlaces;

  /// "More places", with their number.
  String morePlacesCount(int count);

  /// "[label], current page", for the last page of a breadcrumb.
  String currentPage(String label);

  /// "Step [step] of [steps]". The first is 1.
  String stepOf(int step, int steps);

  /// "Notifications", for the bell and the list of toasts.
  String get notifications;

  /// "[name], profile and settings", for the account button of the navigation
  /// pane.
  String accountSettings(String name);

  /// "Profile and settings", for the account button of the top bar.
  String get profileAndSettings;

  /// "Page [page]", for a button of a [Fluent2Pagination].
  String pageNumber(int page);

  /// "Page [page] of [count]". The first is 1.
  String pageOf(int page, int count);

  /// "Increase", for the button of a [Fluent2SpinButton].
  String get increase;

  /// "Decrease", for the button of a [Fluent2SpinButton].
  String get decrease;

  /// "Choose a time", for the time picker.
  String get chooseTime;

  /// "Choose a date", for the date picker.
  String get chooseDate;

  /// "Choose dates", for the date range picker.
  String get chooseDates;

  /// "Hour", for the time picker.
  String get hour;

  /// "Minute", for the time picker.
  String get minute;

  /// "AM", for a time before noon.
  String get am;

  /// "PM", for a time after noon.
  String get pm;

  /// "Drag files here", for a [Fluent2FileUpload].
  String get dropFiles;

  /// "Browse files", for a [Fluent2FileUpload].
  String get browseFiles;

  /// "Remove [name]", for a file.
  String removeFile(String name);

  /// "Hex", for the text field of the colour picker.
  String get hexColor;

  /// "Previous slide", for a carousel.
  String get previousSlide;

  /// "Next slide", for a carousel.
  String get nextSlide;

  /// "Reorder", for the handle of a list row.
  String get reorder;

  /// "Cut", in the menu of a text field.
  String get cut;

  /// "Copy", in the menu of a text field.
  String get copy;

  /// "Paste", in the menu of a text field.
  String get paste;

  /// "Select all", in the menu of a text field.
  String get selectAll;

  /// "Look up", in the menu of a text field.
  String get lookUp;

  /// "Search the web", in the menu of a text field.
  String get searchWeb;

  /// "Share", in the menu of a text field.
  String get share;

  /// "Scan text", in the menu of a text field.
  String get scanText;

  /// "Play", for a carousel.
  String get play;

  /// "Pause", for a carousel.
  String get pause;

  /// "Other", for the small slices of a pie chart.
  String get other;

  /// "Menu", for a menu without a name.
  String get menu;

  /// "Popover", for a panel without a name.
  String get popover;

  /// "Select an option", for a [Fluent2Select] without a value.
  String get selectAnOption;

  /// "Select a date...", for a date field without a value.
  String get selectADate;

  /// "Add people", for an empty tag picker.
  String get addPeople;

  /// "Type a message", for an empty [Fluent2Composer].
  String get typeAMessage;

  /// "Message", the name of a [Fluent2Composer].
  String get message;

  /// "Toolbar", for a toolbar without a name.
  String get toolbar;

  /// "Breadcrumb", for a breadcrumb without a name.
  String get breadcrumb;

  /// "Progress", for a progress bar without a name.
  String get progress;

  /// "Trend", for a [Fluent2Sparkline] without a name.
  String get trend;

  /// "Create", for a create button without a name.
  String get create;

  /// "Expand navigation", for the button of the navigation pane.
  String get expandNavigation;

  /// "Collapse navigation", for the button of the navigation pane.
  String get collapseNavigation;

  /// "Red", for a text field of the colour picker.
  String get red => 'Red';

  /// "Green", for a text field of the colour picker.
  String get green => 'Green';

  /// "Blue", for a text field of the colour picker.
  String get blue => 'Blue';

  /// "Minimize", for the button of a [Fluent2TitleBar].
  String get minimizeWindow => 'Minimize';

  /// "Maximize", for the button of a [Fluent2TitleBar].
  String get maximizeWindow => 'Maximize';

  /// "Restore", for the button of a [Fluent2TitleBar] whose window fills the screen.
  String get restoreWindow => 'Restore';

  /// "New tab", for the button of a [Fluent2TabView].
  String get addTab => 'New tab';

  /// "Close tab", for the button of a tab in a [Fluent2TabView].
  String get closeTab => 'Close tab';

  /// "Got it", for the button of a teaching popover.
  String get gotIt;

  /// "Teaching tip", for a teaching popover without a name.
  String get teachingTip;

  /// "Notifications, [count] unread", for the bell.
  String notificationsUnread(int count);

  /// "Information", for an icon.
  String get information;

  /// "Success", for an icon.
  String get success;

  /// "Warning", for an icon.
  String get warning;

  /// "Error", for an icon.
  String get error;

  /// "Has events", for a day of a [Fluent2WeekStrip].
  String get hasEvents;

  /// "Not started", for the icon of a task.
  String get taskNotStarted;

  /// "In progress", for the icon of a task.
  String get taskInProgress;

  /// "Done", for the icon of a task.
  String get taskDone;

  /// "At risk", for the icon of a task.
  String get taskAtRisk;

  /// "Blocked", for the icon of a task.
  String get taskBlocked;

  /// "Cancelled", for the icon of a task.
  String get taskCancelled;

  /// "available", after the name of a person.
  String get presenceAvailable;

  /// "away", after the name of a person.
  String get presenceAway;

  /// "busy", after the name of a person.
  String get presenceBusy;

  /// "do not disturb", after the name of a person.
  String get presenceDoNotDisturb;

  /// "offline", after the name of a person.
  String get presenceOffline;

  /// "out of office", after the name of a person.
  String get presenceOutOfOffice;

  /// "blocked", after the name of a person.
  String get presenceBlocked;

  /// "status unknown", after the name of a person.
  String get presenceUnknown;

  /// The names of the months, January first.
  List<String> get months;

  /// The short names of the months, January first.
  List<String> get monthsShort;

  /// The short names of the weekdays, Monday first.
  List<String> get weekdaysShort;

  /// A short date, such as "Mar 4, 2026".
  String shortDate(DateTime date) =>
      _translated?.shortDate(date) ??
      '${monthsShort[date.month - 1]} ${date.day}, ${date.year}';

  /// A full date, such as "March 4, 2026".
  String fullDate(DateTime date) =>
      _translated?.fullDate(date) ??
      '${months[date.month - 1]} ${date.day}, ${date.year}';

  /// A month with its year, such as "March 2026".
  String monthYear(DateTime date) => '${months[date.month - 1]} ${date.year}';

  // The counts below came in 0.2.1, with English bodies here, so a language
  // written for 0.2.0 still builds (and says these in English until it adds
  // its own). Each takes the count itself, for a language that picks its
  // plural form from it.

  /// "Rated [value] out of [max]", for a rating that is only shown.
  String ratedOutOf(String value, int max) =>
      _translated?.ratedOutOf(value, max) ?? 'Rated $value out of $max';

  /// How many ratings there are, such as "1,204 ratings". [counted] is [count]
  /// as a text.
  String ratingsCount(int count, String counted) =>
      _translated?.ratingsCount(count, counted) ??
      (count == 1 ? '$counted rating' : '$counted ratings');

  /// "[value] of [max]", for a rating the user sets.
  String ratingValue(String value, int max) =>
      _translated?.ratingValue(value, max) ?? '$value of $max';

  /// "[names] and [more] more", for a group of avatars.
  String namesAndMore(String names, int more) =>
      _translated?.namesAndMore(names, more) ?? '$names and $more more';

  /// "[day], marked", for a day of a calendar with a dot.
  String markedDay(String day) => _translated?.markedDay(day) ?? '$day, marked';

  /// "from [from] to [to]", for the first and the last value of a chart.
  String fromTo(String from, String to) =>
      _translated?.fromTo(from, to) ?? 'from $from to $to';

  /// "[label], required", for a form field.
  String requiredLabel(String label) =>
      _translated?.requiredLabel(label) ?? '$label, required';

  /// "[label], remove", for a tag.
  String removeLabel(String label) =>
      _translated?.removeLabel(label) ?? '$label, remove';
}

/// The English texts. Extend this class to change some of them or to translate
/// them.
///
/// The names for the hour, the minute, the months and the weekdays come from
/// ui_core when [Fluent2Localizations.of] returns this class.
class Fluent2LocalizationsEn extends Fluent2Localizations {
  /// The English texts.
  const Fluent2LocalizationsEn() : _shared = null;

  /// The English texts with the times and dates of [shared].
  const Fluent2LocalizationsEn._time(RawWidgetsLocalizations shared)
    : _shared = shared;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  Fluent2LocalizationsEn.forLocale(Locale locale)
    : _shared = RawWidgetsLocalizations.forLocale(locale),
      super._(Fluent2Localizations.forLocale(locale));

  /// Where the times and dates come from; English when null.
  final RawWidgetsLocalizations? _shared;

  @override
  String backTo(String where) => _translated?.backTo(where) ?? 'Back to $where';
  @override
  String get dismiss => _translated?.dismiss ?? 'Dismiss';
  @override
  String get tryAgain => _translated?.tryAgain ?? 'Try again';
  @override
  String get send => _translated?.send ?? 'Send';
  @override
  String get attachFile => _translated?.attachFile ?? 'Attach a file';
  @override
  String get emoji => _translated?.emoji ?? 'Emoji';
  @override
  String moreOptionsFor(String label) =>
      _translated?.moreOptionsFor(label) ?? 'More options for $label';
  @override
  String get opensMenu => _translated?.opensMenu ?? 'Opens a menu';
  @override
  String get opensList => _translated?.opensList ?? 'Opens a list';
  @override
  String get opensCalendar => _translated?.opensCalendar ?? 'Opens a calendar';
  @override
  String get opensSearch => _translated?.opensSearch ?? 'Opens search';
  @override
  String get filters => _translated?.filters ?? 'Filters';
  @override
  String remove(String label) => _translated?.remove(label) ?? 'Remove $label';
  @override
  String get removeAction => _translated?.removeAction ?? 'Remove';
  @override
  String informationAbout(String label) =>
      _translated?.informationAbout(label) ?? 'Information about $label';
  @override
  String get newItem => _translated?.newItem ?? 'New';
  @override
  String get selectAllRows => _translated?.selectAllRows ?? 'Select all rows';
  @override
  String selectRow(String label) =>
      _translated?.selectRow(label) ?? 'Select $label';
  @override
  String get row => _translated?.row ?? 'row';
  @override
  String sortBy(String column) =>
      _translated?.sortBy(column) ?? 'Sort by $column';
  @override
  String get morePlaces => _translated?.morePlaces ?? 'More places';
  @override
  String morePlacesCount(int count) =>
      _translated?.morePlacesCount(count) ?? 'More places, $count';
  @override
  String currentPage(String label) =>
      _translated?.currentPage(label) ?? '$label, current page';
  @override
  String stepOf(int step, int steps) {
    if (_translated case final words?) return words.stepOf(step, steps);
    return 'Step $step of $steps';
  }

  @override
  String get notifications => _translated?.notifications ?? 'Notifications';
  @override
  String accountSettings(String name) =>
      _translated?.accountSettings(name) ?? '$name, profile and settings';
  @override
  String get profileAndSettings =>
      _translated?.profileAndSettings ?? 'Profile and settings';
  @override
  String pageNumber(int page) => _translated?.pageNumber(page) ?? 'Page $page';
  @override
  String pageOf(int page, int count) =>
      _translated?.pageOf(page, count) ?? 'Page $page of $count';
  @override
  String get increase => _translated?.increase ?? 'Increase';
  @override
  String get decrease => _translated?.decrease ?? 'Decrease';
  @override
  String get chooseTime => _translated?.chooseTime ?? 'Choose a time';
  @override
  String get chooseDate => _translated?.chooseDate ?? 'Choose a date';
  @override
  String get chooseDates => _translated?.chooseDates ?? 'Choose dates';
  @override
  String get hour => _shared?.timePickerHourLabel ?? 'Hour';
  @override
  String get minute => _shared?.timePickerMinuteLabel ?? 'Minute';
  @override
  String get am => _shared?.anteMeridiemAbbreviation ?? 'AM';
  @override
  String get pm => _shared?.postMeridiemAbbreviation ?? 'PM';
  @override
  String get dropFiles => _translated?.dropFiles ?? 'Drag files here';
  @override
  String get browseFiles => _translated?.browseFiles ?? 'Browse files';
  @override
  String removeFile(String name) =>
      _translated?.removeFile(name) ?? 'Remove $name';
  @override
  String get hexColor => _translated?.hexColor ?? 'Hex';
  @override
  String get previousSlide => _translated?.previousSlide ?? 'Previous slide';
  @override
  String get nextSlide => _translated?.nextSlide ?? 'Next slide';
  @override
  String get reorder => _translated?.reorder ?? 'Reorder';
  @override
  String get cut => _translated?.cut ?? 'Cut';
  @override
  String get copy => _translated?.copy ?? 'Copy';
  @override
  String get paste => _translated?.paste ?? 'Paste';
  @override
  String get selectAll => _translated?.selectAll ?? 'Select all';
  @override
  String get lookUp => _translated?.lookUp ?? 'Look up';
  @override
  String get searchWeb => _translated?.searchWeb ?? 'Search the web';
  @override
  String get share => _translated?.share ?? 'Share';
  @override
  String get scanText => _translated?.scanText ?? 'Scan text';
  @override
  String get play => _translated?.play ?? 'Play';
  @override
  String get pause => _translated?.pause ?? 'Pause';
  @override
  String get other => _translated?.other ?? 'Other';
  @override
  String get menu => _translated?.menu ?? 'Menu';
  @override
  String get popover => _translated?.popover ?? 'Popover';
  @override
  String get selectAnOption =>
      _translated?.selectAnOption ?? 'Select an option';
  @override
  String get selectADate => _translated?.selectADate ?? 'Select a date...';
  @override
  String get addPeople => _translated?.addPeople ?? 'Add people';
  @override
  String get typeAMessage => _translated?.typeAMessage ?? 'Type a message';
  @override
  String get message => _translated?.message ?? 'Message';
  @override
  String get toolbar => _translated?.toolbar ?? 'Toolbar';
  @override
  String get breadcrumb => _translated?.breadcrumb ?? 'Breadcrumb';
  @override
  String get progress => _translated?.progress ?? 'Progress';
  @override
  String get trend => _translated?.trend ?? 'Trend';
  @override
  String get create => _translated?.create ?? 'Create';
  @override
  String get expandNavigation =>
      _translated?.expandNavigation ?? 'Expand navigation';
  @override
  String get collapseNavigation =>
      _translated?.collapseNavigation ?? 'Collapse navigation';
  @override
  String get red => _translated?.red ?? 'Red';
  @override
  String get green => _translated?.green ?? 'Green';
  @override
  String get blue => _translated?.blue ?? 'Blue';
  @override
  String get minimizeWindow => _translated?.minimizeWindow ?? 'Minimize';
  @override
  String get maximizeWindow => _translated?.maximizeWindow ?? 'Maximize';
  @override
  String get restoreWindow => _translated?.restoreWindow ?? 'Restore';
  @override
  String get addTab => _translated?.addTab ?? 'New tab';
  @override
  String get closeTab => _translated?.closeTab ?? 'Close tab';
  @override
  String get gotIt => _translated?.gotIt ?? 'Got it';
  @override
  String get teachingTip => _translated?.teachingTip ?? 'Teaching tip';
  @override
  String notificationsUnread(int count) =>
      _translated?.notificationsUnread(count) ?? 'Notifications, $count unread';
  @override
  String get information => _translated?.information ?? 'Information';
  @override
  String get success => _translated?.success ?? 'Success';
  @override
  String get warning => _translated?.warning ?? 'Warning';
  @override
  String get error => _translated?.error ?? 'Error';
  @override
  String get hasEvents => _translated?.hasEvents ?? 'Has events';
  @override
  String get taskNotStarted => _translated?.taskNotStarted ?? 'Not started';
  @override
  String get taskInProgress => _translated?.taskInProgress ?? 'In progress';
  @override
  String get taskDone => _translated?.taskDone ?? 'Done';
  @override
  String get taskAtRisk => _translated?.taskAtRisk ?? 'At risk';
  @override
  String get taskBlocked => _translated?.taskBlocked ?? 'Blocked';
  @override
  String get taskCancelled => _translated?.taskCancelled ?? 'Cancelled';
  @override
  String get presenceAvailable => _translated?.presenceAvailable ?? 'available';
  @override
  String get presenceAway => _translated?.presenceAway ?? 'away';
  @override
  String get presenceBusy => _translated?.presenceBusy ?? 'busy';
  @override
  String get presenceDoNotDisturb =>
      _translated?.presenceDoNotDisturb ?? 'do not disturb';
  @override
  String get presenceOffline => _translated?.presenceOffline ?? 'offline';
  @override
  String get presenceOutOfOffice =>
      _translated?.presenceOutOfOffice ?? 'out of office';
  @override
  String get presenceBlocked => _translated?.presenceBlocked ?? 'blocked';
  @override
  String get presenceUnknown =>
      _translated?.presenceUnknown ?? 'status unknown';
  @override
  List<String> get months =>
      _translated?.months ??
      const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
  @override
  List<String> get monthsShort =>
      _translated?.monthsShort ??
      const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
  // The calendar words come from ui_core in the app's language, as the
  // calendar's and the date picker's do (their English is the same).
  @override
  List<String> get weekdaysShort {
    final shared = _shared;
    if (shared == null) {
      return const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    }
    return [
      for (var day = DateTime.monday; day <= DateTime.sunday; day++)
        shared.formatShortWeekday(day),
    ];
  }

  @override
  String monthYear(DateTime date) =>
      _shared?.formatMonthYear(date) ?? super.monthYear(date);
}

// Fluent 2's texts in another language when the app gives none: ui_core's where
// it has them, or else Fluent 2's own.
class _Fluent2LocalizationsShared extends Fluent2LocalizationsEn {
  const _Fluent2LocalizationsShared(super.shared, this._own) : super._time();

  final RawTranslations _own;

  RawWidgetsLocalizations get _words => _shared!;

  @override
  String get send => _words.sendButtonLabel;

  @override
  String get attachFile => _words.attachFileButtonLabel;

  @override
  String get filters => _words.filtersButtonLabel;

  @override
  String get newItem => _words.newLabel;

  @override
  String get profileAndSettings => _words.profileAndSettingsLabel;

  @override
  String get increase => _words.increaseButtonLabel;

  @override
  String get decrease => _words.decreaseButtonLabel;

  @override
  String get dropFiles => _words.dropFilesLabel;

  @override
  String get browseFiles => _words.chooseFilesButtonLabel;

  @override
  String get hexColor => _words.hexColorLabel;

  @override
  String get reorder => _words.dragHandleLabel;

  @override
  String get play => _words.playButtonLabel;

  @override
  String get pause => _words.pauseButtonLabel;

  @override
  String get popover => _words.dialogLabel;

  @override
  String get selectAnOption => _words.chooseOptionHint;

  @override
  String get typeAMessage => _words.messageFieldHint;

  @override
  String get message => _words.messageFieldLabel;

  @override
  String get breadcrumb => _words.breadcrumbLabel;

  @override
  String get create => _words.createButtonLabel;

  @override
  String get expandNavigation => _words.showSidebarTooltip;

  @override
  String get collapseNavigation => _words.hideSidebarTooltip;

  @override
  String get gotIt => _words.gotItButtonLabel;

  @override
  String get information => _words.informationLabel;

  @override
  String get success => _words.successLabel;

  @override
  String get warning => _words.warningLabel;

  @override
  String get taskNotStarted => _words.notStartedLabel;

  @override
  String get taskCancelled => _words.canceledLabel;

  @override
  String get taskDone => _words.workStateLabel(RawWorkState.done);

  @override
  String get emoji => _own.text('emoji', super.emoji);

  @override
  String get opensMenu => _own.text('opensMenu', super.opensMenu);

  @override
  String get opensList => _own.text('opensList', super.opensList);

  @override
  String get opensCalendar => _own.text('opensCalendar', super.opensCalendar);

  @override
  String get opensSearch => _own.text('opensSearch', super.opensSearch);

  @override
  String get row => _own.text('row', super.row);

  @override
  String get morePlaces => _own.text('morePlaces', super.morePlaces);

  @override
  String get other => _own.text('other', super.other);

  @override
  String get addPeople => _own.text('addPeople', super.addPeople);

  @override
  String get toolbar => _own.text('toolbar', super.toolbar);

  @override
  String get red => _own.text('red', super.red);

  @override
  String get green => _own.text('green', super.green);

  @override
  String get blue => _own.text('blue', super.blue);

  @override
  String get minimizeWindow =>
      _own.text('minimizeWindow', super.minimizeWindow);

  @override
  String get maximizeWindow =>
      _own.text('maximizeWindow', super.maximizeWindow);

  @override
  String get restoreWindow => _own.text('restoreWindow', super.restoreWindow);

  @override
  String get addTab => _own.text('addTab', super.addTab);

  @override
  String get closeTab => _own.text('closeTab', super.closeTab);

  @override
  String get progress => _own.text('progress', super.progress);

  @override
  String get trend => _own.text('trend', super.trend);

  @override
  String get teachingTip => _own.text('teachingTip', super.teachingTip);

  @override
  String get hasEvents => _own.text('hasEvents', super.hasEvents);

  @override
  String get taskInProgress => _words.workStateLabel(RawWorkState.working);

  @override
  String get taskAtRisk => _own.text('taskAtRisk', super.taskAtRisk);

  @override
  String get taskBlocked => _own.text('taskBlocked', super.taskBlocked);

  @override
  String get presenceAvailable =>
      _own.text('presenceAvailable', super.presenceAvailable);

  @override
  String get presenceAway => _own.text('presenceAway', super.presenceAway);

  @override
  String get presenceBusy => _own.text('presenceBusy', super.presenceBusy);

  @override
  String get presenceDoNotDisturb =>
      _own.text('presenceDoNotDisturb', super.presenceDoNotDisturb);

  @override
  String get presenceOffline =>
      _own.text('presenceOffline', super.presenceOffline);

  @override
  String get presenceOutOfOffice =>
      _own.text('presenceOutOfOffice', super.presenceOutOfOffice);

  @override
  String get presenceBlocked =>
      _own.text('presenceBlocked', super.presenceBlocked);

  @override
  String get presenceUnknown =>
      _own.text('presenceUnknown', super.presenceUnknown);

  @override
  String informationAbout(String label) => _own.text(
    'informationAbout',
    super.informationAbout(label),
    {'label': label},
  );

  @override
  String selectRow(String label) => _words.selectForLabel(label);

  @override
  String sortBy(String column) =>
      _own.text('sortBy', super.sortBy(column), {'column': column});

  @override
  String currentPage(String label) =>
      [label, _words.currentPageLabel].join(_words.listSeparator);

  @override
  String accountSettings(String name) =>
      [name, _words.profileAndSettingsLabel].join(_words.listSeparator);

  @override
  String ratingsCount(int count, String counted) => _own.text(
    'ratingsCount',
    super.ratingsCount(count, counted),
    {'count': counted},
  );

  @override
  String markedDay(String day) =>
      _own.text('markedDay', super.markedDay(day), {'day': day});

  @override
  String backTo(String where) => _words.backToLabel(where);

  @override
  String get dismiss => _words.modalBarrierDismissLabel;

  @override
  String get tryAgain => _words.retryButtonLabel;

  @override
  String get error => _words.errorLabel;

  @override
  String moreOptionsFor(String label) =>
      [_words.splitButtonMenuLabel, label].join(_words.listSeparator);

  @override
  String remove(String label) => _words.removeForLabel(label);

  @override
  String get removeAction => _words.tagInputDeleteLabel;

  @override
  String get selectAllRows => _words.selectAllButtonLabel;

  @override
  String get notifications => _words.toasterRegionLabel;

  @override
  String pageOf(int page, int count) => _words.positionLabel(page, count);

  @override
  String pageNumber(int page) => _words.pageNumberLabel(page);

  @override
  String stepOf(int step, int steps) => _words.tourStepLabel(step, steps);

  @override
  String morePlacesCount(int count) =>
      [morePlaces, _words.formatDecimal(count)].join(_words.listSeparator);

  @override
  String notificationsUnread(int count) =>
      [notifications, _words.newCountLabel(count)].join(_words.listSeparator);

  @override
  String ratedOutOf(String value, int max) => ratingValue(value, max);

  @override
  String ratingValue(String value, int max) {
    final score = _words.parseDecimal(value);
    return score == null
        ? super.ratingValue(value, max)
        : _words.ratingValueLabel(score.toDouble(), max);
  }

  @override
  String namesAndMore(String names, int more) =>
      [names, '+${_words.formatDecimal(more)}'].join(_words.listSeparator);

  @override
  String get chooseTime => _words.timePickerDialHelpText;

  @override
  String get chooseDate => _words.datePickerHelpText;

  @override
  String get chooseDates => _words.dateRangePickerHelpText;

  @override
  String get selectADate => _words.datePickerHelpText;

  @override
  String removeFile(String name) => _words.removeForLabel(name);

  @override
  String get previousSlide => _words.previousPageTooltip;

  @override
  String get nextSlide => _words.nextPageTooltip;

  @override
  String get cut => _words.cutButtonLabel;

  @override
  String get copy => _words.copyButtonLabel;

  @override
  String get paste => _words.pasteButtonLabel;

  @override
  String get selectAll => _words.selectAllButtonLabel;

  @override
  String get lookUp => _words.lookUpButtonLabel;

  @override
  String get searchWeb => _words.searchWebButtonLabel;

  @override
  String get share => _words.shareButtonLabel;

  @override
  String get scanText => _words.scanTextButtonLabel;

  @override
  String get menu => _words.popupMenuLabel;

  @override
  List<String> get months => [
    for (var month = 1; month <= 12; month++)
      _words.formatMonth(DateTime(2000, month)),
  ];

  @override
  List<String> get monthsShort => [
    for (var month = 1; month <= 12; month++)
      _words.formatShortMonth(DateTime(2000, month)),
  ];

  // Whole dates in the language's own order, not English's with its names.
  @override
  String shortDate(DateTime date) => _words.formatMediumDate(date);

  @override
  String fullDate(DateTime date) => _words.formatFullDate(date);

  @override
  String fromTo(String from, String to) => _words.chartRangeLabel(from, to);

  @override
  String requiredLabel(String label) =>
      [label, _words.requiredHint].join(_words.listSeparator);

  @override
  String removeLabel(String label) =>
      [label, _words.tagInputDeleteLabel].join(_words.listSeparator);
}

class _Fluent2LocalizationsDelegate
    extends LocalizationsDelegate<Fluent2Localizations> {
  const _Fluent2LocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Fluent2Localizations> load(Locale locale) =>
      SynchronousFuture<Fluent2Localizations>(const Fluent2LocalizationsEn());

  @override
  bool shouldReload(_Fluent2LocalizationsDelegate old) => false;
}
