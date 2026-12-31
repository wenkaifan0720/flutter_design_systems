// The words only Retro Desktop's parts say, and its date and number formats. The words every look says (Cancel, Close,
// Today, Next month, Loading, a text menu's Copy) are ui_core's RawWidgetsLocalizations: the parts read them there, so
// an app translates them once for every look by extending DefaultRawWidgetsLocalizations.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The texts that Retro Desktop's components show when you give none, such as "Drop files here". They are in the 30
/// languages of `RawWidgetsLocalizations`, which has the common ones, such as Cancel and Close. Numbers and dates are
/// in the language of the app.
///
/// To change some of them and keep the others in the user's language, extend [RetroDesktopLocalizationsEn] with
/// [RetroDesktopLocalizationsEn.forLocale]. Load your class with a `LocalizationsDelegate<RetroDesktopLocalizations>`
/// in the app's `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends RetroDesktopLocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get noData => 'No files yet';
/// }
/// ```
abstract class RetroDesktopLocalizations {
  /// For a class that extends it.
  const RetroDesktopLocalizations() : _translated = null;

  const RetroDesktopLocalizations._(this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final RetroDesktopLocalizations? _translated;

  /// The texts at [context].
  static RetroDesktopLocalizations of(BuildContext context) {
    final installed = Localizations.of<RetroDesktopLocalizations>(
      context,
      RetroDesktopLocalizations,
    );
    if (installed != null && installed is! _StockWords) return installed;
    final own = installed == null
        ? RawTranslations.of(context, retroDesktopTexts)
        : RawTranslations.forLocale(
            Localizations.localeOf(context),
            retroDesktopTexts,
          );
    return _WidgetWords(
      Localizations.of<WidgetsLocalizations>(context, WidgetsLocalizations),
      Localizations.of<RawWidgetsLocalizations>(
            context,
            RawWidgetsLocalizations,
          ) ??
          (installed == null
              ? null
              : RawWidgetsLocalizations.forLocale(
                  Localizations.localeOf(context),
                )),
      own,
      localeName: installed?.localeName ?? _localeNameOf(context, own),
    );
  }

  /// Retro Desktop's own texts for [locale], the same that [of] gives without a delegate.
  static RetroDesktopLocalizations forLocale(Locale locale) {
    final own = RawTranslations.forLocale(locale, retroDesktopTexts);
    final localeName = locale.toString();
    return own.isEnglish
        ? RetroDesktopLocalizationsEn(localeName: localeName)
        : _WidgetWords(
            null,
            RawWidgetsLocalizations.forLocale(locale),
            own,
            localeName: localeName,
          );
  }

  /// Loads Retro Desktop's texts for every language, with the numbers and dates of that language.
  static const LocalizationsDelegate<RetroDesktopLocalizations> delegate =
      _RetroDesktopLocalizationsDelegate();

  /// The language and the country of the numbers and dates, such as "en_US" or "de".
  String get localeName => 'en_US';

  // ui_core's formats in [localeName]'s language: its digits, separators, month names and date orders.
  RawWidgetsLocalizations get _formats =>
      RawWidgetsLocalizations.forLocale(_localeFromName(localeName));

  /// A number with up to three decimals, such as "1,234.5".
  String formatNumber(num value) => _formats.formatDecimal(
    value is int ? value : (value * 1000).round() / 1000,
  );

  /// A whole number without separators, with zeros before it up to [digits], such as "07".
  String formatInteger(int value, {int digits = 1}) {
    assert(digits > 0);
    final shown = StringBuffer(value < 0 ? '-' : '');
    for (final unit in value.abs().toString().padLeft(digits, '0').codeUnits) {
      shown.write(_formats.formatDecimal(unit - 0x30));
    }
    return shown.toString();
  }

  /// A month and its year, such as "November 2026".
  String formatMonthYear(DateTime value) => _formats.formatMonthYear(value);

  /// A full date, such as "Thursday, November 26, 2026".
  String formatDate(DateTime value) => _formats.formatFullDate(value);

  /// A fraction as a percentage: 0.42 is "42%".
  String formatPercent(double value) => _formats.formatPercent(value);

  /// The name of a priority for a screen reader.
  String priorityLabel(int level) =>
      _translated?.priorityLabel(level) ?? 'Priority ${formatInteger(level)}';

  /// How many of a number of things are done.
  String completedCount(int done, int total) =>
      _translated?.completedCount(done, total) ??
      '${formatInteger(done)} of ${formatInteger(total)}';

  /// What a chart without values shows.
  String get noData => _translated?.noData ?? 'Nothing to show yet';

  /// The name of a breadcrumb for a screen reader.
  String get breadcrumbs => _translated?.breadcrumbs ?? 'Breadcrumbs';

  /// The name of a pagination for a screen reader.
  String get pages => _translated?.pages ?? 'Pages';

  /// The name of a page's button for a screen reader.
  String pageOf(int page, int total) =>
      _translated?.pageOf(page, total) ??
      'Page ${formatInteger(page)} of ${formatInteger(total)}';

  /// The text "Previous slide".
  @Deprecated('No component of Retro Desktop shows it.')
  String get previousSlide => 'Previous slide';

  /// The text "Next slide".
  @Deprecated('No component of Retro Desktop shows it.')
  String get nextSlide => 'Next slide';

  /// The text "Play".
  @Deprecated('No component of Retro Desktop shows it.')
  String get play => 'Play';

  /// The text "Pause".
  @Deprecated('No component of Retro Desktop shows it.')
  String get pause => 'Pause';

  /// A slide and how many there are.
  @Deprecated('No component of Retro Desktop shows it.')
  String slideOf(int slide, int total) =>
      'Slide ${formatInteger(slide)} of ${formatInteger(total)}';

  /// A rating for a screen reader.
  String ratingOf(num value, int most) =>
      _translated?.ratingOf(value, most) ??
      '${formatNumber(value)} of ${formatInteger(most)}';

  /// The text of a file upload.
  String get dropFiles => _translated?.dropFiles ?? 'Drop files here';

  /// The button of a file upload.
  String get chooseFiles => _translated?.chooseFiles ?? 'Choose files';

  /// The button that removes a file.
  String get removeFile => _translated?.removeFile ?? 'Remove';

  /// The checkbox of a table's row.
  String get selectRow => _translated?.selectRow ?? 'Select row';

  /// The checkbox for all rows of a table's page.
  String get selectAllRows =>
      _translated?.selectAllRows ?? 'Select all rows on this page';

  /// The handle of a row that can be moved.
  String get reorder => _translated?.reorder ?? 'Reorder';

  /// The button that loads a page again after an error.
  String get tryAgain;

  /// The button that sends a message.
  String get send;

  /// The text "Less".
  @Deprecated('No component of Retro Desktop shows it.')
  String get less;

  /// The button for a greater number.
  String get more;

  /// What a select shows while nothing is chosen, and the button that confirms a date or a time.
  String get choose;

  /// The title of a dialog for a date.
  String get chooseDate;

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

  /// The button that scrolls a row of tabs back.
  String get earlierTabs;

  /// The button that scrolls a row of tabs on.
  String get laterTabs;

  /// The text "Average".
  @Deprecated('No component of Retro Desktop shows it.')
  String get average;

  /// "Cut" in the menu of selected text.
  String get cut;

  /// "Copy" in the menu of selected text.
  String get copy;

  /// "Paste" in the menu of selected text.
  String get paste;

  /// "Select all" in the menu of selected text.
  String get selectAll;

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

  /// The names of the days, Monday first.
  List<String> get weekdays => weekdaysShort;

  /// The names of the days in two letters, Monday first.
  List<String> get weekdaysShort;
}

/// The English texts.
class RetroDesktopLocalizationsEn extends RetroDesktopLocalizations {
  /// The English texts, with the numbers and dates of [localeName].
  const RetroDesktopLocalizationsEn({this.localeName = 'en_US'});

