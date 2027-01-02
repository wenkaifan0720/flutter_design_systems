import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'color_picker.dart' show RawColorChannel;
import 'data_table.dart' show RawSortDirection;
import 'date_field.dart' show RawDateSegmentType, RawTimeOfDay;
import 'internal/decimal.dart' as decimal;
import 'internal/flutter_widgets_words.dart';
import 'internal/localizations_data.dart';
import 'internal/money_data.dart';
import 'internal/money_text.dart';
import 'internal/segments.dart';
import 'internal/templates.dart';
import 'money.dart';
import 'platform.dart' show RawPlatformScope;
import 'work_mark.dart' show RawWorkState;

/// The name of the language of [locale] in the tables, for the rest of ui_core.
String languageKeyOf(Locale locale) => RawWidgetsLocalizations._key(locale);

/// The digits and separators of [words], for the rest of ui_core.
decimal.DecimalSymbols decimalSymbolsOf(RawWidgetsLocalizations words) =>
    _defaultsOf(words)._symbols;

/// The sign of [currency] in the language of [words], and whether it comes before
/// the number, for the rest of ui_core.
({String sign, bool first}) currencySignOf(
  RawWidgetsLocalizations words,
  String currency,
) {
  final format = _defaultsOf(words)._moneyFormat;
  return (
    sign: format.signs[currency] ?? currency,
    first: format.sign.indexOf('¤') < format.sign.indexOf('0'),
  );
}

DefaultRawWidgetsLocalizations _defaultsOf(RawWidgetsLocalizations words) =>
    words is DefaultRawWidgetsLocalizations
    ? words
    : const DefaultRawWidgetsLocalizations();

// iOS and macOS, where Material's text field takes its menu's words from
// CupertinoLocalizations (AdaptiveTextSelectionToolbar.getButtonLabel).
bool _isApple(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS || TargetPlatform.macOS => true,
  _ => false,
};

// The device's: where no RawPlatformScope chose (an app's own subclass, or
// words read with no context).
bool get _onApple => _isApple(defaultTargetPlatform);

/// The text that widgets show or a screen reader says by default, such as
/// "Cancel" or "Next month", and the formats of dates, times and numbers.
///
/// It comes in 30 languages ([supportedLocales]). Add [delegates] to the app's
/// `localizationsDelegates`; without them, and in any other language, the text
/// is English.
///
/// For the date formats of a region, such as `Locale('en', 'GB')`, add it to
/// the app's `supportedLocales`. To change a text or a format, extend
/// [DefaultRawWidgetsLocalizations] with its `forLocale` constructor.
///
/// ```dart
/// Localizations(
///   locale: const Locale('en'),
///   delegates: const [
///     DefaultRawWidgetsLocalizations.delegate,
///     DefaultWidgetsLocalizations.delegate,
///   ],
///   child: Builder(
///     builder: (context) =>
///         Text(RawWidgetsLocalizations.of(context).carouselLabel),
///   ),
/// )
/// ```
///
/// {@category Localization}
abstract class RawWidgetsLocalizations {
  /// For subclasses.
  const RawWidgetsLocalizations();

  /// The text for the language at [context], or English if the app has no
  /// delegate for it.
  ///
  /// On iOS and macOS, or if a [RawPlatformScope] says so, the menu for
  /// selected text uses Apple's labels.
  static RawWidgetsLocalizations of(BuildContext context) {
    final words =
        Localizations.of<RawWidgetsLocalizations>(
          context,
          RawWidgetsLocalizations,
        ) ??
        const DefaultRawWidgetsLocalizations();
    final platform = RawPlatformScope.maybeOf(context);
    if (platform == null || words is! DefaultRawWidgetsLocalizations) {
      return words;
    }
    return words._on(_isApple(platform));
  }

  /// The text for [locale], or English if there is no translation. An English
  /// region, such as `Locale('en', 'GB')`, gets its own dates, times and
  /// numbers.
  static RawWidgetsLocalizations forLocale(Locale locale) =>
      _translation(locale) ?? const DefaultRawWidgetsLocalizations();

  // The text for [locale], or null for American English and for a language
  // without a translation.
  static DefaultRawWidgetsLocalizations? _translation(Locale locale) {
    final key = _key(locale);
    final data = rawLocaleData[key];
    if (data == null || key == 'en') return null;
    return _TranslatedDesignLocalizations(data);
  }

