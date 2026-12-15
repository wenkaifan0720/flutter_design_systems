/// Hologram's own words, the few that ui_core's RawWidgetsLocalizations has
/// no entry for. English by default; an app in another language gives its
/// own through Flutter's localizations.
library;

import 'package:flutter/widgets.dart';

/// The strings Hologram's parts say that ui_core's `RawWidgetsLocalizations`
/// does not carry.
///
/// The class is English. An app in another language subclasses it and gives
/// it to [Localizations] with a `LocalizationsDelegate<HologramLocalizations>`
/// in its `localizationsDelegates`; with none, Hologram says these in English.
///
/// ```dart
/// Text(HologramLocalizations.of(context).playLabel)
/// ```
@immutable
class HologramLocalizations {
  /// English.
  const HologramLocalizations();

  /// The app's [HologramLocalizations] for [context]'s locale, else English.
  static HologramLocalizations of(BuildContext context) =>
      Localizations.of<HologramLocalizations>(context, HologramLocalizations) ??
      const HologramLocalizations();

  /// A carousel's key that starts it turning (English: Play).
  String get playLabel => 'Play';

  /// A carousel's key that stops it turning (English: Pause).
  String get pauseLabel => 'Pause';
}
