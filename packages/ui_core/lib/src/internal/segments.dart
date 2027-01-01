// Date and time patterns (CLDR's, as RawLocaleData holds them): read
// into the segments a field types in and the text between, and written out
// for a date or a time in a locale's names and digits.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../date_field.dart' show RawDateSegmentType;
import 'localizations_data.dart';

/// A piece of a date or time pattern: a segment, or the text between two.
@immutable
class PatternPart {
  /// A segment of [type], from the pattern [letter] repeated [width] times.
  const PatternPart.segment(this.type, this.letter, this.width)
    : literal = null;

  /// Text between segments.
  const PatternPart.literal(String this.literal)
    : type = null,
      letter = '',
      width = 0;

  /// What the segment holds; null for text.
  final RawDateSegmentType? type;

  /// The pattern letter: `h`, `H`, `K` and `k` are different clocks.
  final String letter;

  /// How often the letter is repeated, such as 2 for `MM`.
  final int width;

  /// The text; null for a segment.
  final String? literal;

  @override
  bool operator ==(Object other) =>
      other is PatternPart &&
      other.type == type &&
      other.letter == letter &&
      other.width == width &&
      other.literal == literal;

  @override
  int get hashCode => Object.hash(type, letter, width, literal);

  @override
  String toString() => literal != null
      ? 'PatternPart.literal(${literal!.runes.map((r) => r.toRadixString(16)).join(' ')})'
      : 'PatternPart.segment($type, $letter×$width)';
}

RawDateSegmentType? _typeOf(String letter) => switch (letter) {
  'y' => RawDateSegmentType.year,
  'M' || 'L' => RawDateSegmentType.month,
  'd' => RawDateSegmentType.day,
  'h' || 'H' || 'K' || 'k' => RawDateSegmentType.hour,
  'm' => RawDateSegmentType.minute,
  's' => RawDateSegmentType.second,
  'a' => RawDateSegmentType.dayPeriod,
  _ => null,
};

/// Goes through [pattern]: calls [onField] for each letter that repeats, and
/// [onText] for the text between, without its quotes.
void _walk(
  String pattern,
  void Function(String letter, int width) onField,
  void Function(String text) onText,
) {
  var i = 0;
  while (i < pattern.length) {
    final c = pattern[i];
    if (c == "'") {
      if (i + 1 < pattern.length && pattern[i + 1] == "'") {
        onText("'");
        i += 2;
        continue;
      }
      // Quoted text runs to the next lone quote; `''` inside is a quote.
      final quoted = StringBuffer();
      i++;
      while (i < pattern.length) {
        if (pattern[i] == "'") {
          if (i + 1 < pattern.length && pattern[i + 1] == "'") {
            quoted.write("'");
            i += 2;
            continue;
          }
          i++;
          break;
        }
        quoted.write(pattern[i]);
        i++;
      }
      onText(quoted.toString());
      continue;
    }
    final isLetter = RegExp('[A-Za-z]').hasMatch(c);
    if (!isLetter) {
      onText(c);
      i++;
      continue;
    }
    var j = i;
    while (j < pattern.length && pattern[j] == c) {
      j++;
    }
    onField(c, j - i);
    i = j;
  }
}

/// The segments of [pattern] and the text between them.
List<PatternPart> parsePattern(String pattern) {
  final parts = <PatternPart>[];
  void text(String t) {
    if (t.isEmpty) return;
    final last = parts.isEmpty ? null : parts.last;
    if (last?.literal != null) {
      parts[parts.length - 1] = PatternPart.literal(last!.literal! + t);
    } else {
      parts.add(PatternPart.literal(t));
    }
  }

  _walk(pattern, (letter, width) {
    final type = _typeOf(letter);
    if (type == null) {
      text(letter * width);
    } else {
      parts.add(PatternPart.segment(type, letter, width));
    }
  }, text);
  return parts;
}

/// [parts] without the day and the text between it and the rest: "16.11.2026" is
/// "11.2026", and "11/16/2026" is "11/2026".
List<PatternPart> withoutDay(List<PatternPart> parts) {
  final i = parts.indexWhere((part) => part.type == RawDateSegmentType.day);
  if (i < 0) return parts;
  return [...parts]..removeRange(
    i == 0 ? 0 : i - 1,
    i == 0 ? math.min(2, parts.length) : i + 1,
  );
}

/// [n] with at least [width] digits, in the digits that start at [zero].
String digitsFrom(String zero, int n, {int width = 1}) {
  final base = zero.codeUnitAt(0);
  return String.fromCharCodes(
    n
        .toString()
        .padLeft(width, '0')
        .codeUnits
        .map((c) => c >= 0x30 && c <= 0x39 ? base + c - 0x30 : c),
  );
}

/// [n] with at least [width] digits, in the digits of [data].
String localDigits(RawLocaleData data, int n, {int width = 1}) {
  final ascii = n.toString().padLeft(width, '0');
  final zero = data.zeroDigit;
  if (zero == null) return ascii;
  final base = zero.codeUnitAt(0);
  return String.fromCharCodes(
    ascii.codeUnits.map((c) => c >= 0x30 && c <= 0x39 ? base + c - 0x30 : c),
  );
}

