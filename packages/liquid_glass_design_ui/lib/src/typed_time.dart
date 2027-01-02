import 'dart:math' as math;

/// One of the two numbers of a time.
enum TimeNumber {
  /// The hours.
  hour,

  /// The minutes.
  minute,
}

/// A time as it is typed with a number keyboard, each digit coming in from the right: 845 is 8:45. Not exported.
class TypedTime {
  const TypedTime._(this.digits, this.h24, this.only);

  /// [raw], of which four digits that are no time lose the first until the rest is one: 8451 becomes 4:51. Fewer may still become one and
  /// stay, as 84 does on its way to 8:45. [only] one of the two numbers takes two digits.
  factory TypedTime(String raw, {required bool h24, TimeNumber? only}) {
    final all = only == null ? 4 : 2;
    if (raw.length < all) return TypedTime._(raw, h24, only);
    for (var from = raw.length - all; from < raw.length; from++) {
      final typed = TypedTime._(raw.substring(from), h24, only);
      if ((typed.hour != null || only == .minute) &&
          (typed.minute != null || only == .hour)) {
        return typed;
      }
    }
    return TypedTime._('', h24, only);
  }

  /// What is typed, 0 to 9.
  final String digits;

  /// Whether the hours go to 23.
  final bool h24;

  /// The one number that is typed; null: both.
  final TimeNumber? only;

  int get _split => switch (only) {
    null => math.max(0, digits.length - 2),
    .hour => digits.length,
    .minute => 0,
  };

  /// The digits of the hour.
  String get hourDigits => digits.substring(0, _split);

  /// The digits of the minute.
  String get minuteDigits => digits.substring(_split);

  /// The hour: 0 to 23, or 1 to 12 as the wheel has it; null while there is none or it isn't one. Minutes alone are in the first hour.
  int? get hour {
    if (digits.isEmpty || only == .minute) return null;
    if (hourDigits.isEmpty) return h24 ? 0 : 12;
    final hour = int.parse(hourDigits);
    return hour <= (h24 ? 23 : 12) && hour >= (h24 ? 0 : 1) ? hour : null;
  }

  /// The minute; null while there is none or it isn't one.
  int? get minute {
    if (minuteDigits.isEmpty) return null;
    final minute = int.parse(minuteDigits);
    return minute < 60 ? minute : null;
  }
}
