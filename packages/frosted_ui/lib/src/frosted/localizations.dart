// The words only Frosted's parts say on their own: a card's labels, the
// composer's, the text menu's. The words every design system says (Close,
// Back, Cancel, Loading) are ui_core's RawWidgetsLocalizations. A part takes the
// caller's words when given, and these otherwise, so an app in another
// language installs a delegate for each and every part speaks it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/texts.dart';

/// The texts of Frosted's components, as Material's `MaterialLocalizations`.
/// They are in the 30 languages of `RawWidgetsLocalizations`, which has the
/// common ones, such as Done, Back or the name of a month.
///
/// To change some of them and keep the others in the user's language, extend
/// [FrostedLocalizationsEn] with [FrostedLocalizationsEn.forLocale]. Load your
/// class with a `LocalizationsDelegate<FrostedLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends FrostedLocalizationsEn {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get tryAgain => 'Once more';
/// }
/// ```
abstract class FrostedLocalizations {
  /// For subclasses.
  const FrostedLocalizations() : _translated = null;

  const FrostedLocalizations._(this._translated);

  // The texts in another language, for a subclass that changes some of them.
  final FrostedLocalizations? _translated;

  /// The texts at [context]: those of your app, or else Frosted's own in the
  /// reader's language.
  static FrostedLocalizations of(BuildContext context) {
    final words = Localizations.of<FrostedLocalizations>(
      context,
      FrostedLocalizations,
    );
    if (words != null && !identical(words, const FrostedLocalizationsEn())) {
      return words;
    }
    final own = RawTranslations.of(context, frostedTexts);
    return own.isEnglish
        ? const FrostedLocalizationsEn()
        : _FrostedLocalizationsShared(RawWidgetsLocalizations.of(context), own);
  }

  /// Frosted's own texts for [locale], the same that [of] gives without a
  /// delegate.
  static FrostedLocalizations forLocale(Locale locale) {
    final own = RawTranslations.forLocale(locale, frostedTexts);
    return own.isEnglish
        ? const FrostedLocalizationsEn()
        : _FrostedLocalizationsShared(
            RawWidgetsLocalizations.forLocale(locale),
            own,
          );
  }

  /// Loads Frosted's texts for every language. Install it beside
  /// `RawWidgetsLocalizations.delegate`, which says which language it is.
  static const LocalizationsDelegate<FrostedLocalizations> delegate =
      _FrostedLocalizationsDelegate();

  /// A finished step.
  String get done;

  /// The button of an error state.
  String get tryAgain;

  /// The label of a tab bar for a screen reader.
  String get sections;

  /// The label of the avatar in the top bar.
  String get profileAndSettings;

  /// The label of the bell in the top bar.
  String get notifications;

  /// The button to send in a composer.
  String get send;

  /// The button to stop a reply in a composer.
  String get stop;

  /// The microphone button in a composer.
  String get dictate;

  /// The button to attach a file in a composer.
  String get attach;

  /// The hint in an empty composer.
  String get message;

  /// The hint in an empty composer for an assistant.
  String get askAnything;

  /// The label of a row of filter chips for a screen reader.
  String get filters;

  /// The label of a month switch for a screen reader.
  String get month;

  /// The label of a row of quick actions for a screen reader.
  String get quickActions;

  /// The label of an icon picker for a screen reader.
  String get icon;

  /// The balance of a card.
  String get balance;

  /// The name on a card.
  String get name;

  /// Money received, above a comparison.
  String get moneyIn;

  /// Money spent, above a comparison.
  String get spent;

  /// The money that is left, in a comparison.
  String get kept;

  /// The dot for something unread.
  String get unread;

  /// The checkbox that selects all rows of a table.
  String get selectAll;

  /// The minus button of a number field for [what].
  String lower(String what);

  /// The plus button of a number field for [what].
  String raise(String what);

  /// The label of the bell with [count] unread notifications.
  String unreadNotifications(int count);

  /// A button whose action is running.
  String get working;

  // The finance parts' words round their figures. Each figure comes in
  // already written ("$1,150.00", "Oct 26", "42%"), so a language orders
  // the words round it as it reads.

