/// The texts that Pixel's components have by themselves.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The few texts that Pixel words itself. In another language they are those of
/// ui_core's `RawWidgetsLocalizations`.
///
/// To change some of them and keep the others in the user's language, extend
/// this class with [PixelLocalizations.forLocale]. Load your class with a
/// `LocalizationsDelegate<PixelLocalizations>` in the app's
/// `localizationsDelegates`.
///
/// ```dart
/// class AppTexts extends PixelLocalizations {
///   AppTexts(super.locale) : super.forLocale();
///
///   @override
///   String get playLabel => 'Start';
/// }
/// ```
@immutable
class PixelLocalizations {
  /// The English texts.
  const PixelLocalizations() : _translated = null;

  /// The texts in the language of [locale], for a subclass that changes some of
  /// them.
  PixelLocalizations.forLocale(Locale locale)
    : _translated = _translation(locale);

  // The texts in another language; null in English.
  final PixelLocalizations? _translated;

  // The texts for [locale], or null if they are in English.
  static PixelLocalizations? _translation(Locale locale) {
    if (RawTranslations.forLocale(locale, const {}).isEnglish) return null;
    return _PixelLocalizationsShared(RawWidgetsLocalizations.forLocale(locale));
  }

  /// The texts for [context].
  static PixelLocalizations of(BuildContext context) =>
      Localizations.of<PixelLocalizations>(context, PixelLocalizations) ??
      ((Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en'
          ? const PixelLocalizations()
          : _PixelLocalizationsShared(RawWidgetsLocalizations.of(context)));

  /// The name of the button that lets a carousel turn by itself: "Play" in
  /// English.
  String get playLabel => _translated?.playLabel ?? 'Play';

  /// The name of the button that stops a carousel: "Pause" in English.
  String get pauseLabel => _translated?.pauseLabel ?? 'Pause';

  /// The name of the checkbox that selects every row on a page of a data table:
  /// "Select all" in English.
  String get selectAllLabel => _translated?.selectAllLabel ?? 'Select all';
}

// Pixel's texts in another language when the app gives none: ui_core's.
class _PixelLocalizationsShared extends PixelLocalizations {
  const _PixelLocalizationsShared(this._shared);

  final RawWidgetsLocalizations _shared;

  @override
  String get playLabel => _shared.playButtonLabel;

  @override
  String get pauseLabel => _shared.pauseButtonLabel;

  @override
  String get selectAllLabel => _shared.selectAllButtonLabel;
}
