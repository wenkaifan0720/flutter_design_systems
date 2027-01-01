// An amount of money written in a language, with the sign of its currency.
import '../money.dart';
import 'decimal.dart';
import 'money_data.dart';

final RegExp _letter = RegExp(r'\p{L}', unicode: true);

/// Writes [money] as [format] and [symbols] say.
String writeMoney(RawMoney money, MoneyFormat format, DecimalSymbols symbols) {
  final sign = format.signs[money.currency] ?? money.currency;
  final before = format.sign.indexOf('¤') < format.sign.indexOf('0');
  final beside = before ? sign[sign.length - 1] : sign[0];
  final patterns = (_letter.hasMatch(beside) ? format.letters : format.sign)
      .split(';');
  final pattern = money.minorUnits >= 0
      ? patterns.first
      : patterns.length > 1
      ? patterns.last
      : '-${patterns.first}';
  return pattern.replaceAllMapped(
    RegExp('[-0¤]'),
    (m) => switch (m[0]) {
      '-' => symbols.minusSign,
      '0' => writeAmount(money, symbols),
      _ => sign,
    },
  );
}

/// Writes the number of [money] without its sign and without a minus. A
/// currency whose decimals people leave out has them only if they say something.
String writeAmount(RawMoney money, DecimalSymbols symbols) {
  final digits = money.fractionDigits;
  final text = money.minorUnits.abs().toString().padLeft(digits + 1, '0');
  final at = text.length - digits;
  final fraction = text.substring(at);
  final bare =
      moneyWithoutDecimals.contains(money.currency) &&
      !fraction.contains(RegExp('[1-9]'));
  return writeDigits(text.substring(0, at), bare ? '' : fraction, symbols);
}
