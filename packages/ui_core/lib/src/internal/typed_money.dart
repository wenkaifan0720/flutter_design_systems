/// An amount as it is typed. Inside ui_core; not exported.
library;

import '../localizations.dart';
import '../money.dart';
import 'decimal.dart';
import 'money_text.dart';
import 'typed_text.dart';

/// The first of [currencies] that people mean by [sign], such as "€" or "EUR";
/// null if it is none of them.
String? currencyMeant(
  String sign,
  Iterable<String> currencies,
  RawWidgetsLocalizations words,
) {
  String plain(String text) => text
      .replaceAll(RegExp('[.\\s\u{A0}\u{200E}\u{200F}]'), '')
      .replaceAll('￥', '¥')
      .toUpperCase();
  final meant = plain(sign);
  Iterable<String> signs(String currency) => [
    currency,
    currencySignOf(words, currency).sign,
    currencySignOf(const DefaultRawWidgetsLocalizations(), currency).sign,
  ].map(plain);
  for (final currency in currencies) {
    if (signs(currency).contains(meant)) return currency;
  }
  // "$" for a dollar whose sign says which one it is.
  if (!const [r'$', '¥', '£'].contains(meant)) return null;
  for (final currency in currencies) {
    if (signs(currency).any((s) => s.contains(meant))) return currency;
  }
  return null;
}

/// Writes an amount in groups while it is typed, and reads one that is pasted.
///
/// What counts are the digits as 0 to 9, a minus in front, a full stop for the
/// decimal sign, and a comma for a full stop or a comma of which it isn't clear
/// yet what it is: see [put].
class TypedMoney extends TypedText {
  /// Amounts in [currency], written with [symbols].
  const TypedMoney({
    required this.currency,
    required this.symbols,
    this.signed = false,
    this.isPointKnown = false,
    this.currencyOf,
    this.onAmount,
  });

  /// The currency's ISO 4217 code.
  final String currency;

  /// The marks and digits of the language.
  final DecimalSymbols symbols;

  /// Whether it can be below zero.
  final bool signed;

  /// Whether the decimal sign in the text is known to be one, as in an amount that
  /// the field wrote itself. Else it may have parted thousands: see [isUnclear].
  final bool isPointKnown;

  /// The currency that a sign or a code stands for, in a text that is pasted;
  /// null if the field doesn't have it.
  final String? Function(String sign)? currencyOf;

  /// Called as a whole amount is pasted, with its currency if that is another one.
  final void Function(String? currency)? onAmount;

  // More digits than a double holds to the last one.
  static const _most = 15;

  static int _digitsOf(String currency) => RawMoney(0, currency).fractionDigits;

  int get _decimals => _digitsOf(currency);
  int get _group => DecimalSymbols.primaryGroup(symbols.decimalPattern);

  static final _digit = RegExp('[0-9]');
  // These only ever part thousands.
  static final _quotes = RegExp("['’٬\\s\u{A0}\u{202F}\u{2009}]");
  static final _marks = RegExp('[\u{200E}\u{200F}\u{61C}\u{2066}-\u{2069}]');
  static final _minus = RegExp('^[-−–]');

  bool _isGroup(String mark) =>
      mark == symbols.groupSeparator || _quotes.hasMatch(mark);

  bool _isDecimal(String mark) =>
      !_isGroup(mark) &&
      (mark == symbols.decimalSeparator || '.,٫،'.contains(mark));

  @override
  (String, List<int>) take(String text) {
    final kept = StringBuffer();
    final places = <int>[];
    final minus = symbols.minusSign.replaceAll(_marks, '');
    // The last group sign is one still to be decided if fewer digits follow
    // than a group has.
    final last = text.lastIndexOf(symbols.groupSeparator);
    final open =
        last >= 0 &&
            '.,'.contains(symbols.groupSeparator) &&
            !text.contains(symbols.decimalSeparator) &&
            text.length - last - 1 < _group
        ? last
        : -1;
    for (var i = 0; i < text.length; i++) {
      final digit = digitValue(text[i]);
      final counts = digit != null
          ? '$digit'
          : i == open
          ? ','
          : text[i] == symbols.decimalSeparator
          ? '.'
          : kept.isEmpty && (text[i] == minus || _minus.hasMatch(text[i]))
          ? '-'
          : null;
      if (counts == null) continue;
      kept.write(counts);
      places.add(i);
    }
    return (kept.toString(), places);
  }