  /// The languages with a translation: English and 29 more. Add the regions
  /// whose date formats you want, such as `Locale('en', 'GB')`, yourself.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('bn'),
    Locale('cs'),
    Locale('de'),
    Locale('el'),
    Locale('es'),
    Locale('fa'),
    Locale('fil'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('ms'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('sv'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('ur'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// Loads the text for the app's language, or English if there is no
  /// translation.
  static const LocalizationsDelegate<RawWidgetsLocalizations> delegate =
      _RawLocalizationsDelegate();

  /// Loads Flutter's own [WidgetsLocalizations] in the same languages, with the
  /// reading direction. You don't need it if the app has
  /// `GlobalWidgetsLocalizations.delegate`.
  static const LocalizationsDelegate<WidgetsLocalizations> widgetsDelegate =
      _FlutterWidgetsWordsDelegate();

  /// [delegate] and [widgetsDelegate], for the app's `localizationsDelegates`.
  ///
  /// ```dart
  /// WidgetsApp(
  ///   color: const Color(0xFF000000),
  ///   localizationsDelegates: RawWidgetsLocalizations.delegates,
  ///   supportedLocales: RawWidgetsLocalizations.supportedLocales,
  ///   builder: (context, child) => const Text('App'),
  /// )
  /// ```
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    delegate,
    widgetsDelegate,
  ];

  static String _key(Locale locale) => switch (locale.languageCode) {
    'zh'
        when locale.scriptCode == 'Hant' ||
            const ['TW', 'HK', 'MO'].contains(locale.countryCode) =>
      'zh_TW',
    // English in a region Material speaks: its own dates and numbers.
    'en' when rawLocaleData.containsKey('en_${locale.countryCode}') =>
      'en_${locale.countryCode}',
    // Older codes for Hebrew, Indonesian and Filipino.
    'iw' => 'he',
    'in' => 'id',
    'tl' => 'fil',
    final language => language,
  };

  // The general words: what a look shows or says on its own, under
  // MaterialLocalizations' names where Flutter has the word.

  /// The label of a button that cancels ("Cancel").
  String get cancelButtonLabel;

  /// The label of a button that accepts ("OK").
  String get okButtonLabel;

  /// The label of a button that closes a dialog, a sheet or a banner ("Close").
  String get closeButtonLabel;

  /// The tooltip of a button that clears a field ("Clear").
  String get clearButtonTooltip;

  /// The tooltip of a button that goes back ("Back").
  String get backButtonTooltip;

  /// The tooltip of a button that deletes something ("Delete").
  String get deleteButtonTooltip;

  /// The tooltip of a button for more ("More").
  String get moreButtonTooltip;

  /// The tooltip of a button that opens a menu ("Show menu").
  String get showMenuTooltip;

  /// The name of a button that opens the menu of [name] ("Show menu for
  /// Report.pdf").
  String showMenuForLabel(String name);

  /// The label of a search field ("Search").
  String get searchFieldLabel;

  /// The name of the barrier behind a dialog, for a screen reader ("Dismiss").
  String get modalBarrierDismissLabel;

  /// The label for today in a calendar ("Today").
  String get currentDateLabel;

  /// The tooltip of a calendar's button to the month before ("Previous month").
  String get previousMonthTooltip;

  /// The tooltip of a calendar's button to the next month ("Next month").
  String get nextMonthTooltip;

  /// The tooltip of a button to the page before ("Previous page").
  String get previousPageTooltip;

  /// The tooltip of a button to the next page ("Next page").
  String get nextPageTooltip;

  /// The hint of a button that opens a section ("Expand").
  String get collapsedIconTapHint;

  /// The hint of a button that closes a section ("Collapse").
  String get expandedIconTapHint;

  /// The label of a button that shows the rest of a list or a text ("Show
  /// more").
  String get showMoreLabel;

  /// The label of a button that shows less again ("Show less").
  String get showLessLabel;

  /// Says that an item is selected ("Selected").
  String get selectedLabel;

  /// The name of a loading indicator ("Loading").
  String get loadingLabel;

  /// Shown when a search finds nothing ("No results").
  String get noResultsLabel;

  /// The label of a button that tries again after an error ("Try again").
  String get retryButtonLabel;

  /// The label of a button that finishes in a picker or a sheet ("Done").
  String get doneButtonLabel;

  /// The label of a dialog's confirm button ("Confirm").
  String get confirmButtonLabel;

  /// How many items are selected ("3 items selected").
  String selectedRowCountTitle(int count);

  /// A place in a list, with [position] from 1 ("2 of 5").
  String positionLabel(int position, int count);

  /// The name of a `RawCarousel` ("Carousel").
  String get carouselLabel;

  /// The name of a slide in a `RawCarousel` ("Slide 1 of 3"). [index] counts
  /// from 0, but the text from 1: `carouselSlideLabel(0, 3)` is "Slide 1 of 3".
  String carouselSlideLabel(int index, int count);

  /// The name of a `RawColorArea` ("Saturation and brightness").
  String get colorAreaLabel;

  /// The name of a `RawColorSlider` for [channel] ("Hue").
  String colorChannelLabel(RawColorChannel channel);

  /// The name of a `RawCommandPalette` ("Commands").
  String get commandPaletteLabel;

  /// The name of the barrier behind a command palette ("Close commands").
  String get commandPaletteBarrierLabel;

  /// How many results a command palette has ("2 results").
  String commandPaletteResultsMessage(int count);

  /// Says how a table is sorted by a column ("sorted ascending").
  String dataTableSortedHint(RawSortDirection direction);

  /// Writes a full date, as a screen reader says it ("Monday, November 9,
  /// 2026").
  String formatFullDate(DateTime date);

  /// Writes the month and year of a date ("November 2026").
  String formatMonthYear(DateTime date);

  /// Writes a date with a short month ("Nov 26, 2026"), in the order of the
  /// language: "26 Nov 2026" in British English. Use it for a date in a field
  /// or a list.
  String formatMediumDate(DateTime date);

  /// The short name of a day of the week in a calendar ("Mo"). [weekday] is
  /// [DateTime.monday] to [DateTime.sunday].
  String formatShortWeekday(int weekday);

  /// The first day of the week, from [DateTime.monday] to [DateTime.sunday].
  int get firstDayOfWeek;

  /// Says that a field is required ("required").
  String get requiredHint;

  /// How many fields of a form have an error ("2 fields need attention").
  String formProblemsMessage(int count);

  /// The label of the button that shows a password ("Show password").
  String get showPasswordLabel;

  /// The label of the button that hides a password ("Hide password").
  String get hidePasswordLabel;

  /// The name of a `RawMenuBar` ("Menu bar").
  String get menuBarLabel;

  /// The label of the button that refreshes a list ("Refresh").
  String get refreshLabel;

  /// Said when a refresh starts ("Refreshing").
  String get refreshingMessage;

  /// Said when a refresh ends ("Refreshed").
  String get refreshedMessage;

  /// The name of a range slider's first thumb ("Minimum").
  String get rangeSliderStartLabel;

  /// The name of a range slider's second thumb ("Maximum").
  String get rangeSliderEndLabel;

  /// Said when an item has moved in a `RawReorderableList`, with [position]
  /// from 1 ("Moved Milk to position 2 of 5").
  String reorderableListMovedMessage(String label, int position, int count);

  /// The name of the barrier behind a side sheet ("Close sheet").
  String get sideSheetBarrierLabel;

  /// The label of the button that opens the menu of a `RawSplitButton` ("More
  /// options").
  String get splitButtonMenuLabel;

  /// The name of the handle of a `RawSplitView` ("Resize").
  String get splitViewHandleLabel;

  /// The label of the button that removes a tag ("Remove").
  String get tagInputDeleteLabel;

  /// The name of the area with the toasts ("Notifications").
  String get toasterRegionLabel;

  /// The place of a row in a `RawTree`, with [level] and [position] from 1
  /// ("level 2, 1 of 4").
  String treeLevelHint(int level, int position, int count);

  // A shortcut's keys (rawShortcutKeys).

  /// The Alt key in a shortcut ("Alt").
  String get keyboardKeyAlt;

  /// The Control key in a shortcut ("Ctrl").
  String get keyboardKeyControl;

  /// The Shift key in a shortcut ("Shift").
  String get keyboardKeyShift;

  /// The Meta key in a shortcut ("Meta").
  String get keyboardKeyMeta;

  /// The Windows key in a shortcut ("Win").
  String get keyboardKeyMetaWindows;

  /// The ⌘ key in a shortcut ("Command").
  String get keyboardKeyMetaMacOs;

  /// The Backspace key in a shortcut ("Backspace").
  String get keyboardKeyBackspace;

  /// The Delete key in a shortcut ("Del").
  String get keyboardKeyDelete;

  /// The End key in a shortcut ("End").
  String get keyboardKeyEnd;

  /// The Escape key in a shortcut ("Esc").
  String get keyboardKeyEscape;

  /// The Home key in a shortcut ("Home").
  String get keyboardKeyHome;

  /// The Insert key in a shortcut ("Insert").
  String get keyboardKeyInsert;

  /// The Page Down key in a shortcut ("PgDown").
  String get keyboardKeyPageDown;

  /// The Page Up key in a shortcut ("PgUp").
  String get keyboardKeyPageUp;

  /// The Space key in a shortcut ("Space").
  String get keyboardKeySpace;

  /// The Option key in a shortcut ("Option").
  String get keyboardKeyOption;

  /// The Enter key in a shortcut ("Enter").
  String get keyboardKeyEnter;

  /// The Tab key in a shortcut ("Tab").
  String get keyboardKeyTab;

  // A search that failed (RawCombobox.errorBuilder).

  /// Shown when a search in a combobox or a tag input fails ("Couldn't load
  /// results").
  String get searchFailedMessage;

  // A one-time code field (RawOtpField).

  /// The name of a `RawOtpField` ("One-time code").
  String get oneTimeCodeLabel;

  // A chart's data table (RawChartTable.slices).

  /// The heading of the column with the values in a pie chart's table
  /// ("Value").
  String get chartValueHeader;

  /// The heading of the column with the shares in a pie chart's table
  /// ("Share").
  String get chartShareHeader;

  // The words ui_core's routes, tabs and shell say, under
  // MaterialLocalizations' names.

  /// The name of an alert dialog without a label ("Alert").
  String get alertDialogLabel;

  /// The name of a bottom sheet without a label ("Bottom Sheet").
  String get bottomSheetLabel;

  /// The name of a dialog without a label ("Dialog").
  String get dialogLabel;

  /// The name of a sidebar ("Navigation menu").
  String get drawerLabel;

  /// The name of a bottom sheet's drag handle ("Drag handle").
  String get dragHandleLabel;

  /// The place of a tab, with [tabIndex] from 1 ("Tab 2 of 5").
  String tabLabel({required int tabIndex, required int tabCount});

  // The value behaviours' words, and numbers, dates and times
  // in the reader's symbols, digits and patterns (CLDR's).

  /// The short form for a time before noon ("AM").
  String get anteMeridiemAbbreviation;

  /// The short form for a time after noon ("PM").
  String get postMeridiemAbbreviation;

  /// The name of the hour in a time field ("Hour").
  String get timePickerHourLabel;

  /// The name of the minute in a time field ("Minute").
  String get timePickerMinuteLabel;

  /// The name of the year in a date field ("Year").
  String get dateFieldYearLabel;

  /// The name of the month in a date field ("Month").
  String get dateFieldMonthLabel;

  /// The name of the day in a date field ("Day").
  String get dateFieldDayLabel;

  /// The name of the second in a time field ("Second").
  String get timeFieldSecondLabel;

  /// The name of the AM or PM in a time field ("AM/PM").
  String get timeFieldDayPeriodLabel;

  /// Shown for an empty year in a date field ("yyyy").
  String get dateFieldYearPlaceholder;

  /// Shown for an empty month in a date field ("mm").
  String get dateFieldMonthPlaceholder;

  /// Shown for an empty day in a date field ("dd").
  String get dateFieldDayPlaceholder;

  /// The error for a date before the first or after the last one allowed ("Out
  /// of range.").
  String get dateOutOfRangeLabel;

  /// Says that a field is empty ("Empty").
  String get emptyValueLabel;

  /// Says that something failed, such as a step ("Error"). For the name of an
  /// alert, use [alertDialogLabel].
  String get errorLabel;

  /// The name of a `RawRating` without a label ("Rating").
  String get ratingLabel;

  /// The value of a rating ("3.5 of 5").
  String ratingValueLabel(double value, int count);

  /// How many series a chart has ("2 series").
  String chartSeriesCountLabel(int count);

  /// How many points a chart has ("12 points").
  String chartPointCountLabel(int count);

  /// How many slices a pie chart has ("4 slices").
  String chartSliceCountLabel(int count);

  /// The start and the end of a chart's x axis ("Jan to Dec").
  String chartRangeLabel(String from, String to);

  /// The lowest and the highest value of a chart ("lowest 820, highest 1,640").
  String chartExtremesLabel(String lowest, String highest);

  /// A point of a chart, with its place [x], its [series] and its value [y]
  /// ("Mar 2026, Revenue: 1,240").
  String chartPointLabel(String x, String series, String y);

  /// The label of the button that shows a chart as a table ("Show data table").
  String get chartShowTableLabel;

  /// Separates the items of a list in a sentence (", ").
  String get listSeparator;

  /// Writes a number in the app's language: "1,240.5", or "1.240,5" in German.
  /// [fractionDigits] is the number of decimals; null writes as many as needed,
  /// up to three.
  ///
  /// The minus is the one that people type: a hyphen in most languages. Use it
  /// for a number that is typed, copied or exported, and [formatFigure] for one
  /// that is only shown.
  String formatDecimal(num value, {int? fractionDigits});

  /// Writes a number as [formatDecimal], with a real minus sign ("−5"), which
  /// is as wide as a digit. For a number that is only shown, such as on the axis
  /// of a chart.
  String formatFigure(num value, {int? fractionDigits}) => formatDecimal(
    value,
    fractionDigits: fractionDigits,
  ).replaceFirst('-', '−');

  /// Reads a number that was typed in the app's language; null if [text] isn't
  /// a number.
  double? parseDecimal(String text);

  /// Writes [fraction] as a percentage: 0.4 is "40%".
  String formatPercent(double fraction, {int fractionDigits = 0});

  /// Writes [money] with the sign of its currency where the app's language has
  /// it: "€85.00", or "85,00 €" in German. In currencies such as the forint,
  /// whose decimals people leave out, it has some only if they aren't zero.
  String formatMoney(RawMoney money) =>
      '${money.currency} ${formatDecimal(money.minorUnits / math.pow(10, money.fractionDigits), fractionDigits: money.fractionDigits)}';

  /// Writes the year of a date ("2026").
  String formatYear(DateTime date);

  /// Writes the short name of a date's month ("Nov").
  String formatShortMonth(DateTime date);

  /// Writes the name of a date's month ("November").
  String formatMonth(DateTime date);

  /// Writes the month and the day of a date ("Nov 16").
  String formatShortMonthDay(DateTime date);

  /// Writes the months from [start] to [end], such as those of a week
  /// ("Jan – Feb 2027" or "Dec 2026 – Jan 2027"). Of two dates in one month it
  /// is [formatMonthYear].
  String formatMonthRange(DateTime start, DateTime end) =>
      _isOneMonth(start, end)
      ? formatMonthYear(start)
      : '${formatMonthYear(start)} – ${formatMonthYear(end)}';

  /// Writes a time: "3:05 PM", or "15:05" in languages with a 24-hour clock.
  String formatTimeOfDay(
    RawTimeOfDay time, {
    bool alwaysUse24HourFormat = false,
    bool showSeconds = false,
  });

  /// The order of a date field and what is between, such as "M/d/y" or, in
  /// German, "d.M.y".
  String get dateFieldPattern;

  /// The order of a time field and what is between, such as "h:mm a" or
  /// "HH:mm".
  String timeFieldPattern({
    bool alwaysUse24HourFormat = false,
    bool showSeconds = false,
  });

  // The words of a text field's menus and counter, added in 3.2.0. Each has
  // its English here too, so a class that extends this one keeps working.
  // The menu's words follow the platform as Material's text field does: on
  // iOS and macOS `CupertinoLocalizations`' words, elsewhere
  // `MaterialLocalizations`'.

  /// The label of a menu item that cuts the selected text ("Cut").
  String get cutButtonLabel => 'Cut';

  /// The label of a menu item that copies the selected text ("Copy").
  String get copyButtonLabel => 'Copy';

  /// The label of a menu item that pastes ("Paste").
  String get pasteButtonLabel => 'Paste';

  /// The label of a menu item that takes back the last change ("Undo"). Flutter's
  /// own menus have none; a menu on Windows or Linux has it as its first.
  String get undoButtonLabel => 'Undo';

  /// The label of a menu item that makes the change again that was taken back
  /// ("Redo").
  String get redoButtonLabel => 'Redo';

  /// The label of a menu item that selects all the text ("Select All" on iOS
  /// and macOS, "Select all" on other platforms).
  String get selectAllButtonLabel => _onApple ? 'Select All' : 'Select all';

  /// The label of a menu item that shows a dictionary's entry for the selected
  /// text, on iOS ("Look Up").
  String get lookUpButtonLabel => 'Look Up';

  /// The label of a menu item that searches the web for the selected text, on
  /// iOS and Android ("Search Web").
  String get searchWebButtonLabel => 'Search Web';

  /// The label of a menu item that shares the selected text ("Share..." on iOS
  /// and macOS, "Share" on other platforms).
  String get shareButtonLabel => _onApple ? 'Share...' : 'Share';

  /// The label of a menu item that reads text with the camera, on iOS ("Scan
  /// text").
  String get scanTextButtonLabel => 'Scan text';

  /// Shown when the spell check has no suggestion, on iOS and macOS ("No
  /// Replacements Found").
  String get noSpellCheckReplacementsLabel => 'No Replacements Found';

  /// How many more characters a text field takes, for a screen reader ("7
  /// characters remaining").
  String remainingTextFieldCharacterCount(int remaining) => switch (remaining) {
    0 => 'No characters remaining',
    1 => '1 character remaining',
    _ => '$remaining characters remaining',
  };

  // The words of date and time pickers, a popup menu, a scrim and a close
  // button, added in 3.2.0 under `MaterialLocalizations`' names, with
  // Material's translations. Each has its English here too, so a class that
  // extends this one keeps working.

  /// The tooltip of an icon button that closes something ("Close"). For the
  /// label of a text button, use [closeButtonLabel].
  String get closeButtonTooltip => 'Close';

  /// The name of a popup menu ("Popup menu").
  String get popupMenuLabel => 'Popup menu';

  /// The name of the barrier behind a sheet or a drawer ("Scrim").
  String get scrimLabel => 'Scrim';

  /// The title of a picker for a date range ("Select range"). For a single
  /// date, use `datePickerHelpText`.
  String get dateRangePickerHelpText => 'Select range';

  /// The label of the first day of a date range ("Start Date").
  String get dateRangeStartLabel => 'Start Date';

  /// The label of the last day of a date range ("End Date").
  String get dateRangeEndLabel => 'End Date';

  /// The error for a date range that ends before it starts ("Invalid range.").
  String get invalidDateRangeLabel => 'Invalid range.';

  /// The title of a date picker without a date ("Date").
  String get unspecifiedDate => 'Date';

  /// The name of the button that opens the years in a date picker ("Select
  /// year").
  String get selectYearSemanticsLabel => 'Select year';

  /// The label of the button that changes a date picker to its calendar
  /// ("Switch to calendar").
  String get calendarModeButtonLabel => 'Switch to calendar';

  /// The label of the button that changes a date picker to a text field
  /// ("Switch to input").
  String get inputDateModeButtonLabel => 'Switch to input';

  /// The title of a time picker with text fields ("Enter time"). With a clock,
  /// use `timePickerDialHelpText`.
  String get timePickerInputHelpText => 'Enter time';

  /// Said when a time picker changes to the hours ("Select hours").
  String get timePickerHourModeAnnouncement => 'Select hours';

  /// Said when a time picker changes to the minutes ("Select minutes").
  String get timePickerMinuteModeAnnouncement => 'Select minutes';

  /// The label of the button that changes a time picker to its clock ("Switch
  /// to dial picker mode").
  String get dialModeButtonLabel => 'Switch to dial picker mode';

  /// The label of the button that changes a time picker to text fields ("Switch
  /// to text input mode").
  String get inputTimeModeButtonLabel => 'Switch to text input mode';

  /// The shortest name of a day of the week, one letter in many languages
  /// ("M"). [weekday] is [DateTime.monday] to [DateTime.sunday].
  String formatNarrowWeekday(int weekday) =>
      const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'][weekday - 1];

  /// The abbreviated name of a day of the week, beside a date or over a day
  /// ("Mon"). In a calendar's narrow columns use [formatShortWeekday]. [weekday]
  /// is [DateTime.monday] to [DateTime.sunday].
  String formatMediumWeekday(int weekday) =>
      DefaultRawWidgetsLocalizations._weekdays[weekday - 1].substring(0, 3);

  /// The full name of [weekday], where [DateTime.monday] is 1: "Monday".
  String formatWeekday(int weekday) =>
      DefaultRawWidgetsLocalizations._weekdays[weekday - 1];

  /// The state of a task or a step ("Working").
  String workStateLabel(RawWorkState state) => switch (state) {
    RawWorkState.waiting => 'Waiting',
    RawWorkState.working => 'Working',
    RawWorkState.needsYou => 'Needs you',
    RawWorkState.paused => 'Paused',
    RawWorkState.done => 'Done',
    RawWorkState.failed => 'Failed',
  };

  /// The label of the button that goes to the end of a list ("Go to the
  /// newest").
  String get followEndLabel => 'Go to the newest';

  /// The tooltip of the button that shows a sidebar ("Show the side list").
  String get showSidebarTooltip => 'Show the side list';

  /// The tooltip of the button that hides a sidebar ("Hide the side list").
  String get hideSidebarTooltip => 'Hide the side list';

  /// How many items are new, such as in a list or on a badge ("3 new").
  String newCountLabel(int count) => '${formatDecimal(count)} new';

  /// The length of a stay ("3 nights").
  String nightCountLabel(int count) => switch (count) {
    1 => '${formatDecimal(count)} night',
    _ => '${formatDecimal(count)} nights',
  };

  /// A number of days ("3 days").
  String dayCountLabel(int count) => switch (count) {
    1 => '${formatDecimal(count)} day',
    _ => '${formatDecimal(count)} days',
  };

  /// How many more there are than there is room for ("3 more").
  String moreCountLabel(int count) => '${formatDecimal(count)} more';

  /// How many events a day of a schedule has ("4 events").
  String eventCountLabel(int count) => switch (count) {
    0 => 'No events',
    1 => '${formatDecimal(count)} event',
    _ => '${formatDecimal(count)} events',
  };

  /// How many rows a table has ("3 rows").
  String rowCountLabel(int count) => switch (count) {
    1 => '${formatDecimal(count)} row',
    _ => '${formatDecimal(count)} rows',
  };

  /// Says that people have selected more rows than can be copied or changed at
  /// once, which is [count] ("At most 10,000 rows at once").
  String rowLimitLabel(int count) => 'At most ${rowCountLabel(count)} at once';

  /// Says that what people typed couldn't be saved, such as without a connection
  /// ("Not saved").
  String get saveFailedMessage => 'Not saved';

  /// Says how many values that were pasted have no place in the cells, such as
  /// words in a column with numbers ("3 values didn't fit").
  String valuesLeftOutLabel(int count) => switch (count) {
    1 => "${formatDecimal(count)} value didn't fit",
    _ => "${formatDecimal(count)} values didn't fit",
  };

  /// Opens a cell, to change what is in it ("Edit").
  String get editButtonLabel => 'Edit';

  /// Says that the rows of a group, or those in a row of a tree, are shown
  /// ("Expanded").
  String get expandedLabel => 'Expanded';

  /// Says that they aren't ("Collapsed").
  String get collapsedLabel => 'Collapsed';

  /// The day that is [days] after today ("Today", "Tomorrow", "In 3 days"), or
  /// before it if [days] is negative ("Yesterday", "3 days ago").
  String relativeDayLabel(int days) => switch (days) {
    0 => 'Today',
    1 => 'Tomorrow',
    -1 => 'Yesterday',
    > 1 => 'In ${formatDecimal(days)} days',
    _ => '${formatDecimal(-days)} days ago',
  };

  /// Shown for a moment after something was copied ("Copied").
  String get copiedLabel => 'Copied';

  /// Said before a line of code that was added ("Added").
  String get codeLineAddedLabel => 'Added';

  /// Said before a line of code that was removed ("Removed").
  String get codeLineRemovedLabel => 'Removed';

  /// The name of a voice message ("Voice message").
  String get voiceMessageLabel => 'Voice message';

  /// The name of a voice message that is being recorded ("Recording").
  String get recordingLabel => 'Recording';

  /// A time in a sound or a video: "0:12", or "1:05:30" from an hour on.
  String formatPlaybackTime(Duration time) =>
      _playbackTime(time, formatDecimal(0));

  /// How far a sound or a video has played ("0:12 of 0:48").
  String playbackPositionLabel(Duration position, Duration duration) =>
      '${formatPlaybackTime(position)} of ${formatPlaybackTime(duration)}';

  /// How much of a sound or a video is left ("0:36 left").
  String timeLeftLabel(Duration time) => '${formatPlaybackTime(time)} left';

  /// A number of seconds ("10 seconds").
  String secondCountLabel(int count) => switch (count) {
    1 => '${formatDecimal(count)} second',
    _ => '${formatDecimal(count)} seconds',
  };

  /// Shown when a button that must be held was released too early ("Keep
  /// holding").
  String get keepHoldingLabel => 'Keep holding';

  /// Says which [key] confirms ("Press Enter to confirm").
  String pressToConfirmLabel(String key) => 'Press $key to confirm';

  /// The tooltip of the button to the image before ("Previous image").
  String get previousImageTooltip => 'Previous image';

  /// The tooltip of the button to the next image ("Next image").
  String get nextImageTooltip => 'Next image';

  /// The tooltip of the button that zooms in ("Zoom in").
  String get zoomInTooltip => 'Zoom in';

  /// The tooltip of the button that zooms out ("Zoom out").
  String get zoomOutTooltip => 'Zoom out';

  /// The title of a page where people crop an image, and the name of the image
  /// there ("Crop image").
  String get cropImageLabel => 'Crop image';

  /// The tooltip of a button that turns an image left by 90 degrees ("Rotate
  /// left").
  String get turnLeftTooltip => 'Rotate left';

  /// The tooltip of a button that turns an image right by 90 degrees ("Rotate
  /// right").
  String get turnRightTooltip => 'Rotate right';

  /// The tooltip of a button that mirrors an image left to right ("Mirror").
  String get mirrorTooltip => 'Mirror';

  /// The name of a ruler that turns an image by a few degrees ("Straighten").
  String get straightenLabel => 'Straighten';

  /// The name of a shape of any width and height ("Free").
  String get freeShapeLabel => 'Free';

  /// The name of a square shape ("Square").
  String get squareShapeLabel => 'Square';

  /// The name of a round shape ("Circle").
  String get circleShapeLabel => 'Circle';

  /// The name of the left edge, such as of an image or a window ("Left edge").
  String get leftEdgeLabel => 'Left edge';

  /// The name of the top edge ("Top edge").
  String get topEdgeLabel => 'Top edge';

  /// The name of the right edge ("Right edge").
  String get rightEdgeLabel => 'Right edge';

  /// The name of the bottom edge ("Bottom edge").
  String get bottomEdgeLabel => 'Bottom edge';

  /// The name of how far to the right something is ("Horizontal position").
  String get horizontalPositionLabel => 'Horizontal position';

  /// The name of how far down something is ("Vertical position").
  String get verticalPositionLabel => 'Vertical position';

  /// The name of how large an image is shown ("Zoom").
  String get zoomLabel => 'Zoom';

  /// The label of a button that takes all changes back ("Reset").
  String get resetButtonLabel => 'Reset';

  /// A screen reader's action on a table's heading that makes its column wider
  /// ("Make column wider").
  String get tableColumnWiderLabel => 'Make column wider';

  /// A screen reader's action on a table's heading that makes its column
  /// narrower ("Make column narrower").
  String get tableColumnNarrowerLabel => 'Make column narrower';

  /// The row of a table's menu that hides the [column] whose heading was pressed
  /// ("Hide “Size”").
  String tableMenuHideLabel(String column) => 'Hide “$column”';

  /// The row of a table's menu that shows all its columns ("Show all").
  String get tableMenuShowAllLabel => _onApple ? 'Show All' : 'Show all';

  /// The name of the button that opens the menu with a table's columns
  /// ("Columns").
  String get tableMenuLabel => 'Columns';

  /// A screen reader's action on a table's heading that hides its column ("Hide
  /// column").
  String get tableColumnHideLabel => 'Hide column';

  /// A screen reader's action on a table's heading that opens the menu with its
  /// columns ("Choose columns").
  String get tableColumnsChooseLabel => 'Choose columns';

  /// Said when a [column] of a table has been hidden ("Size, hidden").
  String tableColumnHiddenMessage(String column) => '$column, hidden';

  /// Said when a [column] of a table has been shown ("Size, shown").
  String tableColumnShownMessage(String column) => '$column, shown';

  /// Shown in place of an image that can't be loaded ("The image can't be
  /// shown").
  String get imageErrorLabel => "The image can't be shown";

  /// A screen reader's action that picks up something to move it ("Pick up").
  String get boardPickUpLabel => 'Pick up';

  /// A screen reader's action that moves only the start of a thing, such as of an
  /// event on a schedule ("Move the start").
  String get dragStartLabel => 'Move the start';

  /// A screen reader's action that moves only the end of a thing, which makes it
  /// longer or shorter ("Move the end").
  String get dragEndLabel => 'Move the end';

  /// The place to the left of [panel], where a panel of a window can go ("Left
  /// of Comments").
  String dockLeftOfLabel(String panel) => 'Left of $panel';

  /// The place to the right of [panel] ("Right of Comments").
  String dockRightOfLabel(String panel) => 'Right of $panel';

  /// The place above [panel] ("Above Comments").
  String dockAboveLabel(String panel) => 'Above $panel';

  /// The place below [panel] ("Below Comments").
  String dockBelowLabel(String panel) => 'Below $panel';

  /// Said when a card of a board is picked up with the keyboard ("Picked up").
  String get boardPickedUpLabel => 'Picked up';

  /// Said when a card of a board is put down ("Put down").
  String get boardPutDownLabel => 'Put down';

  /// Said when a card of a board goes back to its place ("Put back").
  String get boardPutBackLabel => 'Put back';

  /// The label of the screen reader's action that moves a card to another
  /// [column] ("Move to Done").
  String boardMoveToLabel(String column) => 'Move to $column';

  /// Says how to move a card of a board with the keyboard, where [key] picks it
  /// up ("Space picks it up, the arrow keys move it").
  String boardItemHint(String key) =>
      '$key picks it up, the arrow keys move it';

  /// Says what a text field suggests ("Suggestion: for your answer").
  String suggestionLabel(String text) => 'Suggestion: $text';

  /// The label of the button that takes a suggestion ("Use suggestion").
  String get useSuggestionLabel => 'Use suggestion';

  /// The name of a breadcrumb for a screen reader ("Breadcrumb").
  String get breadcrumbLabel => 'Breadcrumb';

  /// The name of the buttons that turn pages for a screen reader ("Pages").
  String get paginationLabel => 'Pages';

  /// The name of the app's navigation bar for a screen reader ("Main").
  String get mainNavigationLabel => 'Main';

  /// The name of a tab bar for a screen reader ("Tabs").
  String get tabBarLabel => 'Tabs';

  /// Says that a step of a breadcrumb is the page that is open ("Current
  /// page").
  String get currentPageLabel => 'Current page';

  /// Says that a step or an entry of a timeline is the one under way
  /// ("Current").
  String get currentStepLabel => 'Current';

  /// Says that a step or an entry of a timeline comes later ("To come").
  String get upcomingStepLabel => 'To come';

  /// Says that a task hasn't started ("Not started").
  String get notStartedLabel => 'Not started';

  /// Says that something planned for a day wasn't done ("Missed").
  String get missedLabel => 'Missed';

  /// What a screen reader on a Mac says after the name of a check box that stands
  /// for several of which only some are checked ("mixed").
  String get mixedLabel => 'mixed';

  /// The name of a video without one of its own ("Video").
  String get videoLabel => 'Video';

  /// The name of a sound without one of its own ("Audio").
  String get audioLabel => 'Audio';

  /// The name of the line that shows how far a video or a sound has played
  /// ("Position").
  String get playbackLineLabel => 'Position';

  /// The button that goes some seconds back ("Skip back").
  String get skipBackLabel => 'Skip back';

  /// The button that goes some seconds on ("Skip forward").
  String get skipForwardLabel => 'Skip forward';

  /// The choice of how fast a video or a sound plays ("Speed").
  String get speedLabel => 'Speed';

  /// The speed at which something was recorded ("Normal").
  String get normalSpeedLabel => 'Normal';

  /// The button that turns the sound off ("Mute").
  String get muteButtonLabel => 'Mute';

  /// The button that turns the sound on again ("Unmute").
  String get unmuteButtonLabel => 'Unmute';

  /// How loud something plays ("Volume").
  String get volumeLabel => 'Volume';

  /// Shown while the sound is off ("Muted").
  String get mutedLabel => 'Muted';

  /// The choice of the subtitles ("Subtitles").
  String get subtitlesLabel => 'Subtitles';

  /// The choice of no subtitles ("Off").
  String get subtitlesOffLabel => 'Off';

  /// The button that fills the window with a video ("Full screen").
  String get fullScreenButtonLabel => 'Full screen';

  /// The button that puts a video back at its place ("Exit full screen").
  String get exitFullScreenButtonLabel => 'Exit full screen';

  /// Shown for what plays as it happens ("Live").
  String get liveLabel => 'Live';

  /// The button that plays from the start once the end is reached ("Play
  /// again").
  String get playAgainButtonLabel => 'Play again';

  /// The list of chapters ("Chapters").
  String get chaptersLabel => 'Chapters';

  /// The button to what comes before, such as a song ("Previous").
  String get previousButtonLabel => 'Previous';

  /// The button to what comes next, such as a song ("Next").
  String get nextButtonLabel => 'Next';

  /// The view of a schedule that lists its events by days ("Agenda").
  String get agendaLabel => 'Agenda';

  /// What a schedule calls the choice between a day, a week and a month ("View").
  String get scheduleViewLabel => 'View';

  /// The view of a schedule with a week ("Week").
  String get weekLabel => 'Week';

  /// Said of the time between two events of a schedule ("Free").
  String get freeTimeLabel => 'Free';

  /// What an event without a time has in place of one ("All day").
  String get allDayLabel => 'All day';

  /// Says that what a button started failed ("That didn't work. Try again.").
  String get actionFailedMessage => "That didn't work. Try again.";

  /// Says that a step was skipped ("Skipped").
  String get skippedLabel => 'Skipped';

  /// The label of a button that plays something ("Play").
  String get playButtonLabel => 'Play';

  /// The label of a button that pauses it ("Pause").
  String get pauseButtonLabel => 'Pause';

  /// The label of a button that sends a message ("Send").
  String get sendButtonLabel => 'Send';

  /// The label of a button that stops something, such as an answer that is
  /// being written ("Stop").
  String get stopButtonLabel => 'Stop';

  /// The label of a button that writes what the user says ("Dictate").
  String get dictateButtonLabel => 'Dictate';

  /// The label of a button that attaches a file to a message ("Attach a file").
  String get attachFileButtonLabel => 'Attach a file';

  /// The label of a button that makes something new ("New"). [newLabel] says
  /// that something is new.
  String get createButtonLabel => 'New';

  /// The label of a button that opens the filters of a search ("Filters").
  String get filtersButtonLabel => 'Filters';

  /// The label of a button that sorts ("Sort").
  String get sortButtonLabel => 'Sort';

  /// The label of a button that takes what is selected ("Choose").
  /// [chooseOptionHint] is the hint of an empty field.
  String get chooseButtonLabel => 'Choose';

  /// The label of a button that closes a tip once it is read ("Got it").
  String get gotItButtonLabel => 'Got it';

  /// The label of a button that opens the file picker for one file ("Choose a
  /// file").
  String get chooseFileButtonLabel => 'Choose a file';

  /// The label of a button that opens the file picker for several files
  /// ("Choose files").
  String get chooseFilesButtonLabel => 'Choose files';

  /// The label of a button that raises a number ("Increase").
  String get increaseButtonLabel => 'Increase';

  /// The label of a button that lowers a number ("Decrease").
  String get decreaseButtonLabel => 'Decrease';

  /// Says that an amount of money is too low, with the lowest one, which is
  /// already formatted ("Must be €10.00 or more").
  String amountTooLowLabel(String least) => 'Must be $least or more';

  /// Says that an amount of money is too high, with the highest one, which is
  /// already formatted ("Must be €100.00 or less").
  String amountTooHighLabel(String most) => 'Must be $most or less';

  /// Says that a text in a field for money isn't an amount, or is one in another
  /// currency ("Can't read this amount").
  String get amountUnreadableLabel => "Can't read this amount";

  /// Says that what was typed in a cell isn't a number ("Can't read this
  /// number").
  String get numberUnreadableLabel => "Can't read this number";

  /// Says that what was typed in a cell isn't a date ("Can't read this date").
  String get dateUnreadableLabel => "Can't read this date";

  /// Says that digits are missing in a phone number ("This phone number is too
  /// short").
  String get phoneTooShortLabel => 'This phone number is too short';

  /// Says that a phone number has too many digits ("This phone number is too
  /// long").
  String get phoneTooLongLabel => 'This phone number is too long';

  /// Says that no phone number is like this one ("Check this phone number").
  String get phoneUnknownLabel => 'Check this phone number';

  /// Says that a text that was pasted into a field for a phone number isn't one
  /// ("Can't read the pasted phone number").
  String get phoneUnreadableLabel => "Can't read the pasted phone number";

  /// Says that a phone number is from a country that the field doesn't take
  /// ("Numbers from this country can't be used here").
  String get phoneWrongCountryLabel =>
      "Numbers from this country can't be used here";

  /// The name of the list of countries of a field for a phone number
  /// ("Country").
  String get countryLabel => 'Country';

  /// The name of the list of currencies of a field for money ("Currency").
  String get currencyLabel => 'Currency';

  /// The label of a button that raises the number called [name] ("Increase
  /// Guests").
  String increaseForLabel(String name) => 'Increase $name';

  /// The label of a button that lowers the number called [name] ("Decrease
  /// Guests").
  String decreaseForLabel(String name) => 'Decrease $name';

  /// The label of a button that removes [name], such as a file or a tag
  /// ("Remove Report.pdf").
  String removeForLabel(String name) => 'Remove $name';

  /// The label of a button that goes back to [place], the title of the page
  /// before ("Back to Orders").
  String backToLabel(String place) => 'Back to $place';

  /// The label of the button for a [page], counted from 1 ("Page 4").
  String pageNumberLabel(int page) => 'Page ${formatDecimal(page)}';

  /// The label of a button that gives a rating, such as a star ("Rate 3 of 5").
  /// [ratingValueLabel] says what a rating is.
  String rateLabel(int value, int count) =>
      'Rate ${formatDecimal(value)} of ${formatDecimal(count)}';

  /// The label of the checkbox of a table's row ("Select row").
  String get selectRowLabel => 'Select row';

  /// The label of the checkbox of the row or item called [name] ("Select
  /// Report.pdf").
  String selectForLabel(String name) => 'Select $name';

  /// The label of a field for a message ("Message").
  String get messageFieldLabel => 'Message';

  /// The hint of an empty field for a message ("Write a message").
  String get messageFieldHint => 'Write a message';

  /// The hint of a select without a value ("Choose an option").
  String get chooseOptionHint => 'Choose an option';

  /// The hint of the field of a command palette ("Type a command or search").
  String get commandPaletteHint => 'Type a command or search';

  /// Says that files can be dropped here ("Drop files here").
  String get dropFilesLabel => 'Drop files here';

  /// The label of a field for the hex code of a color ("Hex").
  String get hexColorLabel => 'Hex';

  /// Says that something is new ("New"). [newCountLabel] says how many are.
  String get newLabel => 'New';

  /// Says that something is unread ("Unread").
  String get unreadLabel => 'Unread';

  /// Says that a message is for information ("Information").
  String get informationLabel => 'Information';

  /// Says that a message is about something that worked ("Success").
  String get successLabel => 'Success';

  /// Says that a message is a warning ("Warning").
  String get warningLabel => 'Warning';

  /// Says that something was canceled ("Canceled").
  String get canceledLabel => 'Canceled';

  /// Says how important a task is, with the app's own name for the [level]
  /// ("Priority: High").
  String priorityLabel(String level) => 'Priority: $level';

  /// Shown in a chart or a table without data ("No data").
  String get noDataLabel => 'No data';

  /// Shown in a data grid without rows ("No rows").
  String get noRowsLabel => 'No rows';

  /// The name of a sum, such as that of a table or a chart ("Total").
  String get totalLabel => 'Total';

  /// The name of a picker for an icon ("Icon").
  String get iconLabel => 'Icon';

  /// The label of the button for the account ("Profile and settings").
  String get profileAndSettingsLabel => 'Profile and settings';

  /// The name of the index of letters at a list's side ("Section index").
  String get sectionIndexLabel => 'Section index';

  /// The name of the contents of a page, the list of its headings ("On this page").
  String get contentsLabel => 'On this page';

  /// Says that pulling further refreshes the list ("Pull to refresh").
  String get pullToRefreshLabel => 'Pull to refresh';

  /// Says that letting go refreshes the list ("Release to refresh").
  String get releaseToRefreshLabel => 'Release to refresh';
}

// [time] as a clock says it, in the digits that start at [zero].
String _playbackTime(Duration time, String zero) {
  final seconds = digitsFrom(zero, time.inSeconds % 60, width: 2);
  return time.inHours == 0
      ? '${digitsFrom(zero, time.inMinutes)}:$seconds'
      : '${digitsFrom(zero, time.inHours)}:'
            '${digitsFrom(zero, time.inMinutes % 60, width: 2)}:$seconds';
}

/// The text in English, with American dates such as "Nov 9, 2026".
///
/// To change a text or a format, extend it with
/// [DefaultRawWidgetsLocalizations.forLocale]. All others stay in the user's
/// language. Load your class with a delegate of your own, first in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends DefaultRawWidgetsLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get searchFieldLabel => 'Find';
/// }
/// ```
///
/// {@category Localization}
class DefaultRawWidgetsLocalizations implements RawWidgetsLocalizations {
  /// The text in English.
  const DefaultRawWidgetsLocalizations() : _apple = null, _translated = null;

  /// The text in the language of [locale], as [RawWidgetsLocalizations.forLocale]
  /// gives it, for a subclass that changes some of it.
  DefaultRawWidgetsLocalizations.forLocale(Locale locale)
    : _apple = null,
      _translated = RawWidgetsLocalizations._translation(locale);

  // English with the menu's words for Apple's platforms or the others, as a
  // RawPlatformScope chose.
  const DefaultRawWidgetsLocalizations._on(bool this._apple)
    : _translated = null;

  // The text in another language; null in English.
  final DefaultRawWidgetsLocalizations? _translated;

  // Whether this is the text in English as it comes, not an app's subclass.
  bool get _isEnglish =>
      runtimeType == DefaultRawWidgetsLocalizations && _translated == null;

  // Whether the menu says Apple's words: the scope's choice, else the
  // device's.
  final bool? _apple;

  bool get _menuApple => _apple ?? _onApple;

  // This text with the menu's words for Apple's platforms ([apple]) or the
  // others. An app's subclass is its own, kept as it is.
  RawWidgetsLocalizations _on(bool apple) {
    if (runtimeType != DefaultRawWidgetsLocalizations) return this;
    if (_translated case final words?) return words._on(apple);
    return apple
        ? const DefaultRawWidgetsLocalizations._on(true)
        : const DefaultRawWidgetsLocalizations._on(false);
  }

  /// Returns the English text, whatever the [locale].
  static Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(
        const DefaultRawWidgetsLocalizations(),
      );

  /// A delegate that always loads English.
  static const LocalizationsDelegate<RawWidgetsLocalizations> delegate =
      _DefaultDesignLocalizationsDelegate();

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _narrowWeekdays = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  String get cancelButtonLabel => _translated?.cancelButtonLabel ?? 'Cancel';

  @override
  String get okButtonLabel => _translated?.okButtonLabel ?? 'OK';

  @override
  String get closeButtonLabel => _translated?.closeButtonLabel ?? 'Close';

  @override
  String get clearButtonTooltip => _translated?.clearButtonTooltip ?? 'Clear';

  @override
  String get backButtonTooltip => _translated?.backButtonTooltip ?? 'Back';

  @override
  String get deleteButtonTooltip =>
      _translated?.deleteButtonTooltip ?? 'Delete';

  @override
  String get moreButtonTooltip => _translated?.moreButtonTooltip ?? 'More';

  @override
  String get showMenuTooltip => _translated?.showMenuTooltip ?? 'Show menu';

  @override
  String showMenuForLabel(String name) =>
      _translated?.showMenuForLabel(name) ?? 'Show menu for $name';

  @override
  String get searchFieldLabel => _translated?.searchFieldLabel ?? 'Search';

  @override
  String get modalBarrierDismissLabel =>
      _translated?.modalBarrierDismissLabel ?? 'Dismiss';

  @override
  String get currentDateLabel => _translated?.currentDateLabel ?? 'Today';

  @override
  String get previousMonthTooltip =>
      _translated?.previousMonthTooltip ?? 'Previous month';

  @override
  String get nextMonthTooltip => _translated?.nextMonthTooltip ?? 'Next month';

  @override
  String get previousPageTooltip =>
      _translated?.previousPageTooltip ?? 'Previous page';

  @override
  String get nextPageTooltip => _translated?.nextPageTooltip ?? 'Next page';

  @override
  String get collapsedIconTapHint =>
      _translated?.collapsedIconTapHint ?? 'Expand';

  @override
  String get expandedIconTapHint =>
      _translated?.expandedIconTapHint ?? 'Collapse';

  @override
  String get showMoreLabel => _translated?.showMoreLabel ?? 'Show more';

  @override
  String get showLessLabel => _translated?.showLessLabel ?? 'Show less';

  @override
  String get selectedLabel => _translated?.selectedLabel ?? 'Selected';

  @override
  String get loadingLabel => _translated?.loadingLabel ?? 'Loading';

  @override
  String get noResultsLabel => _translated?.noResultsLabel ?? 'No results';

  @override
  String get retryButtonLabel => _translated?.retryButtonLabel ?? 'Try again';

  @override
  String get doneButtonLabel => _translated?.doneButtonLabel ?? 'Done';

  @override
  String get confirmButtonLabel => _translated?.confirmButtonLabel ?? 'Confirm';

  @override
  String selectedRowCountTitle(int count) =>
      _translated?.selectedRowCountTitle(count) ??
      switch (count) {
        0 => 'No items selected',
        1 => '1 item selected',
        _ => '$count items selected',
      };

  @override
  String positionLabel(int position, int count) =>
      _translated?.positionLabel(position, count) ?? '$position of $count';

  @override
  String get carouselLabel => _translated?.carouselLabel ?? 'Carousel';

  @override
  String carouselSlideLabel(int index, int count) =>
      _translated?.carouselSlideLabel(index, count) ??
      'Slide ${index + 1} of $count';

  @override
  String get colorAreaLabel =>
      _translated?.colorAreaLabel ?? 'Saturation and brightness';

  @override
  String colorChannelLabel(RawColorChannel channel) =>
      _translated?.colorChannelLabel(channel) ??
      switch (channel) {
        RawColorChannel.hue => 'Hue',
        RawColorChannel.saturation => 'Saturation',
        RawColorChannel.brightness => 'Brightness',
        RawColorChannel.alpha => 'Alpha',
      };

  @override
  String get commandPaletteLabel =>
      _translated?.commandPaletteLabel ?? 'Commands';

  @override
  String get commandPaletteBarrierLabel =>
      _translated?.commandPaletteBarrierLabel ?? 'Close commands';

  @override
  String commandPaletteResultsMessage(int count) =>
      _translated?.commandPaletteResultsMessage(count) ??
      switch (count) {
        0 => 'No results',
        1 => '1 result',
        _ => '$count results',
      };

  @override
  String dataTableSortedHint(RawSortDirection direction) =>
      _translated?.dataTableSortedHint(direction) ??
      (direction == RawSortDirection.ascending
          ? 'sorted ascending'
          : 'sorted descending');

  @override
  String formatFullDate(DateTime date) =>
      _translated?.formatFullDate(date) ?? _pattern(_valueData.fullDate, date);

  @override
  String formatMonthYear(DateTime date) =>
      _translated?.formatMonthYear(date) ??
      _pattern(_valueData.monthYear, date);

  @override
  String formatMediumDate(DateTime date) =>
      _translated?.formatMediumDate(date) ??
      _pattern(_valueData.mediumDate, date);

  @override
  String formatShortWeekday(int weekday) =>
      _translated?.formatShortWeekday(weekday) ??
      _weekdays[weekday - 1].substring(0, 2);

  @override
  int get firstDayOfWeek => _translated?.firstDayOfWeek ?? DateTime.sunday;

  @override
  String get requiredHint => _translated?.requiredHint ?? 'required';

  @override
  String get cutButtonLabel => _translated?.cutButtonLabel ?? 'Cut';

  @override
  String get copyButtonLabel => _translated?.copyButtonLabel ?? 'Copy';

  @override
  String get pasteButtonLabel => _translated?.pasteButtonLabel ?? 'Paste';

  @override
  String get undoButtonLabel => _translated?.undoButtonLabel ?? 'Undo';

  @override
  String get redoButtonLabel => _translated?.redoButtonLabel ?? 'Redo';

  @override
  String get selectAllButtonLabel =>
      _translated?.selectAllButtonLabel ??
      (_menuApple ? 'Select All' : 'Select all');

  @override
  String get lookUpButtonLabel => _translated?.lookUpButtonLabel ?? 'Look Up';

  @override
  String get searchWebButtonLabel =>
      _translated?.searchWebButtonLabel ?? 'Search Web';

  @override
  String get shareButtonLabel =>
      _translated?.shareButtonLabel ?? (_menuApple ? 'Share...' : 'Share');

  @override
  String get scanTextButtonLabel =>
      _translated?.scanTextButtonLabel ?? 'Scan text';

  @override
  String get noSpellCheckReplacementsLabel =>
      _translated?.noSpellCheckReplacementsLabel ?? 'No Replacements Found';

  @override
  String remainingTextFieldCharacterCount(int remaining) =>
      _translated?.remainingTextFieldCharacterCount(remaining) ??
      switch (remaining) {
        0 => 'No characters remaining',
        1 => '1 character remaining',
        _ => '$remaining characters remaining',
      };

  @override
  String get closeButtonTooltip => _translated?.closeButtonTooltip ?? 'Close';

  @override
  String get popupMenuLabel => _translated?.popupMenuLabel ?? 'Popup menu';

  @override
  String get scrimLabel => _translated?.scrimLabel ?? 'Scrim';

  @override
  String get dateRangePickerHelpText =>
      _translated?.dateRangePickerHelpText ?? 'Select range';

  @override
  String get dateRangeStartLabel =>
      _translated?.dateRangeStartLabel ?? 'Start Date';

  @override
  String get dateRangeEndLabel => _translated?.dateRangeEndLabel ?? 'End Date';

  @override
  String get invalidDateRangeLabel =>
      _translated?.invalidDateRangeLabel ?? 'Invalid range.';

  @override
  String get unspecifiedDate => _translated?.unspecifiedDate ?? 'Date';

  @override
  String get selectYearSemanticsLabel =>
      _translated?.selectYearSemanticsLabel ?? 'Select year';

  @override
  String get calendarModeButtonLabel =>
      _translated?.calendarModeButtonLabel ?? 'Switch to calendar';

  @override
  String get inputDateModeButtonLabel =>
      _translated?.inputDateModeButtonLabel ?? 'Switch to input';

  @override
  String get timePickerInputHelpText =>
      _translated?.timePickerInputHelpText ?? 'Enter time';

  @override
  String get timePickerHourModeAnnouncement =>
      _translated?.timePickerHourModeAnnouncement ?? 'Select hours';

  @override
  String get timePickerMinuteModeAnnouncement =>
      _translated?.timePickerMinuteModeAnnouncement ?? 'Select minutes';

  @override
  String get dialModeButtonLabel =>
      _translated?.dialModeButtonLabel ?? 'Switch to dial picker mode';

  @override
  String get inputTimeModeButtonLabel =>
      _translated?.inputTimeModeButtonLabel ?? 'Switch to text input mode';

  @override
  String formatNarrowWeekday(int weekday) =>
      _translated?.formatNarrowWeekday(weekday) ?? _narrowWeekdays[weekday - 1];

  @override
  String formatMediumWeekday(int weekday) =>
      _translated?.formatMediumWeekday(weekday) ??
      _weekdays[weekday - 1].substring(0, 3);

  @override
  String formatWeekday(int weekday) =>
      _translated?.formatWeekday(weekday) ?? _weekdays[weekday - 1];

  @override
  String workStateLabel(RawWorkState state) =>
      _translated?.workStateLabel(state) ??
      switch (state) {
        RawWorkState.waiting => 'Waiting',
        RawWorkState.working => 'Working',
        RawWorkState.needsYou => 'Needs you',
        RawWorkState.paused => 'Paused',
        RawWorkState.done => 'Done',
        RawWorkState.failed => 'Failed',
      };

  @override
  String get followEndLabel =>
      _translated?.followEndLabel ?? 'Go to the newest';

  @override
  String get showSidebarTooltip =>
      _translated?.showSidebarTooltip ?? 'Show the side list';

  @override
  String get hideSidebarTooltip =>
      _translated?.hideSidebarTooltip ?? 'Hide the side list';

  @override
  String newCountLabel(int count) =>
      _translated?.newCountLabel(count) ?? '${formatDecimal(count)} new';

  @override
  String nightCountLabel(int count) =>
      _translated?.nightCountLabel(count) ??
      switch (count) {
        1 => '${formatDecimal(count)} night',
        _ => '${formatDecimal(count)} nights',
      };

  @override
  String dayCountLabel(int count) =>
      _translated?.dayCountLabel(count) ??
      switch (count) {
        1 => '${formatDecimal(count)} day',
        _ => '${formatDecimal(count)} days',
      };

  @override
  String moreCountLabel(int count) =>
      _translated?.moreCountLabel(count) ?? '${formatDecimal(count)} more';

  @override
  String eventCountLabel(int count) =>
      _translated?.eventCountLabel(count) ??
      switch (count) {
        0 => 'No events',
        1 => '${formatDecimal(count)} event',
        _ => '${formatDecimal(count)} events',
      };

  @override
  String rowCountLabel(int count) =>
      _translated?.rowCountLabel(count) ??
      switch (count) {
        1 => '${formatDecimal(count)} row',
        _ => '${formatDecimal(count)} rows',
      };

  @override
  String rowLimitLabel(int count) =>
      _translated?.rowLimitLabel(count) ??
      'At most ${rowCountLabel(count)} at once';

  @override
  String get saveFailedMessage => _translated?.saveFailedMessage ?? 'Not saved';

  @override
  String valuesLeftOutLabel(int count) =>
      _translated?.valuesLeftOutLabel(count) ??
      switch (count) {
        1 => "${formatDecimal(count)} value didn't fit",
        _ => "${formatDecimal(count)} values didn't fit",
      };

  @override
  String get editButtonLabel => _translated?.editButtonLabel ?? 'Edit';

  @override
  String get expandedLabel => _translated?.expandedLabel ?? 'Expanded';

  @override
  String get collapsedLabel => _translated?.collapsedLabel ?? 'Collapsed';

  @override
  String relativeDayLabel(int days) =>
      _translated?.relativeDayLabel(days) ??
      switch (days) {
        0 => 'Today',
        1 => 'Tomorrow',
        -1 => 'Yesterday',
        > 1 => 'In ${formatDecimal(days)} days',
        _ => '${formatDecimal(-days)} days ago',
      };

  @override
  String get copiedLabel => _translated?.copiedLabel ?? 'Copied';

  @override
  String get codeLineAddedLabel => _translated?.codeLineAddedLabel ?? 'Added';

  @override
  String get codeLineRemovedLabel =>
      _translated?.codeLineRemovedLabel ?? 'Removed';

  @override
  String get voiceMessageLabel =>
      _translated?.voiceMessageLabel ?? 'Voice message';

  @override
  String get recordingLabel => _translated?.recordingLabel ?? 'Recording';

  @override
  String formatPlaybackTime(Duration time) =>
      _playbackTime(time, formatDecimal(0));

  @override
  String playbackPositionLabel(Duration position, Duration duration) =>
      _translated?.playbackPositionLabel(position, duration) ??
      '${formatPlaybackTime(position)} of ${formatPlaybackTime(duration)}';

  @override
  String timeLeftLabel(Duration time) =>
      _translated?.timeLeftLabel(time) ?? '${formatPlaybackTime(time)} left';

  @override
  String secondCountLabel(int count) =>
      _translated?.secondCountLabel(count) ??
      switch (count) {
        1 => '${formatDecimal(count)} second',
        _ => '${formatDecimal(count)} seconds',
      };

  @override
  String get keepHoldingLabel =>
      _translated?.keepHoldingLabel ?? 'Keep holding';

  @override
  String pressToConfirmLabel(String key) =>
      _translated?.pressToConfirmLabel(key) ?? 'Press $key to confirm';

  @override
  String get previousImageTooltip =>
      _translated?.previousImageTooltip ?? 'Previous image';

  @override
  String get nextImageTooltip => _translated?.nextImageTooltip ?? 'Next image';

  @override
  String get zoomInTooltip => _translated?.zoomInTooltip ?? 'Zoom in';

  @override
  String get zoomOutTooltip => _translated?.zoomOutTooltip ?? 'Zoom out';

  @override
  String get cropImageLabel => _translated?.cropImageLabel ?? 'Crop image';

  @override
  String get turnLeftTooltip => _translated?.turnLeftTooltip ?? 'Rotate left';

  @override
  String get turnRightTooltip =>
      _translated?.turnRightTooltip ?? 'Rotate right';

  @override
  String get mirrorTooltip => _translated?.mirrorTooltip ?? 'Mirror';

  @override
  String get straightenLabel => _translated?.straightenLabel ?? 'Straighten';

  @override
  String get freeShapeLabel => _translated?.freeShapeLabel ?? 'Free';

  @override
  String get squareShapeLabel => _translated?.squareShapeLabel ?? 'Square';

  @override
  String get circleShapeLabel => _translated?.circleShapeLabel ?? 'Circle';

  @override
  String get leftEdgeLabel => _translated?.leftEdgeLabel ?? 'Left edge';

  @override
  String get topEdgeLabel => _translated?.topEdgeLabel ?? 'Top edge';

  @override
  String get rightEdgeLabel => _translated?.rightEdgeLabel ?? 'Right edge';

  @override
  String get bottomEdgeLabel => _translated?.bottomEdgeLabel ?? 'Bottom edge';

  @override
  String get horizontalPositionLabel =>
      _translated?.horizontalPositionLabel ?? 'Horizontal position';

  @override
  String get verticalPositionLabel =>
      _translated?.verticalPositionLabel ?? 'Vertical position';

  @override
  String get zoomLabel => _translated?.zoomLabel ?? 'Zoom';

  @override
  String get resetButtonLabel => _translated?.resetButtonLabel ?? 'Reset';

  @override
  String get tableColumnWiderLabel =>
      _translated?.tableColumnWiderLabel ?? 'Make column wider';

  @override
  String get tableColumnNarrowerLabel =>
      _translated?.tableColumnNarrowerLabel ?? 'Make column narrower';

  @override
  String tableMenuHideLabel(String column) =>
      _translated?.tableMenuHideLabel(column) ?? 'Hide “$column”';

  @override
  String get tableMenuShowAllLabel =>
      _translated?.tableMenuShowAllLabel ??
      (_menuApple ? 'Show All' : 'Show all');

  @override
  String get tableMenuLabel => _translated?.tableMenuLabel ?? 'Columns';

  @override
  String get tableColumnHideLabel =>
      _translated?.tableColumnHideLabel ?? 'Hide column';

  @override
  String get tableColumnsChooseLabel =>
      _translated?.tableColumnsChooseLabel ?? 'Choose columns';

  @override
  String tableColumnHiddenMessage(String column) =>
      _translated?.tableColumnHiddenMessage(column) ?? '$column, hidden';

  @override
  String tableColumnShownMessage(String column) =>
      _translated?.tableColumnShownMessage(column) ?? '$column, shown';

  @override
  String get imageErrorLabel =>
      _translated?.imageErrorLabel ?? "The image can't be shown";

  @override
  String get boardPickUpLabel => _translated?.boardPickUpLabel ?? 'Pick up';

  @override
  String get dragStartLabel => _translated?.dragStartLabel ?? 'Move the start';

  @override
  String get dragEndLabel => _translated?.dragEndLabel ?? 'Move the end';

  @override
  String dockLeftOfLabel(String panel) =>
      _translated?.dockLeftOfLabel(panel) ?? 'Left of $panel';

  @override
  String dockRightOfLabel(String panel) =>
      _translated?.dockRightOfLabel(panel) ?? 'Right of $panel';

  @override
  String dockAboveLabel(String panel) =>
      _translated?.dockAboveLabel(panel) ?? 'Above $panel';

  @override
  String dockBelowLabel(String panel) =>
      _translated?.dockBelowLabel(panel) ?? 'Below $panel';

  @override
  String get boardPickedUpLabel =>
      _translated?.boardPickedUpLabel ?? 'Picked up';

  @override
  String get boardPutDownLabel => _translated?.boardPutDownLabel ?? 'Put down';

  @override
  String get boardPutBackLabel => _translated?.boardPutBackLabel ?? 'Put back';

  @override
  String boardMoveToLabel(String column) =>
      _translated?.boardMoveToLabel(column) ?? 'Move to $column';

  @override
  String boardItemHint(String key) =>
      _translated?.boardItemHint(key) ??
      '$key picks it up, the arrow keys move it';

  @override
  String suggestionLabel(String text) =>
      _translated?.suggestionLabel(text) ?? 'Suggestion: $text';

  @override
  String get useSuggestionLabel =>
      _translated?.useSuggestionLabel ?? 'Use suggestion';

  @override
  String get breadcrumbLabel => _translated?.breadcrumbLabel ?? 'Breadcrumb';

  @override
  String get paginationLabel => _translated?.paginationLabel ?? 'Pages';

  @override
  String get mainNavigationLabel => _translated?.mainNavigationLabel ?? 'Main';

  @override
  String get tabBarLabel => _translated?.tabBarLabel ?? 'Tabs';

  @override
  String get currentPageLabel =>
      _translated?.currentPageLabel ?? 'Current page';

  @override
  String get currentStepLabel => _translated?.currentStepLabel ?? 'Current';

  @override
  String get upcomingStepLabel => _translated?.upcomingStepLabel ?? 'To come';

  @override
  String get notStartedLabel => _translated?.notStartedLabel ?? 'Not started';

  @override
  String get missedLabel => _translated?.missedLabel ?? 'Missed';

  @override
  String get mixedLabel => _translated?.mixedLabel ?? 'mixed';

  @override
  String get videoLabel => _translated?.videoLabel ?? 'Video';

  @override
  String get audioLabel => _translated?.audioLabel ?? 'Audio';

  @override
  String get playbackLineLabel => _translated?.playbackLineLabel ?? 'Position';

  @override
  String get skipBackLabel => _translated?.skipBackLabel ?? 'Skip back';

  @override
  String get skipForwardLabel =>
      _translated?.skipForwardLabel ?? 'Skip forward';

  @override
  String get speedLabel => _translated?.speedLabel ?? 'Speed';

  @override
  String get normalSpeedLabel => _translated?.normalSpeedLabel ?? 'Normal';

  @override
  String get muteButtonLabel => _translated?.muteButtonLabel ?? 'Mute';

  @override
  String get unmuteButtonLabel => _translated?.unmuteButtonLabel ?? 'Unmute';

  @override
  String get volumeLabel => _translated?.volumeLabel ?? 'Volume';

  @override
  String get mutedLabel => _translated?.mutedLabel ?? 'Muted';

  @override
  String get subtitlesLabel => _translated?.subtitlesLabel ?? 'Subtitles';

  @override
  String get subtitlesOffLabel => _translated?.subtitlesOffLabel ?? 'Off';

  @override
  String get fullScreenButtonLabel =>
      _translated?.fullScreenButtonLabel ?? 'Full screen';

  @override
  String get exitFullScreenButtonLabel =>
      _translated?.exitFullScreenButtonLabel ?? 'Exit full screen';

  @override
  String get liveLabel => _translated?.liveLabel ?? 'Live';

  @override
  String get playAgainButtonLabel =>
      _translated?.playAgainButtonLabel ?? 'Play again';

  @override
  String get chaptersLabel => _translated?.chaptersLabel ?? 'Chapters';

  @override
  String get previousButtonLabel =>
      _translated?.previousButtonLabel ?? 'Previous';

  @override
  String get nextButtonLabel => _translated?.nextButtonLabel ?? 'Next';

  @override
  String get agendaLabel => _translated?.agendaLabel ?? 'Agenda';

  @override
  String get scheduleViewLabel => _translated?.scheduleViewLabel ?? 'View';

  @override
  String get weekLabel => _translated?.weekLabel ?? 'Week';

  @override
  String get freeTimeLabel => _translated?.freeTimeLabel ?? 'Free';

  @override
  String get allDayLabel => _translated?.allDayLabel ?? 'All day';

  @override
  String get actionFailedMessage =>
      _translated?.actionFailedMessage ?? "That didn't work. Try again.";

  @override
  String get skippedLabel => _translated?.skippedLabel ?? 'Skipped';

  @override
  String get playButtonLabel => _translated?.playButtonLabel ?? 'Play';

  @override
  String get pauseButtonLabel => _translated?.pauseButtonLabel ?? 'Pause';

  @override
  String get sendButtonLabel => _translated?.sendButtonLabel ?? 'Send';

  @override
  String get stopButtonLabel => _translated?.stopButtonLabel ?? 'Stop';

  @override
  String get dictateButtonLabel => _translated?.dictateButtonLabel ?? 'Dictate';

  @override
  String get attachFileButtonLabel =>
      _translated?.attachFileButtonLabel ?? 'Attach a file';

  @override
  String get createButtonLabel => _translated?.createButtonLabel ?? 'New';

  @override
  String get filtersButtonLabel => _translated?.filtersButtonLabel ?? 'Filters';

  @override
  String get sortButtonLabel => _translated?.sortButtonLabel ?? 'Sort';

  @override
  String get chooseButtonLabel => _translated?.chooseButtonLabel ?? 'Choose';

  @override
  String get gotItButtonLabel => _translated?.gotItButtonLabel ?? 'Got it';

  @override
  String get chooseFileButtonLabel =>
      _translated?.chooseFileButtonLabel ?? 'Choose a file';

  @override
  String get chooseFilesButtonLabel =>
      _translated?.chooseFilesButtonLabel ?? 'Choose files';

  @override
  String get increaseButtonLabel =>
      _translated?.increaseButtonLabel ?? 'Increase';

  @override
  String get decreaseButtonLabel =>
      _translated?.decreaseButtonLabel ?? 'Decrease';

  @override
  String amountTooLowLabel(String least) =>
      _translated?.amountTooLowLabel(least) ?? 'Must be $least or more';

  @override
  String amountTooHighLabel(String most) =>
      _translated?.amountTooHighLabel(most) ?? 'Must be $most or less';

  @override
  String get amountUnreadableLabel =>
      _translated?.amountUnreadableLabel ?? "Can't read this amount";

  @override
  String get numberUnreadableLabel =>
      _translated?.numberUnreadableLabel ?? "Can't read this number";

  @override
  String get dateUnreadableLabel =>
      _translated?.dateUnreadableLabel ?? "Can't read this date";

  @override
  String get phoneTooShortLabel =>
      _translated?.phoneTooShortLabel ?? 'This phone number is too short';

  @override
  String get phoneTooLongLabel =>
      _translated?.phoneTooLongLabel ?? 'This phone number is too long';

  @override
  String get phoneUnknownLabel =>
      _translated?.phoneUnknownLabel ?? 'Check this phone number';

  @override
  String get phoneUnreadableLabel =>
      _translated?.phoneUnreadableLabel ?? "Can't read the pasted phone number";

  @override
  String get phoneWrongCountryLabel =>
      _translated?.phoneWrongCountryLabel ??
      "Numbers from this country can't be used here";

  @override
  String get countryLabel => _translated?.countryLabel ?? 'Country';

  @override
  String get currencyLabel => _translated?.currencyLabel ?? 'Currency';

  @override
  String increaseForLabel(String name) =>
      _translated?.increaseForLabel(name) ?? 'Increase $name';

  @override
  String decreaseForLabel(String name) =>
      _translated?.decreaseForLabel(name) ?? 'Decrease $name';

  @override
  String removeForLabel(String name) =>
      _translated?.removeForLabel(name) ?? 'Remove $name';

  @override
  String backToLabel(String place) =>
      _translated?.backToLabel(place) ?? 'Back to $place';

  @override
  String pageNumberLabel(int page) =>
      _translated?.pageNumberLabel(page) ?? 'Page ${formatDecimal(page)}';

  @override
  String rateLabel(int value, int count) =>
      _translated?.rateLabel(value, count) ??
      'Rate ${formatDecimal(value)} of ${formatDecimal(count)}';

  @override
  String get selectRowLabel => _translated?.selectRowLabel ?? 'Select row';

  @override
  String selectForLabel(String name) =>
      _translated?.selectForLabel(name) ?? 'Select $name';

  @override
  String get messageFieldLabel => _translated?.messageFieldLabel ?? 'Message';

  @override
  String get messageFieldHint =>
      _translated?.messageFieldHint ?? 'Write a message';

  @override
  String get chooseOptionHint =>
      _translated?.chooseOptionHint ?? 'Choose an option';

  @override
  String get commandPaletteHint =>
      _translated?.commandPaletteHint ?? 'Type a command or search';

  @override
  String get dropFilesLabel => _translated?.dropFilesLabel ?? 'Drop files here';

  @override
  String get hexColorLabel => _translated?.hexColorLabel ?? 'Hex';

  @override
  String get newLabel => _translated?.newLabel ?? 'New';

  @override
  String get unreadLabel => _translated?.unreadLabel ?? 'Unread';

  @override
  String get informationLabel => _translated?.informationLabel ?? 'Information';

  @override
  String get successLabel => _translated?.successLabel ?? 'Success';

  @override
  String get warningLabel => _translated?.warningLabel ?? 'Warning';

  @override
  String get canceledLabel => _translated?.canceledLabel ?? 'Canceled';

  @override
  String priorityLabel(String level) =>
      _translated?.priorityLabel(level) ?? 'Priority: $level';

  @override
  String get noDataLabel => _translated?.noDataLabel ?? 'No data';

  @override
  String get noRowsLabel => _translated?.noRowsLabel ?? 'No rows';

  @override
  String get totalLabel => _translated?.totalLabel ?? 'Total';

  @override
  String get iconLabel => _translated?.iconLabel ?? 'Icon';

  @override
  String get profileAndSettingsLabel =>
      _translated?.profileAndSettingsLabel ?? 'Profile and settings';

  @override
  String get sectionIndexLabel =>
      _translated?.sectionIndexLabel ?? 'Section index';

  @override
  String get contentsLabel => _translated?.contentsLabel ?? 'On this page';

  @override
  String get pullToRefreshLabel =>
      _translated?.pullToRefreshLabel ?? 'Pull to refresh';

  @override
  String get releaseToRefreshLabel =>
      _translated?.releaseToRefreshLabel ?? 'Release to refresh';

  @override
  String formProblemsMessage(int count) =>
      _translated?.formProblemsMessage(count) ??
      (count == 1 ? '1 field needs attention' : '$count fields need attention');

  @override
  String get showPasswordLabel =>
      _translated?.showPasswordLabel ?? 'Show password';

  @override
  String get hidePasswordLabel =>
      _translated?.hidePasswordLabel ?? 'Hide password';

  @override
  String get menuBarLabel => _translated?.menuBarLabel ?? 'Menu bar';

  @override
  String get refreshLabel => _translated?.refreshLabel ?? 'Refresh';

  @override
  String get refreshingMessage =>
      _translated?.refreshingMessage ?? 'Refreshing';

  @override
  String get refreshedMessage => _translated?.refreshedMessage ?? 'Refreshed';

  @override
  String get rangeSliderStartLabel =>
      _translated?.rangeSliderStartLabel ?? 'Minimum';

  @override
  String get rangeSliderEndLabel =>
      _translated?.rangeSliderEndLabel ?? 'Maximum';

  @override
  String reorderableListMovedMessage(String label, int position, int count) =>
      _translated?.reorderableListMovedMessage(label, position, count) ??
      'Moved $label to position $position of $count';

  @override
  String get sideSheetBarrierLabel =>
      _translated?.sideSheetBarrierLabel ?? 'Close sheet';

  @override
  String get splitButtonMenuLabel =>
      _translated?.splitButtonMenuLabel ?? 'More options';

  @override
  String get splitViewHandleLabel =>
      _translated?.splitViewHandleLabel ?? 'Resize';

  @override
  String get tagInputDeleteLabel =>
      _translated?.tagInputDeleteLabel ?? 'Remove';

  @override
  String get toasterRegionLabel =>
      _translated?.toasterRegionLabel ?? 'Notifications';

  @override
  String treeLevelHint(int level, int position, int count) =>
      _translated?.treeLevelHint(level, position, count) ??
      'level $level, $position of $count';

  // A shortcut's keys (rawShortcutKeys).

  @override
  String get keyboardKeyAlt => _translated?.keyboardKeyAlt ?? 'Alt';

  @override
  String get keyboardKeyControl => _translated?.keyboardKeyControl ?? 'Ctrl';

  @override
  String get keyboardKeyShift => _translated?.keyboardKeyShift ?? 'Shift';

  @override
  String get keyboardKeyMeta => _translated?.keyboardKeyMeta ?? 'Meta';

  @override
  String get keyboardKeyMetaWindows =>
      _translated?.keyboardKeyMetaWindows ?? 'Win';

  @override
  String get keyboardKeyMetaMacOs =>
      _translated?.keyboardKeyMetaMacOs ?? 'Command';

  @override
  String get keyboardKeyBackspace =>
      _translated?.keyboardKeyBackspace ?? 'Backspace';

  @override
  String get keyboardKeyDelete => _translated?.keyboardKeyDelete ?? 'Del';

  @override
  String get keyboardKeyEnd => _translated?.keyboardKeyEnd ?? 'End';

  @override
  String get keyboardKeyEscape => _translated?.keyboardKeyEscape ?? 'Esc';

  @override
  String get keyboardKeyHome => _translated?.keyboardKeyHome ?? 'Home';

  @override
  String get keyboardKeyInsert => _translated?.keyboardKeyInsert ?? 'Insert';

  @override
  String get keyboardKeyPageDown =>
      _translated?.keyboardKeyPageDown ?? 'PgDown';

  @override
  String get keyboardKeyPageUp => _translated?.keyboardKeyPageUp ?? 'PgUp';

  @override
  String get keyboardKeySpace => _translated?.keyboardKeySpace ?? 'Space';

  @override
  String get keyboardKeyOption => _translated?.keyboardKeyOption ?? 'Option';

  @override
  String get keyboardKeyEnter => _translated?.keyboardKeyEnter ?? 'Enter';

  @override
  String get keyboardKeyTab => _translated?.keyboardKeyTab ?? 'Tab';

  // A search that failed (RawCombobox.errorBuilder).

  @override
  String get searchFailedMessage =>
      _translated?.searchFailedMessage ?? "Couldn't load results";

  // A one-time code field (RawOtpField).

  @override
  String get oneTimeCodeLabel =>
      _translated?.oneTimeCodeLabel ?? 'One-time code';

  // A chart's data table (RawChartTable.slices).

  @override
  String get chartValueHeader => _translated?.chartValueHeader ?? 'Value';

  @override
  String get chartShareHeader => _translated?.chartShareHeader ?? 'Share';

  @override
  String get alertDialogLabel => _translated?.alertDialogLabel ?? 'Alert';

  @override
  String get bottomSheetLabel =>
      _translated?.bottomSheetLabel ?? 'Bottom Sheet';

  @override
  String get dialogLabel => _translated?.dialogLabel ?? 'Dialog';

  @override
  String get drawerLabel => _translated?.drawerLabel ?? 'Navigation menu';

  @override
  String get dragHandleLabel => _translated?.dragHandleLabel ?? 'Drag handle';

  @override
  String tabLabel({required int tabIndex, required int tabCount}) =>
      _translated?.tabLabel(tabIndex: tabIndex, tabCount: tabCount) ??
      'Tab $tabIndex of $tabCount';

  // The data the numbers, dates and times read: English's here, a
  // translation's own in _TranslatedDesignLocalizations.
  RawLocaleData get _valueData =>
      _translated?._valueData ?? rawLocaleData['en']!;

  decimal.DecimalSymbols get _symbols => decimal.DecimalSymbols.of(_valueData);

  String _pattern(String pattern, DateTime when) => formatPattern(
    pattern,
    when,
    data: _valueData,
    am: anteMeridiemAbbreviation,
    pm: postMeridiemAbbreviation,
  );

  @override
  String get anteMeridiemAbbreviation =>
      _translated?.anteMeridiemAbbreviation ?? 'AM';

  @override
  String get postMeridiemAbbreviation =>
      _translated?.postMeridiemAbbreviation ?? 'PM';

  @override
  String get timePickerHourLabel => _translated?.timePickerHourLabel ?? 'Hour';

  @override
  String get timePickerMinuteLabel =>
      _translated?.timePickerMinuteLabel ?? 'Minute';

  /// The title of a date picker ("Select date").
  String get datePickerHelpText =>
      _translated?.datePickerHelpText ?? 'Select date';

  /// The title of a time picker ("Select time").
  String get timePickerDialHelpText =>
      _translated?.timePickerDialHelpText ?? 'Select time';

  /// Says that a chat message is being sent ("Sending").
  String get chatMessageSendingLabel =>
      _translated?.chatMessageSendingLabel ?? 'Sending';

  /// Says that a chat message was sent ("Sent").
  String get chatMessageSentLabel =>
      _translated?.chatMessageSentLabel ?? 'Sent';

  /// Says that a chat message was delivered ("Delivered").
  String get chatMessageDeliveredLabel =>
      _translated?.chatMessageDeliveredLabel ?? 'Delivered';

  /// Says that a chat message was read ("Read").
  String get chatMessageReadLabel =>
      _translated?.chatMessageReadLabel ?? 'Read';

  /// Says that a chat message couldn't be sent ("Not sent").
  String get chatMessageFailedLabel =>
      _translated?.chatMessageFailedLabel ?? 'Not sent';

  /// The sender of the user's own chat messages ("You").
  String get chatMessageFromYouLabel =>
      _translated?.chatMessageFromYouLabel ?? 'You';

  /// Says that a number went up by [change], which is already formatted ("up
  /// 12%").
  String statIncreaseLabel(String change) =>
      _translated?.statIncreaseLabel(change) ?? 'up $change';

  /// Says that a number went down by [change], which is already formatted
  /// ("down 3%").
  String statDecreaseLabel(String change) =>
      _translated?.statDecreaseLabel(change) ?? 'down $change';

  /// Says that a number didn't change ("no change").
  String get statNoChangeLabel => _translated?.statNoChangeLabel ?? 'no change';

  /// The step of a tour ("Step 2 of 5").
  String tourStepLabel(int step, int count) =>
      _translated?.tourStepLabel(step, count) ??
      'Step ${formatDecimal(step)} of ${formatDecimal(count)}';

  /// The label of a tour's button to the next step ("Next").
  String get tourNextButtonLabel => _translated?.tourNextButtonLabel ?? 'Next';

  /// The label of the button that ends a tour ("Skip").
  String get tourSkipButtonLabel => _translated?.tourSkipButtonLabel ?? 'Skip';

  /// Writes the size of a file in the app's language ("240 kB", or "1.5 MB"
  /// with one decimal below 10). A kB has 1000 bytes, or 1024 if [binary] is
  /// true.
  String formatFileSize(int bytes, {bool binary = false}) {
    final (:size, :unit) = _fileSize(bytes, binary: binary);
    return _fileSizeIn(unit, formatDecimal(size));
  }

  // [size], already written in the reader's digits, in [unit]: 0 for bytes,
  // 1 for kilobytes, up to 4 for terabytes.
  String _fileSizeIn(int unit, String size) =>
      _translated?._fileSizeIn(unit, size) ??
      '$size ${const ['B', 'kB', 'MB', 'GB', 'TB'][unit]}';

  @override
  String get dateFieldYearLabel => _translated?.dateFieldYearLabel ?? 'Year';

  @override
  String get dateFieldMonthLabel => _translated?.dateFieldMonthLabel ?? 'Month';

  @override
  String get dateFieldDayLabel => _translated?.dateFieldDayLabel ?? 'Day';

  @override
  String get timeFieldSecondLabel =>
      _translated?.timeFieldSecondLabel ?? 'Second';

  @override
  String get timeFieldDayPeriodLabel =>
      _translated?.timeFieldDayPeriodLabel ?? 'AM/PM';

  @override
  String get dateFieldYearPlaceholder =>
      _translated?.dateFieldYearPlaceholder ?? 'yyyy';

  @override
  String get dateFieldMonthPlaceholder =>
      _translated?.dateFieldMonthPlaceholder ?? 'mm';

  @override
  String get dateFieldDayPlaceholder =>
      _translated?.dateFieldDayPlaceholder ?? 'dd';

  @override
  String get dateOutOfRangeLabel =>
      _translated?.dateOutOfRangeLabel ?? 'Out of range.';

  @override
  String get emptyValueLabel => _translated?.emptyValueLabel ?? 'Empty';

  @override
  String get errorLabel => _translated?.errorLabel ?? 'Error';

  @override
  String get ratingLabel => _translated?.ratingLabel ?? 'Rating';

  @override
  String ratingValueLabel(double value, int count) =>
      _translated?.ratingValueLabel(value, count) ??
      '${formatDecimal(value)} of ${formatDecimal(count)}';

  @override
  String chartSeriesCountLabel(int count) =>
      _translated?.chartSeriesCountLabel(count) ??
      '${formatDecimal(count)} series';

  @override
  String chartPointCountLabel(int count) =>
      _translated?.chartPointCountLabel(count) ??
      '${formatDecimal(count)} ${count == 1 ? 'point' : 'points'}';

  @override
  String chartSliceCountLabel(int count) =>
      _translated?.chartSliceCountLabel(count) ??
      '${formatDecimal(count)} ${count == 1 ? 'slice' : 'slices'}';

  @override
  String chartRangeLabel(String from, String to) =>
      _translated?.chartRangeLabel(from, to) ?? '$from to $to';

  @override
  String chartExtremesLabel(String lowest, String highest) =>
      _translated?.chartExtremesLabel(lowest, highest) ??
      'lowest $lowest, highest $highest';

  @override
  String chartPointLabel(String x, String series, String y) =>
      _translated?.chartPointLabel(x, series, y) ?? '$x, $series: $y';

  @override
  String get chartShowTableLabel =>
      _translated?.chartShowTableLabel ?? 'Show data table';

  @override
  String get listSeparator => _translated?.listSeparator ?? ', ';

  @override
  String formatDecimal(num value, {int? fractionDigits}) =>
      decimal.formatDecimal(value, _symbols, fractionDigits: fractionDigits);

  @override
  String formatFigure(num value, {int? fractionDigits}) => formatDecimal(
    value,
    fractionDigits: fractionDigits,
  ).replaceFirst('-', '−');

  @override
  double? parseDecimal(String text) => decimal.parseDecimal(text, _symbols);

  @override
  String formatPercent(double fraction, {int fractionDigits = 0}) =>
      decimal.formatPercent(fraction, _symbols, fractionDigits: fractionDigits);

  @override
  String formatMoney(RawMoney money) =>
      writeMoney(money, _moneyFormat, _symbols);

  MoneyFormat get _moneyFormat {
    final data = _valueData;
    final language = rawLocaleData.entries
        .firstWhere((entry) => identical(entry.value, data))
        .key;
    return moneyFormats[language]!;
  }

  @override
  String formatYear(DateTime date) => _pattern(_valueData.year, date);

  @override
  String formatShortMonth(DateTime date) =>
      _pattern(_valueData.shortMonth, date);

  @override
  String formatMonth(DateTime date) => _pattern('LLLL', date);

  @override
  String formatShortMonthDay(DateTime date) =>
      _pattern(_valueData.monthDay, date);

  @override
  String formatMonthRange(DateTime start, DateTime end) =>
      _translated?.formatMonthRange(start, end) ??
      _monthRange(start, end, _valueData.monthYear, _pattern);

  @override
  String formatTimeOfDay(
    RawTimeOfDay time, {
    bool alwaysUse24HourFormat = false,
    bool showSeconds = false,
  }) => _pattern(
    timeFieldPattern(
      alwaysUse24HourFormat: alwaysUse24HourFormat,
      showSeconds: showSeconds,
    ),
    DateTime(2000, 1, 1, time.hour, time.minute, time.second),
  );

  @override
  String get dateFieldPattern => _valueData.shortDate;

  @override
  String timeFieldPattern({
    bool alwaysUse24HourFormat = false,
    bool showSeconds = false,
  }) {
    final data = _valueData;
    return switch ((alwaysUse24HourFormat, showSeconds)) {
      (true, true) => data.time24WithSeconds,
      (true, false) => data.time24,
      (false, true) => data.timeWithSeconds,
      (false, false) => data.time,
    };
  }
}

/// Writes the hour and the minute of a time in the app's language, each by
/// itself, for a time picker.
///
/// For the whole time, use [RawWidgetsLocalizations.formatTimeOfDay].
///
/// ```dart
/// Text(
///   RawWidgetsLocalizations.of(context)
///       .formatMinute(const RawTimeOfDay(hour: 9, minute: 5)),
/// )
/// ```
///
/// {@category Localization}
extension RawTimeFormatting on RawWidgetsLocalizations {
  /// Writes the hour: 1 to 12 on a 12-hour clock, 0 to 23 on a 24-hour clock.
  /// It has two digits where the language writes "09".
  String formatHour(RawTimeOfDay time, {bool alwaysUse24HourFormat = false}) {
    final hour = parsePattern(
      timeFieldPattern(alwaysUse24HourFormat: alwaysUse24HourFormat),
    ).where((part) => part.type == RawDateSegmentType.hour).firstOrNull;
    final value = switch (hour?.letter) {
      'h' => time.hourOfPeriod,
      'K' => time.hour % 12,
      'k' => time.hour == 0 ? 24 : time.hour,
      _ => time.hour,
    };
    return digitsFrom(
      formatDecimal(0),
      value,
      width: (hour?.width ?? 1) >= 2 ? 2 : 1,
    );
  }

  /// Writes the minute with two digits ("05").
  String formatMinute(RawTimeOfDay time) =>
      digitsFrom(formatDecimal(0), time.minute, width: 2);
}

/// The titles of date and time pickers, for any [RawWidgetsLocalizations].
///
/// To change them, override them in a subclass of
/// [DefaultRawWidgetsLocalizations]. For a class that doesn't extend it they
/// are in English.
///
/// ```dart
/// Text(RawWidgetsLocalizations.of(context).datePickerHelpText)
/// ```
///
/// {@category Localization}
extension RawPickerWords on RawWidgetsLocalizations {
  /// The title of a date picker ("Select date").
  String get datePickerHelpText => switch (this) {
    final DefaultRawWidgetsLocalizations words => words.datePickerHelpText,
    _ => const DefaultRawWidgetsLocalizations().datePickerHelpText,
  };

  /// The title of a time picker ("Select time").
  String get timePickerDialHelpText => switch (this) {
    final DefaultRawWidgetsLocalizations words => words.timePickerDialHelpText,
    _ => const DefaultRawWidgetsLocalizations().timePickerDialHelpText,
  };
}

/// The text for chat messages, stats and tours, for any
/// [RawWidgetsLocalizations].
///
/// To change it, override it in a subclass of [DefaultRawWidgetsLocalizations].
/// For a class that doesn't extend it the text is in English.
///
/// ```dart
/// Text(RawWidgetsLocalizations.of(context).tourStepLabel(2, 5))
/// ```
///
/// {@category Localization}
extension RawPartWords on RawWidgetsLocalizations {
  DefaultRawWidgetsLocalizations get _words => switch (this) {
    final DefaultRawWidgetsLocalizations words => words,
    _ => const DefaultRawWidgetsLocalizations(),
  };

  /// Says that a chat message is being sent ("Sending").
  String get chatMessageSendingLabel => _words.chatMessageSendingLabel;

  /// Says that a chat message was sent ("Sent").
  String get chatMessageSentLabel => _words.chatMessageSentLabel;

  /// Says that a chat message was delivered ("Delivered").
  String get chatMessageDeliveredLabel => _words.chatMessageDeliveredLabel;

  /// Says that a chat message was read ("Read").
  String get chatMessageReadLabel => _words.chatMessageReadLabel;

  /// Says that a chat message couldn't be sent ("Not sent").
  String get chatMessageFailedLabel => _words.chatMessageFailedLabel;

  /// The sender of the user's own chat messages ("You").
  String get chatMessageFromYouLabel => _words.chatMessageFromYouLabel;

  /// Says that a number went up by [change], which is already formatted ("up
  /// 12%").
  String statIncreaseLabel(String change) => _words.statIncreaseLabel(change);

  /// Says that a number went down by [change], which is already formatted
  /// ("down 3%").
  String statDecreaseLabel(String change) => _words.statDecreaseLabel(change);

  /// Says that a number didn't change ("no change").
  String get statNoChangeLabel => _words.statNoChangeLabel;

  /// The step of a tour ("Step 2 of 5").
  String tourStepLabel(int step, int count) =>
      _words.tourStepLabel(step, count);

  /// The label of a tour's button to the next step ("Next").
  String get tourNextButtonLabel => _words.tourNextButtonLabel;

  /// The label of the button that ends a tour ("Skip").
  String get tourSkipButtonLabel => _words.tourSkipButtonLabel;
}

/// Writes the size of a file, for any [RawWidgetsLocalizations].
///
/// To change it, override it in a subclass of [DefaultRawWidgetsLocalizations].
/// For a class that doesn't extend it the units are in English.
///
/// ```dart
/// Text(RawWidgetsLocalizations.of(context).formatFileSize(1572864))
/// ```
///
/// {@category Localization}
extension RawFileSizeFormatting on RawWidgetsLocalizations {
  /// Writes the size of a file in the app's language ("240 kB", or "1.5 MB"
  /// with one decimal below 10). A kB has 1000 bytes, or 1024 if [binary] is
  /// true.
  String formatFileSize(int bytes, {bool binary = false}) {
    if (this case final DefaultRawWidgetsLocalizations words) {
      return words.formatFileSize(bytes, binary: binary);
    }
    final (:size, :unit) = _fileSize(bytes, binary: binary);
    return const DefaultRawWidgetsLocalizations()._fileSizeIn(
      unit,
      formatDecimal(size),
    );
  }
}

// [bytes] in the largest unit it fills, of 1000 bytes or, when [binary], 1024:
// unit 0 for bytes up to 4 for terabytes. One decimal below 10, whole from 10;
// a size that rounds up to a whole next unit takes it (999.6 kB is 1 MB).
({num size, int unit}) _fileSize(int bytes, {required bool binary}) {
  assert(bytes >= 0, 'A file has no negative size: $bytes');
  final base = binary ? 1024 : 1000;
  var unit = 0;
  var size = bytes.toDouble();
  while (size >= base && unit < 4) {
    size /= base;
    unit++;
  }
  if (unit == 0) return (size: bytes, unit: 0);
  final num shown = size < 10 ? (size * 10).round() / 10 : size.round();
  if (shown >= base && unit < 4) return (size: 1, unit: unit + 1);
  return (size: shown, unit: unit);
}

// Flutter's WidgetsLocalizations in ui_core's languages: flutter_localizations'
// words (internal/flutter_widgets_words.dart), found for a locale as its
// GlobalWidgetsLocalizations.delegate finds them.
class _FlutterWidgetsWordsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _FlutterWidgetsWordsDelegate();

  // Filipino's older code, which Locale keeps (it turns iw and in into he and
  // id itself), as ui_core's own words take it.
  static String _language(Locale locale) =>
      locale.languageCode == 'tl' ? 'fil' : locale.languageCode;

  // The words' locale, as getWidgetsTranslation picks it: Chinese by its
  // script, then by Hong Kong's or Taiwan's region; any other language by
  // its region where Flutter words that region apart.
  static String _tag(Locale locale) {
    final language = _language(locale);
    final region = locale.countryCode;
    if (language == 'zh') {
      final traditional = region == 'HK' || region == 'TW';
      return switch (locale.scriptCode) {
        'Hans' => 'zh_Hans',
        'Hant' => traditional ? 'zh_Hant_$region' : 'zh_Hant',
        _ => traditional ? 'zh_Hant_$region' : 'zh',
      };
    }
    final regional = '${language}_$region';
    return flutterWidgetsWords.containsKey(regional) ? regional : language;
  }

  @override
  bool isSupported(Locale locale) =>
      flutterWidgetsWords.containsKey(_language(locale));

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        _FlutterWidgetsWords(_tag(locale)),
      );

  @override
  bool shouldReload(_FlutterWidgetsWordsDelegate old) => false;
}

// One locale's WidgetsLocalizations. It extends Flutter's English, so a word a
// later Flutter adds is English until the tool copies its translations.
class _FlutterWidgetsWords extends DefaultWidgetsLocalizations {
  const _FlutterWidgetsWords(this._tag);

