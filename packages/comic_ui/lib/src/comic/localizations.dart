// The words only Comic's parts say on their own: a dismiss, a stepper's more and less, the text-editing menu, a
// file drop's prompts. The words every look shares (close, cancel, back, loading, the month steps, a time's hour,
// minute and half of the day) are ui_core's RawWidgetsLocalizations; in another language nearly all of these are
// ui_core's too. A part takes the caller's words when given, and these otherwise.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The texts that Comic's components show when you give none, in the 30
/// languages of `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// [ComicLocalizationsEn] with [ComicLocalizationsEn.forLocale]. Load your
/// class with a `LocalizationsDelegate<ComicLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends ComicLocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get tryAgain => 'Once more';
/// }
/// ```
abstract class ComicLocalizations {
  /// For subclasses.
  const ComicLocalizations();

  /// The texts at [context]: your app's, when a delegate loads them, or else
  /// Comic's own.
  static ComicLocalizations of(BuildContext context) {
    final installed = Localizations.of<ComicLocalizations>(
      context,
      ComicLocalizations,
    );
    if (installed != null) return installed;
    final own = RawTranslations.of(context, comicTexts);
    return own.isEnglish
        ? const ComicLocalizationsEn()
        : _ComicLocalizationsShared(RawWidgetsLocalizations.of(context), own);
  }

  /// Comic's own texts for [locale], the same that [of] gives without a
  /// delegate.
  static ComicLocalizations forLocale(Locale locale) {
    final own = RawTranslations.forLocale(locale, comicTexts);
    return own.isEnglish
        ? const ComicLocalizationsEn()
        : _ComicLocalizationsShared(
            RawWidgetsLocalizations.forLocale(locale),
            own,
          );
  }

  /// Loads Comic's own texts for every locale, the same that [of] gives without
  /// a delegate.
  static const LocalizationsDelegate<ComicLocalizations> delegate =
      _ComicLocalizationsDelegate();

  /// The button that closes a banner or a toast.
  String get dismiss;

  /// The button that tries again after an error.
  String get tryAgain;

  /// The button that sends a message.
  String get send;

  /// The button of a number field for a smaller number.
  String get less;

  /// The button of a number field for a larger number.
  String get more;

  /// The hint of a select without a value, and the button that confirms a
  /// picker.
  String get choose;

  /// The title of a date picker.
  String get chooseDate;

  /// The title of a date range picker; [chooseDate] unless you override it.
  String get chooseDates => chooseDate;

  /// The title of a time picker.
  String get chooseTime;

  /// The name of the navigation.
  String get mainNavigation;

  /// The name of the tabs.
  String get tabs;

  /// The average line of a chart.
  String get average;

  /// "Cut" in the menu of a text field.
  String get cut;

  /// "Copy" in the menu of a text field.
  String get copy;

  /// "Paste" in the menu of a text field.
  String get paste;

  /// "Select all" in the menu of a text field.
  String get selectAll;

  /// "Delete" in the menu of a text field.
  String get delete;

  /// "Look up" in the menu of a text field.
  String get lookUp;

  /// "Search the web" in the menu of a text field.
  String get searchWeb;

  /// "Share" in the menu of a text field.
  String get share;

  /// "Scan text" in the menu of a text field.
  String get scanText;

  /// A rating of [count] out of [total].
  String rating(int count, int total);

  /// The name of the star that gives [count] out of [total].
  String rate(int count, int total);

  /// The name of page [page] of [total].
  String page(int page, int total);

  /// The name of a breadcrumb.
  String get breadcrumbs;

  /// The button for the previous slide.
  String get previous;

  /// The button for the next slide.
  String get next;

  /// The text in the area for files.
  String get dropFiles;

  /// The button that opens a file chooser.
  String get chooseFiles;

  /// The button that removes the file [name].
  String removeFile(String name);

  /// The text of a chart without values.
  String get noData;

  /// The months, from January.
  List<String> get months;

  /// The weekdays with two letters each, from Monday.
  List<String> get weekdaysShort;

  /// An entry of a timeline that is done.
  String get stepDone;

  /// The current entry of a timeline.
  String get stepNow;

  /// An entry of a timeline that is still to come.
  String get stepUpcoming;

  /// The first thumb of the range slider [label].
  String rangeFrom(String label);

  /// The second thumb of the range slider [label].
  String rangeTo(String label);

  /// The hint of a command palette.
  String get searchCommands;

  /// The checkbox of a table row.
  String get selectRow;

  /// The checkbox that selects all rows on a page of a table.
  String get selectPage;

  /// The name of a divider that resizes two areas.
  String get resize;

  /// The name of the area with the toasts.
  String get notifications;
}

/// Comic's texts in English.
class ComicLocalizationsEn extends ComicLocalizations {
  /// Creates the English texts.
  const ComicLocalizationsEn() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  ComicLocalizationsEn.forLocale(Locale locale)
    : _translated = ComicLocalizations.forLocale(locale);

