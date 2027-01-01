/// A phone number and what is known about it.
library;

import 'package:flutter/foundation.dart';

import 'internal/phone_text.dart';
import 'internal/typed_phone.dart';

/// Why a [RawPhoneNumber] can't be one.
///
/// {@category Forms & fields}
enum RawPhoneProblem {
  /// Digits are missing.
  tooShort,

  /// There are too many digits.
  tooLong,

  /// Its country has no numbers like this one. Countries give out new ones now and
  /// then, so this is a reason to ask, not to refuse: a `RawPhoneField` shows it
  /// as advice, and its `errorOf` lets it pass.
  unknown,
}

/// A phone number with its calling code, such as '+442079460018'.
///
/// ```dart
/// final number = RawPhoneNumber.tryParse('020 7946 0018', country: 'GB');
/// final toStore = number?.number; // +442079460018
/// final toShow = number?.formatted; // +44 20 7946 0018
/// ```
///
/// {@category Forms & fields}
@immutable
class RawPhoneNumber {
  /// The number [number], such as '+442079460018'. For one that people have
  /// written, use [tryParse].
  const RawPhoneNumber(this.number);

  /// The first phone number in [text], such as "tel:+44-20-7946-0018" or "(020)
  /// 7946 0018". One without a calling code is a number of [country], an ISO 3166
  /// code. Null if there is none.
  static RawPhoneNumber? tryParse(String text, {String? country}) =>
      switch (phoneIn(text, PhoneRegion.of(country))) {
        null => null,
        (final region, final digits) => numberOf(region, digits),
      };

  /// The plus sign, the calling code and the digits, without spaces. Store this.
  final String number;

  /// The ISO 3166 code of its country, such as 'GB'; null if no country has its
  /// calling code.
  String? get country => splitNumber(this)?.$1.country;

  /// The number as it is written abroad, such as "+44 20 7946 0018".
  String get formatted => switch (splitNumber(this)) {
    null => number,
    (final region, final digits) =>
      '+${region.callingCode} ${region.write(digits)}',
  };

  /// Why it can't be a phone number; null if it can be one. Whether anybody
  /// answers it is another question.
  RawPhoneProblem? get problem {
    final (region, digits) = splitNumber(this) ?? (null, '');
    if (region == null) {
      return number.length < 4
          ? RawPhoneProblem.tooShort
          : RawPhoneProblem.unknown;
    }
    if (region.canBe(digits)) return null;
    return switch (digits.length.compareTo(region.lengths.last)) {
      < 0 => RawPhoneProblem.tooShort,
      0 => RawPhoneProblem.unknown,
      _ => RawPhoneProblem.tooLong,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RawPhoneNumber && other.number == number;

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => number;
}

/// The number with [digits], as they are typed in [region].
RawPhoneNumber numberOf(PhoneRegion region, String digits) =>
    RawPhoneNumber('+${region.callingCode}${region.fromAbroad(digits)}');

/// The country of [number] and its digits without the calling code, or null. Of
/// several countries with the code it is the one it must be, else [now].
(PhoneRegion, String)? splitNumber(RawPhoneNumber number, {PhoneRegion? now}) {
  final whole = number.number.replaceFirst('+', '');
  final code = PhoneRegion.callingCodeOf(whole);
  if (code == null) return null;
  final digits = whole.substring(code.length);
  return (PhoneRegion.find(code, digits, now: now), digits);
}