  /// One key after the other, or a whole amount that is pasted.
  ///
  /// A full stop or a comma is the decimal sign until the next keys show that it
  /// wasn't. It wasn't if the language groups thousands with it and a third digit
  /// or another sign follows: then it is taken out and the digits close up. So
  /// "1,000" in English is a thousand, and "1,5" one and a half. With the decimal
  /// sign of the language three digits and another sign show it: "1.234,5" in
  /// English is one thousand.
  @override
  (String, int)? put(String kept, int start, int end, String typed) {
    final text = typed.replaceAll(_marks, '');
    var now = kept.replaceRange(start, end, '');
    if (text.length > 1 && !now.contains(_digit)) {
      final (amount, currency) = readAmount(text) ?? (null, null);
      if (amount == null) return null;
      onAmount?.call(currency == this.currency ? null : currency);
      // A minus that is there already stays.
      final all = amount.startsWith('-') ? amount : '$now$amount';
      return (all, all.length);
    }
    var caret = start;
    final without = now;
    for (final character in text.split('')) {
      final next = _key(now, caret, character);
      if (next == null) return null;
      (now, caret) = next;
    }
    // Nothing of it counts: what was selected stays, and so does the rest.
    if (now == without && caret == start && (start < end || text.length > 1)) {
      if (text.isNotEmpty) return null;
    }
    return (now, caret);
  }

  (String, int)? _key(String kept, int caret, String character) {
    final digit = digitValue(character);
    if (digit != null) return _withDigit(kept, caret, '$digit');
    if (signed && caret == 0 && !kept.startsWith('-')) {
      if (_minus.hasMatch(character) ||
          character == symbols.minusSign.replaceAll(_marks, '')) {
        return ('-$kept', 1);
      }
    }
    final group = '.,'.contains(character) && _isGroup(character);
    if (_decimals == 0 || !group && !_isDecimal(character)) {
      return (kept, caret);
    }
    final open = kept.indexOf(',');
    if (open >= 0) {
      // Another sign follows: the first one parted thousands.
      return _key(
        kept.replaceRange(open, open + 1, ''),
        open < caret ? caret - 1 : caret,
        character,
      );
    }
    final point = kept.indexOf('.');
    if (point >= 0) {
      // Three digits and then another sign: the first one parted thousands.
      if (caret == kept.length &&
          _isThousand(kept) &&
          (_decimals < _group || character != symbols.decimalSeparator)) {
        final whole = kept.replaceRange(point, point + 1, '');
        return whole.length + _decimals > _most
            ? null
            : ('$whole.', whole.length + 1);
      }
      return (kept, caret == point ? caret + 1 : caret);
    }
    final after = kept.length - caret;
    if (kept.startsWith('-') && caret == 0) return (kept, caret);
    if (group && after >= _group) return (kept, caret);
    if (after > _decimals) return null;
    return (kept.replaceRange(caret, caret, group ? ',' : '.'), caret + 1);
  }

  // Whether the decimal sign in [kept] can also have parted thousands.
  bool _isThousand(String kept) {
    final point = kept.indexOf('.');
    return !isPointKnown &&
        point >= 0 &&
        kept.length - point - 1 == _group &&
        !const {'', '-', '0', '-0'}.contains(kept.substring(0, point));
  }

  (String, int)? _withDigit(String kept, int caret, String digit) {
    if (kept.startsWith('-') && caret == 0) return null;
    // With all the decimals there, a digit takes the place of the next one.
    final point = kept.indexOf('.');
    final isOver =
        point >= 0 &&
        caret > point &&
        caret < kept.length &&
        kept.length - point - 1 >= _decimals;
    var text = kept.replaceRange(caret, isOver ? caret + 1 : caret, digit);
    var at = caret + 1;
    final open = text.indexOf(',');
    if (open >= 0 && text.length - open - 1 >= _group) {
      text = text.replaceRange(open, open + 1, '');
      if (open < at) at--;
    }
    final first = text.startsWith('-') ? 1 : 0;
    while (text.length > first + 1 &&
        text[first] == '0' &&
        _digit.hasMatch(text[first + 1])) {
      text = text.replaceRange(first, first + 1, '');
      if (at > first) at--;
    }
    final parts = text.substring(first).split(RegExp('[.,]'));
    final fraction = parts.length > 1 ? parts.last.length : 0;
    if (parts.first.length + _decimals > _most) return null;
    if (fraction > _decimals) {
      // One digit too many shows, as the sign before the three may have parted
      // thousands: see [isUnclear].
      final isLast = at == text.length || _isThousand(kept);
      if (_decimals == 0 || !isLast || !_isThousand(text)) return null;
    }
    return (text, at);
  }

  @override
  bool isOpen(String text) => take(text).$1.contains(',') || isUnclear(text);

  /// Whether [text] has digits that aren't an amount, such as "1.234" in English
  /// for a currency with two decimals: it may be a thousand, written as in
  /// German, or have a digit too many.
  bool isUnclear(String text) =>
      take(text).$1.contains(_digit) && read(text) == null;

  @override
  String show(String kept) {
    final minus = kept.startsWith('-') ? symbols.minusSign : '';
    final text = minus.isEmpty ? kept : kept.substring(1);
    final at = text.indexOf(RegExp('[.,]'));
    final whole = at < 0 ? text : text.substring(0, at);
    if (at < 0) return '$minus${writeDigits(whole, '', symbols)}';
    final mark = text[at] == '.'
        ? symbols.decimalSeparator
        : symbols.groupSeparator;
    return '$minus${writeDigits(whole, '', symbols)}$mark'
        '${symbols.digits(text.substring(at + 1))}';
  }