  // The texts in another language, for a subclass that changes some of them.
  final ComicLocalizations? _translated;
  @override
  String get dismiss => _translated?.dismiss ?? 'Dismiss';
  @override
  String get tryAgain => _translated?.tryAgain ?? 'Try again';
  @override
  String get send => _translated?.send ?? 'Send';
  @override
  String get less => _translated?.less ?? 'Less';
  @override
  String get more => _translated?.more ?? 'More';
  @override
  String get choose => _translated?.choose ?? 'Choose';
  @override
  String get chooseDate => _translated?.chooseDate ?? 'Choose a date';
  @override
  String get chooseDates => _translated?.chooseDates ?? 'Choose dates';
  @override
  String get chooseTime => _translated?.chooseTime ?? 'Choose a time';
  @override
  String get mainNavigation => _translated?.mainNavigation ?? 'Main';
  @override
  String get tabs => _translated?.tabs ?? 'Tabs';
  @override
  String get average => _translated?.average ?? 'Average';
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
  String rating(int count, int total) =>
      _translated?.rating(count, total) ?? '$count of $total';
  @override
  String rate(int count, int total) =>
      _translated?.rate(count, total) ?? 'Rate $count of $total';
  @override
  String page(int page, int total) =>
      _translated?.page(page, total) ?? 'Page $page of $total';
  @override
  String get breadcrumbs => _translated?.breadcrumbs ?? 'You are here';
  @override
  String get previous => _translated?.previous ?? 'Previous';
  @override
  String get next => _translated?.next ?? 'Next';
  @override
  String get dropFiles => _translated?.dropFiles ?? 'Drop files here';
  @override
  String get chooseFiles => _translated?.chooseFiles ?? 'Choose files';
  @override
  String removeFile(String name) =>
      _translated?.removeFile(name) ?? 'Remove $name';
  @override
  String get noData => _translated?.noData ?? 'Nothing to show yet';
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
  @override
  String get stepDone => _translated?.stepDone ?? 'Done';
  @override
  String get stepNow => _translated?.stepNow ?? 'Now';
  @override
  String get stepUpcoming => _translated?.stepUpcoming ?? 'To come';
  @override
  String rangeFrom(String label) =>
      _translated?.rangeFrom(label) ?? '$label, from';
  @override
  String rangeTo(String label) => _translated?.rangeTo(label) ?? '$label, to';
  @override
  String get searchCommands => _translated?.searchCommands ?? 'Type a command';
  @override
  String get selectRow => _translated?.selectRow ?? 'Select row';
  @override
  String get selectPage => _translated?.selectPage ?? 'Select this page';
  @override
  String get resize => _translated?.resize ?? 'Resize';
  @override
  String get notifications => _translated?.notifications ?? 'Notifications';
}

/// Comic's texts in another language: ui_core's where it has them, or else
/// Comic's own.
class _ComicLocalizationsShared extends ComicLocalizationsEn {
  const _ComicLocalizationsShared(this._shared, this._own);

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;

  @override
  String get send => _shared.sendButtonLabel;
  @override
  String get less => _shared.decreaseButtonLabel;
  @override
  String get more => _shared.increaseButtonLabel;
  @override
  String get choose => _shared.chooseButtonLabel;
  @override
  String get mainNavigation => _shared.mainNavigationLabel;
  @override
  String get tabs => _shared.tabBarLabel;
  @override
  String get cut => _shared.cutButtonLabel;
  @override
  String get copy => _shared.copyButtonLabel;
  @override
  String get paste => _shared.pasteButtonLabel;
  @override
  String get selectAll => _shared.selectAllButtonLabel;
  @override
  String get lookUp => _shared.lookUpButtonLabel;
  @override
  String get searchWeb => _shared.searchWebButtonLabel;
  @override
  String get share => _shared.shareButtonLabel;
  @override
  String get scanText => _shared.scanTextButtonLabel;
  @override
  String get breadcrumbs => _shared.breadcrumbLabel;
  @override
  String get previous => _shared.previousPageTooltip;
  @override
  String get next => _shared.nextPageTooltip;
  @override
  String get dropFiles => _shared.dropFilesLabel;
  @override
  String get chooseFiles => _shared.chooseFilesButtonLabel;
  @override
  String get noData => _shared.noDataLabel;
  @override
  String get stepNow => _shared.currentStepLabel;
  @override
  String get stepUpcoming => _shared.upcomingStepLabel;
  @override
  String get searchCommands => _shared.commandPaletteHint;
  @override
  String get selectRow => _shared.selectRowLabel;
  @override
  String get selectPage => _shared.selectAllButtonLabel;
  @override
  String get average => _own.text('average', super.average);
  @override
  String get stepDone => _shared.workStateLabel(RawWorkState.done);
  @override
  String removeFile(String name) => _shared.removeForLabel(name);
  @override
  String rangeFrom(String label) =>
      [label, _shared.rangeSliderStartLabel].join(_shared.listSeparator);
  @override
  String rangeTo(String label) =>
      [label, _shared.rangeSliderEndLabel].join(_shared.listSeparator);
  @override
  String get dismiss => _shared.modalBarrierDismissLabel;
  @override
  String get tryAgain => _shared.retryButtonLabel;
  @override
  String get delete => _shared.deleteButtonTooltip;
  @override
  String get notifications => _shared.toasterRegionLabel;
  @override
  String get resize => _shared.splitViewHandleLabel;
  @override
  String get chooseDate => _shared.datePickerHelpText;
  @override
  String get chooseDates => _shared.dateRangePickerHelpText;
  @override
  String get chooseTime => _shared.timePickerDialHelpText;
  @override
  String rating(int count, int total) =>
      _shared.ratingValueLabel(count.toDouble(), total);
  @override
  String rate(int count, int total) => _shared.rateLabel(count, total);
  @override
  String page(int page, int total) => _shared.positionLabel(page, total);
  @override
  List<String> get months => [
    for (var month = 1; month <= 12; month++)
      _shared.formatMonth(DateTime(2000, month)),
  ];
  @override
  List<String> get weekdaysShort => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      _shared.formatShortWeekday(day),
  ];
}

class _ComicLocalizationsDelegate
    extends LocalizationsDelegate<ComicLocalizations> {
  const _ComicLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<ComicLocalizations> load(Locale locale) =>
      SynchronousFuture(ComicLocalizations.forLocale(locale));

  @override
  bool shouldReload(_ComicLocalizationsDelegate old) => false;
}
