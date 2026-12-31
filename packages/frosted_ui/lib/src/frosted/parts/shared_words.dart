// The words Frosted's parts say that every design system says too (Done, Try again, a day's and a month's names, a
// time), in the reader's language. Frosted's own, when the app gives Frosted words of its own or the reader reads
// English (its English is the design's: "Monday, November 9, 2026"); else ui_core's RawWidgetsLocalizations, which speak
// 30 languages. An app installs FrostedLocalizations.delegate in any language and its parts speak that language's
// shared words.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../format.dart';
import '../localizations.dart';

/// The texts that all design systems share: those of Frosted in English or when
/// your app has its own, and else those of `RawWidgetsLocalizations` in the
/// reader's language.
class FrostedSharedLocalizations {
  const FrostedSharedLocalizations._(
    this._words,
    this._own,
    this._translated,
    this._shared,
    this._english,
  );

  /// The texts for [context].
  factory FrostedSharedLocalizations.of(BuildContext context) =>
      FrostedSharedLocalizations._(
        FrostedLocalizations.of(context),
        Localizations.of<FrostedLocalizations>(context, FrostedLocalizations) ??
            _stock,
        FrostedLocalizations.forLocale(
          Localizations.maybeLocaleOf(context) ?? const Locale('en'),
        ),
        RawWidgetsLocalizations.of(context),
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en',
      );

  // The app's texts or Frosted's in the reader's language, and the app's or
  // else Frosted's English. An own text that is neither in Frosted's English
  // nor in its translation is one that the app has given.
  final FrostedLocalizations _words, _own, _translated;
  final RawWidgetsLocalizations _shared;
  final bool _english;

  static const _stock = FrostedLocalizationsEn();

  String _say(
    String Function(FrostedLocalizations words) word,
    String Function() shared,
  ) {
    final own = word(_own);
    return _english || own != word(_stock) && own != word(_translated)
        ? own
        : shared();
  }

  /// The label of a button to finish.
  String get done => _say((words) => words.done, () => _shared.doneButtonLabel);

  /// The label of a button to try again.
  String get tryAgain =>
      _say((words) => words.tryAgain, () => _shared.retryButtonLabel);

  /// A date with its weekday and its year.
  String fullDate(DateTime day) =>
      _say((words) => words.fullDate(day), () => _shared.formatFullDate(day));

  /// The title of the dialog with the time picker. It is null in a language in
  /// which your app gives none, and the dialog has no title then.
  String? get selectTime => _sayOrNone(_words.selectTime, _stock.selectTime);

  /// The title of the dialog with the date picker, as [selectTime].
  String? get selectDate => _sayOrNone(_words.selectDate, _stock.selectDate);

  // A title the app's words left in Frosted's English in another language:
  // none.
  String? _sayOrNone(String own, String stock) =>
      _english || own != stock ? own : null;

  /// The short name of a weekday, as "Wed".
  String shortWeekday(DateTime day) => _english
      ? FrostedFormat.weekday(day)
      : _shared.formatShortWeekday(day.weekday);

  /// The short name of a month, as "Nov".
  String shortMonth(DateTime day) => _say(
    (words) => _short(words.monthName(day.month)),
    () => _shared.formatShortMonth(day),
  );

  /// A date without its year, as "Nov 9".
  String shortDate(DateTime day) => _say(
    (words) => '${_short(words.monthName(day.month))} ${day.day}',
    () => _shared.formatShortMonthDay(day),
  );

  // A month's name cut to its first three letters, as Frosted prints it.
  static String _short(String name) =>
      name.length <= 3 ? name : name.substring(0, 3);

  /// The size of a file, as "2.4 MB", or in the units and digits of the
  /// reader's language.
  String fileSize(int bytes, String english) =>
      _english ? english : _shared.formatFileSize(bytes, binary: true);

  /// A month with its year, in the order of the reader's language. A name that
  /// your app gives the month is used.
  String monthYear(DateTime month) {
    final name = _own.monthName(month.month);
    if (_english) return '$name ${_shared.formatYear(month)}';
    final said = _shared.formatMonthYear(month);
    return name == _stock.monthName(month.month)
        ? said
        : said.replaceFirst(_shared.formatMonth(month), name);
  }

  /// A time, as "9:05 AM", or "09:05" with [use24], in the digits of the
  /// reader's language.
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
      told,
      () => _shared.formatTimeOfDay(
        RawTimeOfDay(hour: hour, minute: minute),
        alwaysUse24HourFormat: use24,
      ),
    );
  }
}
