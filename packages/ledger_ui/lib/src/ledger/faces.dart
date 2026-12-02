import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';

/// Ledger's three faces, each a ui_core [RawTypeface]: [sans] for every word
/// of the interface, [serif] for figures, titles and monograms (its italic
/// too) and [mono] for amounts, dates and numbers. Ledger's own
/// ([standard]) are the faces it bundles: Inter Tight, Instrument Serif and
/// IBM Plex Mono. An app's face is set by the family its pubspec declares,
/// with its own fallbacks, at Ledger's sizes, weights and tracking; its
/// `capHeight` centres a label by its capitals as Ledger's are (else
/// ui_core's table of known faces, else Inter Tight's).
///
/// ```dart
/// LedgerThemeData.light().copyWith(typeface: LedgerTypeface.standard.copyWith(serif: const RawTypeface(family: 'Fraunces', capHeight: .7)))
/// ```
@immutable
class LedgerTypeface with Diagnosticable {
  /// The three faces; each left out is Ledger's own.
  const LedgerTypeface({
    this.sans = interTight,
    this.serif = instrumentSerif,
    this.mono = plexMono,
  });

  /// Ledger's own: the faces it bundles.
  static const LedgerTypeface standard = LedgerTypeface();

  /// Inter Tight, bundled: every word of the interface.
  static const RawTypeface interTight = RawTypeface(
    family: 'InterTight',
    package: ledgerFontPackage,
    capHeight: 1490 / 2048,
  );

  /// Instrument Serif (regular and italic), bundled: figures, titles and
  /// monograms.
  static const RawTypeface instrumentSerif = RawTypeface(
    family: 'InstrumentSerif',
    package: ledgerFontPackage,
    capHeight: .72,
  );

  /// IBM Plex Mono, bundled: amounts, dates and numbers.
  static const RawTypeface plexMono = RawTypeface(
    family: 'PlexMono',
    package: ledgerFontPackage,
    capHeight: .698,
  );

  /// Every word of the interface.
  final RawTypeface sans;

  /// Figures, titles and monograms.
  final RawTypeface serif;

  /// Amounts, dates and numbers.
  final RawTypeface mono;

  /// These faces with the given ones replaced.
  LedgerTypeface copyWith({
    RawTypeface? sans,
    RawTypeface? serif,
    RawTypeface? mono,
  }) => LedgerTypeface(
    sans: sans ?? this.sans,
    serif: serif ?? this.serif,
    mono: mono ?? this.mono,
  );

  /// [a] before half way, [b] from there: a face does not blend.
  static LedgerTypeface lerp(LedgerTypeface a, LedgerTypeface b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerTypeface &&
          other.sans == sans &&
          other.serif == serif &&
          other.mono == mono;

  @override
  int get hashCode => Object.hash(sans, serif, mono);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawTypeface>('sans', sans))
      ..add(DiagnosticsProperty<RawTypeface>('serif', serif))
      ..add(DiagnosticsProperty<RawTypeface>('mono', mono));
  }
}