/// [when] written as [pattern] says, with the names and digits of [data].
String formatPattern(
  String pattern,
  DateTime when, {
  required RawLocaleData data,
  required String am,
  required String pm,
}) {
  final out = StringBuffer();
  final month = when.month - 1;
  final day = when.weekday % 7;
  String n(int value, int width) =>
      localDigits(data, value, width: width >= 2 ? 2 : 1);
  _walk(pattern, (c, w) {
    out.write(switch (c) {
      'y' =>
        w == 2
            ? localDigits(data, when.year % 100, width: 2)
            : localDigits(data, when.year),
      'M' when w >= 4 => data.months[month],
      'M' when w == 3 => data.shortMonths[month],
      'L' when w >= 4 => data.standaloneMonths[month],
      'L' when w == 3 => data.standaloneShortMonths[month],
      'M' || 'L' => n(when.month, w),
      'd' => n(when.day, w),
      'E' => w >= 4 ? data.weekdays[day] : data.shortWeekdays[day],
      'c' =>
        w >= 4
            ? data.standaloneWeekdays[day]
            : data.standaloneShortWeekdays[day],
      'G' => data.eras[when.year > 0 ? 1 : 0],
      'h' => n(when.hour % 12 == 0 ? 12 : when.hour % 12, w),
      'H' => n(when.hour, w),
      'K' => n(when.hour % 12, w),
      'k' => n(when.hour == 0 ? 24 : when.hour, w),
      'm' => n(when.minute, w),
      's' => n(when.second, w),
      'a' => when.hour < 12 ? am : pm,
      _ => c * w,
    });
  }, out.write);
  return out.toString();
}

/// The number of days in [month], from 1 to 12. Without a [year], February has
/// 29.
int daysInMonth(int? year, int month) =>
    DateTime.utc(year ?? 2000, month + 1, 0).day;

/// The smallest value of a segment with the pattern [letter].
int segmentMin(String letter) => switch (letter) {
  'H' || 'K' || 'm' || 's' || 'a' => 0,
  _ => 1,
};

/// The largest value of a segment with the pattern [letter]. For a day it is
/// the last day of [month], or 31 without one.
int segmentMax(String letter, {int? year, int? month}) => switch (letter) {
  'y' => 9999,
  'M' || 'L' => 12,
  'd' => month == null ? 31 : daysInMonth(year, month),
  'h' => 12,
  'H' => 23,
  'K' => 11,
  'k' => 24,
  'm' || 's' => 59,
  _ => 1,
};

/// How many digits a segment takes: 4 for a year, none for AM or PM, 2 for the
/// others.
int segmentDigits(String letter) => switch (letter) {
  'y' => 4,
  'a' => 0,
  _ => 2,
};

/// What a segment holds after a digit was typed.
typedef TypedDigit = ({String typed, int value, bool advance});

/// Adds [digit] to the digits [typed] so far, or starts again when the number
/// would be over [max] or longer than [digits].
///
/// `advance` is true when no further digit fits. [reach] is the largest number
/// to wait for, when that is less than [max].
TypedDigit typeDigit(
  String typed,
  int digit, {
  required int min,
  required int max,
  required int digits,
  int? reach,
}) {
  var next = '$typed$digit';
  if (next.length > digits || int.parse(next) > max) next = '$digit';
  final value = int.parse(next);
  final advance = next.length >= digits || value * 10 > (reach ?? max);
  return (typed: next, value: value, advance: advance);
}

/// Changes [value] by [delta] between [min] and [max]. With [wrap] it goes
/// round at the ends.
int stepSegment(int value, int delta, int min, int max, {bool wrap = true}) {
  final next = value + delta;
  if (!wrap) return next.clamp(min, max);
  final span = max - min + 1;
  return min + ((next - min) % span + span) % span;
}

/// Whether [text] has a character that is written right to left.
bool hasRightToLeft(String text) => text.runes.any(
  (r) =>
      r == 0x200F ||
      r == 0x061C ||
      (r >= 0x0590 && r <= 0x08FF) ||
      (r >= 0xFB1D && r <= 0xFDFF) ||
      (r >= 0xFE70 && r <= 0xFEFF),
);

/// Groups the indices of [parts] for a right-to-left line: numbers and the text
/// between them stay together, because they read left to right.
List<List<int>> numberRuns(List<PatternPart> parts) {
  bool numeric(PatternPart p) =>
      p.type != null && p.type != RawDateSegmentType.dayPeriod;
  final runs = <List<int>>[];
  var i = 0;
  while (i < parts.length) {
    if (!numeric(parts[i])) {
      runs.add([i]);
      i++;
      continue;
    }
    final run = [i];
    var j = i + 1;
    // Take text and the next number while the text has no right-to-left.
    while (j + 1 < parts.length &&
        parts[j].literal != null &&
        !hasRightToLeft(parts[j].literal!) &&
        numeric(parts[j + 1])) {
      run
        ..add(j)
        ..add(j + 1);
      j += 2;
    }
    runs.add(run);
    i = j;
  }
  return runs;
}

/// Groups [items] so that no line starts with text: each segment with the text
/// after it.
List<List<T>> unbreakable<T>(List<T> items, bool Function(T item) isText) {
  final groups = <List<T>>[];
  final lead = <T>[];
  for (final item in items) {
    if (!isText(item)) {
      groups.add([...lead, item]);
      lead.clear();
    } else if (groups.isEmpty) {
      lead.add(item);
    } else {
      groups.last.add(item);
    }
  }
  if (lead.isNotEmpty) groups.add(lead);
  return groups;
}
