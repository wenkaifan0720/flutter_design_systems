/// A chosen day, week, month, quarter or year, or a range of them, in words.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../localizations.dart';

/// Whether the number of each week stands beside it: as the app says in [show],
/// else where weeks that begin on Monday are chosen.
bool minimalNumbersWeeks({
  required bool? show,
  required RawCalendarUnit unit,
  required int firstWeekday,
}) => show ?? unit == RawCalendarUnit.week && firstWeekday == DateTime.monday;

/// The [unit] that [date] is in, as a field shows it. A week is its number with
/// [numbersWeeks], else its days.
String minimalDateText(
  BuildContext context,
  DateTime date, {
  RawCalendarUnit unit = RawCalendarUnit.day,
  required int firstWeekday,
  required bool numbersWeeks,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final periods = RawPeriodWords.of(context);
  return switch (unit) {
    RawCalendarUnit.day => words.formatMediumDate(date),
    RawCalendarUnit.week when numbersWeeks => periods.weekYearLabel(
      date,
      firstWeekday: firstWeekday,
    ),
    RawCalendarUnit.week => minimalRangeText(
      context,
      const RawNamedDateRange.thisWeek().rangeOf(date, firstWeekday),
    ),
    RawCalendarUnit.month => words.formatMonthYear(date),
    RawCalendarUnit.quarter => periods.quarterYearLabel(date),
    RawCalendarUnit.year => words.formatYear(date),
  };
}

/// [range] of whole [unit]s as a field shows it, in the language's own order. A
/// year they share is written once.
String minimalRangeText(
  BuildContext context,
  RawDateRange range, {
  RawCalendarUnit unit = RawCalendarUnit.day,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final periods = RawPeriodWords.of(context);
  final start = range.start;
  final end = range.end ?? start;
  final (short, full) = switch (unit) {
    RawCalendarUnit.day ||
    RawCalendarUnit.week => (words.formatShortMonthDay, words.formatMediumDate),
    RawCalendarUnit.month => (words.formatMonth, words.formatMonthYear),
    RawCalendarUnit.quarter => (periods.quarterLabel, periods.quarterYearLabel),
    RawCalendarUnit.year => (words.formatYear, words.formatYear),
  };
  final isOne = switch (unit) {
    RawCalendarUnit.day || RawCalendarUnit.week => false,
    _ => full(start) == full(end),
  };
  if (isOne) return full(end);
  if (start.year != end.year) return '${full(start)} – ${full(end)}';
  // Japanese and others begin with the year.
  final yearFirst =
      unit != RawCalendarUnit.day &&
      unit != RawCalendarUnit.week &&
      full(end).startsWith(MinimalLocalizations.of(context).digits(end.year));
  return yearFirst
      ? '${full(start)} – ${short(end)}'
      : '${short(start)} – ${full(end)}';
}