  final String _tag;

  // The word in this locale, else in the locale it words apart from, else in
  // English.
  String? _wordIn(String tag, String name) =>
      flutterWidgetsWords[tag]?[name] ??
      switch (flutterWidgetsParents[tag]) {
        final String parent => _wordIn(parent, name),
        null => null,
      };

  String _word(String name, String english) => _wordIn(_tag, name) ?? english;

  @override
  TextDirection get textDirection =>
      flutterWidgetsRtl.contains(_tag.split('_').first)
      ? TextDirection.rtl
      : TextDirection.ltr;

  @override
  String get reorderItemToStart =>
      _word('reorderItemToStart', super.reorderItemToStart);

  @override
  String get reorderItemToEnd =>
      _word('reorderItemToEnd', super.reorderItemToEnd);

  @override
  String get reorderItemUp => _word('reorderItemUp', super.reorderItemUp);

  @override
  String get reorderItemDown => _word('reorderItemDown', super.reorderItemDown);

  @override
  String get reorderItemLeft => _word('reorderItemLeft', super.reorderItemLeft);

  @override
  String get reorderItemRight =>
      _word('reorderItemRight', super.reorderItemRight);

  @override
  String get searchResultsFound =>
      _word('searchResultsFound', super.searchResultsFound);

  @override
  String get noResultsFound => _word('noResultsFound', super.noResultsFound);

