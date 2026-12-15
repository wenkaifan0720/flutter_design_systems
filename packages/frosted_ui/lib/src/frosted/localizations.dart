// The words only Frosted's parts say on their own: a card's labels, the
// composer's, the text menu's. The words every design system says (Close,
// Back, Cancel, Loading) are ui_core's RawWidgetsLocalizations. A part takes the
// caller's words when given, and these otherwise, so an app in another
// language installs a delegate for each and every part speaks it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The strings Frosted's own parts say when the caller gives none (a card's
/// number and CVC, the composer's Send, the text menu's Cut and Copy), as
/// Material's `MaterialLocalizations` are. The strings every design system
/// shares (Close, Back, Cancel, Today) are ui_core's `RawWidgetsLocalizations`.
/// English ships ([FrostedLocalizationsEn]); another language is a subclass
/// and a delegate that loads it. ui_core speaks the shared words in 30
/// languages (`RawWidgetsLocalizations.delegate`); an app words them its own way
/// with a `DefaultRawWidgetsLocalizations` subclass. [delegate] serves every
/// locale with the English words: where a part says a word every design
/// system shares (Done, Try again, a day's or a month's name, a time, the
/// time wheel's columns), a reader of another language hears
/// `RawWidgetsLocalizations`' word for it, unless the app gives Frosted words of
/// its own. So do Frosted's own words that ui_core has too (Select all, Back,
/// Previous page, Remove, Hour), with [delegate] or with no delegate
/// installed; the rest are English.
///
/// ```dart
/// MaterialApp(
///   localizationsDelegates: const [
///     FrostedLocalizations.delegate,
///     RawWidgetsLocalizations.delegate,
///   ],
///   home: home,
/// )
/// ```
abstract class FrostedLocalizations {
  /// Const constructor, for subclasses.
  const FrostedLocalizations();