  /// The label of a back button that goes to a [place], as in "Back to Home".
  String backTo(String place);

  /// The label of a meter over its budget, for a screen reader.
  String get overBudget;

  /// A [part] of a [whole], as in "$2,840 of $4,000".
  String partOf(String part, String whole);

  /// A day of the week that was kept, for a screen reader.
  String get dayComplete;

  /// A day of the week that was missed, for a screen reader.
  String get dayMissed;

  /// The current day of the week, for a screen reader.
  String get dayCurrent;

  /// A day of the week still to come, for a screen reader.
  String get dayUpcoming;

  /// The button to the page before.
  String get previous;

  /// The button to the next page.
  String get next;

  /// The number of a page.
  String page(int page, int count);

  /// The number of a step.
  String step(int step, int count);

  /// The button that removes a chip.
  String get remove;

  /// The button that removes the file called [name].
  String removeFile(String name) =>
      _translated?.removeFile(name) ?? '$remove $name';

  /// The value of a rating.
  String rating(num value, int max);

  /// The button to choose a file.
  String get chooseFile;

  /// The text beside that button.
  String get dropFile;

  /// The title of a date picker, and the hint of its field.
  String get selectDate;

  /// The title of a time picker, and the hint of its field.
  String get selectTime;

  /// The hint of a select without a selection.
  String get select;

  /// The label of the hours in a time picker. While it is "Hour", the reader
  /// sees ui_core's text in their language.
  String get hour;

  /// The label of the minutes in a time picker. While it is "Minute", the
  /// reader sees ui_core's text in their language.
  String get minute;

  /// Before noon. While it is "AM", the reader sees ui_core's text in their
  /// language.
  String get am;

  /// After noon. While it is "PM", the reader sees ui_core's text in their
  /// language.
  String get pm;

  /// Whether times have 24 hours.
  bool get alwaysUse24HourFormat;

  /// The name of a [month], from 1 to 12.
  String monthName(int month);

  /// A whole date, as in "Monday, November 9, 2026".
  String fullDate(DateTime date);

  /// A date in a field, as in "Nov 9, 2026".
  String shortDate(DateTime date);

  /// A time in a field, as in "9:05 AM", or "09:05" with 24 hours.
  String time(int hour, int minute);

  /// A chart's series for a screen reader, as in "Sales: 12 to 18, high 20, low
  /// 10".
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  });

  /// A chart without data.
  String get noData;

  /// A slice of a pie chart for a screen reader, as in "Rent, 40%".
  String sliceShare(String name, int percent);

  /// The label of the boxes for a one-time code.
  String get oneTimeCode;

  /// The hint in the field of the command palette.
  String get searchCommands;

  /// The button that starts a carousel.
  String get play;

  /// The button that stops a carousel.
  String get pause;

  /// The label of the handle by which a row is dragged.
  String get reorder;

  /// Moves a row up by one place.
  String get moveUp;

  /// Moves a row down by one place.
  String get moveDown;

  /// The label of the divider in a split view.
  String get resize;

  /// The slider for the hue in a colour picker.
  String get hue;

  /// The slider for the opacity in a colour picker.
  String get opacity;

  /// The field for the hex code in a colour picker.
  String get hex;

  /// The checkbox of a table's row.
  String get selectRow;

  /// The text while a list is pulled, before it is far enough.
  String get pullToRefresh;

  /// The text while a list is pulled far enough.
  String get releaseToRefresh;

  /// An avatar group for a screen reader: the [names] that it shows and how
  /// many [more] there are, as in "Ana, Kai and 3 more".
  String namesAndMore(String names, int more) =>
      _translated?.namesAndMore(names, more) ?? '$names and $more more';
}

/// The English texts.
class FrostedLocalizationsEn extends FrostedLocalizations {
  /// The English texts.
  const FrostedLocalizationsEn();

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  FrostedLocalizationsEn.forLocale(Locale locale)
    : super._(FrostedLocalizations.forLocale(locale));

  @override
  String get done => _translated?.done ?? 'Done';

  @override
  String get tryAgain => _translated?.tryAgain ?? 'Try again';

