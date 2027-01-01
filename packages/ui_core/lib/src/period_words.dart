/// The names of quarters and weeks, and of a length of time.
library;

import 'package:flutter/widgets.dart';

import 'calendar.dart';
import 'internal/period_names.dart';

/// The names of quarters and weeks in the app's language, such as "Q4 2026", and
/// those around a range of times, such as "8 hr 30 min".
///
/// ```dart
/// Text(RawPeriodWords.of(context).quarterYearLabel(DateTime(2026, 11, 16)))
/// ```
///
/// They come in the 30 languages of `RawWidgetsLocalizations`, which has the
/// names of days, months and years.
///
/// {@category Localization}
class RawPeriodWords {
  /// The names for the language at [context].
  RawPeriodWords.of(BuildContext context) : _names = PeriodNames.of(context);

  /// The names for [locale], where there is no context.
  RawPeriodWords.forLocale(Locale locale)
    : _names = PeriodNames.forLocale(locale);

  final PeriodNames _names;

  /// The quarter of [date], such as "Q4".
  String quarterLabel(DateTime date) =>
      _names.text('quarter.${(date.month + 2) ~/ 3}');

  /// The quarter of [date] with its year, such as "Q4 2026".
  String quarterYearLabel(DateTime date) => _names.filled('quarterYear', {
    'quarter': quarterLabel(date),
    'year': _names.year(date.year),
  });

  /// The week of [day] with its year, such as "Week 53 of 2026". It is counted as
  /// [rawWeekOf] does, from [firstWeekday] or else the language's first day.
  String weekYearLabel(DateTime day, {int? firstWeekday}) {
    final week = rawWeekOf(
      day,
      firstWeekday: firstWeekday ?? _names.words.firstDayOfWeek,
    );
    return _names.filled('weekYear', {
      'week': _names.words.formatDecimal(week.number),
      'year': _names.year(week.year),
    });
  }

  /// [date] as a field shows it, or the whole week, month, quarter or year that it
  /// is in: "Nov 16, 2026", "November 2026", "Q4 2026" or "2026". A week is its
  /// days, or with [numbersWeeks] its number, as in [weekYearLabel].
  String dateLabel(
    DateTime date, {
    RawCalendarUnit unit = RawCalendarUnit.day,
    int? firstWeekday,
    bool numbersWeeks = false,
  }) => switch (unit) {
    RawCalendarUnit.day => _names.words.formatMediumDate(date),
    RawCalendarUnit.week when numbersWeeks => weekYearLabel(
      date,
      firstWeekday: firstWeekday,
    ),
    RawCalendarUnit.week => rangeLabel(
      const RawNamedDateRange.thisWeek().rangeOf(
        date,
        firstWeekday ?? _names.words.firstDayOfWeek,
      ),
    ),
    RawCalendarUnit.month => _names.words.formatMonthYear(date),
    RawCalendarUnit.quarter => quarterYearLabel(date),
    RawCalendarUnit.year => _names.words.formatYear(date),
  };

  /// [range] as a field shows it, such as "Nov 16 – Nov 22, 2026", or with another
  /// [unit] "October – November 2026". A year that both share is written once, and
  /// so is a single month. Weeks are their days, or with [numbersWeeks] their
  /// numbers, as in [dateLabel].
  String rangeLabel(
    RawDateRange range, {
    RawCalendarUnit unit = RawCalendarUnit.day,
    int? firstWeekday,
    bool numbersWeeks = false,
  }) {
    final words = _names.words;
    final start = range.start;
    final end = range.end ?? start;
    if (unit == RawCalendarUnit.week && numbersWeeks) {
      final weeks = {
        for (final day in [start, end])
          weekYearLabel(day, firstWeekday: firstWeekday),
      };
      return weeks.join(' – ');
    }
    final ofDays = unit == RawCalendarUnit.day || unit == RawCalendarUnit.week;
    final (short, full) = switch (unit) {
      RawCalendarUnit.day || RawCalendarUnit.week => (
        words.formatShortMonthDay,
        words.formatMediumDate,
      ),
      RawCalendarUnit.month => (words.formatMonth, words.formatMonthYear),
      RawCalendarUnit.quarter => (quarterLabel, quarterYearLabel),
      RawCalendarUnit.year => (words.formatYear, words.formatYear),
    };
    if (!ofDays && full(start) == full(end)) return full(end);
    if (start.year != end.year) return '${full(start)} – ${full(end)}';
    // Japanese and others begin with the year.
    return !ofDays && full(end).startsWith(_names.year(end.year))
        ? '${full(start)} – ${short(end)}'
        : '${short(start)} – ${full(end)}';
  }

  /// A length of time in hours and minutes, such as "8 hr 30 min". Of none it is
  /// "0 min".
  String durationLabel(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final inHours = _names.counted('hours', hours);
    final inMinutes = _names.counted('minutes', minutes);
    if (hours == 0) return inMinutes;
    if (minutes == 0) return inHours;
    return _names.filled('hoursMinutes', {
      'hours': inHours,
      'minutes': inMinutes,
    });
  }

  /// The name of the time at which a range begins, such as "Start".
  String get startTimeLabel => _names.text('startTime');

  /// The name of the time at which a range ends, such as "End".
  String get endTimeLabel => _names.text('endTime');

  /// What stands beside a range that ends on the next day, such as "next day".
  String get nextDayLabel => _names.text('nextDay');

  /// What is wrong with a range that begins and ends at the same time.
  String get sameTimesLabel => _names.text('sameTimes');

  /// The button that shows the year before.
  String get previousYearLabel => _names.text('previousYear');

  /// The button that shows the year after.
  String get nextYearLabel => _names.text('followingYear');
}