  /// The strings in force at [context]: the app's installed delegate's, else
  /// English, with ui_core's words in another language where it has them.
  static FrostedLocalizations of(BuildContext context) {
    final words = Localizations.of<FrostedLocalizations>(
      context,
      FrostedLocalizations,
    );
    if (words != null && !identical(words, const FrostedLocalizationsEn())) {
      return words;
    }
    return (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
        ? const FrostedLocalizationsEn()
        : _FrostedLocalizationsShared(RawWidgetsLocalizations.of(context));
  }

  /// Loads Frosted's English words, for every locale: an app in any
  /// language installs it beside `RawWidgetsLocalizations.delegate`, and the
  /// words the two share come from `RawWidgetsLocalizations` in the reader's
  /// language.
  static const LocalizationsDelegate<FrostedLocalizations> delegate =
      _FrostedLocalizationsDelegate();

  /// What a finished step says.
  String get done;

  /// The error state's way to try again.
  String get tryAgain;

  /// A tab bar's spoken name.
  String get sections;

  /// The avatar in the app bar.
  String get profileAndSettings;

  /// The bell in the app bar.
  String get notifications;

  /// A composer's send.
  String get send;

  /// A composer's stop while a reply streams.
  String get stop;

  /// A composer's microphone.
  String get dictate;

  /// A composer's attach.
  String get attach;

  /// An empty composer's hint.
  String get message;

  /// An empty composer's hint when it talks to an assistant.
  String get askAnything;

  /// A row of filter chips' spoken name.
  String get filters;

  /// A month switch's spoken name.
  String get month;

  /// A row of quick actions' spoken name.
  String get quickActions;

  /// An icon picker's spoken name.
  String get icon;

  /// A card's balance.
  String get balance;

  /// A card's holder.
  String get name;

  /// Money in, over a split of in and out.
  String get moneyIn;

  /// Money out, over the same split.
  String get spent;

  /// The kept share of a split, named.
  String get kept;

  /// An unread note's dot.
  String get unread;

  /// Select all: a table's checkbox over every row. (The text menu says
  /// Material's word, in the app's language.)
  String get selectAll;

  /// A number field's minus, for [what].
  String lower(String what);

  /// A number field's plus, for [what].
  String raise(String what);

  /// The bell with [count] unread.
  String unreadNotifications(int count);

  /// An act whose work is under way.
  String get working;

  // The finance parts' words round their figures. Each figure comes in
  // already written ("$1,150.00", "Oct 26", "42%"), so a language orders
  // the words round it as it reads.

  /// A back button's spoken name toward [place]: "Back to Home".
  String backTo(String place);

  /// A budget pane's meter past its budget, to a screen reader.
  String get overBudget;

  /// [part] of [whole]: "$2,840 of $4,000", a goal's or a budget's progress.
  String partOf(String part, String whole);

  /// A week day that was kept, to a screen reader after its date.
  String get dayComplete;

  /// A week day that was missed, to a screen reader after its date.
  String get dayMissed;

  /// Today in a week strip, to a screen reader after its date.
  String get dayCurrent;

  /// A week day still to come, to a screen reader after its date.
  String get dayUpcoming;

  /// The step back through pages.
  String get previous;

  /// The step on through pages.
  String get next;

  /// A page's place among [count].
  String page(int page, int count);

  /// A step's place among [count].
  String step(int step, int count);

  /// A chip's remove button.
  String get remove;

  /// A rating's value out of [max].
  String rating(num value, int max);

  /// A file drop's button.
  String get chooseFile;

  /// A file drop's invitation, beside its button.
  String get dropFile;

  /// A date picker's title and its field's prompt.
  String get selectDate;

  /// A time picker's title and its field's prompt.
  String get selectTime;

  /// A select's prompt before anything is chosen.
  String get select;

  /// The time wheel's hour column. Left at English ("Hour"), the wheel says
  /// ui_core's `RawWidgetsLocalizations` word in the reader's language
  /// (`timePickerHourLabel`).
  String get hour;

  /// The time wheel's minute column. Left at English ("Minute"), the wheel says
  /// `RawWidgetsLocalizations`' word in the reader's language
  /// (`timePickerMinuteLabel`).
  String get minute;

  /// Before noon. Left at English, the time wheel says
  /// `RawWidgetsLocalizations`' (`anteMeridiemAbbreviation`, and
  /// `timeFieldDayPeriodLabel` for the column).
  String get am;

  /// After noon. Left at English, the time wheel says
  /// `RawWidgetsLocalizations`' (`postMeridiemAbbreviation`, and
  /// `timeFieldDayPeriodLabel` for the column).
  String get pm;

  /// Whether times are told on a 24-hour clock.
  bool get alwaysUse24HourFormat;

  /// A month's name, January 1 to December 12.
  String monthName(int month);

  /// A day as the calendar says it: "Monday, November 9, 2026".
  String fullDate(DateTime date);

  /// A day as a field shows it: "Nov 9, 2026".
  String shortDate(DateTime date);

  /// A time as a field shows it: "9:05 AM", or "09:05" on a 24-hour clock.
  String time(int hour, int minute);

  /// A chart's series read aloud: its name, where it starts and ends, its
  /// high and its low (Sales: 12 to 18, high 20, low 10).
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  });

  /// What a chart with nothing to plot says.
  String get noData;

  /// A slice of a pie read aloud: its name and its share (Rent, 40%).
  String sliceShare(String name, int percent);

  /// A one-time code's boxes, read as one field.
  String get oneTimeCode;

  /// The command palette's field.
  String get searchCommands;

  /// Starts a carousel turning.
  String get play;

  /// Stops a carousel turning.
  String get pause;

  /// A row's drag handle.
  String get reorder;

  /// Moves a row one place up.
  String get moveUp;

  /// Moves a row one place down.
  String get moveDown;

  /// A split view's divider.
  String get resize;

  /// A colour picker's hue slider.
  String get hue;

  /// A colour picker's opacity slider.
  String get opacity;

  /// A colour picker's hex field.
  String get hex;

  /// A data table row's check.
  String get selectRow;

  /// A list's pull, before it is armed.
  String get pullToRefresh;

  /// A list's pull, once armed.
  String get releaseToRefresh;

  /// An avatar group to a screen reader: the [names] it shows, already
  /// joined, and the [more] it leaves out ("Ana, Kai and 3 more").
  String namesAndMore(String names, int more) => '$names and $more more';
}

