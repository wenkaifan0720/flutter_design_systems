// The words Frosted's parts say that every design system says too (Done, Try again, a day's and a month's names, a
// time), in the reader's language. Frosted's own, when the app gives Frosted words of its own or the reader reads
// English (its English is the design's: "Monday, November 9, 2026"); else ui_core's RawWidgetsLocalizations, which speak
// 30 languages. An app installs FrostedLocalizations.delegate in any language and its parts speak that language's
// shared words.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../format.dart';
import '../localizations.dart';

/// The text at a context that Frosted shares with every design system,
/// each Frosted's own unless it is Frosted's stock English and the reader
/// reads another language: then `RawWidgetsLocalizations`' word for it.
class FrostedSharedLocalizations {
  const FrostedSharedLocalizations._(this._own, this._shared, this._english);

  /// The text in force at [context].
  factory FrostedSharedLocalizations.of(BuildContext context) =>
      FrostedSharedLocalizations._(
        FrostedLocalizations.of(context),
        RawWidgetsLocalizations.of(context),
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en',
      );

  final FrostedLocalizations _own;
  final RawWidgetsLocalizations _shared;
  final bool _english;

  static const _stock = FrostedLocalizationsEn();

  String _say(String own, String stock, String Function() shared) =>
      _english || own != stock ? own : shared();

  /// What a finished step says.
  String get done =>
      _say(_own.done, _stock.done, () => _shared.doneButtonLabel);

  /// The error state's way to try again.
  String get tryAgain =>
      _say(_own.tryAgain, _stock.tryAgain, () => _shared.retryButtonLabel);

  /// A day as the calendar says it.
  String fullDate(DateTime day) => _say(
    _own.fullDate(day),
    _stock.fullDate(day),
    () => _shared.formatFullDate(day),
  );

  /// The time picker card's title: Frosted's "Select a time", the app's own
  /// words for it, or with none of the app's ui_core's word in another
  /// language; null where an app's words in another language leave it in
  /// Frosted's English (the card then shows no title and is named a dialog,
  /// as Cupertino's time picker has none).
  String? get selectTime => _sayOrNone(_own.selectTime, _stock.selectTime);

  /// The date picker card's title, as [selectTime] is.
  String? get selectDate => _sayOrNone(_own.selectDate, _stock.selectDate);

  // A title the app's words left in Frosted's English in another language:
  // none.
  String? _sayOrNone(String own, String stock) =>
      _english || own != stock ? own : null;

  /// A weekday's short name, as a week strip prints it: Frosted's own in
  /// English ("Wed"), else `RawWidgetsLocalizations`' ("Mi." in German).
  String shortWeekday(DateTime day) => _english
      ? FrostedFormat.weekday(day)
      : _shared.formatShortWeekday(day.weekday);

  /// A month's short name, as a date block prints it ("Nov"): from Frosted's
  /// month names, else `RawWidgetsLocalizations`' ("Nov." in German).
  String shortMonth(DateTime day) => _say(
    _short(_own.monthName(day.month)),
    _short(_stock.monthName(day.month)),
    () => _shared.formatShortMonth(day),
  );

  /// A day without its year, as a date block says it ("Nov 9"), else
  /// `RawWidgetsLocalizations`' ("9. Nov." in German).
  String shortDate(DateTime day) => _say(
    '${_short(_own.monthName(day.month))} ${day.day}',
    '${_short(_stock.monthName(day.month))} ${day.day}',
    () => _shared.formatShortMonthDay(day),
  );

  // A month's name cut to its first three letters, as Frosted prints it.
  static String _short(String name) =>
      name.length <= 3 ? name : name.substring(0, 3);

  /// A file's size: Frosted's own in English ("820 KB", "2.4 MB"), else in
  /// the reader's units, digits and decimal sign ("2,4 MB", "2,4 Mo").
  String fileSize(int bytes, String english) =>
      _english ? english : _shared.formatFileSize(bytes, binary: true);

  /// A month and its year, as a calendar's head says them.
  String monthYear(DateTime month) => _say(
    '${_own.monthName(month.month)} ${_shared.formatYear(month)}',
    '${_stock.monthName(month.month)} ${_shared.formatYear(month)}',
    () => _shared.formatMonthYear(month),
  );

  /// [hour]:[minute] as a field shows it, on a 24-hour clock when [use24]
  /// ("9:05 AM", "09:05"; German's "09:05" either way). The figures are
  /// always the reader's digits (`RawTimeFormatting.formatHour` and
  /// `formatMinute`), with Frosted's own words for the halves of the day.
  String time(int hour, int minute, {required bool use24}) {
    final at = RawTimeOfDay(hour: hour, minute: minute);
    final mm = _shared.formatMinute(at);
    String told(FrostedLocalizations words) {
      if (use24) {
        return '${_shared.formatHour(at, alwaysUse24HourFormat: true)}:$mm';
      }
      final h = _shared.formatDecimal(at.hourOfPeriod);
      return '$h:$mm ${hour < 12 ? words.am : words.pm}';
    }

    return _say(
      told(_own),
      told(_stock),
      () => _shared.formatTimeOfDay(
        RawTimeOfDay(hour: hour, minute: minute),
        alwaysUse24HourFormat: use24,
      ),
    );
  }
}
