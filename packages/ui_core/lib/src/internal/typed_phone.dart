/// A phone number while it is typed. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

import 'decimal.dart' show asciiDigits;
import 'phone_text.dart';
import 'typed_text.dart';

// The most digits of a number, with what may stand before it at home.
const _most = 17;

// Digits with anything between them but letters and what an extension begins
// with.
final _number = RegExp(r'\+?[0-9](?:[^\p{L}0-9+;,#*]*[0-9])*', unicode: true);

/// The phone number in [text], such as "tel:+44 20-7946-0018" or "(020) 7946 0018
/// ext. 12": its country and its digits without the calling code. A number without
/// a calling code is one of [home]. Null if there is none.
(PhoneRegion, String)? phoneIn(String text, PhoneRegion? home) {
  final ascii = asciiDigits(text).replaceAll('＋', '+');
  final number = _number.firstMatch(ascii)?[0];
  if (number == null) return null;
  final digits = number.replaceAll(RegExp('[^0-9]'), '');
  final abroad = number.startsWith('+') ? 0 : home?.abroadAt(digits);
  if (abroad != null) {
    final whole = digits.substring(abroad);
    final code = PhoneRegion.callingCodeOf(whole);
    if (code != null) return _from(code, whole, home);
    if (number.startsWith('+')) return null;
  }
  if (home == null || digits.length > _most) return null;
  // The calling code without its plus sign.
  if (digits.startsWith(home.callingCode) &&
      !home.canBe(home.fromAbroad(digits))) {
    final rest = digits.substring(home.callingCode.length);
    if (home.canBe(home.fromAbroad(rest))) {
      return _from(home.callingCode, digits, home);
    }
  }
  return (home, digits);
}

(PhoneRegion, String)? _from(String code, String whole, PhoneRegion? now) {
  final digits = whole.substring(code.length);
  if (digits.length > _most) return null;
  return (PhoneRegion.find(code, digits, now: now), digits);
}

/// What counts in a phone number: its digits, and a plus sign before a calling
/// code that isn't complete yet.
class TypedPhone extends TypedText {
  /// A number of [region], until a calling code says that it is from elsewhere,
  /// which [onRegion] is told.
  const TypedPhone(this.region, {required this.onRegion});

  /// The country.
  final PhoneRegion region;

  /// Called with the country of a number with a calling code.
  final ValueChanged<PhoneRegion> onRegion;

  @override
  (String, List<int>) take(String text) {
    final ascii = asciiDigits(text).replaceAll('＋', '+');
    final places = [
      for (var i = 0; i < ascii.length; i++)
        if (ascii[i] == '+' && i == 0 || '0123456789'.contains(ascii[i])) i,
    ];
    return ([for (final place in places) ascii[place]].join(), places);
  }

  @override
  (String, int)? put(String kept, int start, int end, String typed) {
    final whole = typed.contains('+') || start == 0 && end == kept.length;
    if (typed.characters.length > 1 && whole) {
      final number = phoneIn(typed, region);
      if (number == null) return null;
      onRegion(number.$1);
      return (number.$2, number.$2.length);
    }
    final more = take(typed.trim()).$1;
    if (typed.isNotEmpty && more.isEmpty) return null;
    final now = kept.replaceRange(start, end, more);
    if (now.lastIndexOf('+') > 0 || now.length > _most) return null;
    final caret = start + more.length;
    final abroad = now.startsWith('+') ? 1 : region.abroadAt(now);
    if (abroad == null) return (now, caret);
    final code = PhoneRegion.callingCodeOf(now.substring(abroad));
    if (code == null) {
      // No calling code has more than three digits.
      final none = now.startsWith('+') && now.length > 3;
      return none ? null : (now, caret);
    }
    final rest = now.substring(abroad + code.length);
    onRegion(PhoneRegion.find(code, rest, now: region));
    return (rest, (caret - now.length + rest.length).clamp(0, rest.length));
  }

  @override
  String show(String kept) => kept.startsWith('+') ? kept : region.write(kept);
}
