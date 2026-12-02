import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../faces.dart';
import '../theme.dart';

/// Each Ledger face's capitals over its em (OS/2 `sCapHeight` over
/// `unitsPerEm`, read from the bundled files): Inter Tight 1490/2048,
/// Instrument Serif 720/1000, Plex Mono 698/1000.
const Map<String, double> _capHeights = {
  'InterTight': 1490 / 2048,
  'InstrumentSerif': .72,
  'PlexMono': .698,
};

/// The cap height, over its size, of the face [style] sets (its family
/// with or without the package's prefix): the `capHeight` an app's face
/// gives in [faces] (the theme's [LedgerTypeface]), else Ledger's own
/// faces', else ui_core's table of known faces; Inter Tight's when it names
/// none.
double ledgerCapHeight(TextStyle? style, [LedgerTypeface? faces]) {
  final family = style?.fontFamily ?? '';
  final bare = family.substring(family.lastIndexOf('/') + 1);
  if (faces != null) {
    for (final face in [faces.sans, faces.serif, faces.mono]) {
      final cap = face.capHeight;
      if (cap != null && face.family != null && face.family == bare) {
        return cap;
      }
    }
  }
  return _capHeights[bare] ??
      RawCapCenter.knownCapHeights[bare] ??
      _capHeights['InterTight']!;
}

/// [label], a one-line label set in [style], drawn with its capitals on its
/// box's middle: every face's label in Ledger's own widgets goes through it,
/// never an icon.
Widget ledgerCapCenter(TextStyle? style, Widget label) => Builder(
  builder: (context) => RawCapCenter(
    capHeightFactor: ledgerCapHeight(
      style,
      LedgerTheme.maybeOf(context)?.typeface,
    ),
    child: label,
  ),
);