  @override
  String get copyButtonLabel => _word('copyButtonLabel', super.copyButtonLabel);

  @override
  String get cutButtonLabel => _word('cutButtonLabel', super.cutButtonLabel);

  @override
  String get pasteButtonLabel =>
      _word('pasteButtonLabel', super.pasteButtonLabel);

  @override
  String get selectAllButtonLabel =>
      _word('selectAllButtonLabel', super.selectAllButtonLabel);

  @override
  String get lookUpButtonLabel =>
      _word('lookUpButtonLabel', super.lookUpButtonLabel);

  @override
  String get searchWebButtonLabel =>
      _word('searchWebButtonLabel', super.searchWebButtonLabel);

  @override
  String get shareButtonLabel =>
      _word('shareButtonLabel', super.shareButtonLabel);

  @override
  String get radioButtonUnselectedLabel =>
      _word('radioButtonUnselectedLabel', super.radioButtonUnselectedLabel);
}

class _RawLocalizationsDelegate
    extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _RawLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<RawWidgetsLocalizations>(
        RawWidgetsLocalizations.forLocale(locale),
      );

  @override
  bool shouldReload(_RawLocalizationsDelegate old) => false;

  @override
  String toString() => 'RawWidgetsLocalizations.delegate(30 locales)';
}

