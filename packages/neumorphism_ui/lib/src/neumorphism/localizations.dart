// Every word Neumorphism's parts say on their own: a close, a dismiss, a loading line, a picker's month names. A part takes
// the caller's words when given, and these otherwise, in the app's language.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawPartWords,
        RawPickerWords,
        RawSortDirection,
        RawTimeOfDay,
        RawTranslations,
        RawWidgetsLocalizations;

import 'internal/texts.dart';

/// The texts that Neumorphism's components show when you give none, such as "Drop files here". They are in the 30
/// languages of `RawWidgetsLocalizations`, which has the common ones, such as Cancel and Close. Numbers and dates are
/// in the language of the app.
///
/// To change some of them and keep the others in the user's language, extend [NeumorphicLocalizationsEn] with
/// [NeumorphicLocalizationsEn.forLocale]. Load your class with a `LocalizationsDelegate<NeumorphicLocalizations>` in
/// the app's `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends NeumorphicLocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get nothingToShow => 'No steps yet';
/// }
/// ```
abstract class NeumorphicLocalizations {
  /// For a class that extends it.
  const NeumorphicLocalizations() : _translated = null;

  const NeumorphicLocalizations._(this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final NeumorphicLocalizations? _translated;

  /// The texts at [context].
  static NeumorphicLocalizations of(BuildContext context) {
    final installed = Localizations.of<NeumorphicLocalizations>(
      context,
      NeumorphicLocalizations,
    );
    if (installed != null &&
        installed.runtimeType != NeumorphicLocalizationsEn) {
      return installed;
    }
    final own = RawTranslations.of(context, neumorphicTexts);
    return _in(
      Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations),
      RawWidgetsLocalizations.of(context),
      own,
      installed?.localeName ?? _localeNameOf(context, own),
    );
  }

  /// Neumorphism's own texts for [locale], the same that [of] gives without a delegate.
  static NeumorphicLocalizations forLocale(Locale locale) => _in(
    null,
    RawWidgetsLocalizations.forLocale(locale),
    RawTranslations.forLocale(locale, neumorphicTexts),
    locale.toString(),
  );

  static NeumorphicLocalizations _in(
    WidgetsLocalizations? widgets,
    RawWidgetsLocalizations design,
    RawTranslations own,
    String localeName,
  ) => own.isEnglish
      ? _FallbackLocalizations(
          widgets,
          design,
          english: true,
          localeName: localeName,
        )
      : _TranslatedLocalizations(widgets, design, own, localeName: localeName);

  /// The language and the country of the numbers and dates, such as "en_US" or "de".
  String get localeName => 'en_US';

  // The dates and numbers below are ui_core's, in [localeName].
  RawWidgetsLocalizations get _shared =>
      _translated?._shared ??
      RawWidgetsLocalizations.forLocale(_localeFromName(localeName));

  /// A number, such as "1,234.5" in English, with at most [maximumFractionDigits] digits after the point.
  String formatNumber(num value, {int maximumFractionDigits = 1}) {
    final scale = math.pow(10, maximumFractionDigits);
    final rounded = value is int ? value : (value * scale).round() / scale;
    return _shared.formatDecimal(
      rounded,
      fractionDigits: maximumFractionDigits == 0 ? 0 : null,
    );
  }

  /// The number of a day in a calendar.
  String formatDay(DateTime date) =>
      _shared.formatDecimal(date.day, fractionDigits: 0);

  /// A full date, such as "Thursday, November 26, 2026".
  String formatFullDate(DateTime date) => _shared.formatFullDate(date);

  /// A month and its year, such as "November 2026".
  String formatMonthYear(DateTime date) => _shared.formatMonthYear(date);

  /// A fraction as a percentage: 0.42 is "42%".
  String formatPercent(num value) => _shared.formatPercent(value.toDouble());

  /// A time with 24 hours, such as "16:05".
  String formatTime(DateTime time) => _shared.formatTimeOfDay(
    RawTimeOfDay(hour: time.hour, minute: time.minute),
    alwaysUse24HourFormat: true,
  );

  /// Shown in a chart without data.
  String get nothingToShow =>
      _translated?.nothingToShow ?? 'Nothing to show yet';

  /// The label of a field for a code that has none.
  String get verificationCode =>
      _translated?.verificationCode ?? 'Verification code';

