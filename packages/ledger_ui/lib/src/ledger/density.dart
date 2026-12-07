import 'package:ui_core/ui_core.dart' show RawDensity;

/// How tightly Ledger sets its controls and rows, as ui_core's [RawDensity]
/// (Flutter's `VisualDensity` in a look's text): `RawDensity.standard` is
/// the touch size the look is drawn at (a 48 button, a 48 field, a 52 row);
/// each step of `vertical` takes `heightStep` (4) off each, so
/// `RawDensity.comfortable` takes 4 and `RawDensity.compact` 8, and any
/// other step an app gives is drawn as given. Every part that takes a line height reads
/// its height here, so a field, a select and a button that share a line keep
/// one height at every density.
///
/// The default, `RawDensity.adaptivePlatformDensity`, is compact under a pointer
/// (macOS, Windows, Linux) and standard on touch. A tap target stays on
/// ui_core's minimum (40 by 40 by default) at every density: what shrinks is
/// the drawn surface, never the reach.
///
/// ```dart
/// LedgerTheme(
///   data: LedgerThemeData.light().copyWith(density: RawDensity.compact),
///   child: page,
/// )
/// ```
typedef LedgerDensity = RawDensity;