  @override
  String get sections => _translated?.sections ?? 'Sections';

  @override
  String get profileAndSettings =>
      _translated?.profileAndSettings ?? 'Profile and settings';

  @override
  String get notifications => _translated?.notifications ?? 'Notifications';

  @override
  String get send => _translated?.send ?? 'Send';

  @override
  String get stop => _translated?.stop ?? 'Stop';

  @override
  String get dictate => _translated?.dictate ?? 'Dictate';

  @override
  String get attach => _translated?.attach ?? 'Attach';

  @override
  String get message => _translated?.message ?? 'Message';

  @override
  String get askAnything => _translated?.askAnything ?? 'Ask anything';

  @override
  String get filters => _translated?.filters ?? 'Filters';

  @override
  String get month => _translated?.month ?? 'Month';

  @override
  String get quickActions => _translated?.quickActions ?? 'Quick actions';

  @override
  String get icon => _translated?.icon ?? 'Icon';

  @override
  String get balance => _translated?.balance ?? 'Balance';

  @override
  String get name => _translated?.name ?? 'Name';

  @override
  String get moneyIn => _translated?.moneyIn ?? 'Money in';

  @override
  String get spent => _translated?.spent ?? 'Spent';

  @override
  String get kept => _translated?.kept ?? 'Kept';

  @override
  String get unread => _translated?.unread ?? 'Unread';

  @override
  String get selectAll => _translated?.selectAll ?? 'Select all';

  @override
  String lower(String what) => _translated?.lower(what) ?? 'Lower $what';

  @override
  String raise(String what) => _translated?.raise(what) ?? 'Raise $what';

  @override
  String unreadNotifications(int count) =>
      _translated?.unreadNotifications(count) ??
      (count > 0 ? 'Notifications, $count unread' : 'Notifications');

  @override
  String get working => _translated?.working ?? 'Working…';

  @override
  String backTo(String place) => _translated?.backTo(place) ?? 'Back to $place';

  @override
  String get overBudget => _translated?.overBudget ?? 'Over budget';

  @override
  String partOf(String part, String whole) =>
      _translated?.partOf(part, whole) ?? '$part of $whole';

  @override
  String get dayComplete => _translated?.dayComplete ?? 'kept';

  @override
  String get dayMissed => _translated?.dayMissed ?? 'missed';

  @override
  String get dayCurrent => _translated?.dayCurrent ?? 'today';

  @override
  String get dayUpcoming => _translated?.dayUpcoming ?? 'to come';

  @override
  String get previous => _translated?.previous ?? 'Previous';

  @override
  String get next => _translated?.next ?? 'Next';

  @override
  String page(int page, int count) =>
      _translated?.page(page, count) ?? 'Page $page of $count';

  @override
  String step(int step, int count) =>
      _translated?.step(step, count) ?? 'Step $step of $count';

  @override
  String get remove => _translated?.remove ?? 'Remove';

  @override
  String rating(num value, int max) =>
      _translated?.rating(value, max) ?? '$value of $max';

  @override
  String get chooseFile => _translated?.chooseFile ?? 'Choose a file';

  @override
  String get dropFile => _translated?.dropFile ?? 'or drop it here';

  @override
  String get selectDate => _translated?.selectDate ?? 'Select a date';

  @override
  String get selectTime => _translated?.selectTime ?? 'Select a time';

  @override
  String get select => _translated?.select ?? 'Select';

  @override
  String get hour => _translated?.hour ?? 'Hour';

  @override
  String get minute => _translated?.minute ?? 'Minute';

  @override
  String get am => _translated?.am ?? 'AM';

  @override
  String get pm => _translated?.pm ?? 'PM';

  @override
  bool get alwaysUse24HourFormat => false;

  static const _months = [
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

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  String monthName(int month) =>
      _translated?.monthName(month) ?? _months[month - 1];

  @override
  String fullDate(DateTime date) =>
      _translated?.fullDate(date) ??
      '${_days[date.weekday - 1]}, ${monthName(date.month)} ${date.day}, ${date.year}';

  @override
  String shortDate(DateTime date) =>
      _translated?.shortDate(date) ??
      '${monthName(date.month).substring(0, 3)} ${date.day}, ${date.year}';

  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) =>
      _translated?.seriesSummary(
        name: name,
        first: first,
        last: last,
        high: high,
        low: low,
      ) ??
      '$name: $first to $last, high $high, low $low';