  /// The title of a message that informs.
  String get information => _translated?.information ?? 'Information';

  /// The title of a message that something worked.
  String get success => _translated?.success ?? 'Success';

  /// The title of a warning.
  String get warning => _translated?.warning ?? 'Warning';

  /// The title of an error message.
  String get error => _translated?.error ?? 'Error';

  /// The current day.
  String get today => _translated?.today ?? 'Today';

  /// The name of the area with the snack bars, for a screen reader.
  String get notifications => _translated?.notifications ?? 'Notifications';

  /// The name of a menu bar, for a screen reader.
  String get menu => _translated?.menu ?? 'Menu';

  /// The place of a page among all pages, for a screen reader.
  String pageOf(int page, int count) =>
      _translated?.pageOf(page, count) ??
      'Page ${formatNumber(page)} of ${formatNumber(count)}';

  /// The place in a series of steps, from 1: "Step 2 of 4".
  String stepOf(int step, int count) =>
      _translated?.stepOf(step, count) ??
      'Step ${formatNumber(step)} of ${formatNumber(count)}';

  /// How long a range of days is, such as "4 nights". Give every plural form that your language has.
  String nights(int count) =>
      _translated?.nights(count) ??
      (count == 1
          ? '${formatNumber(count)} night'
          : '${formatNumber(count)} nights');

  /// The button for the previous page.
  String get previousPage => _translated?.previousPage ?? 'Previous page';

  /// The button for the next page.
  String get nextPage => _translated?.nextPage ?? 'Next page';

  /// The button for the previous slide of a carousel.
  String get previous => _translated?.previous ?? 'Previous';

  /// The button for the next slide of a carousel.
  String get next => _translated?.next ?? 'Next';

  /// The name of a breadcrumb for a screen reader.
  String get breadcrumbs => _translated?.breadcrumbs ?? 'Breadcrumbs';

  /// A rating for a screen reader, such as "3 of 5".
  String ratingOf(num value, int count) =>
      _translated?.ratingOf(value, count) ??
      '${formatNumber(value)} of ${formatNumber(count)}';

  /// The button of a file upload.
  String get chooseFiles => _translated?.chooseFiles ?? 'Choose files';

  /// The title of a file upload.
  String get dropFiles => _translated?.dropFiles ?? 'Drop files here';

  /// The title of a file upload while a file is held over it.
  String get releaseToAdd => _translated?.releaseToAdd ?? 'Release to add';

  /// The first day of the week, [DateTime.monday] to [DateTime.sunday], for a calendar that sets none.
  int get firstDayOfWeek => _shared.firstDayOfWeek;

  // The words of the action and overlay parts. Concrete, so a delegate written before them still builds.

  /// The marked bar in the legend of a bar chart.
  String get now => _translated?.now ?? 'Now';

  /// The forecast in the legend of a bar chart.
  String get forecast => _translated?.forecast ?? 'Forecast';

  /// The action that removes a tag, for a screen reader.
  String remove(String label) => _translated?.remove(label) ?? 'Remove $label';

  /// The second half of a split button, and a button that opens a menu.
  String get moreOptions => _translated?.moreOptions ?? 'More options';

  /// The hint of a search field.
  String get search => _translated?.search ?? 'Search';

  /// Shown in a list without results.
  String get noResults => _translated?.noResults ?? 'No results';

  /// The text for adding [text] to a list.
  @Deprecated('No component of Neumorphism shows it.')
  String create(String text) => 'Add "$text"';

  /// The text "Pull to refresh".
  @Deprecated('No component of Neumorphism shows it.')
  String get pullToRefresh => 'Pull to refresh';

  /// The text "Release to refresh".
  @Deprecated('No component of Neumorphism shows it.')
  String get releaseToRefresh => 'Release to refresh';

  /// The text "Refreshing".
  @Deprecated('No component of Neumorphism shows it.')
  String get refreshing => _translated?.refreshing ?? 'Refreshing';

  /// The text "Up to date".
  @Deprecated('No component of Neumorphism shows it.')
  String get refreshed => _translated?.refreshed ?? 'Up to date';

  /// The button that opens a row of a tree, or a section.
  String get expand => _translated?.expand ?? 'Expand';

