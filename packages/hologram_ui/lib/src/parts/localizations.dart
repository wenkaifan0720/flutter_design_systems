/// The few texts that Hologram words itself.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Hologram words itself. In another language they are those
/// of ui_core's `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [HologramLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<HologramLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends HologramLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get playLabel => 'Start';
/// }
/// ```
@immutable
class HologramLocalizations {
  /// The texts in English.
  const HologramLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  HologramLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final HologramLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static HologramLocalizations? _translation(Locale locale) {
    if (RawTranslations.forLocale(locale, const {}).isEnglish) return null;
    return _HologramLocalizationsShared(
      RawWidgetsLocalizations.forLocale(locale),
    );
  }

  /// The texts for the language at [context]: the app's, or else Hologram's.
  static HologramLocalizations of(BuildContext context) =>
      Localizations.of<HologramLocalizations>(context, HologramLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const HologramLocalizations()
          : _HologramLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The name of the button that starts a carousel: "Play".
  String get playLabel => _translated?.playLabel ?? 'Play';

  /// The name of the button that pauses a carousel: "Pause".
  String get pauseLabel => _translated?.pauseLabel ?? 'Pause';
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