/// A design system's own texts in the app's language, for those that
/// [RawWidgetsLocalizations] doesn't have.
///
/// It picks the language as [RawWidgetsLocalizations.delegate] does, from the
/// same 30 or fewer. Where those texts are in English ([isEnglish]), these are
/// too, so that a page isn't in two languages.
///
/// ```dart
/// Text(
///   RawTranslations.of(context, const {
///     'de': {'week': 'Woche {week}'},
///     'ja': {'week': '第 {week} 週'},
///   }).text('week', 'Week 3', {'week': '3'}),
/// )
/// ```
///
/// {@category Localization}
class RawTranslations {
  const RawTranslations._(this._texts, {required this.isEnglish});

  /// The texts for the language at [context], from [languages] by language code
  /// ('de'). 'zh_TW' is Traditional Chinese.
  factory RawTranslations.of(
    BuildContext context,
    Map<String, Map<String, String>> languages,
  ) {
    final words = Localizations.of<RawWidgetsLocalizations>(
      context,
      RawWidgetsLocalizations,
    );
    return RawTranslations._beside(
      words,
      Localizations.maybeLocaleOf(context),
      languages,
    );
  }

  /// The texts for [locale], as [RawWidgetsLocalizations.forLocale] picks them.
  factory RawTranslations.forLocale(
    Locale locale,
    Map<String, Map<String, String>> languages,
  ) => RawTranslations._beside(
    RawWidgetsLocalizations.forLocale(locale),
    locale,
    languages,
  );

