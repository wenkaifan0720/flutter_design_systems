import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'components/week-strip/week_strip.dart' show LedgerDayMark;
import 'internal/texts.dart';

/// The texts that Ledger's components show when you give none, such as
/// "Pending". They are in the 30 languages of [RawWidgetsLocalizations], which
/// has the common ones such as Cancel and Close.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [LedgerLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<LedgerLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends LedgerLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get composerHint => 'Ask about your money';
/// }
/// ```
class LedgerLocalizations {
  /// The English texts.
  const LedgerLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  LedgerLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final LedgerLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static LedgerLocalizations? _translation(Locale locale) {
    final own = RawTranslations.forLocale(locale, ledgerTexts);
    if (own.isEnglish) return null;
    return _LedgerLocalizationsShared(
      RawWidgetsLocalizations.forLocale(locale),
      own,
    );
  }

  /// The texts at [context].
  ///
  /// In a language without a [delegateOf], they are ui_core's where it has them,
  /// or else Ledger's own.
  static LedgerLocalizations of(BuildContext context) {
    final words = Localizations.of<LedgerLocalizations>(
      context,
      LedgerLocalizations,
    );
    if (words != null && words is! _LedgerNoWords) return words;
    final own = RawTranslations.of(context, ledgerTexts);
    return own.isEnglish
        ? const LedgerLocalizations()
        : _LedgerLocalizationsShared(RawWidgetsLocalizations.of(context), own);
  }

  /// Puts [words] into an app's `localizationsDelegates`, for the languages
  /// that [isSupported] accepts; null accepts every one.
  static LocalizationsDelegate<LedgerLocalizations> delegateOf(
    LedgerLocalizations words, {
    bool Function(Locale locale)? isSupported,
  }) => _LedgerWordsDelegate(words, isSupported);

  /// The text "Statement balance".
  @Deprecated('No component of Ledger shows it.')
  String get statementBalance => 'Statement balance';

  /// The text "Due".
  @Deprecated('No component of Ledger shows it.')
  String get due => 'Due';

  /// The text "Saved after".
  @Deprecated('No component of Ledger shows it.')
  String get savedAfter => 'Saved after';

  /// The hint of an empty [LedgerComposer].
  String get composerHint => _translated?.composerHint ?? 'Write a message';

  /// The send button of a [LedgerComposer].
  String get send => _translated?.send ?? 'Send';

  /// The attach button of a [LedgerComposer].
  String get attach => _translated?.attach ?? 'Attach';

  /// The stop button of a [LedgerComposer].
  String get stop => _translated?.stop ?? 'Stop';

  /// The voice message button of a [LedgerComposer].
  String get voiceMessage => _translated?.voiceMessage ?? 'Voice message';

  /// The text "Card number".
  @Deprecated('No component of Ledger shows it.')
  String get cardNumber => 'Card number';

  /// The text "Expires".
  @Deprecated('No component of Ledger shows it.')
  String get cardExpires => 'Expires';

  /// The text "CVC".
  @Deprecated('No component of Ledger shows it.')
  String get cardCvc => 'CVC';

  /// The text "Name on card".
  @Deprecated('No component of Ledger shows it.')
  String get nameOnCard => 'Name on card';

  /// The name of a [LedgerNetWorthChart] for a screen reader.
  String get netWorthChart =>
      _translated?.netWorthChart ?? 'Net worth by month';

  /// The name of a [LedgerCumulativeChart] for a screen reader.
  String get cumulativeChart =>
      _translated?.cumulativeChart ??
      'Spent through the month against the budget';

  /// The name of a [LedgerDayBars] for a screen reader.
  String get dayBars => _translated?.dayBars ?? 'Spent per day';

  /// The name of a [LedgerMonthLine] for a screen reader.
  String get monthLine => _translated?.monthLine ?? 'Balance through the month';

  /// The name of a [LedgerMonthBars] for a screen reader.
  String get monthBars => _translated?.monthBars ?? 'By month';

  /// The name of a [LedgerStepTotal] for a screen reader.
  String get stepTotal =>
      _translated?.stepTotal ?? 'Bills summed as they fall due';

  /// The name of a [LedgerGoalChart] for a screen reader.
  String get goalChart =>
      _translated?.goalChart ?? 'Saved over time against the target';

  /// The name of a [LedgerGauge] for a screen reader.
  String get spent => _translated?.spent ?? 'Spent';