/// Frosted's English words.
class FrostedLocalizationsEn extends FrostedLocalizations {
  /// The English words.
  const FrostedLocalizationsEn();

  @override
  String get done => 'Done';

  @override
  String get tryAgain => 'Try again';

  @override
  String get sections => 'Sections';

  @override
  String get profileAndSettings => 'Profile and settings';

  @override
  String get notifications => 'Notifications';

  @override
  String get send => 'Send';

  @override
  String get stop => 'Stop';

  @override
  String get dictate => 'Dictate';

  @override
  String get attach => 'Attach';

  @override
  String get message => 'Message';

  @override
  String get askAnything => 'Ask anything';

  @override
  String get filters => 'Filters';

  @override
  String get month => 'Month';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get icon => 'Icon';

  @override
  String get balance => 'Balance';

  @override
  String get name => 'Name';

  @override
  String get moneyIn => 'Money in';

  @override
  String get spent => 'Spent';

  @override
  String get kept => 'Kept';

  @override
  String get unread => 'Unread';

  @override
  String get selectAll => 'Select all';

  @override
  String lower(String what) => 'Lower $what';

  @override
  String raise(String what) => 'Raise $what';

  @override
  String unreadNotifications(int count) =>
      count > 0 ? 'Notifications, $count unread' : 'Notifications';

  @override
  String get working => 'Working…';

  @override
  String backTo(String place) => 'Back to $place';

  @override
  String get overBudget => 'Over budget';

  @override
  String partOf(String part, String whole) => '$part of $whole';

  @override
  String get dayComplete => 'kept';

  @override
  String get dayMissed => 'missed';

  @override
  String get dayCurrent => 'today';

  @override
  String get dayUpcoming => 'to come';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String page(int page, int count) => 'Page $page of $count';

  @override
  String step(int step, int count) => 'Step $step of $count';

  @override
  String get remove => 'Remove';

  @override
  String rating(num value, int max) => '$value of $max';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get dropFile => 'or drop it here';

  @override
  String get selectDate => 'Select a date';

  @override
  String get selectTime => 'Select a time';

  @override
  String get select => 'Select';

  @override
  String get hour => 'Hour';

  @override
  String get minute => 'Minute';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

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
  String monthName(int month) => _months[month - 1];

  @override
  String fullDate(DateTime date) =>
      '${_days[date.weekday - 1]}, ${monthName(date.month)} ${date.day}, ${date.year}';

  @override
  String shortDate(DateTime date) =>
      '${monthName(date.month).substring(0, 3)} ${date.day}, ${date.year}';

  @override
  String seriesSummary({
    required String name,
    required String first,
    required String last,
    required String high,
    required String low,
  }) => '$name: $first to $last, high $high, low $low';

  @override
  String get noData => 'No data';

  @override
  String sliceShare(String name, int percent) => '$name, $percent%';

  @override
  String get oneTimeCode => 'One-time code';

  @override
  String get searchCommands => 'Type a command or search';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get reorder => 'Reorder';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get resize => 'Resize';

  @override
  String get hue => 'Hue';

  @override
  String get opacity => 'Opacity';

  @override
  String get hex => 'Hex';

  @override
  String get selectRow => 'Select row';

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get releaseToRefresh => 'Release to refresh';

  @override
  String time(int hour, int minute) {
    final mm = minute.toString().padLeft(2, '0');
    if (alwaysUse24HourFormat) return '${hour.toString().padLeft(2, '0')}:$mm';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:$mm ${hour < 12 ? am : pm}';
  }
}

/// Frosted's words in another language when the app gives none: ui_core's
/// where it has the word, English where it has none.
class _FrostedLocalizationsShared extends FrostedLocalizationsEn {
  const _FrostedLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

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

  // Unread ones stay English for want of a ui_core phrase; none is the
  // notifications alone.
  @override
  String unreadNotifications(int count) =>
      count > 0 ? super.unreadNotifications(count) : notifications;

  @override
  String get working => _shared.loadingLabel;

  @override
  String backTo(String place) => _shared.backButtonTooltip;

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
