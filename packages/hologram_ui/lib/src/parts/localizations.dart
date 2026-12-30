/// The few texts that Hologram words itself.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Hologram words itself. In another language they are those
/// of ui_core's `RawWidgetsLocalizations`.
///
/// For your own, extend this class and give it to the app with a
/// `LocalizationsDelegate<HologramLocalizations>` in its
/// `localizationsDelegates`.
///
/// ```dart
/// Text(HologramLocalizations.of(context).playLabel)
/// ```
@immutable
class HologramLocalizations {
  /// The texts in English.
  const HologramLocalizations();

  /// The texts for the language at [context]: the app's, or else Hologram's.
  static HologramLocalizations of(BuildContext context) =>
      Localizations.of<HologramLocalizations>(context, HologramLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const HologramLocalizations()
          : _HologramLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The name of the button that starts a carousel: "Play".
  String get playLabel => 'Play';

  /// The name of the button that pauses a carousel: "Pause".
  String get pauseLabel => 'Pause';
}

// Hologram's texts in another language when the app gives none: ui_core's.
class _HologramLocalizationsShared extends HologramLocalizations {
  const _HologramLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get playLabel => _shared.playButtonLabel;

  @override
  String get pauseLabel => _shared.pauseButtonLabel;
}