  @override
  String get noData => _translated?.noData ?? 'No data';

  @override
  String sliceShare(String name, int percent) =>
      _translated?.sliceShare(name, percent) ?? '$name, $percent%';

  @override
  String get oneTimeCode => _translated?.oneTimeCode ?? 'One-time code';

  @override
  String get searchCommands =>
      _translated?.searchCommands ?? 'Type a command or search';

  @override
  String get play => _translated?.play ?? 'Play';

  @override
  String get pause => _translated?.pause ?? 'Pause';

  @override
  String get reorder => _translated?.reorder ?? 'Reorder';

  @override
  String get moveUp => _translated?.moveUp ?? 'Move up';

  @override
  String get moveDown => _translated?.moveDown ?? 'Move down';

  @override
  String get resize => _translated?.resize ?? 'Resize';

  @override
  String get hue => _translated?.hue ?? 'Hue';

  @override
  String get opacity => _translated?.opacity ?? 'Opacity';

  @override
  String get hex => _translated?.hex ?? 'Hex';

  @override
  String get selectRow => _translated?.selectRow ?? 'Select row';

  @override
  String get pullToRefresh => _translated?.pullToRefresh ?? 'Pull to refresh';

  @override
  String get releaseToRefresh =>
      _translated?.releaseToRefresh ?? 'Release to refresh';

  @override
  String time(int hour, int minute) {
    if (_translated case final words?) return words.time(hour, minute);
    final mm = minute.toString().padLeft(2, '0');
    if (alwaysUse24HourFormat) return '${hour.toString().padLeft(2, '0')}:$mm';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:$mm ${hour < 12 ? am : pm}';
  }
}

/// The texts for another language when your app gives none: ui_core's where it
/// has them, or else Frosted's own.
class _FrostedLocalizationsShared extends FrostedLocalizationsEn {
  const _FrostedLocalizationsShared(this._shared, this._own);

  final RawWidgetsLocalizations _shared;
  final RawTranslations _own;

  @override
  String get sections => _shared.tabBarLabel;

  @override
  String get profileAndSettings => _shared.profileAndSettingsLabel;

  @override
  String get send => _shared.sendButtonLabel;

  @override
  String get stop => _shared.stopButtonLabel;

  @override
  String get dictate => _shared.dictateButtonLabel;

  @override
  String get attach => _shared.attachFileButtonLabel;

  @override
  String get message => _shared.messageFieldLabel;

  @override
  String get filters => _shared.filtersButtonLabel;

  @override
  String get icon => _shared.iconLabel;

  @override
  String get unread => _shared.unreadLabel;

  @override
  String get dayMissed => _shared.missedLabel;

  @override
  String get dayUpcoming => _shared.upcomingStepLabel;

  @override
  String get chooseFile => _shared.chooseFileButtonLabel;

  @override
  String get select => _shared.chooseOptionHint;

  @override
  String get noData => _shared.noDataLabel;

  @override
  String get searchCommands => _shared.commandPaletteHint;

  @override
  String get play => _shared.playButtonLabel;

  @override
  String get pause => _shared.pauseButtonLabel;

  @override
  String get reorder => _shared.dragHandleLabel;

  @override
  String get hex => _shared.hexColorLabel;

  @override
  String get selectRow => _shared.selectRowLabel;

  @override
  String get pullToRefresh => _shared.pullToRefreshLabel;

  @override
  String get releaseToRefresh => _shared.releaseToRefreshLabel;

  @override
  String get dayComplete => _shared.workStateLabel(RawWorkState.done);

  @override
  String get askAnything => _own.text('askAnything', super.askAnything);

  @override
  String get quickActions => _own.text('quickActions', super.quickActions);

  @override
  String get balance => _own.text('balance', super.balance);

  @override
  String get name => _own.text('name', super.name);

  @override
  String get moneyIn => _own.text('moneyIn', super.moneyIn);