  /// The name of a [LedgerStackBar] for a screen reader.
  String get allocation => _translated?.allocation ?? 'Allocation';

  /// The text "Budget".
  @Deprecated('No component of Ledger shows it.')
  String get budget => 'Budget';

  /// The text "Saved".
  @Deprecated('No component of Ledger shows it.')
  String get saved => 'Saved';

  /// The tag of an unread [LedgerNoteRow].
  String get unread => _translated?.unread ?? 'New';

  /// The title of a [LedgerSuggestion].
  String get suggested => _translated?.suggested ?? 'Suggested';

  /// The button of a [LedgerSuggestion].
  String get use => _translated?.use ?? 'Use';

  /// A [LedgerSuggestion] for a screen reader, such as "Use the suggested $40".
  String suggestionLabel(String action, String title, String figure) =>
      _translated?.suggestionLabel(action, title, figure) ??
      '$action the ${title.toLowerCase()} $figure';

  /// The name of a [LedgerIconPicker] for a screen reader.
  String get icon => _translated?.icon ?? 'Icon';

  /// The name of a [LedgerWays] for a screen reader.
  String get waysToMoveMoney =>
      _translated?.waysToMoveMoney ?? 'Ways to move money';

  /// What a [LedgerActionBar] says while it is busy.
  String get working => _translated?.working ?? 'Working…';

  /// What a [LedgerTransactionRow] says before the payment is booked.
  String get pending => _translated?.pending ?? 'Pending';

  /// The hint of a [LedgerFileUpload].
  String get attachHint => _translated?.attachHint ?? 'Attach a photo or a PDF';

  /// The label of a date field.
  String get date => _translated?.date ?? 'Date';

  /// The name of a [LedgerWeekStrip] for a screen reader.
  String get thisWeek => _translated?.thisWeek ?? 'This week';

  /// The hint of a [LedgerCommandPalette].
  String get commandHint =>
      _translated?.commandHint ?? 'Type a command or search';

  /// The filter button of a [LedgerSearchEntry].
  String get filters => _translated?.filters ?? 'Filters';

  /// The name of the avatar that opens the profile and the settings.
  String get profileAndSettings =>
      _translated?.profileAndSettings ?? 'Profile and settings';

  /// The name of a [LedgerPagination] or [LedgerPageDots] for a screen reader.
  String get pages => _translated?.pages ?? 'Pages';

  /// The name of a [LedgerBreadcrumb] for a screen reader.
  String get breadcrumb => _translated?.breadcrumb ?? 'Breadcrumb';

  /// The name of the menu that chooses a page of a table.
  String get choosePage => _translated?.choosePage ?? 'Choose the page';

  /// What a screen reader offers in place of pulling down to refresh.
  String get fetchAgain => _translated?.fetchAgain ?? 'Fetch again';

  /// What is shown while a pull to refresh is loading.
  String get fetching => _translated?.fetching ?? 'Fetching';

  /// What a screen reader says when a pull to refresh is done.
  String get fetched => _translated?.fetched ?? 'Fetched';

  /// What is shown while the page is pulled down.
  String get pullToFetch => _translated?.pullToFetch ?? 'Pull to fetch';

  /// What is shown once letting go would refresh the page.
  String get letGoToFetch => _translated?.letGoToFetch ?? 'Let go to fetch';

  /// The button of a dialog that only informs.
  String get gotIt => _translated?.gotIt ?? 'Got it';

  /// What a select shows before something is chosen.
  String get chooseOne => _translated?.chooseOne ?? 'Choose one';

  /// What a screen reader adds to the last page of a [LedgerBreadcrumb].
  String get currentPage => _translated?.currentPage ?? 'Current page';

  /// The minus button of the [LedgerStepper] called [label].
  String lower(String label) => _translated?.lower(label) ?? 'Lower $label';

  /// The plus button of the [LedgerStepper] called [label].
  String raise(String label) => _translated?.raise(label) ?? 'Raise $label';

  /// The label of the first day of a range.
  String get rangeFrom => _translated?.rangeFrom ?? 'From';

  /// The label of the last day of a range.
  String get rangeTo => _translated?.rangeTo ?? 'To';

  /// How many [nights] a range of days has.
  String nightsLabel(int nights) =>
      _translated?.nightsLabel(nights) ?? '${_digits(nights)} nights';