  /// The button that closes a row of a tree, or a section.
  String get collapse => _translated?.collapse ?? 'Collapse';

  /// The text "Drag to reorder".
  @Deprecated('No component of Neumorphism shows it.')
  String get reorder => 'Drag to reorder';

  /// The text "Move up".
  @Deprecated('No component of Neumorphism shows it.')
  String get moveUp => 'Move up';

  /// The text "Move down".
  @Deprecated('No component of Neumorphism shows it.')
  String get moveDown => 'Move down';

  /// The name of the knob between two panes, for a screen reader.
  String get resize => _translated?.resize ?? 'Resize';

  /// The text "Play".
  @Deprecated('No component of Neumorphism shows it.')
  String get play => 'Play';

  /// The text "Pause".
  @Deprecated('No component of Neumorphism shows it.')
  String get pause => 'Pause';

  /// The text "Type a command or search".
  @Deprecated('No component of Neumorphism shows it.')
  String get typeCommand => 'Type a command or search';

  /// Read for a field that must be filled in.
  String get requiredField => _translated?.requiredField ?? 'Required';

  /// The first day of a range.
  String get startDate => _translated?.startDate ?? 'Start';

  /// The last day of a range.
  String get endDate => _translated?.endDate ?? 'End';

  /// The text "Colour".
  @Deprecated('No component of Neumorphism shows it.')
  String get colour => 'Colour';

  /// The text "Hue".
  @Deprecated('No component of Neumorphism shows it.')
  String get hue => 'Hue';

  /// The text "Opacity".
  @Deprecated('No component of Neumorphism shows it.')
  String get opacity => 'Opacity';

  /// The text "Hex".
  @Deprecated('No component of Neumorphism shows it.')
  String get hex => 'Hex';

  /// The checkbox of a row in a table, for a screen reader.
  String select(String label) => _translated?.select(label) ?? 'Select $label';

  /// The checkbox for all rows of a table's page.
  String get selectAllRows => _translated?.selectAllRows ?? 'Select all rows';

  /// The text "Sorted ascending".
  @Deprecated('No component of Neumorphism shows it.')
  String get sortedAscending =>
      _translated?.sortedAscending ?? 'Sorted ascending';

  /// The text "Sorted descending".
  @Deprecated('No component of Neumorphism shows it.')
  String get sortedDescending =>
      _translated?.sortedDescending ?? 'Sorted descending';

  /// The title of a success page.
  String get done => _translated?.done ?? 'Done';

  /// The lower knob of a range slider, read after its label.
  String get minimum => _translated?.minimum ?? 'Minimum';

  /// The upper knob of a range slider, read after its label.
  String get maximum => _translated?.maximum ?? 'Maximum';

  /// The current step of a timeline, for a screen reader.
  String get current => _translated?.current ?? 'Current';

  /// A step of a timeline that is still to come, for a screen reader.
  String get upcoming => _translated?.upcoming ?? 'Upcoming';

  /// Read when the value of a meter is outside its usual range.
  String get outOfRange => _translated?.outOfRange ?? 'Outside the usual range';

  /// Loads Neumorphism's texts for every language, with the numbers and dates of that language.
  static const LocalizationsDelegate<NeumorphicLocalizations> delegate =
      _NeumorphicLocalizationsDelegate();

  /// The button that closes a sheet or a dialog.
  String get close;

  /// The back button.
  String get back;

  /// The button that closes a message.
  String get dismiss;

  /// Read while something is loading.
  String get loading;

  /// The button that loads a page again after an error.
  String get tryAgain;

  /// The button that sends a message.
  String get send;

  /// The button for a smaller value on a [NeumorphicDial].
  String get less => _translated?.less ?? 'Less';

  /// The button for a larger value on a [NeumorphicDial].
  String get more => _translated?.more ?? 'More';

  /// The button that clears a search field.
  String get clearSearch;

  /// What a select shows while nothing is chosen, and the button that confirms a date or a time.
  String get choose;

  /// The button that cancels a dialog or a picker.
  String get cancel;

  /// The button that shows the password.
  String get showPassword;

  /// The button that hides the password.
  String get hidePassword;

  /// The title of a dialog for a date.
  String get chooseDate;

  /// The title of a dialog for a range of days; [chooseDate] unless you set it.
  String get chooseDates => chooseDate;