  /// The texts in the language of [locale], for a subclass that changes some of them.
  RetroDesktopLocalizationsEn.forLocale(Locale locale)
    : localeName = locale.toString(),
      super._(RetroDesktopLocalizations.forLocale(locale));

  @override
  final String localeName;
  @override
  String get tryAgain => _translated?.tryAgain ?? 'Try again';
  @override
  String get send => _translated?.send ?? 'Send';
  @override
  String get less => 'Less';
  @override
  String get more => _translated?.more ?? 'More';
  @override
  String get choose => _translated?.choose ?? 'Choose';
  @override
  String get chooseDate => _translated?.chooseDate ?? 'Choose a date';
  @override
  String get chooseTime => _translated?.chooseTime ?? 'Choose a time';
  @override
  String get hour => _translated?.hour ?? 'Hour';
  @override
  String get minute => _translated?.minute ?? 'Minute';
  @override
  String get period => _translated?.period ?? 'AM or PM';
  @override
  String get am => _translated?.am ?? 'AM';
  @override
  String get pm => _translated?.pm ?? 'PM';
  @override
  String get mainNavigation => _translated?.mainNavigation ?? 'Main';
  @override
  String get tabs => _translated?.tabs ?? 'Tabs';
  @override
  String get earlierTabs => _translated?.earlierTabs ?? 'Earlier tabs';
  @override
  String get laterTabs => _translated?.laterTabs ?? 'Later tabs';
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
  String get lookUp => _translated?.lookUp ?? 'Look up';
  @override
  String get searchWeb => _translated?.searchWeb ?? 'Search the web';
  @override
  String get share => _translated?.share ?? 'Share';
  @override
  String get scanText => _translated?.scanText ?? 'Scan text';
  @override
  List<String> get months => List.unmodifiable([
    for (var month = 1; month <= 12; month++)
      _formats.formatMonth(DateTime(2024, month)),
  ]);
  @override
  // English says its three-letter names; another language says ui_core's calendar names for its days.
  List<String> get weekdays => List.unmodifiable(
    _localeFromName(localeName).languageCode == 'en'
        ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
        : [
            for (var day = DateTime.monday; day <= DateTime.sunday; day++)
              _formats.formatShortWeekday(day),
          ],
  );
  @override
  List<String> get weekdaysShort => List.unmodifiable([
    for (final name in weekdays) name.characters.take(2).toString(),
  ]);
}

class _RetroDesktopLocalizationsDelegate
    extends LocalizationsDelegate<RetroDesktopLocalizations> {
  const _RetroDesktopLocalizationsDelegate();

  // Every locale: one that says only English would be skipped in a German or Arabic app, with Flutter's warning
  // that no delegate supports it.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RetroDesktopLocalizations> load(Locale locale) {
    // The formats are ui_core's, set up at once, so the words load in the frame that asks for them: an app's first
    // frame shows its page, not an empty one while a future settles.
    final name = locale.toString();
    return SynchronousFuture<RetroDesktopLocalizations>(
      locale.languageCode == 'en'
          ? RetroDesktopLocalizationsEn(localeName: name)
          : _StockWords(localeName: name),
    );
  }