  factory RawTranslations._beside(
    RawWidgetsLocalizations? words,
    Locale? locale,
    Map<String, Map<String, String>> languages,
  ) =>
      locale == null ||
          locale.languageCode == 'en' ||
          words == null ||
          words is DefaultRawWidgetsLocalizations && words._isEnglish
      ? const RawTranslations._(null, isEnglish: true)
      : RawTranslations._(
          languages[RawWidgetsLocalizations._key(locale)],
          isEnglish: false,
        );

  final Map<String, String>? _texts;

  /// Whether [RawWidgetsLocalizations] is in English: the app is, or it has no
  /// delegate for its language.
  final bool isEnglish;

  /// The text called [name], or [english] if the language has none.
  ///
  /// [values] replace the placeholders in it: `{'week': '3'}` stands for
  /// `{week}`. A name in Latin letters keeps its place in an Arabic sentence.
  String text(
    String name,
    String english, [
    Map<String, String> values = const {},
  ]) {
    final template = _texts?[name];
    if (template == null) return english;
    return fillTemplate(template, (name) => values[name]);
  }
}

// One locale's words from its table (rawLocaleData), English for a word
// the table lacks.
class _TranslatedDesignLocalizations extends DefaultRawWidgetsLocalizations {
  const _TranslatedDesignLocalizations(this._data);

  const _TranslatedDesignLocalizations._onApple(this._data, bool apple)
    : super._on(apple);

  @override
  RawWidgetsLocalizations _on(bool apple) =>
      _TranslatedDesignLocalizations._onApple(_data, apple);

  final RawLocaleData _data;

  String _word(String key, String english) => _data.words[key] ?? english;

  // A text selection menu's word: Cupertino's on iOS and macOS where it
  // differs from Material's.
  String _menuWord(String key, String english) =>
      (_menuApple ? _data.appleWords[key] : null) ?? _word(key, english);

  // [template] with each {name} replaced: a number in the locale's digits, a
  // name apart from a sentence that runs the other way.
  String _fill(String template, Map<String, Object> values) => fillTemplate(
    template,
    (name) => switch (values[name]) {
      final int n => _digits(n),
      final value => value?.toString(),
    },
  );

  String _message(String key, String english, Map<String, Object> values) {
    final template = _data.words[key];
    return template == null ? english : _fill(template, values);
  }

  // A counted message: the form for exactly [count], else its plural
  // category's, else the other form.
  String _plural(String key, int count, String english) {
    final forms = _data.plurals[key];
    if (forms == null) return english;
    final form =
        forms['=$count'] ??
        forms[pluralCategory(_data.plural, count)] ??
        forms['other']!;
    return _fill(form, {'count': count});
  }

  String _digits(int n) {
    final zero = _data.zeroDigit;
    if (zero == null) return '$n';
    final base = zero.codeUnitAt(0);
    return String.fromCharCodes(
      '$n'.codeUnits.map((c) => c >= 0x30 && c <= 0x39 ? base + c - 0x30 : c),
    );
  }

  String _padded(int n) => n < 10 ? _digits(0) + _digits(n) : _digits(n);

  // [date] in a CLDR [pattern]: the fields the locales' full-date and
  // month-and-year patterns use (y, M, L, d, E, c, G), quoted text as is.
  String _formatDate(String pattern, DateTime date) {
    final out = StringBuffer();
    var i = 0;
    while (i < pattern.length) {
      final c = pattern[i];
      if (c == "'") {
        if (i + 1 < pattern.length && pattern[i + 1] == "'") {
          out.write("'");
          i += 2;
          continue;
        }
        final end = pattern.indexOf("'", i + 1);
        out.write(pattern.substring(i + 1, end < 0 ? pattern.length : end));
        i = end < 0 ? pattern.length : end + 1;
        continue;
      }
      var j = i;
      while (j < pattern.length && pattern[j] == c) {
        j++;
      }
      final n = j - i;
      final month = date.month - 1;
      final day = date.weekday % 7;
      out.write(switch (c) {
        'y' => n == 2 ? _padded(date.year % 100) : _digits(date.year),
        'M' when n >= 4 => _data.months[month],
        'M' when n == 3 => _data.shortMonths[month],
        'L' when n >= 4 => _data.standaloneMonths[month],
        'L' when n == 3 => _data.standaloneShortMonths[month],
        'M' || 'L' => n == 2 ? _padded(date.month) : _digits(date.month),
        'd' => n == 2 ? _padded(date.day) : _digits(date.day),
        'E' => n >= 4 ? _data.weekdays[day] : _data.shortWeekdays[day],
        'c' =>
          n >= 4
              ? _data.standaloneWeekdays[day]
              : _data.standaloneShortWeekdays[day],
        'G' => _data.eras[date.year > 0 ? 1 : 0],
        _ => pattern.substring(i, j),
      });
      i = j;
    }
    return out.toString();
  }

  @override
  String get cancelButtonLabel =>
      _word('cancelButtonLabel', super.cancelButtonLabel);

  @override
  String get okButtonLabel => _word('okButtonLabel', super.okButtonLabel);

  @override
  String get closeButtonLabel =>
      _word('closeButtonLabel', super.closeButtonLabel);

  @override
  String get clearButtonTooltip =>
      _word('clearButtonTooltip', super.clearButtonTooltip);

  @override
  String get backButtonTooltip =>
      _word('backButtonTooltip', super.backButtonTooltip);

  @override
  String get deleteButtonTooltip =>
      _word('deleteButtonTooltip', super.deleteButtonTooltip);

  @override
  String get moreButtonTooltip =>
      _word('moreButtonTooltip', super.moreButtonTooltip);

  @override
  String get showMenuTooltip => _word('showMenuTooltip', super.showMenuTooltip);

  @override
  String showMenuForLabel(String name) => _message(
    'showMenuForLabel',
    super.showMenuForLabel(name),
    {'name': name},
  );

  @override
  String get searchFieldLabel =>
      _word('searchFieldLabel', super.searchFieldLabel);

  @override
  String get modalBarrierDismissLabel =>
      _word('modalBarrierDismissLabel', super.modalBarrierDismissLabel);

  @override
  String get currentDateLabel =>
      _word('currentDateLabel', super.currentDateLabel);

  @override
  String get previousMonthTooltip =>
      _word('previousMonthTooltip', super.previousMonthTooltip);

  @override
  String get nextMonthTooltip =>
      _word('nextMonthTooltip', super.nextMonthTooltip);

  @override
  String get previousPageTooltip =>
      _word('previousPageTooltip', super.previousPageTooltip);

  @override
  String get nextPageTooltip => _word('nextPageTooltip', super.nextPageTooltip);

  @override
  String get collapsedIconTapHint =>
      _word('collapsedIconTapHint', super.collapsedIconTapHint);

  @override
  String get expandedIconTapHint =>
      _word('expandedIconTapHint', super.expandedIconTapHint);

  @override
  String get showMoreLabel => _word('showMoreLabel', super.showMoreLabel);

  @override
  String get showLessLabel => _word('showLessLabel', super.showLessLabel);

  @override
  String get selectedLabel => _word('selectedLabel', super.selectedLabel);

  @override
  String get loadingLabel => _word('loadingLabel', super.loadingLabel);

  @override
  String get noResultsLabel => _word('noResultsLabel', super.noResultsLabel);

  @override
  String get retryButtonLabel =>
      _word('retryButtonLabel', super.retryButtonLabel);

  @override
  String get doneButtonLabel => _word('doneButtonLabel', super.doneButtonLabel);

  @override
  String get confirmButtonLabel =>
      _word('confirmButtonLabel', super.confirmButtonLabel);

  @override
  String selectedRowCountTitle(int count) => _plural(
    'selectedRowCountTitle',
    count,
    super.selectedRowCountTitle(count),
  );

  @override
  String positionLabel(int position, int count) => _message(
    'positionLabel',
    super.positionLabel(position, count),
    {'position': position, 'count': count},
  );

  @override
  String get carouselLabel => _word('carouselLabel', super.carouselLabel);

  @override
  String carouselSlideLabel(int index, int count) => _message(
    'carouselSlideLabel',
    super.carouselSlideLabel(index, count),
    {'slide': index + 1, 'count': count},
  );

