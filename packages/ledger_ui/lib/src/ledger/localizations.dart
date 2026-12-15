import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/week-strip/week_strip.dart' show LedgerDayMark;

/// The text only Ledger's parts say when the caller gives none: a statement
/// slip's "Statement balance", a composer's "Send", a card's "Card number", a
/// chart's name. The text every look shares (Cancel, Close, Loading, the
/// months) are ui_core's `RawWidgetsLocalizations`, in its 30 languages.
///
/// English is built in. An app in another language extends this class,
/// overrides the text it translates, and registers it with [delegateOf]:
///
/// ```dart
/// MaterialApp(localizationsDelegates: [LedgerLocalizations.delegateOf(germanWords, isSupported: (l) => l.languageCode == 'de'), RawWidgetsLocalizations.delegate], home: const HomePage())
/// ```
class LedgerLocalizations {
  /// Ledger's text in English, for a subclass to override.
  const LedgerLocalizations();

  /// The text in force at [context]: the app's own when its
  /// `localizationsDelegates` load a [LedgerLocalizations] ([delegateOf]),
  /// else English, with ui_core's words where it has them in another
  /// language (a date picker's label, a busy action bar, a data table's page
  /// box, a pull to refresh's words, a range's From and To, a back key, a
  /// page's place, a file's remove key).
  static LedgerLocalizations of(BuildContext context) =>
      Localizations.of<LedgerLocalizations>(context, LedgerLocalizations) ??
      _fallback(
        Localizations.maybeLocaleOf(context),
        () => RawWidgetsLocalizations.of(context),
      );

  // Ledger's text with none of the app's: English, or in another language
  // English with ui_core's words where it has them.
  static LedgerLocalizations _fallback(
    Locale? locale,
    RawWidgetsLocalizations Function() shared,
  ) => (locale?.languageCode ?? 'en') == 'en'
      ? const LedgerLocalizations()
      : _LedgerLocalizationsShared(shared());

  /// A delegate for an app's `localizationsDelegates` that loads [words] in
  /// the locales [isSupported] accepts (every locale when null) and Ledger's
  /// own in the others (English, with ui_core's words where it has them), so
  /// it stands in every locale the app supports.
  static LocalizationsDelegate<LedgerLocalizations> delegateOf(
    LedgerLocalizations words, {
    bool Function(Locale locale)? isSupported,
  }) => _LedgerWordsDelegate(words, isSupported);

  /// The header of a statement slip's balance (`LedgerStatementSlip`).
  String get statementBalance => 'Statement balance';

  /// The header of a statement slip's due date.
  String get due => 'Due';

  /// The title of a savings summary's "saved after" line (`LedgerSavedAfter`).
  String get savedAfter => 'Saved after';

  /// A composer's hint while it is empty (`LedgerComposer`).
  String get composerHint => 'Write a message';

  /// A composer's send button.
  String get send => 'Send';

  /// A composer's attach button.
  String get attach => 'Attach';

  /// A composer's stop button, while a reply is coming.
  String get stop => 'Stop';

  /// A composer's voice message button.
  String get voiceMessage => 'Voice message';

  /// A card's number field (`LedgerCardDetails`).
  String get cardNumber => 'Card number';

  /// A card's expiry field.
  String get cardExpires => 'Expires';

  /// A card's security code field.
  String get cardCvc => 'CVC';

  /// A card's name field.
  String get nameOnCard => 'Name on card';

  /// `LedgerNetWorthChart`'s name, as a screen reader says it.
  String get netWorthChart => 'Net worth by month';

  /// `LedgerCumulativeChart`'s name.
  String get cumulativeChart => 'Spent through the month against the budget';

  /// `LedgerDayBars`' name.
  String get dayBars => 'Spent per day';

  /// `LedgerMonthLine`'s name.
  String get monthLine => 'Balance through the month';

  /// `LedgerMonthBars`' name.
  String get monthBars => 'By month';

  /// `LedgerStepTotal`'s name.
  String get stepTotal => 'Bills summed as they fall due';