  @override
  String get spent => _own.text('spent', super.spent);

  @override
  String get kept => _own.text('kept', super.kept);

  @override
  String get overBudget => _own.text('overBudget', super.overBudget);

  @override
  String get dropFile => _own.text('dropFile', super.dropFile);

  @override
  String get moveUp => _own.text('moveUp', super.moveUp);

  @override
  String get moveDown => _own.text('moveDown', super.moveDown);

  @override
  String partOf(String part, String whole) => _own.text(
    'partOf',
    super.partOf(part, whole),
    {'part': part, 'whole': whole},
  );

  @override
  String lower(String what) => _shared.decreaseForLabel(what);

  @override
  String raise(String what) => _shared.increaseForLabel(what);

  @override
  String removeFile(String name) => _shared.removeForLabel(name);

  @override
  String monthName(int month) => _shared.formatMonth(DateTime(2000, month));

  @override
  String time(int hour, int minute) => _shared.formatTimeOfDay(
    RawTimeOfDay(hour: hour, minute: minute),
    alwaysUse24HourFormat: alwaysUse24HourFormat,
  );

  @override
  String get done => _shared.doneButtonLabel;

  @override
  String get tryAgain => _shared.retryButtonLabel;

  @override
  String get notifications => _shared.toasterRegionLabel;

  @override
  String get month => _shared.dateFieldMonthLabel;

  @override
  String get selectAll => _shared.selectAllButtonLabel;

  @override
  String unreadNotifications(int count) => count > 0
      ? '$notifications${_shared.listSeparator}${_shared.newCountLabel(count)}'
      : notifications;

  @override
  String namesAndMore(String names, int more) =>
      '$names${_shared.listSeparator}+${_shared.formatDecimal(more)}';

  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) =>
      '$name: ${_shared.chartRangeLabel(first, last)}'
      '${_shared.listSeparator}${_shared.chartExtremesLabel(low, high)}';

  @override
  String sliceShare(String name, int percent) =>
      '$name${_shared.listSeparator}${_shared.formatPercent(percent / 100)}';

  @override
  String get working => _shared.loadingLabel;

  @override
  String backTo(String place) => _shared.backToLabel(place);

  @override
  String get dayCurrent => _shared.currentDateLabel;

  @override
  String get previous => _shared.previousPageTooltip;

  @override
  String get next => _shared.nextPageTooltip;

  @override
  String page(int page, int count) => _shared.positionLabel(page, count);

  @override
  String step(int step, int count) => _shared.tourStepLabel(step, count);

  @override
  String get remove => _shared.tagInputDeleteLabel;

  @override
  String rating(num value, int max) =>
      _shared.ratingValueLabel(value.toDouble(), max);

  @override
  String get selectDate => _shared.datePickerHelpText;

  @override
  String get selectTime => _shared.timePickerDialHelpText;

  @override
  String get hour => _shared.timePickerHourLabel;

  @override
  String get minute => _shared.timePickerMinuteLabel;

  @override
  String get am => _shared.anteMeridiemAbbreviation;

  @override
  String get pm => _shared.postMeridiemAbbreviation;

  @override
  String fullDate(DateTime date) => _shared.formatFullDate(date);

  @override
  String shortDate(DateTime date) => _shared.formatMediumDate(date);

  @override
  String get oneTimeCode => _shared.oneTimeCodeLabel;

  @override
  String get resize => _shared.splitViewHandleLabel;

  @override
  String get hue => _shared.colorChannelLabel(RawColorChannel.hue);

  @override
  String get opacity => _shared.colorChannelLabel(RawColorChannel.alpha);
}

class _FrostedLocalizationsDelegate
    extends LocalizationsDelegate<FrostedLocalizations> {
  const _FrostedLocalizationsDelegate();

  // Every locale: the shared words come from RawWidgetsLocalizations, and an
  // app missing a delegate for its locale is warned at startup.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FrostedLocalizations> load(Locale locale) =>
      SynchronousFuture<FrostedLocalizations>(const FrostedLocalizationsEn());

  @override
  bool shouldReload(_FrostedLocalizationsDelegate old) => false;
}