  /// The button for the previous month.
  String get previousMonth;

  /// The button for the next month.
  String get nextMonth;

  /// The title of a dialog for a time.
  String get chooseTime;

  /// The hours of a time picker.
  String get hour;

  /// The minutes of a time picker.
  String get minute;

  /// The choice between AM and PM in a time picker.
  String get period;

  /// The time before noon.
  String get am;

  /// The time after noon.
  String get pm;

  /// The name of the app's navigation for a screen reader.
  String get mainNavigation;

  /// The name of a row of tabs for a screen reader.
  String get tabs;

  /// The text "Average".
  @Deprecated('No component of Neumorphism shows it.')
  String get average;

  /// "Cut" in the menu of selected text.
  String get cut;

  /// "Copy" in the menu of selected text.
  String get copy;

  /// "Paste" in the menu of selected text.
  String get paste;

  /// "Select all" in the menu of selected text.
  String get selectAll;

  /// "Delete" in the menu of selected text.
  String get delete;

  /// "Look up" in the menu of selected text.
  String get lookUp;

  /// "Search the web" in the menu of selected text.
  String get searchWeb;

  /// "Share" in the menu of selected text.
  String get share;

  /// "Scan text" in the menu of a text field.
  String get scanText;

  /// The names of the months, January first.
  List<String> get months;

  /// The names of the days in two letters, Monday first.
  List<String> get weekdaysShort;
}

/// The English texts.
class NeumorphicLocalizationsEn extends NeumorphicLocalizations {
  /// The English texts, with the numbers and dates of [localeName].
  const NeumorphicLocalizationsEn({this.localeName = 'en_US'});

  /// The texts in the language of [locale], for a subclass that changes some of them.
  NeumorphicLocalizationsEn.forLocale(Locale locale)
    : localeName = locale.toString(),
      super._(NeumorphicLocalizations.forLocale(locale));

  @override
  final String localeName;
  @override
  String get close => _translated?.close ?? 'Close';
  @override
  String get back => _translated?.back ?? 'Back';
  @override
  String get dismiss => _translated?.dismiss ?? 'Dismiss';
  @override
  String get loading => _translated?.loading ?? 'Loading';
  @override
  String get tryAgain => _translated?.tryAgain ?? 'Try again';
  @override
  String get send => _translated?.send ?? 'Send';
  @override
  String get clearSearch => _translated?.clearSearch ?? 'Clear search';
  @override
  String get choose => _translated?.choose ?? 'Choose';
  @override
  String get cancel => _translated?.cancel ?? 'Cancel';
  @override
  String get showPassword => _translated?.showPassword ?? 'Show password';
  @override
  String get hidePassword => _translated?.hidePassword ?? 'Hide password';
  @override
  String get chooseDate => _translated?.chooseDate ?? 'Choose a date';
  @override
  String get chooseDates => _translated?.chooseDates ?? 'Choose dates';
  @override
  String get previousMonth => _translated?.previousMonth ?? 'Previous month';
  @override
  String get nextMonth => _translated?.nextMonth ?? 'Next month';
  @override
  String get chooseTime => _translated?.chooseTime ?? 'Choose a time';
  @override
  String get hour => _translated?.hour ?? 'Hour';
  @override
  String get minute => _translated?.minute ?? 'Minute';
  @override
  String get period => _translated?.period ?? 'Morning or evening';
  @override
  String get am => _translated?.am ?? 'AM';
  @override
  String get pm => _translated?.pm ?? 'PM';
  @override
  String get mainNavigation => _translated?.mainNavigation ?? 'Main';
  @override
  String get tabs => _translated?.tabs ?? 'Tabs';
  @override
  String get average => 'Average';
  @override
  String get cut => _translated?.cut ?? 'Cut';
  @override
  String get copy => _translated?.copy ?? 'Copy';
  @override
  String get paste => _translated?.paste ?? 'Paste';
  @override
  String get selectAll => _translated?.selectAll ?? 'Select all';
  @override
  String get delete => _translated?.delete ?? 'Delete';
  @override
  String get lookUp => _translated?.lookUp ?? 'Look up';
  @override
  String get searchWeb => _translated?.searchWeb ?? 'Search the web';
  @override
  String get share => _translated?.share ?? 'Share';
  @override
  String get scanText => _translated?.scanText ?? 'Scan text';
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
  List<String> get weekdaysShort =>
      _translated?.weekdaysShort ??
      const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
}