  @override
  String get colorAreaLabel => _word('colorAreaLabel', super.colorAreaLabel);

  @override
  String colorChannelLabel(RawColorChannel channel) => _word(switch (channel) {
    RawColorChannel.hue => 'colorChannelHue',
    RawColorChannel.saturation => 'colorChannelSaturation',
    RawColorChannel.brightness => 'colorChannelBrightness',
    RawColorChannel.alpha => 'colorChannelAlpha',
  }, super.colorChannelLabel(channel));

  @override
  String get commandPaletteLabel =>
      _word('commandPaletteLabel', super.commandPaletteLabel);

  @override
  String get commandPaletteBarrierLabel =>
      _word('commandPaletteBarrierLabel', super.commandPaletteBarrierLabel);

  @override
  String commandPaletteResultsMessage(int count) => _plural(
    'commandPaletteResultsMessage',
    count,
    super.commandPaletteResultsMessage(count),
  );

  @override
  String dataTableSortedHint(RawSortDirection direction) => _word(
    direction == RawSortDirection.ascending
        ? 'sortedAscendingHint'
        : 'sortedDescendingHint',
    super.dataTableSortedHint(direction),
  );

  @override
  String formatFullDate(DateTime date) => _formatDate(_data.fullDate, date);

  @override
  String formatMonthYear(DateTime date) => _formatDate(_data.monthYear, date);

  @override
  String formatMonthRange(DateTime start, DateTime end) =>
      _monthRange(start, end, _data.monthYear, _formatDate);

  @override
  String formatMediumDate(DateTime date) => _formatDate(_data.mediumDate, date);

  @override
  String formatShortWeekday(int weekday) => _data.calendarWeekdays[weekday % 7];

  @override
  int get firstDayOfWeek => _data.firstDayOfWeek;

  @override
  String get requiredHint => _word('requiredHint', super.requiredHint);

  @override
  String get cutButtonLabel =>
      _menuWord('cutButtonLabel', super.cutButtonLabel);

  @override
  String get copyButtonLabel =>
      _menuWord('copyButtonLabel', super.copyButtonLabel);

  @override
  String get pasteButtonLabel =>
      _menuWord('pasteButtonLabel', super.pasteButtonLabel);

  @override
  String get undoButtonLabel => _word('undoButtonLabel', super.undoButtonLabel);

  @override
  String get redoButtonLabel => _word('redoButtonLabel', super.redoButtonLabel);

  @override
  String get selectAllButtonLabel =>
      _menuWord('selectAllButtonLabel', super.selectAllButtonLabel);

  @override
  String get lookUpButtonLabel =>
      _menuWord('lookUpButtonLabel', super.lookUpButtonLabel);

  @override
  String get searchWebButtonLabel =>
      _menuWord('searchWebButtonLabel', super.searchWebButtonLabel);

  @override
  String get shareButtonLabel =>
      _menuWord('shareButtonLabel', super.shareButtonLabel);

  @override
  String get scanTextButtonLabel =>
      _word('scanTextButtonLabel', super.scanTextButtonLabel);

  @override
  String get noSpellCheckReplacementsLabel => _menuWord(
    'noSpellCheckReplacementsLabel',
    super.noSpellCheckReplacementsLabel,
  );

  @override
  String remainingTextFieldCharacterCount(int remaining) => _plural(
    'remainingTextFieldCharacterCount',
    remaining,
    super.remainingTextFieldCharacterCount(remaining),
  );

  @override
  String get closeButtonTooltip =>
      _word('closeButtonTooltip', super.closeButtonTooltip);

  @override
  String get popupMenuLabel => _word('popupMenuLabel', super.popupMenuLabel);

  @override
  String get scrimLabel => _word('scrimLabel', super.scrimLabel);

  @override
  String get dateRangePickerHelpText =>
      _word('dateRangePickerHelpText', super.dateRangePickerHelpText);

  @override
  String get dateRangeStartLabel =>
      _word('dateRangeStartLabel', super.dateRangeStartLabel);

  @override
  String get dateRangeEndLabel =>
      _word('dateRangeEndLabel', super.dateRangeEndLabel);

  @override
  String get invalidDateRangeLabel =>
      _word('invalidDateRangeLabel', super.invalidDateRangeLabel);

  @override
  String get unspecifiedDate => _word('unspecifiedDate', super.unspecifiedDate);

  @override
  String get selectYearSemanticsLabel =>
      _word('selectYearSemanticsLabel', super.selectYearSemanticsLabel);

  @override
  String get calendarModeButtonLabel =>
      _word('calendarModeButtonLabel', super.calendarModeButtonLabel);

  @override
  String get inputDateModeButtonLabel =>
      _word('inputDateModeButtonLabel', super.inputDateModeButtonLabel);

  @override
  String get timePickerInputHelpText =>
      _word('timePickerInputHelpText', super.timePickerInputHelpText);

  @override
  String get timePickerHourModeAnnouncement => _word(
    'timePickerHourModeAnnouncement',
    super.timePickerHourModeAnnouncement,
  );

  @override
  String get timePickerMinuteModeAnnouncement => _word(
    'timePickerMinuteModeAnnouncement',
    super.timePickerMinuteModeAnnouncement,
  );

  @override
  String get dialModeButtonLabel =>
      _word('dialModeButtonLabel', super.dialModeButtonLabel);

  @override
  String get inputTimeModeButtonLabel =>
      _word('inputTimeModeButtonLabel', super.inputTimeModeButtonLabel);

  @override
  String formatNarrowWeekday(int weekday) => _data.narrowWeekdays[weekday % 7];

  @override
  String formatMediumWeekday(int weekday) =>
      _data.standaloneShortWeekdays[weekday % 7];

  @override
  String formatWeekday(int weekday) => _data.standaloneWeekdays[weekday % 7];

  @override
  String formProblemsMessage(int count) =>
      _plural('formProblemsMessage', count, super.formProblemsMessage(count));

  @override
  String get showPasswordLabel =>
      _word('showPasswordLabel', super.showPasswordLabel);

  @override
  String get hidePasswordLabel =>
      _word('hidePasswordLabel', super.hidePasswordLabel);

  @override
  String get menuBarLabel => _word('menuBarLabel', super.menuBarLabel);

  @override
  String get refreshLabel => _word('refreshLabel', super.refreshLabel);

  @override
  String get refreshingMessage =>
      _word('refreshingMessage', super.refreshingMessage);

  @override
  String get refreshedMessage =>
      _word('refreshedMessage', super.refreshedMessage);

  @override
  String get rangeSliderStartLabel =>
      _word('rangeSliderStartLabel', super.rangeSliderStartLabel);

  @override
  String get rangeSliderEndLabel =>
      _word('rangeSliderEndLabel', super.rangeSliderEndLabel);

  @override
  String reorderableListMovedMessage(String label, int position, int count) =>
      _message(
        'reorderableListMovedMessage',
        super.reorderableListMovedMessage(label, position, count),
        {'label': label, 'position': position, 'count': count},
      );

  @override
  String get sideSheetBarrierLabel =>
      _word('sideSheetBarrierLabel', super.sideSheetBarrierLabel);

  @override
  String get splitButtonMenuLabel =>
      _word('splitButtonMenuLabel', super.splitButtonMenuLabel);

  @override
  String get splitViewHandleLabel =>
      _word('splitViewHandleLabel', super.splitViewHandleLabel);

  @override
  String get tagInputDeleteLabel =>
      _word('tagInputDeleteLabel', super.tagInputDeleteLabel);

  @override
  String get toasterRegionLabel =>
      _word('toasterRegionLabel', super.toasterRegionLabel);

  @override
  String treeLevelHint(int level, int position, int count) => _message(
    'treeLevelHint',
    super.treeLevelHint(level, position, count),
    {'level': level, 'position': position, 'count': count},
  );

  // A shortcut's keys (rawShortcutKeys).

  @override
  String get keyboardKeyAlt => _word('keyboardKeyAlt', super.keyboardKeyAlt);

  @override
  String get keyboardKeyControl =>
      _word('keyboardKeyControl', super.keyboardKeyControl);

  @override
  String get keyboardKeyShift =>
      _word('keyboardKeyShift', super.keyboardKeyShift);

  @override
  String get keyboardKeyMeta => _word('keyboardKeyMeta', super.keyboardKeyMeta);

  @override
  String get keyboardKeyMetaWindows =>
      _word('keyboardKeyMetaWindows', super.keyboardKeyMetaWindows);

  @override
  String get keyboardKeyMetaMacOs =>
      _word('keyboardKeyMetaMacOs', super.keyboardKeyMetaMacOs);

  @override
  String get keyboardKeyBackspace =>
      _word('keyboardKeyBackspace', super.keyboardKeyBackspace);

  @override
  String get keyboardKeyDelete =>
      _word('keyboardKeyDelete', super.keyboardKeyDelete);

  @override
  String get keyboardKeyEnd => _word('keyboardKeyEnd', super.keyboardKeyEnd);

  @override
  String get keyboardKeyEscape =>
      _word('keyboardKeyEscape', super.keyboardKeyEscape);

  @override
  String get keyboardKeyHome => _word('keyboardKeyHome', super.keyboardKeyHome);

  @override
  String get keyboardKeyInsert =>
      _word('keyboardKeyInsert', super.keyboardKeyInsert);

  @override
  String get keyboardKeyPageDown =>
      _word('keyboardKeyPageDown', super.keyboardKeyPageDown);

  @override
  String get keyboardKeyPageUp =>
      _word('keyboardKeyPageUp', super.keyboardKeyPageUp);

  @override
  String get keyboardKeySpace =>
      _word('keyboardKeySpace', super.keyboardKeySpace);

  @override
  String get keyboardKeyOption =>
      _word('keyboardKeyOption', super.keyboardKeyOption);

  @override
  String get keyboardKeyEnter =>
      _word('keyboardKeyEnter', super.keyboardKeyEnter);

  @override
  String get keyboardKeyTab => _word('keyboardKeyTab', super.keyboardKeyTab);

  // A search that failed (RawCombobox.errorBuilder).

  @override
  String get searchFailedMessage =>
      _word('searchFailedMessage', super.searchFailedMessage);

  // A one-time code field (RawOtpField).

  @override
  String get oneTimeCodeLabel =>
      _word('oneTimeCodeLabel', super.oneTimeCodeLabel);

  // A chart's data table (RawChartTable.slices).

  @override
  String get chartValueHeader =>
      _word('chartValueHeader', super.chartValueHeader);

  @override
  String get chartShareHeader =>
      _word('chartShareHeader', super.chartShareHeader);

  @override
  String get alertDialogLabel =>
      _word('alertDialogLabel', super.alertDialogLabel);

  @override
  String get bottomSheetLabel =>
      _word('bottomSheetLabel', super.bottomSheetLabel);

  @override
  String get dialogLabel => _word('dialogLabel', super.dialogLabel);

  @override
  String get drawerLabel => _word('drawerLabel', super.drawerLabel);

  @override
  String get dragHandleLabel => _word('dragHandleLabel', super.dragHandleLabel);

  @override
  String tabLabel({required int tabIndex, required int tabCount}) => _message(
    'tabLabel',
    super.tabLabel(tabIndex: tabIndex, tabCount: tabCount),
    {'tabIndex': tabIndex, 'tabCount': tabCount},
  );

  @override
  RawLocaleData get _valueData => _data;

  // A counted value message: as _plural, its count grouped as a number.
  String _countedValue(String key, int count, String english) {
    final forms = _data.plurals[key];
    if (forms == null) return english;
    final form =
        forms['=$count'] ??
        forms[pluralCategory(_data.plural, count)] ??
        forms['other']!;
    return _fill(form, {'count': formatDecimal(count)});
  }

  @override
  String get anteMeridiemAbbreviation =>
      _word('anteMeridiemAbbreviation', super.anteMeridiemAbbreviation);

  @override
  String get postMeridiemAbbreviation =>
      _word('postMeridiemAbbreviation', super.postMeridiemAbbreviation);

  @override
  String get timePickerHourLabel =>
      _word('timePickerHourLabel', super.timePickerHourLabel);

  @override
  String get timePickerMinuteLabel =>
      _word('timePickerMinuteLabel', super.timePickerMinuteLabel);

  @override
  String get datePickerHelpText =>
      _word('datePickerHelpText', super.datePickerHelpText);

  @override
  String get timePickerDialHelpText =>
      _word('timePickerDialHelpText', super.timePickerDialHelpText);

  @override
  String get chatMessageSendingLabel =>
      _word('chatMessageSendingLabel', super.chatMessageSendingLabel);

  @override
  String get chatMessageSentLabel =>
      _word('chatMessageSentLabel', super.chatMessageSentLabel);

  @override
  String get chatMessageDeliveredLabel =>
      _word('chatMessageDeliveredLabel', super.chatMessageDeliveredLabel);

  @override
  String get chatMessageReadLabel =>
      _word('chatMessageReadLabel', super.chatMessageReadLabel);

  @override
  String get chatMessageFailedLabel =>
      _word('chatMessageFailedLabel', super.chatMessageFailedLabel);

  @override
  String get chatMessageFromYouLabel =>
      _word('chatMessageFromYouLabel', super.chatMessageFromYouLabel);

  @override
  String statIncreaseLabel(String change) => _message(
    'statIncreaseLabel',
    super.statIncreaseLabel(change),
    {'change': change},
  );

  @override
  String statDecreaseLabel(String change) => _message(
    'statDecreaseLabel',
    super.statDecreaseLabel(change),
    {'change': change},
  );

  @override
  String get statNoChangeLabel =>
      _word('statNoChangeLabel', super.statNoChangeLabel);

  @override
  String tourStepLabel(int step, int count) => _message(
    'tourStepLabel',
    super.tourStepLabel(step, count),
    {'step': step, 'count': count},
  );

  @override
  String get tourNextButtonLabel =>
      _word('tourNextButtonLabel', super.tourNextButtonLabel);

  @override
  String get tourSkipButtonLabel =>
      _word('tourSkipButtonLabel', super.tourSkipButtonLabel);

  @override
  String _fileSizeIn(int unit, String size) => _message(
    const [
      'fileSizeBytes',
      'fileSizeKilobytes',
      'fileSizeMegabytes',
      'fileSizeGigabytes',
      'fileSizeTerabytes',
    ][unit],
    super._fileSizeIn(unit, size),
    {'size': size},
  );

  @override
  String get dateFieldYearLabel =>
      _word('dateFieldYearLabel', super.dateFieldYearLabel);

  @override
  String get dateFieldMonthLabel =>
      _word('dateFieldMonthLabel', super.dateFieldMonthLabel);

  @override
  String get dateFieldDayLabel =>
      _word('dateFieldDayLabel', super.dateFieldDayLabel);

  @override
  String get timeFieldSecondLabel =>
      _word('timeFieldSecondLabel', super.timeFieldSecondLabel);

  @override
  String get timeFieldDayPeriodLabel =>
      _word('timeFieldDayPeriodLabel', super.timeFieldDayPeriodLabel);

  @override
  String get dateFieldYearPlaceholder =>
      _word('dateFieldYearPlaceholder', super.dateFieldYearPlaceholder);

  @override
  String get dateFieldMonthPlaceholder =>
      _word('dateFieldMonthPlaceholder', super.dateFieldMonthPlaceholder);

  @override
  String get dateFieldDayPlaceholder =>
      _word('dateFieldDayPlaceholder', super.dateFieldDayPlaceholder);

  @override
  String get dateOutOfRangeLabel =>
      _word('dateOutOfRangeLabel', super.dateOutOfRangeLabel);

  @override
  String get emptyValueLabel => _word('emptyValueLabel', super.emptyValueLabel);

  @override
  String get errorLabel => _word('errorLabel', super.errorLabel);

  @override
  String get ratingLabel => _word('ratingLabel', super.ratingLabel);

  @override
  String ratingValueLabel(double value, int count) => _message(
    'ratingValueLabel',
    super.ratingValueLabel(value, count),
    {'value': formatDecimal(value), 'count': formatDecimal(count)},
  );

  @override
  String chartSeriesCountLabel(int count) => _countedValue(
    'chartSeriesCountLabel',
    count,
    super.chartSeriesCountLabel(count),
  );

  @override
  String chartPointCountLabel(int count) => _countedValue(
    'chartPointCountLabel',
    count,
    super.chartPointCountLabel(count),
  );

  @override
  String chartSliceCountLabel(int count) => _countedValue(
    'chartSliceCountLabel',
    count,
    super.chartSliceCountLabel(count),
  );

  @override
  String chartRangeLabel(String from, String to) => _message(
    'chartRangeLabel',
    super.chartRangeLabel(from, to),
    {'from': from, 'to': to},
  );

  @override
  String chartExtremesLabel(String lowest, String highest) => _message(
    'chartExtremesLabel',
    super.chartExtremesLabel(lowest, highest),
    {'lowest': lowest, 'highest': highest},
  );

  @override
  String chartPointLabel(String x, String series, String y) => _message(
    'chartPointLabel',
    super.chartPointLabel(x, series, y),
    {'x': x, 'series': series, 'y': y},
  );

  @override
  String get chartShowTableLabel =>
      _word('chartShowTableLabel', super.chartShowTableLabel);

  @override
  String get listSeparator => _word('listSeparator', super.listSeparator);

  @override
  String workStateLabel(RawWorkState state) => _word(switch (state) {
    RawWorkState.waiting => 'workWaitingLabel',
    RawWorkState.working => 'workWorkingLabel',
    RawWorkState.needsYou => 'workNeedsYouLabel',
    RawWorkState.paused => 'workPausedLabel',
    RawWorkState.done => 'workDoneLabel',
    RawWorkState.failed => 'workFailedLabel',
  }, super.workStateLabel(state));

  @override
  String get followEndLabel => _word('followEndLabel', super.followEndLabel);

  @override
  String get showSidebarTooltip =>
      _word('showSidebarTooltip', super.showSidebarTooltip);

  @override
  String get hideSidebarTooltip =>
      _word('hideSidebarTooltip', super.hideSidebarTooltip);

  @override
  String newCountLabel(int count) =>
      _countedValue('newCountLabel', count, super.newCountLabel(count));

  @override
  String nightCountLabel(int count) =>
      _countedValue('nightCountLabel', count, super.nightCountLabel(count));

  @override
  String dayCountLabel(int count) =>
      _countedValue('dayCountLabel', count, super.dayCountLabel(count));

  @override
  String moreCountLabel(int count) =>
      _countedValue('moreCountLabel', count, super.moreCountLabel(count));

  @override
  String eventCountLabel(int count) =>
      _countedValue('eventCountLabel', count, super.eventCountLabel(count));