  /// `LedgerGoalChart`'s name.
  String get goalChart => 'Saved over time against the target';

  /// `LedgerGauge`'s name.
  String get spent => 'Spent';

  /// `LedgerStackBar`'s name.
  String get allocation => 'Allocation';

  /// `LedgerBudgetRule`'s name.
  String get budget => 'Budget';

  /// A goal's saved figure, as a screen reader names it.
  String get saved => 'Saved';

  /// An unread note's tag (`LedgerNoteRow`).
  String get unread => 'New';

  /// A suggestion's title (`LedgerSuggestion`).
  String get suggested => 'Suggested';

  /// A suggestion's action.
  String get use => 'Use';

  /// A suggestion as a screen reader says it: its [action], its [title] and
  /// its [figure] ("Use the suggested $40").
  String suggestionLabel(String action, String title, String figure) =>
      '$action the ${title.toLowerCase()} $figure';

  /// An icon picker's name (`LedgerIconPicker`).
  String get icon => 'Icon';

  /// The name of the ways to move money (`LedgerWays`).
  String get waysToMoveMoney => 'Ways to move money';

  /// An action bar's text while it works (`LedgerActionBar`).
  String get working => 'Working…';

  /// A transaction that has not cleared (`LedgerTransactionRow`).
  String get pending => 'Pending';

  /// A file upload's hint (`LedgerFileUpload`).
  String get attachHint => 'Attach a photo or a PDF';

  /// A date picker's label (`LedgerDatePicker`).
  String get date => 'Date';

  /// A week strip's name (`LedgerWeekStrip`).
  String get thisWeek => 'This week';

  /// A command palette's hint (`LedgerCommandPalette`).
  String get commandHint => 'Type an act or a place';

  /// A search entry's filter button (`LedgerSearchEntry`).
  String get filters => 'Filters';

  /// The avatar button that opens the profile and settings.
  String get profileAndSettings => 'Profile and settings';

  /// A pager's or page dots' name.
  String get pages => 'Pages';

  /// A breadcrumb trail's name.
  String get breadcrumb => 'Breadcrumb';

  /// A data table's page chooser.
  String get choosePage => 'Choose the page';

  /// A pull to refresh's action for a screen reader.
  String get fetchAgain => 'Fetch again';

  /// A pull to refresh's word while it fetches (shown in capitals).
  String get fetching => 'Fetching';

  /// What a screen reader hears when a pull to refresh is done.
  String get fetched => 'Fetched';

  /// A pull to refresh's word as it is pulled (shown in capitals).
  String get pullToFetch => 'Pull to fetch';

  /// A pull to refresh's word once a letting go would fetch (shown in
  /// capitals).
  String get letGoToFetch => 'Let go to fetch';

  /// An acknowledging dialog's one answer.
  String get gotIt => 'Got it';

  /// A select's line before a choice.
  String get chooseOne => 'Choose one';

  /// What a breadcrumb's last crumb says it is.
  String get currentPage => 'Current page';

  /// A stepper's minus key, for its field named [label]: "Lower Amount".
  String lower(String label) => 'Lower $label';

  /// A stepper's plus key, for its field named [label]: "Raise Amount".
  String raise(String label) => 'Raise $label';

  /// A date range picker's start, over its first day (English: From; shown
  /// in capitals).
  String get rangeFrom => 'From';

  /// A date range picker's end, over its last day (English: To).
  String get rangeTo => 'To';

  /// How many [nights] a date range spans, when the picker is given no unit
  /// of its own (English: 3 nights).
  String nightsLabel(int nights) => '$nights nights';

  /// A week strip's [day] and how it stands (English: Monday kept, Tuesday
  /// missed, Wednesday today, still to do, Thursday to come).
  String dayMarkLabel(String day, LedgerDayMark mark) => switch (mark) {
    LedgerDayMark.kept => '$day kept',
    LedgerDayMark.missed => '$day missed',
    LedgerDayMark.today => '$day today, still to do',
    LedgerDayMark.upcoming => '$day to come',
  };