  /// A [day] of a [LedgerWeekStrip] for a screen reader, such as "Monday kept".
  String dayMarkLabel(String day, LedgerDayMark mark) =>
      _translated?.dayMarkLabel(day, mark) ??
      switch (mark) {
        LedgerDayMark.kept => '$day kept',
        LedgerDayMark.missed => '$day missed',
        LedgerDayMark.today => '$day today, still to do',
        LedgerDayMark.upcoming => '$day to come',
      };

  /// What a screen reader says of a finished entry of a [LedgerTimeline].
  String get timelineDone => _translated?.timelineDone ?? 'done';

  /// What a screen reader says of the current entry of a [LedgerTimeline].
  String get timelineUnderWay => _translated?.timelineUnderWay ?? 'under way';

  /// What a screen reader says of a coming entry of a [LedgerTimeline].
  String get timelineToCome => _translated?.timelineToCome ?? 'to come';

  /// The name of the back button that leads to [place].
  String backTo(String place) => _translated?.backTo(place) ?? 'Back to $place';

  /// The name of the button for [page] in a [LedgerPagination].
  String pageLabel(int page, int count) =>
      _translated?.pageLabel(page, count) ?? 'Page ${_digits(page)}';

  /// The [names] of a [LedgerAvatarStack] for a screen reader, and how many
  /// [more] there are.
  String avatarsLabel(List<String> names, int more) {
    if (_translated case final words?) return words.avatarsLabel(names, more);
    if (more > 0) return '${names.join(', ')} and ${_digits(more)} more';
    return names.length == 1
        ? names.first
        : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  }

  /// The name of the logo that leads to the first page, with the app's [name].
  String homeLabel(String name) =>
      _translated?.homeLabel(name) ?? '$name, home';

  /// What a screen reader adds to an unread [LedgerNoteRow].
  String get unreadState => _translated?.unreadState ?? 'unread';

  /// A badge's [count] for a screen reader.
  String unreadCount(int count) =>
      _translated?.unreadCount(count) ?? '${_digits(count)} unread';

  /// What a day adds up to, from an [amount] that is already text.
  String netLabel(String amount) =>
      _translated?.netLabel(amount) ?? 'Net $amount';

  /// The button that removes the file called [name].
  String removeFile(String name) =>
      _translated?.removeFile(name) ?? 'Remove $name';

  /// A [LedgerBell] with [unread] new notifications, for a screen reader.
  String notificationsLabel(int unread) =>
      _translated?.notificationsLabel(unread) ??
      'Notifications, ${_digits(unread)} unread';

  /// How many filters of a search are on.
  String filtersInForce(int count) =>
      _translated?.filtersInForce(count) ?? '${_digits(count)} in force';

  /// The text below the sum in the middle of a [LedgerPieChart]; null shows
  /// none.
  String? get pieTotal => _translated != null ? _translated.pieTotal : 'Total';

  // A count in the reader's digits: English's here, the reader's in another
  // language.
  String _digits(int n) =>
      _translated?._digits(n) ??
      const DefaultRawWidgetsLocalizations().formatDecimal(n);
}

// Ledger's texts in another language when the app gives none: ui_core's where
// it has them, or else Ledger's own.
class _LedgerLocalizationsShared extends LedgerLocalizations {
  const _LedgerLocalizationsShared(this._shared, this._own);

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;

  @override
  String get composerHint => _shared.messageFieldHint;

  @override
  String get send => _shared.sendButtonLabel;

  @override
  String get attach => _shared.attachFileButtonLabel;

  @override
  String get stop => _shared.stopButtonLabel;

  @override
  String get voiceMessage => _shared.voiceMessageLabel;

  @override
  String get netWorthChart => _own.text('netWorthChart', super.netWorthChart);

  @override
  String get cumulativeChart =>
      _own.text('cumulativeChart', super.cumulativeChart);

  @override
  String get dayBars => _own.text('dayBars', super.dayBars);

  @override
  String get monthLine => _own.text('monthLine', super.monthLine);

  @override
  String get monthBars => _own.text('monthBars', super.monthBars);

  @override
  String get stepTotal => _own.text('stepTotal', super.stepTotal);

  @override
  String get goalChart => _own.text('goalChart', super.goalChart);

  @override
  String get spent => _own.text('spent', super.spent);

  @override
  String get allocation => _own.text('allocation', super.allocation);

  @override
  String get unread => _shared.newLabel;

  @override
  String get suggested => _own.text('suggested', super.suggested);

