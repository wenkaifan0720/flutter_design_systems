/// An amount of money.
library;

import 'package:flutter/foundation.dart';

import 'localizations.dart' show RawWidgetsLocalizations;

/// An amount of money in whole units of the currency's smallest coin, such as
/// cents, so that adding amounts up never loses one.
///
/// [RawWidgetsLocalizations.formatMoney] writes it in the app's language.
///
/// ```dart
/// const rate = RawMoney(8500, 'EUR'); // €85.00
/// const hours = 12;
/// final total = RawMoney(rate.minorUnits * hours, rate.currency);
/// ```
///
/// {@category Forms & fields}
@immutable
class RawMoney {
  /// [minorUnits] of [currency]: `RawMoney(8500, 'EUR')` is 85 euros, and
  /// `RawMoney(8500, 'JPY')` is 8,500 yen.
  const RawMoney(this.minorUnits, this.currency)
    : assert(currency.length == 3, 'A currency is its ISO 4217 code: EUR');

  /// The amount that [toJson] wrote.
  factory RawMoney.fromJson(Map<String, Object?> json) => RawMoney(
    (json['minorUnits']! as num).toInt(),
    json['currency']! as String,
  );

  /// The amount in the smallest unit of the currency, as most payment services
  /// have it. Below zero it is owed.
  final int minorUnits;

  /// The currency's ISO 4217 code, such as 'EUR'.
  final String currency;

  /// How many of its digits are decimals, by ISO 4217: 2 for the euro, 0 for the
  /// yen, 3 for the Kuwaiti dinar.
  int get fractionDigits => switch (currency) {
    'BIF' ||
    'CLP' ||
    'DJF' ||
    'GNF' ||
    'ISK' ||
    'JPY' ||
    'KMF' ||
    'KRW' ||
    'PYG' ||
    'RWF' ||
    'UGX' ||
    'UYI' ||
    'VND' ||
    'VUV' ||
    'XAF' ||
    'XOF' ||
    'XPF' => 0,
    'BHD' || 'IQD' || 'JOD' || 'KWD' || 'LYD' || 'OMR' || 'TND' => 3,
    'CLF' || 'UYW' => 4,
    _ => 2,
  };

  /// The amount as JSON.
  Map<String, Object?> toJson() => {
    'minorUnits': minorUnits,
    'currency': currency,
  };

  @override
  bool operator ==(Object other) =>
      other is RawMoney &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => 'RawMoney($minorUnits, $currency)';
}