  /// The amount in [text], a text that [show] wrote; null if it has no digit, or
  /// more decimals than there are.
  RawMoney? read(String text) {
    final kept = take(text).$1;
    if (!kept.contains(_digit)) return null;
    final minus = kept.startsWith('-');
    final parts = kept.substring(minus ? 1 : 0).split(RegExp('[.,]'));
    final fraction = parts.length > 1 ? parts[1] : '';
    if (fraction.length > _decimals) return null;
    final all = fraction.padRight(_decimals, '0');
    final units = int.parse('${parts.first}$all'.padLeft(1, '0'));
    return RawMoney(minus ? -units : units, currency);
  }

  /// What counts of [money], an amount in another currency, in this one: the
  /// number stays, rounded to the decimals there are.
  String figureOf(RawMoney money) {
    final more = money.fractionDigits - _decimals;
    final scale = BigInt.from(10).pow(more.abs());
    var units = BigInt.from(money.minorUnits.abs());
    units = more > 0 ? (units + scale ~/ BigInt.two) ~/ scale : units * scale;
    final digits = '$units'.padLeft(_decimals + 1, '0');
    final at = digits.length - _decimals;
    return '${money.minorUnits < 0 ? '-' : ''}${digits.substring(0, at)}'
        '${_decimals == 0 ? '' : '.${digits.substring(at)}'}';
  }

  /// Writes [money] as it stands in a field that isn't being changed.
  String write(RawMoney money) =>
      '${money.minorUnits < 0 ? symbols.minusSign : ''}${writeAmount(money, symbols)}';

  /// Reads an amount that was written somewhere else: what counts in it, and the
  /// currency if it has a sign of one. Null if it isn't clear what it says.
  (String, String?)? readAmount(String text) {
    // "85,–" has no cents.
    var rest = text.trim().replaceFirst(RegExp(r'[.,]\s*[-−–—]+(?=\D*$)'), '');
    final minus =
        rest.contains(RegExp(r'^\D*[-−–]\s*\D{0,4}[0-9٠-٩۰-۹]')) ||
        rest.startsWith(symbols.minusSign.replaceAll(_marks, ''));
    if (minus && !signed) return null;
    rest = rest.split('').map((c) => '${digitValue(c) ?? c}').join();
    final number = RegExp(
      "[0-9](?:[0-9.,٫'’٬\\s\u{A0}\u{202F}\u{2009}]*[0-9])?|[.,٫][0-9]+",
    ).allMatches(rest).toList();
    if (number.length != 1) return null;
    final sign = rest
        .replaceRange(number.single.start, number.single.end, '')
        .replaceAll(RegExp(r'[-−–\s\u{A0}\u{202F}]', unicode: true), '');
    final currency = sign.isEmpty ? this.currency : currencyOf?.call(sign);
    if (currency == null) return null;
    final amount = _readNumber(
      number.single[0]!.replaceAll(_quotes, "'"),
      _digitsOf(currency),
    );
    if (amount == null) return null;
    return (minus ? '-$amount' : amount, sign.isEmpty ? null : currency);
  }

  // The digits of [text], with a full stop before the decimals.
  String? _readNumber(String text, int decimals) {
    final marks = RegExp('[.,٫]').allMatches(text).toList();
    var point = -1;
    if (marks.isNotEmpty) {
      final last = marks.last, sign = last[0]!;
      final same = marks.where((m) => m[0] == sign).length;
      final digits = text.length - last.end;
      if (marks.length > same) {
        // Two kinds: the last one is the decimal sign, and it is there once.
        if (same > 1) return null;
        point = last.start;
      } else if (same == 1) {
        final thousands =
            digits == 3 && (sign == symbols.groupSeparator || decimals == 0);
        // "1.000" in English can be one or a thousand, so it is neither.
        if (digits == 3 && !thousands && decimals < 3) return null;
        if (!thousands) point = last.start;
      }
    }
    final whole = point < 0 ? text : text.substring(0, point);
    final groups = whole.split(RegExp("[.,']"));
    for (var i = 1; i < groups.length; i++) {
      final isLast = i == groups.length - 1;
      if (groups[i].length != 3 && (isLast || groups[i].length != 2)) {
        return null;
      }
    }
    var fraction = point < 0 ? '' : text.substring(point + 1);
    if (fraction.length > decimals) {
      if (fraction.substring(decimals).contains(RegExp('[1-9]'))) return null;
      fraction = fraction.substring(0, decimals);
    }
    final number = groups.join().replaceFirst(RegExp('^0+(?=[0-9])'), '');
    if (number.length + decimals > _most) return null;
    final start = number.isEmpty ? '0' : number;
    return fraction.isEmpty ? start : '$start.$fraction';
  }
}
