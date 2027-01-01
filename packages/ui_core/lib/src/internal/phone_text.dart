/// How the phone numbers of each country are read and written. Inside ui_core; not
/// exported.
library;

import 'phone_data.dart';

/// A country's phone numbers.
class PhoneRegion {
  PhoneRegion._(this.country, this._head, this._lines)
    : callingCode = _head[0],
      isMain = _head[1].isNotEmpty;

  // The parts of the first line in phone_data.dart, and the other lines.
  final List<String> _head;
  final List<String> _lines;

  /// The ISO 3166 code, such as 'GB'.
  final String country;

  /// What a number from abroad begins with, without the plus sign.
  final String callingCode;

  /// Whether a number is taken for one of this country if nothing else says which
  /// one it is from, where several have the same calling code.
  final bool isMain;

  /// How many digits a number can have, without the calling code.
  late final List<int> lengths = [
    for (final length in _head[2].split(',')) int.parse(length),
  ];

  // What a number begins with at home alone, such as a 0, and what stands for it
  // abroad where something does.
  late final RegExp? _atHome = _head[3].isEmpty ? null : RegExp(_head[3]);
  String get _abroad => _head[4];
  // What one dials before a calling code.
  late final _dialled = RegExp(_head[5].isEmpty ? '00' : _head[5]);
  late final RegExp? _own = _head[6].isEmpty ? null : RegExp(_head[6]);
  late final _all = RegExp('^(?:${_head[7]})\$');
  late final _forms = [for (final line in _lines) _Form(line.split(';'))];

  static final _regions = <String, PhoneRegion>{};

  /// The country with the ISO 3166 code [country], or null.
  static PhoneRegion? of(String? country) {
    final known = _regions[country];
    if (known != null) return known;
    final data = phoneData[country];
    if (data == null) return null;
    final [head, ...lines] = data.split('\n');
    return _regions[country!] = PhoneRegion._(country, head.split(';'), lines);
  }

  /// The countries by their calling codes.
  static final Map<String, List<PhoneRegion>> byCallingCode = () {
    final all = <String, List<PhoneRegion>>{};
    for (final country in phoneData.keys) {
      final region = of(country)!;
      (all[region.callingCode] ??= []).add(region);
    }
    return all;
  }();

  /// The calling code that [digits] begin with, or null.
  static String? callingCodeOf(String digits) {
    for (var length = 1; length <= 3 && length <= digits.length; length++) {
      final code = digits.substring(0, length);
      if (byCallingCode.containsKey(code)) return code;
    }
    return null;
  }

  /// The country of a number with [callingCode]: the one whose numbers are like
  /// that, else [now] if it has the same code.
  static PhoneRegion find(
    String callingCode,
    String number, {
    PhoneRegion? now,
  }) {
    final all = byCallingCode[callingCode]!;
    if (all.length == 1) return all.single;
    final main = all.firstWhere((region) => region.isMain);
    for (final region in [main, ...all]) {
      if (region._own?.matchAsPrefix(number) != null) return region;
    }
    return now?.callingCode == callingCode ? now! : main;
  }

  // Countries that share a code write their numbers in the same way.
  late final PhoneRegion _writer = _lines.isNotEmpty
      ? this
      : byCallingCode[callingCode]!.firstWhere(
          (region) => region.isMain,
          orElse: () => this,
        );

  /// Whether [number], without what stands at home alone, can be one.
  bool canBe(String number) => _all.hasMatch(number);

  /// The place in [digits] behind what one dials for abroad, or null.
  int? abroadAt(String digits) => _dialled.matchAsPrefix(digits)?.end;

  Match? _home(String digits) {
    final home = _atHome?.matchAsPrefix(digits);
    if (home == null || home.end == 0) return null;
    // Russia dials an 8 at home, and some of its numbers begin with one.
    return canBe(digits) && !canBe(_without(digits, home)) ? null : home;
  }

  String _without(String digits, Match home) {
    final rest = digits.substring(home.end);
    final changed =
        _abroad.isNotEmpty &&
        home.groupCount > 0 &&
        home[home.groupCount] != null;
    return changed ? '${_fill(_abroad, home)}$rest' : rest;
  }

  /// [digits] as one dials them from abroad, without the 0 of home.
  String fromAbroad(String digits) {
    final home = _home(digits);
    return home == null ? digits : _without(digits, home);
  }

  /// Writes [digits] as far as they go: '2079' becomes '20 79'.
  String write(String digits) {
    if (digits.length < 3) return digits;
    if (_writer != this) return _writer.write(digits);
    var home = _home(digits);
    // All of it, with something to add: a number without its area code.
    if (home?.end == digits.length) home = null;
    final start = home?.end ?? 0;
    final number = digits.substring(start);
    final first = digits.substring(0, start);
    String behind(String text, {bool space = false}) =>
        first.isNotEmpty && (space || callingCode == '1')
        ? '$first $text'
        : '$first$text';
    if (number.length < 3) return behind(number);
    final forms = [
      for (final form in _forms)
        if (form.text(atHome: home != null) != null && form.takes(number)) form,
    ];
    for (final form in forms) {
      final groups = form.groups.matchAsPrefix(number);
      if (groups == null || groups.end < number.length) continue;
      final text = _fill(form.text(atHome: home != null)!, groups);
      if (text.replaceAll(_marks, '') == number) {
        return behind(text, space: form.space);
      }
    }
    for (final form in forms) {
      final groups = form.groups.firstMatch('9' * 15)!;
      if (groups[0]!.length < number.length) continue;
      final places = _fill(form.text(atHome: home != null)!, groups);
      final text = StringBuffer();
      var at = 0;
      for (final place in places.split('')) {
        if (at == number.length) break;
        text.write(place == '9' ? number[at++] : place);
      }
      return behind('$text', space: form.space);
    }
    return digits;
  }
}

final _marks = RegExp('[^0-9]');

String _fill(String text, Match groups) => text.replaceAllMapped(
  RegExp(r'\$(\d)'),
  (place) => groups[int.parse(place[1]!)] ?? '',
);

/// One way of writing a country's numbers.
class _Form {
  _Form(List<String> parts)
    : groups = RegExp(parts[0]),
      _abroad = parts[1],
      _atHome = parts[2],
      space = parts[3].isNotEmpty,
      leading = [for (final digits in parts.skip(4)) RegExp(digits)];

  /// The digits in groups.
  final RegExp groups;
  final String _abroad;
  final String _atHome;

  /// Whether a space stands behind the 0 of home.
  final bool space;

  /// What a number begins with, as it has three digits, four, and so on.
  final List<RegExp> leading;

  /// The groups as they are written, or null if this isn't for such a number.
  String? text({required bool atHome}) =>
      switch (atHome && _atHome.isNotEmpty ? _atHome : _abroad) {
        '-' => null,
        final text => text,
      };

  /// Whether a number that begins with [number] can be written so.
  bool takes(String number) {
    for (var i = 0; i < leading.length && i + 3 <= number.length; i++) {
      if (leading[i].matchAsPrefix(number.substring(0, i + 3)) == null) {
        return false;
      }
    }
    return leading.isEmpty ||
        leading.last.matchAsPrefix(number) != null ||
        number.length < leading.length + 2;
  }
}