  @override
  String rowCountLabel(int count) =>
      _countedValue('rowCountLabel', count, super.rowCountLabel(count));

  @override
  String rowLimitLabel(int count) => _message(
    'rowLimitLabel',
    super.rowLimitLabel(count),
    {'rows': rowCountLabel(count)},
  );

  @override
  String get saveFailedMessage =>
      _word('saveFailedMessage', super.saveFailedMessage);

  @override
  String valuesLeftOutLabel(int count) => _countedValue(
    'valuesLeftOutLabel',
    count,
    super.valuesLeftOutLabel(count),
  );

  @override
  String get editButtonLabel => _word('editButtonLabel', super.editButtonLabel);

  @override
  String get expandedLabel => _word('expandedLabel', super.expandedLabel);

  @override
  String get collapsedLabel => _word('collapsedLabel', super.collapsedLabel);

  @override
  String relativeDayLabel(int days) => _countedValue(
    days < 0 ? 'relativeDaysAgo' : 'relativeDaysAhead',
    days.abs(),
    super.relativeDayLabel(days),
  );

  @override
  String get copiedLabel => _word('copiedLabel', super.copiedLabel);

  @override
  String get codeLineAddedLabel =>
      _word('codeLineAddedLabel', super.codeLineAddedLabel);

  @override
  String get codeLineRemovedLabel =>
      _word('codeLineRemovedLabel', super.codeLineRemovedLabel);

  @override
  String get voiceMessageLabel =>
      _word('voiceMessageLabel', super.voiceMessageLabel);

  @override
  String get recordingLabel => _word('recordingLabel', super.recordingLabel);

  @override
  String playbackPositionLabel(Duration position, Duration duration) =>
      _message(
        'playbackPositionLabel',
        super.playbackPositionLabel(position, duration),
        {
          'elapsed': formatPlaybackTime(position),
          'duration': formatPlaybackTime(duration),
        },
      );

  @override
  String timeLeftLabel(Duration time) => _message(
    'timeLeftLabel',
    super.timeLeftLabel(time),
    {'time': formatPlaybackTime(time)},
  );

  @override
  String secondCountLabel(int count) =>
      _countedValue('secondCountLabel', count, super.secondCountLabel(count));

  @override
  String get keepHoldingLabel =>
      _word('keepHoldingLabel', super.keepHoldingLabel);

  @override
  String pressToConfirmLabel(String key) => _message(
    'pressToConfirmLabel',
    super.pressToConfirmLabel(key),
    {'key': key},
  );

  @override
  String get previousImageTooltip =>
      _word('previousImageTooltip', super.previousImageTooltip);

  @override
  String get nextImageTooltip =>
      _word('nextImageTooltip', super.nextImageTooltip);

  @override
  String get zoomInTooltip => _word('zoomInTooltip', super.zoomInTooltip);

  @override
  String get zoomOutTooltip => _word('zoomOutTooltip', super.zoomOutTooltip);

  @override
  String get cropImageLabel => _word('cropImageLabel', super.cropImageLabel);

  @override
  String get turnLeftTooltip => _word('turnLeftTooltip', super.turnLeftTooltip);

  @override
  String get turnRightTooltip =>
      _word('turnRightTooltip', super.turnRightTooltip);

  @override
  String get mirrorTooltip => _word('mirrorTooltip', super.mirrorTooltip);

  @override
  String get straightenLabel => _word('straightenLabel', super.straightenLabel);

  @override
  String get freeShapeLabel => _word('freeShapeLabel', super.freeShapeLabel);

  @override
  String get squareShapeLabel =>
      _word('squareShapeLabel', super.squareShapeLabel);

  @override
  String get circleShapeLabel =>
      _word('circleShapeLabel', super.circleShapeLabel);

  @override
  String get leftEdgeLabel => _word('leftEdgeLabel', super.leftEdgeLabel);

  @override
  String get topEdgeLabel => _word('topEdgeLabel', super.topEdgeLabel);

  @override
  String get rightEdgeLabel => _word('rightEdgeLabel', super.rightEdgeLabel);

  @override
  String get bottomEdgeLabel => _word('bottomEdgeLabel', super.bottomEdgeLabel);

  @override
  String get horizontalPositionLabel =>
      _word('horizontalPositionLabel', super.horizontalPositionLabel);

  @override
  String get verticalPositionLabel =>
      _word('verticalPositionLabel', super.verticalPositionLabel);

  @override
  String get zoomLabel => _word('zoomLabel', super.zoomLabel);

  @override
  String get resetButtonLabel =>
      _word('resetButtonLabel', super.resetButtonLabel);

  @override
  String get tableColumnWiderLabel =>
      _word('tableColumnWiderLabel', super.tableColumnWiderLabel);

  @override
  String get tableColumnNarrowerLabel =>
      _word('tableColumnNarrowerLabel', super.tableColumnNarrowerLabel);

  @override
  String tableMenuHideLabel(String column) => _message(
    'tableMenuHideLabel',
    super.tableMenuHideLabel(column),
    {'column': column},
  );

  @override
  String get tableMenuShowAllLabel =>
      _menuWord('tableMenuShowAllLabel', super.tableMenuShowAllLabel);

  @override
  String get tableMenuLabel => _word('tableMenuLabel', super.tableMenuLabel);

  @override
  String get tableColumnHideLabel =>
      _word('tableColumnHideLabel', super.tableColumnHideLabel);

  @override
  String get tableColumnsChooseLabel =>
      _word('tableColumnsChooseLabel', super.tableColumnsChooseLabel);

  @override
  String tableColumnHiddenMessage(String column) => _message(
    'tableColumnHiddenMessage',
    super.tableColumnHiddenMessage(column),
    {'column': column},
  );

  @override
  String tableColumnShownMessage(String column) => _message(
    'tableColumnShownMessage',
    super.tableColumnShownMessage(column),
    {'column': column},
  );

  @override
  String get imageErrorLabel => _word('imageErrorLabel', super.imageErrorLabel);

  @override
  String get boardPickUpLabel =>
      _word('boardPickUpLabel', super.boardPickUpLabel);

  @override
  String get dragStartLabel => _word('dragStartLabel', super.dragStartLabel);

  @override
  String get dragEndLabel => _word('dragEndLabel', super.dragEndLabel);

  @override
  String dockLeftOfLabel(String panel) => _message(
    'dockLeftOfLabel',
    super.dockLeftOfLabel(panel),
    {'panel': panel},
  );

  @override
  String dockRightOfLabel(String panel) => _message(
    'dockRightOfLabel',
    super.dockRightOfLabel(panel),
    {'panel': panel},
  );

  @override
  String dockAboveLabel(String panel) =>
      _message('dockAboveLabel', super.dockAboveLabel(panel), {'panel': panel});

  @override
  String dockBelowLabel(String panel) =>
      _message('dockBelowLabel', super.dockBelowLabel(panel), {'panel': panel});

  @override
  String get boardPickedUpLabel =>
      _word('boardPickedUpLabel', super.boardPickedUpLabel);

  @override
  String get boardPutDownLabel =>
      _word('boardPutDownLabel', super.boardPutDownLabel);

  @override
  String get boardPutBackLabel =>
      _word('boardPutBackLabel', super.boardPutBackLabel);

  @override
  String boardMoveToLabel(String column) => _message(
    'boardMoveToLabel',
    super.boardMoveToLabel(column),
    {'column': column},
  );

  @override
  String boardItemHint(String key) =>
      _message('boardItemHint', super.boardItemHint(key), {'key': key});

  @override
  String suggestionLabel(String text) =>
      _message('suggestionLabel', super.suggestionLabel(text), {'text': text});

  @override
  String get useSuggestionLabel =>
      _word('useSuggestionLabel', super.useSuggestionLabel);

  @override
  String get breadcrumbLabel => _word('breadcrumbLabel', super.breadcrumbLabel);

  @override
  String get paginationLabel => _word('paginationLabel', super.paginationLabel);

  @override
  String get mainNavigationLabel =>
      _word('mainNavigationLabel', super.mainNavigationLabel);

  @override
  String get tabBarLabel => _word('tabBarLabel', super.tabBarLabel);

  @override
  String get currentPageLabel =>
      _word('currentPageLabel', super.currentPageLabel);

  @override
  String get currentStepLabel =>
      _word('currentStepLabel', super.currentStepLabel);

  @override
  String get upcomingStepLabel =>
      _word('upcomingStepLabel', super.upcomingStepLabel);

  @override
  String get notStartedLabel => _word('notStartedLabel', super.notStartedLabel);

  @override
  String get missedLabel => _word('missedLabel', super.missedLabel);

  @override
  String get mixedLabel => _word('mixedLabel', super.mixedLabel);

  @override
  String get videoLabel => _word('videoLabel', super.videoLabel);

  @override
  String get audioLabel => _word('audioLabel', super.audioLabel);

  @override
  String get playbackLineLabel =>
      _word('playbackLineLabel', super.playbackLineLabel);

  @override
  String get skipBackLabel => _word('skipBackLabel', super.skipBackLabel);

  @override
  String get skipForwardLabel =>
      _word('skipForwardLabel', super.skipForwardLabel);

  @override
  String get speedLabel => _word('speedLabel', super.speedLabel);

  @override
  String get normalSpeedLabel =>
      _word('normalSpeedLabel', super.normalSpeedLabel);

  @override
  String get muteButtonLabel => _word('muteButtonLabel', super.muteButtonLabel);

  @override
  String get unmuteButtonLabel =>
      _word('unmuteButtonLabel', super.unmuteButtonLabel);

  @override
  String get volumeLabel => _word('volumeLabel', super.volumeLabel);

  @override
  String get mutedLabel => _word('mutedLabel', super.mutedLabel);

  @override
  String get subtitlesLabel => _word('subtitlesLabel', super.subtitlesLabel);

  @override
  String get subtitlesOffLabel =>
      _word('subtitlesOffLabel', super.subtitlesOffLabel);

  @override
  String get fullScreenButtonLabel =>
      _word('fullScreenButtonLabel', super.fullScreenButtonLabel);

  @override
  String get exitFullScreenButtonLabel =>
      _word('exitFullScreenButtonLabel', super.exitFullScreenButtonLabel);

  @override
  String get liveLabel => _word('liveLabel', super.liveLabel);

  @override
  String get playAgainButtonLabel =>
      _word('playAgainButtonLabel', super.playAgainButtonLabel);

  @override
  String get chaptersLabel => _word('chaptersLabel', super.chaptersLabel);

  @override
  String get previousButtonLabel =>
      _word('previousButtonLabel', super.previousButtonLabel);

  @override
  String get nextButtonLabel => _word('nextButtonLabel', super.nextButtonLabel);

  @override
  String get agendaLabel => _word('agendaLabel', super.agendaLabel);

  @override
  String get scheduleViewLabel =>
      _word('scheduleViewLabel', super.scheduleViewLabel);

  @override
  String get weekLabel => _word('weekLabel', super.weekLabel);

  @override
  String get freeTimeLabel => _word('freeTimeLabel', super.freeTimeLabel);

  @override
  String get allDayLabel => _word('allDayLabel', super.allDayLabel);

  @override
  String get actionFailedMessage =>
      _word('actionFailedMessage', super.actionFailedMessage);

  @override
  String get skippedLabel => _word('skippedLabel', super.skippedLabel);

  @override
  String get playButtonLabel => _word('playButtonLabel', super.playButtonLabel);

  @override
  String get pauseButtonLabel =>
      _word('pauseButtonLabel', super.pauseButtonLabel);

  @override
  String get sendButtonLabel => _word('sendButtonLabel', super.sendButtonLabel);

  @override
  String get stopButtonLabel => _word('stopButtonLabel', super.stopButtonLabel);

  @override
  String get dictateButtonLabel =>
      _word('dictateButtonLabel', super.dictateButtonLabel);

  @override
  String get attachFileButtonLabel =>
      _word('attachFileButtonLabel', super.attachFileButtonLabel);

  @override
  String get createButtonLabel =>
      _word('createButtonLabel', super.createButtonLabel);

  @override
  String get filtersButtonLabel =>
      _word('filtersButtonLabel', super.filtersButtonLabel);

  @override
  String get sortButtonLabel => _word('sortButtonLabel', super.sortButtonLabel);

  @override
  String get chooseButtonLabel =>
      _word('chooseButtonLabel', super.chooseButtonLabel);

  @override
  String get gotItButtonLabel =>
      _word('gotItButtonLabel', super.gotItButtonLabel);

  @override
  String get chooseFileButtonLabel =>
      _word('chooseFileButtonLabel', super.chooseFileButtonLabel);

  @override
  String get chooseFilesButtonLabel =>
      _word('chooseFilesButtonLabel', super.chooseFilesButtonLabel);

  @override
  String get increaseButtonLabel =>
      _word('increaseButtonLabel', super.increaseButtonLabel);

  @override
  String get decreaseButtonLabel =>
      _word('decreaseButtonLabel', super.decreaseButtonLabel);

  @override
  String amountTooLowLabel(String least) => _message(
    'amountTooLowLabel',
    super.amountTooLowLabel(least),
    {'amount': least},
  );

  @override
  String amountTooHighLabel(String most) => _message(
    'amountTooHighLabel',
    super.amountTooHighLabel(most),
    {'amount': most},
  );

  @override
  String get amountUnreadableLabel =>
      _word('amountUnreadableLabel', super.amountUnreadableLabel);

  @override
  String get numberUnreadableLabel =>
      _word('numberUnreadableLabel', super.numberUnreadableLabel);

  @override
  String get dateUnreadableLabel =>
      _word('dateUnreadableLabel', super.dateUnreadableLabel);

  @override
  String get phoneTooShortLabel =>
      _word('phoneTooShortLabel', super.phoneTooShortLabel);

  @override
  String get phoneTooLongLabel =>
      _word('phoneTooLongLabel', super.phoneTooLongLabel);

  @override
  String get phoneUnknownLabel =>
      _word('phoneUnknownLabel', super.phoneUnknownLabel);

  @override
  String get phoneUnreadableLabel =>
      _word('phoneUnreadableLabel', super.phoneUnreadableLabel);

  @override
  String get phoneWrongCountryLabel =>
      _word('phoneWrongCountryLabel', super.phoneWrongCountryLabel);

  @override
  String get countryLabel => _word('countryLabel', super.countryLabel);

  @override
  String get currencyLabel => _word('currencyLabel', super.currencyLabel);

  @override
  String increaseForLabel(String name) => _message(
    'increaseForLabel',
    super.increaseForLabel(name),
    {'name': name},
  );

  @override
  String decreaseForLabel(String name) => _message(
    'decreaseForLabel',
    super.decreaseForLabel(name),
    {'name': name},
  );

  @override
  String removeForLabel(String name) =>
      _message('removeForLabel', super.removeForLabel(name), {'name': name});

  @override
  String backToLabel(String place) =>
      _message('backToLabel', super.backToLabel(place), {'name': place});

  @override
  String pageNumberLabel(int page) =>
      _message('pageNumberLabel', super.pageNumberLabel(page), {'page': page});

  @override
  String rateLabel(int value, int count) => _message(
    'rateLabel',
    super.rateLabel(value, count),
    {'value': value, 'count': count},
  );

  @override
  String get selectRowLabel => _word('selectRowLabel', super.selectRowLabel);

  @override
  String selectForLabel(String name) =>
      _message('selectForLabel', super.selectForLabel(name), {'name': name});

  @override
  String get messageFieldLabel =>
      _word('messageFieldLabel', super.messageFieldLabel);

  @override
  String get messageFieldHint =>
      _word('messageFieldHint', super.messageFieldHint);

  @override
  String get chooseOptionHint =>
      _word('chooseOptionHint', super.chooseOptionHint);

  @override
  String get commandPaletteHint =>
      _word('commandPaletteHint', super.commandPaletteHint);

  @override
  String get dropFilesLabel => _word('dropFilesLabel', super.dropFilesLabel);

  @override
  String get hexColorLabel => _word('hexColorLabel', super.hexColorLabel);

  @override
  String get newLabel => _word('newLabel', super.newLabel);

  @override
  String get unreadLabel => _word('unreadLabel', super.unreadLabel);

  @override
  String get informationLabel =>
      _word('informationLabel', super.informationLabel);

  @override
  String get successLabel => _word('successLabel', super.successLabel);

  @override
  String get warningLabel => _word('warningLabel', super.warningLabel);

  @override
  String get canceledLabel => _word('canceledLabel', super.canceledLabel);

  @override
  String priorityLabel(String level) =>
      _message('priorityLabel', super.priorityLabel(level), {'level': level});

  @override
  String get noDataLabel => _word('noDataLabel', super.noDataLabel);

  @override
  String get noRowsLabel => _word('noRowsLabel', super.noRowsLabel);

  @override
  String get totalLabel => _word('totalLabel', super.totalLabel);

  @override
  String get iconLabel => _word('iconLabel', super.iconLabel);

  @override
  String get profileAndSettingsLabel =>
      _word('profileAndSettingsLabel', super.profileAndSettingsLabel);

  @override
  String get sectionIndexLabel =>
      _word('sectionIndexLabel', super.sectionIndexLabel);

  @override
  String get contentsLabel => _word('contentsLabel', super.contentsLabel);

  @override
  String get pullToRefreshLabel =>
      _word('pullToRefreshLabel', super.pullToRefreshLabel);

  @override
  String get releaseToRefreshLabel =>
      _word('releaseToRefreshLabel', super.releaseToRefreshLabel);
}

class _DefaultDesignLocalizationsDelegate
    extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _DefaultDesignLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      DefaultRawWidgetsLocalizations.load(locale);

  @override
  bool shouldReload(_DefaultDesignLocalizationsDelegate old) => false;

  @override
  String toString() => 'DefaultRawWidgetsLocalizations.delegate(en)';
}

bool _isOneMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

// Two months in the order of [pattern], the one of a month and its year, with
// short names. Two months of one year have the year once: after the second, or
// before the first where the year comes first.
String _monthRange(
  DateTime start,
  DateTime end,
  String pattern,
  String Function(String pattern, DateTime date) write,
) {
  if (_isOneMonth(start, end)) return write(pattern, start);
  final short = pattern.replaceAllMapped(
    RegExp('M{4}|L{4}'),
    (name) => name[0]!.substring(1),
  );
  var first = short, last = short;
  if (start.year == end.year) {
    final month = RegExp('[ML]+').firstMatch(short)!;
    if (short.indexOf('y') > month.start) {
      first = short.substring(0, month.end);
    } else {
      last = short.substring(month.start);
    }
  }
  return '${write(first, start)} – ${write(last, end)}';
}