class _NeumorphicLocalizationsDelegate
    extends LocalizationsDelegate<NeumorphicLocalizations> {
  const _NeumorphicLocalizationsDelegate();

  // Every locale: the shared words come from RawWidgetsLocalizations, and an
  // app missing a delegate for its locale is warned at startup.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<NeumorphicLocalizations> load(Locale locale) => SynchronousFuture(
    NeumorphicLocalizationsEn(localeName: locale.toString()),
  );

  @override
  bool shouldReload(_NeumorphicLocalizationsDelegate old) => false;
}

/// The English texts, with the common ones from ui_core, and those of the text menu from the app's
/// [WidgetsLocalizations].
class _FallbackLocalizations extends NeumorphicLocalizationsEn {
  const _FallbackLocalizations(
    this.widgets,
    this.design, {
    required this.english,
    super.localeName,
  });
  final WidgetsLocalizations? widgets;
  final RawWidgetsLocalizations design;

  /// Whether the app is in English. In another language, more of the texts come from [design].
  final bool english;
  @override
  String get hour => english ? super.hour : design.timePickerHourLabel;
  @override
  String get minute => english ? super.minute : design.timePickerMinuteLabel;
  @override
  String get period => english ? super.period : design.timeFieldDayPeriodLabel;
  @override
  String get am => english ? super.am : design.anteMeridiemAbbreviation;
  @override
  String get pm => english ? super.pm : design.postMeridiemAbbreviation;
  @override
  String get done => english ? super.done : design.doneButtonLabel;
  @override
  String get chooseDate =>
      english ? super.chooseDate : design.datePickerHelpText;
  @override
  String get chooseDates =>
      english ? super.chooseDates : design.dateRangePickerHelpText;
  @override
  String get startDate =>
      english ? super.startDate : design.dateRangeStartLabel;
  @override
  String get endDate => english ? super.endDate : design.dateRangeEndLabel;
  @override
  String get chooseTime =>
      english ? super.chooseTime : design.timePickerDialHelpText;
  @override
  List<String> get months => english
      ? super.months
      : [
          for (var month = 1; month <= 12; month++)
            design.formatMonth(DateTime(2000, month)),
        ];
  @override
  List<String> get weekdaysShort => english
      ? super.weekdaysShort
      : [for (var day = 1; day <= 7; day++) design.formatShortWeekday(day)];
  // The dates and numbers in the reader's language, ui_core's in force.
  @override
  RawWidgetsLocalizations get _shared => design;
  @override
  String get tryAgain => english ? super.tryAgain : design.retryButtonLabel;
  @override
  String get error => english ? super.error : design.errorLabel;
  @override
  String get requiredField =>
      english ? super.requiredField : design.requiredHint;
  @override
  String get sortedAscending => english
      ? super.sortedAscending
      : design.dataTableSortedHint(RawSortDirection.ascending);
  @override
  String get sortedDescending => english
      ? super.sortedDescending
      : design.dataTableSortedHint(RawSortDirection.descending);
  @override
  String get cancel => design.cancelButtonLabel;
  @override
  String get close => design.closeButtonLabel;
  @override
  String get clearSearch => design.clearButtonTooltip;
  @override
  String get back => design.backButtonTooltip;
  @override
  String get delete => design.deleteButtonTooltip;
  @override
  String get moreOptions => design.splitButtonMenuLabel;
  @override
  String get resize => design.splitViewHandleLabel;
  @override
  String get refreshing => design.refreshingMessage;
  @override
  String get refreshed => design.refreshedMessage;
  @override
  String get minimum => design.rangeSliderStartLabel;
  @override
  String get maximum => design.rangeSliderEndLabel;
  @override
  String get notifications => design.toasterRegionLabel;
  @override
  String get menu => design.menuBarLabel;
  @override
  String get search => design.searchFieldLabel;
  @override
  String get dismiss => design.modalBarrierDismissLabel;
  @override
  String get today => design.currentDateLabel;
  @override
  String get previousMonth => design.previousMonthTooltip;
  @override
  String get nextMonth => design.nextMonthTooltip;
  @override
  String get previousPage => design.previousPageTooltip;
  @override
  String get nextPage => design.nextPageTooltip;
  // A carousel's steps: another language reads ui_core's page words.
  @override
  String get previous => english ? super.previous : design.previousPageTooltip;
  @override
  String get next => english ? super.next : design.nextPageTooltip;
  @override
  String get expand => design.collapsedIconTapHint;
  @override
  String get collapse => design.expandedIconTapHint;
  @override
  String get loading => design.loadingLabel;
  @override
  String get noResults => design.noResultsLabel;
  @override
  String pageOf(int page, int count) => design.positionLabel(page, count);
  @override
  String get showPassword => design.showPasswordLabel;
  @override
  String get hidePassword => design.hidePasswordLabel;
  @override
  String get cut => widgets?.cutButtonLabel ?? design.cutButtonLabel;
  @override
  String get copy => widgets?.copyButtonLabel ?? design.copyButtonLabel;
  @override
  String get paste => widgets?.pasteButtonLabel ?? design.pasteButtonLabel;
  @override
  String get selectAll =>
      widgets?.selectAllButtonLabel ?? design.selectAllButtonLabel;
  @override
  String get lookUp => widgets?.lookUpButtonLabel ?? design.lookUpButtonLabel;
  @override
  String get searchWeb =>
      widgets?.searchWebButtonLabel ?? design.searchWebButtonLabel;
  @override
  String get share => widgets?.shareButtonLabel ?? design.shareButtonLabel;
}