  @override
  bool shouldReload(_RetroDesktopLocalizationsDelegate old) => false;
}

// The English words the delegate loads in another language; [RetroDesktopLocalizations.of] reads the app's own
// editing and time words over them (_WidgetWords), with their locale's dates and numbers.
class _StockWords extends RetroDesktopLocalizationsEn {
  const _StockWords({required super.localeName});
}

// The words when no look delegate was supplied, or its stock English: the text menu says the app's own editing words
// (flutter_localizations gives them in its language); where it gives none, ui_core's (RawWidgetsLocalizations, in 30
// languages and the platform's wording); else English. The others are the app's RawWidgetsLocalizations' too, or, where
// those are its English ones, the look's English. The few that ui_core doesn't have are in internal/texts.dart.
class _WidgetWords extends RetroDesktopLocalizationsEn {
  _WidgetWords(
    WidgetsLocalizations? widgets,
    this.design,
    this._own, {
    super.localeName,
  }) : widgets = widgets.runtimeType == DefaultWidgetsLocalizations
           ? null
           : widgets;
  final RawTranslations _own;
  final WidgetsLocalizations? widgets;
  final RawWidgetsLocalizations? design;

  static const RawWidgetsLocalizations _english =
      DefaultRawWidgetsLocalizations();

  String _shared(String Function(RawWidgetsLocalizations) word, String own) {
    final said = design == null ? null : word(design!);
    return said == null || _own.isEnglish && said == word(_english)
        ? own
        : said;
  }