  @override
  String get use => _own.text('use', super.use);

  @override
  String suggestionLabel(String action, String title, String figure) =>
      [action, title, figure].join(_shared.listSeparator);

  @override
  String get icon => _shared.iconLabel;

  @override
  String get waysToMoveMoney =>
      _own.text('waysToMoveMoney', super.waysToMoveMoney);

  @override
  String get working => _shared.loadingLabel;

  @override
  String get pending => _own.text('pending', super.pending);

  @override
  String get attachHint => _own.text('attachHint', super.attachHint);

  @override
  String get date => _shared.unspecifiedDate;

  @override
  String get thisWeek => _own.text('thisWeek', super.thisWeek);

  @override
  String get commandHint => _shared.commandPaletteHint;

  @override
  String get filters => _shared.filtersButtonLabel;

  @override
  String get profileAndSettings => _shared.profileAndSettingsLabel;

  @override
  String get pages => _shared.paginationLabel;

  @override
  String get breadcrumb => _shared.breadcrumbLabel;

  @override
  String get choosePage => _shared.selectAllButtonLabel;

  @override
  String get fetchAgain => _shared.refreshLabel;

  @override
  String get fetching => _shared.refreshingMessage;

  @override
  String get fetched => _shared.refreshedMessage;

  @override
  String get pullToFetch => _shared.pullToRefreshLabel;

  @override
  String get letGoToFetch => _shared.releaseToRefreshLabel;

  @override
  String get gotIt => _shared.gotItButtonLabel;

  @override
  String get chooseOne => _shared.chooseOptionHint;

  @override
  String get currentPage => _shared.currentPageLabel;

  @override
  String lower(String label) => _shared.decreaseForLabel(label);

  @override
  String raise(String label) => _shared.increaseForLabel(label);

  @override
  String get rangeFrom => _shared.dateRangeStartLabel;

  @override
  String get rangeTo => _shared.dateRangeEndLabel;

  @override
  String nightsLabel(int nights) => _shared.nightCountLabel(nights);

  @override
  String dayMarkLabel(String day, LedgerDayMark mark) => [
    day,
    ...switch (mark) {
      LedgerDayMark.kept => [timelineDone],
      LedgerDayMark.missed => [_shared.missedLabel],
      LedgerDayMark.today => [
        _shared.currentDateLabel,
        _shared.notStartedLabel,
      ],
      LedgerDayMark.upcoming => [timelineToCome],
    },
  ].join(_shared.listSeparator);

  @override
  String get timelineDone => _shared.workStateLabel(RawWorkState.done);

  @override
  String get timelineUnderWay => _shared.currentStepLabel;

  @override
  String get timelineToCome => _shared.upcomingStepLabel;

  @override
  String backTo(String place) => _shared.backToLabel(place);

  @override
  String pageLabel(int page, int count) => _shared.positionLabel(page, count);

  @override
  String avatarsLabel(List<String> names, int more) =>
      [...names, if (more > 0) '+${_digits(more)}'].join(_shared.listSeparator);

  @override
  String homeLabel(String name) =>
      _own.text('homeLabel', super.homeLabel(name), {'name': name});

  @override
  String get unreadState => _shared.unreadLabel;

  @override
  String unreadCount(int count) => _own.text(
    'unreadCount',
    super.unreadCount(count),
    {'count': _digits(count)},
  );

  @override
  String netLabel(String amount) =>
      _own.text('netLabel', super.netLabel(amount), {'amount': amount});

  @override
  String removeFile(String name) => _shared.removeForLabel(name);

  @override
  String notificationsLabel(int unread) => _own.text(
    'notificationsLabel',
    super.notificationsLabel(unread),
    {'count': _digits(unread)},
  );

  @override
  String filtersInForce(int count) => _own.text(
    'filtersInForce',
    super.filtersInForce(count),
    {'count': _digits(count)},
  );

  @override
  String get pieTotal => _shared.totalLabel;

  @override
  String _digits(int n) => _shared.formatDecimal(n);
}

// What a delegate of the app's loads in a locale it leaves out: English,
// which [LedgerLocalizations.of] reads as no words of the app's.
class _LedgerNoWords extends LedgerLocalizations {
  const _LedgerNoWords();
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
        supported?.call(locale) ?? true ? words : const _LedgerNoWords(),
      );

  @override
  bool shouldReload(_LedgerWordsDelegate old) =>
      old.words != words || old.supported != supported;
}