/// The texts in another language than English: ui_core's where it has them, or else Neumorphism's own.
class _TranslatedLocalizations extends _FallbackLocalizations {
  const _TranslatedLocalizations(
    super.widgets,
    super.design,
    this._own, {
    super.localeName,
  }) : super(english: false);

  final RawTranslations _own;
  @override
  String get nothingToShow => design.noDataLabel;
  @override
  String get verificationCode => design.oneTimeCodeLabel;
  @override
  String get information => design.informationLabel;
  @override
  String get success => design.successLabel;
  @override
  String get warning => design.warningLabel;
  @override
  String get breadcrumbs => design.breadcrumbLabel;
  @override
  String get chooseFiles => design.chooseFilesButtonLabel;
  @override
  String get dropFiles => design.dropFilesLabel;
  @override
  String get selectAllRows => design.selectAllButtonLabel;
  @override
  String get current => design.currentStepLabel;
  @override
  String get upcoming => design.upcomingStepLabel;
  @override
  String get send => design.sendButtonLabel;
  @override
  String get less => design.decreaseButtonLabel;
  @override
  String get more => design.increaseButtonLabel;
  @override
  String get choose => design.chooseButtonLabel;
  @override
  String get mainNavigation => design.mainNavigationLabel;
  @override
  String get tabs => design.tabBarLabel;
  @override
  String get scanText => design.scanTextButtonLabel;
  @override
  String get releaseToAdd => _own.text('releaseToAdd', super.releaseToAdd);
  @override
  String get now => _own.text('now', super.now);
  @override
  String get forecast => _own.text('forecast', super.forecast);
  @override
  String get outOfRange => _own.text('outOfRange', super.outOfRange);
  @override
  String stepOf(int step, int count) => design.tourStepLabel(step, count);
  @override
  String nights(int count) => design.nightCountLabel(count);
  @override
  String ratingOf(num value, int count) =>
      design.ratingValueLabel(value.toDouble(), count);
  @override
  String remove(String label) => design.removeForLabel(label);
  @override
  String select(String label) => design.selectForLabel(label);
}

// The app's language and country, or American English when the texts [own] are
// in English in an app that isn't.
String _localeNameOf(BuildContext context, RawTranslations own) {
  final locale = Localizations.maybeLocaleOf(context);
  return locale == null || own.isEnglish && locale.languageCode != 'en'
      ? 'en_US'
      : locale.toString();
}

// [name] ('en_US', 'zh_Hans_CN', 'de') as a locale.
Locale _localeFromName(String name) {
  final parts = name.split(RegExp('[-_]'));
  final script = parts.length > 1 && parts[1].length == 4 ? parts[1] : null;
  final country = parts.length > (script == null ? 1 : 2) ? parts.last : null;
  return Locale.fromSubtags(
    languageCode: parts.first,
    scriptCode: script,
    countryCode: country,
  );
}