  @override
  String priorityLabel(int level) => _shared(
    (l) => l.priorityLabel(formatInteger(level)),
    super.priorityLabel(level),
  );
  @override
  String completedCount(int done, int total) => _shared(
    (l) => l.positionLabel(done, total),
    super.completedCount(done, total),
  );
  @override
  String pageOf(int page, int total) =>
      _shared((l) => l.positionLabel(page, total), super.pageOf(page, total));
  @override
  String ratingOf(num value, int most) => _shared(
    (l) => l.ratingValueLabel(value.toDouble(), most),
    super.ratingOf(value, most),
  );
  @override
  String get noData => _shared((l) => l.noDataLabel, super.noData);
  @override
  String get breadcrumbs =>
      _shared((l) => l.breadcrumbLabel, super.breadcrumbs);
  @override
  String get pages => _shared((l) => l.paginationLabel, super.pages);
  @override
  String get dropFiles => _shared((l) => l.dropFilesLabel, super.dropFiles);
  @override
  String get chooseFiles =>
      _shared((l) => l.chooseFilesButtonLabel, super.chooseFiles);
  @override
  String get removeFile =>
      _shared((l) => l.tagInputDeleteLabel, super.removeFile);
  @override
  String get selectRow => _shared((l) => l.selectRowLabel, super.selectRow);
  @override
  String get selectAllRows =>
      _shared((l) => l.selectAllButtonLabel, super.selectAllRows);
  @override
  String get reorder => _shared((l) => l.dragHandleLabel, super.reorder);
  @override
  String get tryAgain => _shared((l) => l.retryButtonLabel, super.tryAgain);
  @override
  String get send => _shared((l) => l.sendButtonLabel, super.send);
  @override
  String get more => _shared((l) => l.increaseButtonLabel, super.more);
  @override
  String get choose => _shared((l) => l.chooseButtonLabel, super.choose);
  @override
  String get mainNavigation =>
      _shared((l) => l.mainNavigationLabel, super.mainNavigation);
  @override
  String get tabs => _shared((l) => l.tabBarLabel, super.tabs);
  @override
  String get earlierTabs => _own.text('earlierTabs', super.earlierTabs);
  @override
  String get laterTabs => _own.text('laterTabs', super.laterTabs);
  @override
  String get hour => _shared((l) => l.timePickerHourLabel, super.hour);
  @override
  String get minute => _shared((l) => l.timePickerMinuteLabel, super.minute);
  @override
  String get period => _shared((l) => l.timeFieldDayPeriodLabel, super.period);
  @override
  String get am => _shared((l) => l.anteMeridiemAbbreviation, super.am);
  @override
  String get pm => _shared((l) => l.postMeridiemAbbreviation, super.pm);
  @override
  String get chooseDate =>
      _shared((l) => l.datePickerHelpText, super.chooseDate);
  @override
  String get chooseTime =>
      _shared((l) => l.timePickerDialHelpText, super.chooseTime);
  @override
  String get cut =>
      widgets?.cutButtonLabel ?? design?.cutButtonLabel ?? super.cut;
  @override
  String get copy =>
      widgets?.copyButtonLabel ?? design?.copyButtonLabel ?? super.copy;
  @override
  String get paste =>
      widgets?.pasteButtonLabel ?? design?.pasteButtonLabel ?? super.paste;
  @override
  String get selectAll =>
      widgets?.selectAllButtonLabel ??
      design?.selectAllButtonLabel ??
      super.selectAll;
  @override
  String get lookUp =>
      widgets?.lookUpButtonLabel ?? design?.lookUpButtonLabel ?? super.lookUp;
  @override
  String get searchWeb =>
      widgets?.searchWebButtonLabel ??
      design?.searchWebButtonLabel ??
      super.searchWeb;
  @override
  String get share =>
      widgets?.shareButtonLabel ?? design?.shareButtonLabel ?? super.share;
  @override
  String get scanText => design?.scanTextButtonLabel ?? super.scanText;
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
