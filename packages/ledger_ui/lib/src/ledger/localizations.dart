import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';

/// The words only Ledger's parts say when the caller gives none: a statement
/// slip's "Statement balance", a composer's "Send", a card's "Card number", a
/// chart's name. The words every look shares (Cancel, Close, Loading, the
/// months) are ui_core's `RawWidgetsLocalizations`, in its 30 languages.
///
/// English is built in. An app in another language extends this class,
/// overrides the words it translates, and registers it with [delegateOf]:
///
/// ```dart
/// MaterialApp(localizationsDelegates: [LedgerLocalizations.delegateOf(germanWords, isSupported: (l) => l.languageCode == 'de'), RawWidgetsLocalizations.delegate], home: const HomePage())
/// ```
class LedgerLocalizations {
  /// Ledger's words in English, for a subclass to override.
  const LedgerLocalizations();

  /// The words in force at [context]: the app's own when its
  /// `localizationsDelegates` load a [LedgerLocalizations] ([delegateOf]),
  /// else English.
  static LedgerLocalizations of(BuildContext context) =>
      Localizations.of<LedgerLocalizations>(context, LedgerLocalizations) ??
      const LedgerLocalizations();

  /// A delegate for an app's `localizationsDelegates` that loads [words] in
  /// the locales [isSupported] accepts (every locale when null) and Ledger's
  /// English in the others, so it stands in every locale the app supports.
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

  /// An action bar's words while it works (`LedgerActionBar`).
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
        supported?.call(locale) ?? true ? words : const LedgerLocalizations(),
      );

  @override
  bool shouldReload(_LedgerWordsDelegate old) =>
      old.words != words || old.supported != supported;
}