  /// A timeline entry that is done (English: done).
  String get timelineDone => 'done';

  /// A timeline entry under way (English: under way).
  String get timelineUnderWay => 'under way';

  /// A timeline entry still to come (English: to come).
  String get timelineToCome => 'to come';

  /// A top bar's back key, back to [place] (English: Back to Home).
  String backTo(String place) => 'Back to $place';

  /// A pagination's key for [page] of [count] (English: Page 3).
  String pageLabel(int page, int count) => 'Page $page';

  /// An avatar stack's [names] and the [more] it leaves out (English: Ana,
  /// Ben and Cem; Ana, Ben, Cem and 4 more).
  String avatarsLabel(List<String> names, int more) {
    if (more > 0) return '${names.join(', ')} and $more more';
    return names.length == 1
        ? names.first
        : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  /// A wordmark's link home, by the brand's [name] (English: Ledger, home).
  String homeLabel(String name) => '$name, home';

  /// What a note row adds while it is unread (English: unread).
  String get unreadState => 'unread';

  /// A badge's [count] of unread things (English: 3 unread).
  String unreadCount(int count) => '${_digits(count)} unread';

  /// A day's net [amount], already written (English: Net +€42.10).
  String netLabel(String amount) => 'Net $amount';

  /// A file upload's key that removes the file [name] (English: Remove
  /// receipt.pdf).
  String removeFile(String name) => 'Remove $name';

  /// A bell's [unread] notifications (English: Notifications, 3 unread).
  String notificationsLabel(int unread) =>
      'Notifications, ${_digits(unread)} unread';

  /// How many of a search's filters are on (English: 2 in force).
  String filtersInForce(int count) => '${_digits(count)} in force';

  /// What a pie chart's middle reads under its whole, when the chart is given
  /// no word of its own (English: Total); null shows the figure alone.
  String? get pieTotal => 'Total';

  // A count in the reader's digits: English's here, the reader's in another
  // language.
  String _digits(int n) =>
      const DefaultRawWidgetsLocalizations().formatDecimal(n);
}

// Ledger's text in another language when the app gives none: ui_core's
// where it has the word, English where it has none, and the reader's digits.
class _LedgerLocalizationsShared extends LedgerLocalizations {
  const _LedgerLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get date => _shared.unspecifiedDate;

  @override
  String get working => _shared.loadingLabel;

  @override
  String get choosePage => _shared.selectAllButtonLabel;

  @override
  String get fetchAgain => _shared.refreshLabel;

  @override
  String get fetching => _shared.refreshingMessage;

  @override
  String get fetched => _shared.refreshedMessage;

  @override
  String get rangeFrom => _shared.dateRangeStartLabel;

  @override
  String get rangeTo => _shared.dateRangeEndLabel;

  @override
  String backTo(String place) => _shared.backButtonTooltip;

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String avatarsLabel(List<String> names, int more) => more == 0
      ? names.join(_shared.listSeparator)
      : super.avatarsLabel(names, more);

  @override
  String removeFile(String name) =>
      [_shared.tagInputDeleteLabel, name].join(_shared.listSeparator);

  // ui_core has no word for a pie's whole: the figure stands alone.
  @override
  String? get pieTotal => null;

  @override
  String _digits(int n) => _shared.formatDecimal(n);
}

class _LedgerWordsDelegate extends LocalizationsDelegate<LedgerLocalizations> {
  const _LedgerWordsDelegate(this.words, this.supported);

  final LedgerLocalizations words;
  final bool Function(Locale locale)? supported;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<LedgerLocalizations> load(Locale locale) =>
      SynchronousFuture<LedgerLocalizations>(
        supported?.call(locale) ?? true
            ? words
            : LedgerLocalizations._fallback(
                locale,
                () => RawWidgetsLocalizations.forLocale(locale),
              ),
      );

  @override
  bool shouldReload(_LedgerWordsDelegate old) =>
      old.words != words || old.supported != supported;
}
